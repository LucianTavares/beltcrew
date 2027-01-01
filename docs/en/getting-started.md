# Getting started

## 1. Install
```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```

To try a local copy without installing: `claude --plugin-dir /path/to/beltcrew`.

## 2. Set up a project
Open Claude Code in the project (new or existing) and run `/beltcrew:init`. It will:
1. read the project (manifests, scripts, CI, git hooks, existing AI instructions);
2. propose the stack profiles and the commands that run without approval;
3. ask a few decisions at once: your language, commit policy, plan file, cost preset (see [cost.md](cost.md)), other AI tools, pre-push hook;
4. show a preview and wait for your approval;
5. write the files, merging with what exists, and list them. It never commits.

| Created | Purpose |
| --- | --- |
| `AGENTS.md` | The rules, read by every AI tool |
| `CLAUDE.md` | Imports `AGENTS.md` and adds Claude Code specifics |
| `.claude/settings.json` | Permissions: reading and validation run freely; commit, push and deletions ask; secrets are denied |
| `.claude/rules/` | Rules that load only for matching files (UI, backend, stack) |
| `.beltcrew/config.json` | Language, profiles, commands, plan file, default mode, model per role |
| `.beltcrew/bin/` | `run-check.sh`: runs the validation commands and prints only the result |
| `.beltcrew/templates/` | Block, task, ADR, PR, incident and release templates |
| `.beltcrew/work/` | One folder per block with the story, plan, tasks and QA report |
| `PLAN.md` | The current state only |

## 3. Work
```text
/beltcrew:start <what you want>
```
The Conductor chooses **full** or **lean** mode (or uses the one you name: `/beltcrew:start mvp <idea>`; see [crew.md](crew.md)) and brings you one block proposal to approve, with any questions that really need you. Inside the block, the crew takes the low-risk decisions itself (reversible, local, inside the goal) and records them in `decisions.md`; you review that list at the closing and in the PR. It asks only before anything irreversible, external or that changes the goal.

When a block closes, use `/clear` before the next one: everything needed is on disk, and a long conversation is what costs the most. To continue a block later, run `/beltcrew:start` with no request.

To follow the work in the browser, you do not have to run anything: `/beltcrew:start` opens the panel when a block begins or continues (`"panel": false` in `.beltcrew/config.json` turns this off, and `/beltcrew:panel` reopens or stops it). It is a read-only page on your own machine with the active agent and what it is doing, the tasks, the review, the proofs, and a highlight when the conversation waits for you. You still answer in the conversation. The page follows the agents through the logs of Claude Code; blocks run in other AI tools show only their files.

## Other AI tools
Codex and Cursor read `AGENTS.md` directly. `/beltcrew:init` adds `GEMINI.md` for Gemini CLI and `.github/copilot-instructions.md` for GitHub Copilot when you choose them. In those tools there are no subagents: the assistant plays each role in turn, following section 5 of `AGENTS.md`.
