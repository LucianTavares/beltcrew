---
name: close-block
description: Close the current Beltcrew block. Runs the full suite, type check, lint and architecture check, collects QA's scenario report, updates the plan, and presents the closing summary with the suggested next block. Use when all tasks of a block are done, or when the user asks to close the block.
argument-hint: "[block id]"
---

Close block $ARGUMENTS (if empty, the block marked in progress in the plan).

1. Read `.beltcrew/config.json`, the plan, and `.beltcrew/work/<block-id>/` (block, tasks, reviews, qa-report).
2. Check every task is **done** and has an approved review in `reviews.md` with no open blocking finding (accepted findings must have their line in `decisions.md`). If not, list what is open and ask the user whether to finish it or close with it pending.
3. Run the consolidated validation from the config: `test`, `typecheck`, `lint` and `architecture` when it is set and not "none" (they need no approval). Keep the real output.
4. Ask `qa` for the final scenario report of the block: every scenario covered, by which means, or pending with the reason. Use the model from `models.qa` in the config, but the escalation model when the block is high risk or QA's last report said `Confidence: low` (see `/beltcrew:start`, "Models and escalation"). Pass the validation output from step 3 by path or quote its summary; QA does not run the full suite again.
5. If the block closes a milestone, check the real-environment proof exists. If it does not, tell the user what must be proven and prepare the walkthrough; building or installing needs approval.
6. Have `tech-lead` update the plan: 3 to 5 lines for the block, the status table, and the epic's credit (only for accepted results with evidence). In lean mode, update it yourself.
7. Present the closing with the block closing template: changes, results, code review (findings fixed and accepted), scenarios (✅ / ⏳), the **assumed decisions to review** from `decisions.md`, open items, escalations to the stronger model (if any), suggested next block (one line of value), improvement suggestions (what, gain, cost).
8. Ask the user whether to continue with the suggested next block.

Do not commit or push unless the user asks. If they ask for "commit and push", run the validation command first, push without hiding `error` or `rejected`, and open the PR with the PR template, copying the assumed decisions and the code review summary into its review sections.
