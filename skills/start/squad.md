# Squad mode

Full mode with up to 3 developers at the same time. It buys **time**, not tokens: the same tasks cost about the same or a little more. It only pays off when the tasks are truly independent, so most of the work here is proving that before anyone codes.

## 1. Proposal
Follow section 2 of `/beltcrew:start` in full mode, with these differences:
- When parts built apart talk to each other (API and screen, module and module), delegate to `architect` for the **contract** between them: names, types, errors, one example. It is written before the block is approved.
- Tell `tech-lead` the mode is squad. It plans the **waves** in `block.md`:
  1. **Foundation** (one task, alone): the contract in code, shared types, schema and migrations, new dependencies, anything two tasks would need.
  2. **Wave** (2 or 3 tasks at the same time): each owns its files.
  3. **Integration** (one task, alone): what connects the parts (routes, menus, exports, texts) and the test that goes through all of them.
- Two tasks are independent only when **all** of these hold: no file changed by both; neither needs the other's code, only the contract; neither changes the database schema, the lockfile or a shared configuration; their tests can run at the same time (no shared database, port or fixture, or one per task). High-risk tasks (`AGENTS.md` section 2) run alone, never in a wave.
- **Not worth it?** With fewer than 2 independent tasks, or tasks a developer finishes in a couple of minutes (most small screens and functions), say so in the proposal and plan the block in full mode. Forcing a split costs more than it saves.
- The proposal shows the waves and who owns which files, in one short table.

## 2. Before the wave
Finish, review and accept the foundation first: a mistake there is copied into every task. Then:
1. `sh .beltcrew/bin/squad.sh open <task-id> <task-id> [<task-id>]`, all the tasks of the wave in one call. Each gets a copy of the project as it is now, uncommitted work included, and the command prints its folder. If `squad.sh` is missing, suggest `/beltcrew:update` and run the tasks one at a time.
2. If the setup fails or a check needs something that is not in the copy (ignored files such as `.env` are never copied), do not work around it: run the wave one task at a time in the project, and record why.

## 3. The wave
- Call one `developer` per task, **all in the same message**, so they run at the same time. Give each one: the absolute path of its task file, the absolute path of its copy, and "Squad: work only inside your copy". Do **not** use the subagent's own worktree isolation: that copy starts from the last commit and would miss the block's uncommitted work.
- While they work, do not edit the project and do not start other work in it.
- A developer that needs a file it does not own sends that need back. Small and additive: give it to the integration task. It changes the contract: let the others finish, then decide with `tech-lead` what has to be redone. Never let two tasks change the contract on their own.
- One task returned or failed does not stop the others.

## 4. Bring it together
1. `sh .beltcrew/bin/squad.sh status`: compare the files of each task with what it owns. A file changed by more than one task is a planning mistake: look at both changes before collecting.
2. `squad.sh collect <task-id>`, one at a time. On `CONFLICT` nothing was changed: keep the collected ones and give the patch named in the output to a `developer`, to apply by hand in the project. On `WARNING`, find out who changed those files (the user, or a developer outside its copy) before going on.
3. `squad.sh close <task-id>` for each. It refuses to remove work that was not collected.
4. Copy the decisions the developers reported to `decisions.md`.
5. Run the targeted tests of the whole wave in the project. What passed apart may fail together, and only this result counts as evidence.
6. Run the integration task, one developer, in the project itself.

## 5. Checks
After the integration, as in full mode, in one call each: `tech-lead-review` for the whole wave (also: does each part follow the contract, was the same helper written twice), then `qa`, whose first scenario is the flow that goes through all the parts. Fixes are made by **one** developer in the project, not by a new wave, unless they are large and independent.

A block with more than one wave repeats sections 2 to 4 for each, and checks each wave before opening the next.

## Resuming
After `/clear`, run `squad.sh status` first: open copies may hold finished work that was not collected. Read the task's **Evidence** to know whether it was finished; if not, call a new `developer` on the same copy.

At closing, `squad.sh status` must say that nothing is open. In the closing, say how long the wave took compared with the sum of its tasks (`/beltcrew:usage` shows it), so the user knows whether Squad paid off.
