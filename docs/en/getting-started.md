# Getting started

## 1. Install
```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```
While the repository is private, your GitHub credentials must have access to it.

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
| `.beltcrew/config.json` | Language, profiles, commands, plan file, model per role |
| `.beltcrew/templates/` | Block, task, ADR, PR, incident and release templates |
| `.beltcrew/work/` | One folder per block with the story, plan, tasks and QA report |
| `PLAN.md` | The current state only |

## 3. Work
```text
/beltcrew:start <what you want>
```
The Conductor proposes **full** or **lean** mode and asks if you agree. It then brings you one block proposal to approve, and drives the block until `/beltcrew:close-block`.

## Other AI tools
Codex and Cursor read `AGENTS.md` directly. `/beltcrew:init` adds `GEMINI.md` for Gemini CLI and `.github/copilot-instructions.md` for GitHub Copilot when you choose them. In those tools there are no subagents: the assistant plays each role in turn, following section 5 of `AGENTS.md`.
