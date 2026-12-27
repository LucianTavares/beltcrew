---
name: close-block
description: Close the current Beltcrew block. Runs the full suite, type check, lint and architecture check, collects the scenario report, trims the plan, and presents the closing summary with the suggested next block. Use when all tasks of a block are done, or when the user asks to close the block.
argument-hint: "[block id]"
---

Close block $ARGUMENTS (if empty, the block in progress in the plan). The mode is D1 in its `decisions.md`.

1. Read `.beltcrew/config.json`, the plan, and from `.beltcrew/work/<block-id>/`: `block.md`, `tasks.md`, `decisions.md` and `reviews.md` (MVP: only `brief.md` and `decisions.md`; the mode does not produce the others). Open a task file or `qa-report.md` only for what those leave unclear.
2. **Everything finished?**
   - Full, lean, refactor and squad: every task is **done** and has an approved review in `reviews.md` with no open blocking finding (accepted findings must have their line in `decisions.md`).
   - A delivery still written as a sketch in `block.md` was not built: it is open. When the user closes without it, move it to the plan's open items in one line, as the suggestion for a next block.
   - Squad: also `sh .beltcrew/bin/squad.sh status` says that no copy is open.
   - MVP: every step of the brief's build order is done, and the launch check exists when the brief requires it.
   If not, list what is open and ask the user whether to finish it or close with it pending.
3. **Consolidated validation:** `sh .beltcrew/bin/run-check.sh` for `test`, `typecheck`, `lint` and `architecture` (they need no approval; "SKIPPED" is not a pass). Without that file, run the commands of the config with quiet reporters.
4. **Scenario report.**
   - Full, refactor and squad mode, and any high-risk block: ask `qa` for the final report: every scenario covered, by which means, or pending with the reason. Use the model from `models.qa`, but the escalation model when the block is high risk or the last report said `Confidence: low` (see `/beltcrew:start`, "Models and escalation"). Quote the result lines of step 3; QA does not run the full suite again.
   - Lean: use the scenario tables the Tech Lead left in `reviews.md`. No new call.
   - MVP: list the required tests and the walk through the star flow.
   **Visual proof:** when the block changed a screen, find it in `qa-report.md` or `reviews.md` (MVP: you took it yourself, in the last step with a screen), taken after the last change to the screens. If it is missing or older, have it done now (`/beltcrew:start`, section 3). Close without it only when the user says so, and write "nobody saw this running" in the closing.
5. If the block closes a milestone, check the real-environment proof exists. If it does not, tell the user what must be proven and prepare the walkthrough (or have `qa` do it, when the user asked for that); cloud or paid builds need approval.
6. **Update the plan** (full, refactor and squad mode: `tech-lead`; lean and MVP: you): block in progress "none", open items, next step, one line for this block, the epic's credit (only for accepted results with evidence). In a refactor block, also mark each debt in `docs/architecture/tech-debt.md` as paid, partly paid or dropped. Move longer records of closed blocks, unchanged, to the end of the history file. The plan must end below `planMaxBytes` (default 8000 bytes); if a plan from an earlier version is far above it, do this move now, checking that nothing was lost: what left the plan must be in the history.
7. **Present the closing** with the block closing template: changes, results, code review (who checked, findings fixed and accepted; in an MVP, say plainly what nobody else reviewed), scenarios (✅ / ⏳), the **assumed decisions to review** and the `Debt:` lines from `decisions.md`, open items, escalations to the stronger model (if any), suggested next block (one line of value; in an MVP, the next step is the user trying it, so ask how it went before suggesting more building), improvement suggestions (what, gain, cost). In an MVP, also give the address where the product is running now, checked just before, and say that the proof of the idea is pending.
8. **End the session.** Everything is on disk, and the next block would pay to re-read this one at every step. Recommend `/clear` and give the exact line to paste next, for example `/beltcrew:start <suggested request>`. If the user still has something for this block (questions, commit, PR), do that first; if they prefer to go on here, go on.

Do not commit or push unless the user asks. If they ask for "commit and push", run the validation command first, push without hiding `error` or `rejected`, and open the PR with the PR template, copying the assumed decisions and the code review summary into its review sections.
