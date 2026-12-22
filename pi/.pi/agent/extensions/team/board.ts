import { createHash, randomUUID } from "node:crypto";
import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, realpathSync } from "node:fs";
import { join, posix } from "node:path";
import type { DatabaseSync } from "node:sqlite";

const TTL = 30000;
const lead = "coordinator";
function check(ok: unknown, reason: string): asserts ok {
  if (!ok) throw Error(reason);
}
function name(value: string) {
  check(
    /^[a-z][a-z0-9_-]{0,23}$/.test(value || "") && value !== "all",
    "Use a short lowercase role name (not all).",
  );
  return value;
}
function text(value: string) {
  const s = value.replace(/[\x00-\x1f\x7f-\x9f]/g, " ").trim();
  check(s && s.length <= 3000, "Supply 1–3000 characters of text.");
  return s;
}
function git(cwd: string, ...args: string[]) {
  return execFileSync("git", args, {
    cwd,
    encoding: "utf8",
    timeout: 15000,
    stdio: ["ignore", "pipe", "pipe"],
  }).trim();
}
export function location(cwd: string, state: string) {
  const root = realpathSync(git(cwd, "rev-parse", "--show-toplevel"));
  const common = realpathSync(git(root, "rev-parse", "--path-format=absolute", "--git-common-dir"));
  const key = createHash("sha256").update(common).digest("hex").slice(0, 16);
  return { root, common, key, dir: join(state, key) };
}
export const help = `Pi Team — /team <command>
start | join NAME | observe NAME | leave | status | dashboard | tasks | messages | reviews
spawn NAME [assignment] | scout NAME [read-only assignment] | prepare NAME | assign NAME TASK | add TASK | after ID TASK
claim ID | update ID NOTE | block ID REASON | review ID SUMMARY | approve ID | reopen ID
message NAME TEXT | ask NAME TEXT | broadcast TEXT | reserve PATH | release PATH
pause [NAME] | resume [NAME] | stop [NAME] | budget N | done ID
mode [standard|autonomous] (owner sets per project)
Use /team start in the main checkout. Join from a different worktree. No automatic merges.`;

export class Board {
  db: DatabaseSync;
  loc: ReturnType<typeof location>;
  token = randomUUID();
  role: string;
  readonly readOnly: boolean;
  constructor(cwd: string, state: string, role: string, terminal = "manual", readOnly = false) {
    this.readOnly = readOnly;
    check(!readOnly || role !== lead, "Coordinator cannot be an observer.");
    if (readOnly) terminal += " [read-only]";
    this.role = name(role);
    this.loc = location(cwd, state);
    mkdirSync(this.loc.dir, { recursive: true, mode: 0o700 });
    const sqlite = process.getBuiltinModule("node:sqlite");
    check(sqlite, "Pi Team requires Node with node:sqlite (22.13+).");
    this.db = new sqlite.DatabaseSync(join(this.loc.dir, "team.sqlite"));
    try {
      this.db.exec(`PRAGMA busy_timeout=1500; PRAGMA journal_mode=WAL;
        CREATE TABLE IF NOT EXISTS agents(role TEXT PRIMARY KEY, token TEXT, root TEXT, terminal TEXT, seen INTEGER, activity TEXT, control TEXT);
        CREATE TABLE IF NOT EXISTS queue(id INTEGER PRIMARY KEY, sender TEXT, dest TEXT, body TEXT, wake INTEGER, delivered INTEGER DEFAULT 0, at INTEGER DEFAULT(unixepoch()));
        CREATE INDEX IF NOT EXISTS inbox ON queue(dest,delivered,id);
        CREATE TABLE IF NOT EXISTS tasks(id INTEGER PRIMARY KEY, title TEXT, owner TEXT, state TEXT, dependency INTEGER, note TEXT DEFAULT '');
        CREATE TABLE IF NOT EXISTS holds(path TEXT PRIMARY KEY, role TEXT);
        CREATE TABLE IF NOT EXISTS settings(key TEXT PRIMARY KEY, value TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS limits(id INTEGER PRIMARY KEY, wakes INTEGER);
        INSERT OR IGNORE INTO limits VALUES(1,20);`);
      this.tx(() => {
        const live = this.live();
        check(
          !live.some((a) =>
            a.role === role || (!readOnly && !a.terminal.endsWith(" [read-only]") && a.root === this.loc.root)
          ),
          "Role or checkout already active. Use a distinct worktree or wait 30s after a crash.",
        );
        this.run("DELETE FROM holds WHERE role=?", role);
        check(
          role === lead || live.filter((a) => a.role !== lead).length < 4,
          "Four workers already active.",
        );
        this.run(
          `INSERT OR REPLACE INTO agents VALUES(?,?,?,?,?,'idle','run')`,
          role,
          this.token,
          this.loc.root,
          terminal,
          Date.now(),
        );
      });
    } catch (e) {
      this.db.close();
      throw e;
    }
  }
  all(q: string, ...args: (string | number)[]) {
    return this.db.prepare(q).all(...args) as Record<string, any>[];
  }
  run(q: string, ...args: (string | number)[]) {
    return this.db.prepare(q).run(...args);
  }
  tx<T>(fn: () => T): T {
    this.db.exec("BEGIN IMMEDIATE");
    try {
      const result = fn();
      this.db.exec("COMMIT");
      return result;
    } catch (e) {
      this.db.exec("ROLLBACK");
      throw e;
    }
  }
  live() {
    return this.all(
      "SELECT role,root,activity,control,terminal FROM agents WHERE seen>? ORDER BY role",
      Date.now() - TTL,
    );
  }
  guard() {
    const row = this.all("SELECT control FROM agents WHERE role=? AND token=?", this.role, this.token)[0];
    check(row, "Team membership expired. Leave and rejoin.");
    return row.control as string;
  }
  beat(activity: string) {
    this.run("UPDATE agents SET seen=?,activity=? WHERE token=?", Date.now(), activity, this.token);
    return this.guard();
  }
  close() {
    try {
      this.tx(() => {
        if (this.run("UPDATE agents SET seen=0,activity='offline' WHERE token=?", this.token).changes) {
          this.run("DELETE FROM holds WHERE role=?", this.role);
        }
      });
    } finally {
      this.db.close();
    }
  }
  pending() {
    return this.all(
      "SELECT id,sender,body,wake FROM queue WHERE dest=? AND delivered=0 ORDER BY id LIMIT 4",
      this.role,
    );
  }
  acknowledge(id: number) {
    this.run("UPDATE queue SET delivered=1 WHERE dest=? AND id<=?", this.role, id);
  }
  consumeWake() {
    return !!this.run("UPDATE limits SET wakes=wakes-1 WHERE wakes>0").changes;
  }
  send(dest: string, body: string, wake = false) {
    check(
      dest !== this.role && this.all("SELECT role FROM agents WHERE role=?", dest).length,
      "Unknown recipient or self. Check status.",
    );
    this.run("INSERT INTO queue(sender,dest,body,wake) VALUES(?,?,?,?)", this.role, dest, body, Number(wake));
  }
  mode(): "standard" | "autonomous" {
    const value = this.all("SELECT value FROM settings WHERE key='mode'")[0]?.value;
    return value === "autonomous" ? "autonomous" : "standard";
  }
  summary() {
    const rows = this.live().map((a) => `${a.role}: ${a.control === "run" ? a.activity : a.control}`);
    const tasks = this.all("SELECT id,owner,state FROM tasks WHERE state!='done' ORDER BY id LIMIT 8");
    return [
      `Team · ${this.mode()} · ${rows.join("  ")} · wakes ${this.all("SELECT wakes FROM limits")[0].wakes}`,
      tasks.map((t) => `#${t.id} ${t.owner || "-"} ${t.state}`).join(" | ") || "No open tasks",
    ];
  }
  worktree(worker: string, observer = false) {
    check(this.role === lead && name(worker) !== lead && this.guard() === "run", "Active coordinator only.");
    check(!this.live().some((a) => a.role === worker), "Worker already active.");
    if (observer) return this.loc.root;
    const root = join(this.loc.dir, "worktrees", worker), branch = `pi-team/${worker}`;
    if (!existsSync(root)) {
      try {
        git(this.loc.root, "rev-parse", "--verify", "HEAD");
      } catch {
        throw Error("Worktrees need a first local commit. No commit was created.");
      }
      mkdirSync(join(this.loc.dir, "worktrees"), { recursive: true, mode: 0o700 });
      git(this.loc.root, "worktree", "add", "-b", branch, root, "HEAD");
    }
    const where = location(root, this.loc.dir);
    check(
      where.common === this.loc.common && where.root === root &&
        git(root, "branch", "--show-current") === branch,
      "Unexpected worktree or branch. Inspect git worktree list.",
    );
    return root;
  }
  command(input: string, human = false): string {
    const [cmd, arg = "", ...rest] = input.trim().split(/\s+/),
      tail = rest.join(" "),
      body = [arg, ...rest].join(" ");
    const me = this.role, coordinator = me === lead;
    return this.tx(() => {
      const control = this.guard();
      if (cmd === "status") {
        return [
          ...this.summary(),
          ...this.live().map((a) => `${a.role} ${a.root} (${a.terminal})`),
          ...this.all("SELECT * FROM holds").map((h) => `${h.role} reserves ${h.path}`),
        ].join("\n");
      }
      if (cmd === "messages") {
        return this.all("SELECT * FROM queue WHERE sender=? OR dest=? ORDER BY id DESC LIMIT 20", me, me)
          .reverse().map((m) => `${m.id} ${m.sender} → ${m.dest}${m.delivered ? "" : " [queued]"}: ${m.body}`)
          .join("\n") || "No messages";
      }
      if (["tasks", "reviews"].includes(cmd)) {
        return this.all(
          `SELECT * FROM tasks ${cmd === "reviews" ? "WHERE state='review'" : ""} ORDER BY id DESC LIMIT 60`,
        ).map((t) =>
          `#${t.id} ${t.state} ${t.owner || "-"}${
            t.dependency ? " after #" + t.dependency : ""
          }: ${t.title} ${t.note}`
        ).join("\n") || "No tasks";
      }
      if (["pause", "resume", "stop"].includes(cmd)) {
        check(coordinator && (human || (arg && arg !== lead)), "Coordinator only; specify worker.");
        const targets = this.live().filter((a) =>
          a.role !== lead && (!arg || arg === "all" || a.role === arg)
        );
        check(targets.length, "No matching live workers.");
        for (const a of targets) {
          this.run("UPDATE agents SET control=? WHERE role=?", cmd === "resume" ? "run" : cmd, a.role);
        }
        return `${cmd} requested: ${targets.map((a) => a.role).join(", ")}`;
      }
      check(control === "run", "Worker paused or stopping.");
      if (cmd === "mode") {
        if (arg) {
          check(human && coordinator, "Only the owner in the coordinator UI can change team mode.");
          check(!tail && ["standard", "autonomous"].includes(arg), "Use /team mode standard or /team mode autonomous.");
          this.run("INSERT OR REPLACE INTO settings(key,value) VALUES('mode',?)", arg);
        }
        return `Project mode: ${this.mode()}. No automatic merges.`;
      }
      if (cmd === "budget") {
        check(human && coordinator && /^\d{1,3}$/.test(arg), "Coordinator UI only: budget 0–999");
        this.run("UPDATE limits SET wakes=?", Number(arg));
        return `Automatic turns remaining: ${arg}`;
      }
      if (cmd === "message" || cmd === "ask") {
        this.send(name(arg), text(tail), cmd === "ask");
        return "Queued";
      }
      if (cmd === "broadcast") {
        const peers = this.live().filter((a) => a.role !== me);
        for (const a of peers) this.send(a.role, text(body));
        return `Queued for ${peers.length}`;
      }
      if (cmd === "reserve" || cmd === "release") {
        const p = posix.normalize(text(body)).replace(/\/$/, "");
        check(
          p && !posix.isAbsolute(p) && !/^\.\.?($|\/)/.test(p),
          "Use a project-relative file or directory.",
        );
        check(!this.readOnly, "Observers cannot reserve files.");
        if (cmd === "release") {
          check(
            this.run("DELETE FROM holds WHERE path=? AND role=?", p, me).changes,
            "Not your reservation.",
          );
          return "Released";
        }
        this.run(
          "DELETE FROM holds WHERE role NOT IN (SELECT role FROM agents WHERE seen>?)",
          Date.now() - TTL,
        );
        for (const h of this.all("SELECT * FROM holds WHERE role<>?", me)) {
          check(
            !(p === h.path || p.startsWith(h.path + "/") || h.path.startsWith(p + "/")),
            `Reserved by ${h.role}: ${h.path}`,
          );
        }
        this.run("INSERT OR IGNORE INTO holds VALUES(?,?)", p, me);
        return `Reserved ${p}`;
      }
      if (["add", "assign", "after"].includes(cmd)) {
        check(coordinator, "Coordinator only.");
        const title = text(cmd === "add" ? body : tail), owner = cmd === "assign" ? name(arg) : "";
        const dep = cmd === "after" ? this.all("SELECT * FROM tasks WHERE id=?", arg)[0] : undefined;
        check(cmd !== "after" || dep, "Unknown prerequisite.");
        const id = this.run(
          "INSERT INTO tasks(title,owner,state,dependency) VALUES(?,?,?,?)",
          title,
          owner,
          owner ? "active" : dep && dep.state !== "done" ? "waiting" : "ready",
          dep?.id || 0,
        ).lastInsertRowid;
        if (owner) this.send(owner, `Assigned #${id}: ${title}`, true);
        return `Created #${id}`;
      }
      const task = this.all("SELECT * FROM tasks WHERE id=?", arg)[0];
      check(task, "Unknown command or task. Use /team help.");
      let owner = task.owner, state = task.state;
      if (cmd === "claim") {
        check(!coordinator, "Assign work to a worker for independent review.");
        check(state === "ready", "Task not ready.");
        owner = me;
        state = "active";
      } else if (cmd === "reopen") {
        check(
          coordinator && state !== "waiting" && state !== "done",
          "Coordinator only; cannot reopen waiting/done tasks.",
        );
        owner = "";
        state = "ready";
      } else if (cmd === "approve") {
        check(
          coordinator && state === "review" && owner !== me,
          "Coordinator must review another worker’s submission.",
        );
        state = "approved";
      } else if (cmd === "done") {
        check(
          coordinator && (human || this.mode() === "autonomous") && state === "approved" && owner !== me,
          "Owner confirmation via /team done ID in standard mode; requires an approved worker task in either mode.",
        );
        state = "done";
        this.run("UPDATE tasks SET state='ready' WHERE dependency=? AND state='waiting'", task.id);
      } else {
        check(
          owner === me && ["active", "blocked"].includes(state) &&
            ["update", "block", "review"].includes(cmd),
          "Only the owner can update, block or submit active work.",
        );
        state = cmd === "update" ? "active" : cmd === "block" ? "blocked" : "review";
        text(tail);
      }
      this.run(
        "UPDATE tasks SET owner=?,state=?,note=? WHERE id=?",
        owner,
        state,
        tail || task.note,
        task.id,
      );
      const dest = coordinator ? task.owner : lead;
      if (dest && dest !== me && this.all("SELECT role FROM agents WHERE role=?", dest).length) {
        this.send(dest, `#${arg} ${state}: ${tail}`, state === "blocked" || state === "review");
      }
      return `#${arg} ${state}`;
    });
  }
}
