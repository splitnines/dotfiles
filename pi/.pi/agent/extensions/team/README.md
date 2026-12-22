# Local Pi Team

An opt-in Pi extension for trusted Git repositories, not part of any particular project. Requires Pi (tested on 1.11.0), Node with `node:sqlite` (22.13+), Git, and tmux for automatic launch. No database service, network listener, or npm install. In an existing Pi session run `/reload` first. Use the default `/agent` profile; restricted profiles can disable the tool. Team roles are independent of that global profile setting.

## Quick start

In the main checkout, enter these individually in Pi:

```text
/team start
/team scout reviewer Read SPECIFICATION.md and report three unresolved decisions. Do not change files.
/team status
/team tasks
```

`scout` starts a Pi session in the **current** checkout with an agent tool allowlist (read, find, ls, grep, team_coord). It can inspect uncommitted files and works before the first commit. To start an observer manually, launch Pi in a second terminal in that checkout and run `/team observe reviewer` instead. Pick a unique name for each live role.

After the first local commit, use `/team spawn engine TASK` for a coding worker, or `/team spawn engine` followed by `/team assign engine TASK`. This creates a local `pi-team/engine` branch and a separate worktree at the coordinator's HEAD, **not including uncommitted changes**. Reusing a name reuses its existing checkout, including unfinished work. It does not automatically update its base. Inspect `git worktree list` and `git status` before reuse. For a manual coding session use `/team prepare engine`, start `pi` at the printed path and run `/team join engine`. Busy checkouts cannot take a second writer. Don't run independent writers outside the team there.

After `/team start`, the coordinator model can use the `team_coord` tool to launch workers and coordinate their work in response to normal prompts. Example: “Use two read-only scouts to compare the UI and engine contracts; collect their findings. Do not edit files.” Workers start fresh Pi sessions using normal Pi defaults, not copies of this conversation. Include requirements, limits, and file names in each assignment. Do not change your global `/agent` profile while workers are active.

## Visibility and control

- `/team` or `/team help`: commands. `/team dashboard`: toggle the live widget. `/team status`: roles, checkouts, tmux names and reservations.
- From a second terminal use the printed `tmux attach -t pit-…` command. Inside tmux use `tmux switch-client -t NAME`. Detach using your tmux prefix followed by `d`. Type directly in any worker's Pi session. Accept any Pi trust prompts manually, then assign the task if startup timed out.
- `/team message NAME TEXT` delivers context without starting an idle model. `/team ask NAME TEXT` requests a response. `/team broadcast TEXT` informs all other active members. `/team messages` shows the last 20 incoming/outgoing records, including queued items. Offline direct messages persist by role. Delivery means handed to Pi, not that the agent acted on it. Delivery is polled every 1.5 seconds. Messages are not slash commands or human approvals.
- `/team pause [NAME]` requests cancellation of current work and suspends delivery. `/team resume [NAME]` resumes delivery; use `ask` to restart interrupted work. `/team stop [NAME]` requests worker shutdown. Without a name these target all live workers, not the coordinator. Manually joined workers leave team mode but their interactive Pi stays open. `/team leave` disconnects this session. Stop workers before leaving: they can continue independently. After a crash allow 30 seconds for membership expiry. Manual participants must rejoin after `/reload`.
- Maximum four workers per project. `/team budget N` (human coordinator only) sets the remaining shared automatic wake/steering batches to 0–999, initially 20 per project. Assignments, questions, blocks and reviews can wake idle agents. Ordinary messages can steer active ones. At zero, messages still arrive but do not request more turns. Increasing the budget doesn't replay prior items; use `ask`. This is **not a spending or token cap**. Each Pi process uses its own model and billing. Inspect `/session` in each. Local coordination does not make hosted model inference offline.

## Project autonomy

`/team mode` shows the current mode. Only the human at the coordinator UI can select `/team mode autonomous` or `/team mode standard`. The setting persists in this project's local SQLite database across sessions and is shared by its worktrees. Other repositories default to standard. Updated instructions apply on the next agent run; changing mode does not launch workers or replenish wakes.

Autonomous mode delegates routine implementation, scoped worker-branch commits, testing, and review follow-up within the requested milestone. After checking review evidence the coordinator may mark an approved task done to release dependencies. This is board bookkeeping, **not** Git integration. Architecture and scope changes, destructive operations, and final integration still require the owner. No automatic merges or publishing.

## Task workflow

1. Coordinator: `assign NAME TASK` for immediate work, `add TASK` for an unassigned task, or `after ID TASK` for a task waiting on another. Use `/team` before each command in the UI. IDs are numeric without `#`.
2. Worker: `claim ID` on a ready task. `reserve PATH` and `release PATH` use repository-relative files or directories. Reservations are advisory, checked for ordinary Pi edits/writes and released on exit. `update ID NOTE` or `block ID REASON` reports progress. `review ID SUMMARY` submits the work; include the branch, relevant changes and test results. To inspect another worktree from a reviewer, provide the exact paths or committed branch to inspect.
3. Coordinator: `reviews`, then `approve ID` after review or `reopen ID` to release an unfinished task for a new claim. `tasks` shows up to 60 recent items. `approve` does not merge anything. In standard mode only the human coordinator can mark approved work `done ID`; in autonomous mode the coordinator agent can also close verified work. Dependent tasks then become ready.

## Boundaries

A per-repository SQLite database and worktrees live under `${XDG_STATE_HOME:-~/.local/state}/pi-team/<project-key>/` (derived from Git's common directory). The DB contains local message text, tasks and role state in plaintext. No automatic cleanup of history, worktrees or branches. Don't delete the directory while it contains work. Never put secrets in messages.

Team mode is coordination for trusted agents, **not a security sandbox**. It instructs agents to ask before architecture changes and final integration, checks common risky shell commands, and does not provide automatic merging or publication. Shell filters cannot enforce arbitrary command semantics, file isolation, or network isolation. Human terminal commands are not subject to the model tool gate. Review changes and use OS-level isolation for untrusted work. Use the same user and local filesystem for all members.

Test with `node --test board.test.ts` from this directory on Node 24+. To remove, stop workers and leave team mode, move this extension directory outside Pi's extension paths and `/reload`. This does not delete project state.
