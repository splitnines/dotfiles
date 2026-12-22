import { test } from "node:test";
import assert from "node:assert/strict";
import { mkdtempSync, rmSync } from "node:fs";
import { join } from "node:path";
import { tmpdir } from "node:os";
import { execFileSync } from "node:child_process";
import { Board } from "./board.ts";

test("project isolation, ownership, reservations, dependencies and human integration", (t) => {
  const dir = mkdtempSync(join(tmpdir(), "team-test-"));
  const repo = join(dir, "repo"), other = join(dir, "other"), state = join(dir, "state");
  const boards: Board[] = [];
  function open(path: string, who: string, observe = false) {
    const board = new Board(path, state, who, "manual", observe);
    boards.push(board);
    return board;
  }
  t.after(() => {
    for (const b of boards) b.close();
    rmSync(dir, { recursive: true, force: true });
  });
  for (const path of [repo, other]) execFileSync("git", ["init", "-q", path]);
  const lead = open(repo, "coordinator"), scout = open(repo, "reviewer", true);
  assert.throws(() => lead.worktree("dev"), /first local commit/);
  assert.throws(() => open(repo, "second"), /already active/);
  assert.throws(() => scout.command("reserve src"), /Observers/);
  assert.throws(() => scout.worktree("worker"), /coordinator/);
  assert.throws(() => lead.worktree("../evil"), /lowercase/);
  execFileSync("git", [
    "-c",
    "user.name=test",
    "-c",
    "user.email=test@example.invalid",
    "commit",
    "--allow-empty",
    "-qm",
    "test",
  ], { cwd: repo });
  const dev = open(lead.worktree("dev"), "dev");
  assert.equal(dev.loc.key, lead.loc.key);
  const independent = open(other, "coordinator");
  lead.command("add Develop");
  lead.command("after 1 Check");
  assert.equal(independent.command("tasks"), "No tasks");
  dev.command("claim 1");
  assert.throws(() => scout.command("claim 1"), /not ready/);
  assert.throws(() => scout.command("claim 2"), /not ready/);
  dev.command("reserve src");
  assert.throws(() => lead.command("reserve src/x"), /Reserved/);
  dev.command("release src");
  lead.command("reserve src/x");
  dev.command("review 1 tests pass");
  lead.command("approve 1");
  assert.throws(() => lead.command("done 1"), /Owner confirmation/);
  lead.command("done 1", true);
  scout.command("claim 2");
  assert.throws(() => dev.command("approve 2"), /Coordinator/);
  lead.command("pause dev");
  assert.throws(() => dev.command("message reviewer hi"), /paused/);
  lead.command("resume dev");
  dev.command("ask reviewer what changed?");
  const msg = scout.pending().at(-1)!;
  assert.equal(msg.body, "what changed?");
  assert.equal(msg.wake, 1);
  scout.acknowledge(msg.id);
  assert.deepEqual(scout.pending(), []);
  lead.command("budget 1", true);
  assert.equal(dev.consumeWake(), true);
  assert.equal(scout.consumeWake(), false);
  assert.throws(() => lead.command("assign nobody should rollback"), /Unknown/);
  assert.doesNotMatch(lead.command("tasks"), /rollback/);
  assert.equal(lead.mode(), "standard");
  assert.throws(() => lead.command("mode autonomous"), /owner/);
  assert.throws(() => dev.command("mode autonomous", true), /owner/);
  assert.throws(() => lead.command("mode unlimited", true), /standard/);
  lead.command("mode autonomous", true);
  assert.equal(dev.mode(), "autonomous");
  assert.equal(independent.mode(), "standard");
  assert.equal(lead.consumeWake(), false);
  assert.throws(() => lead.command("budget 100"), /UI only/);
  lead.command("after 2 Follow-up");
  scout.command("review 2 checked");
  assert.throws(() => lead.command("done 2"), /approved/);
  lead.command("approve 2");
  assert.throws(() => dev.command("done 2"), /Owner confirmation/);
  lead.command("done 2");
  assert.equal(dev.command("claim 3"), "#3 active");
  dev.command("review 3 verified");
  lead.command("approve 3");
  lead.command("mode standard", true);
  assert.throws(() => lead.command("done 3"), /Owner confirmation/);
  lead.command("stop dev");
  assert.equal(dev.guard(), "stop");
});
