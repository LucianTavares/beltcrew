---
name: init
description: Set up Beltcrew in the current project - detect the stack, choose profiles, generate AGENTS.md, CLAUDE.md, permissions, area rules, plan and adapters for other AI tools, with a preview before writing anything.
disable-model-invocation: true
argument-hint: "[mvp] [profile ids, optional]"
---

Set up Beltcrew in this project. Arguments: $ARGUMENTS (`mvp` means the short setup below; the rest are profile ids; empty means detect them).

The plugin's files are under `${CLAUDE_PLUGIN_ROOT}`: the core rules (`core/AGENTS.base.md`), area rules (`core/rules/`), templates (`core/templates/`), adapters (`core/adapters/`) and profiles (`profiles/<id>/profile.yaml`, see `profiles/README.md`).

Treat this as one block: read, propose, get **one** approval, write, report. Do not commit or push.

**Short setup (`mvp`):** for a new idea. Set `defaultMode` to `mvp` and ask only the user's language (when it is not obvious), the stack (with your recommendation) and the plan to charge or store personal data (yes or no). Take the default for everything else in step 3, write `<to be defined>` where the project does not know yet, and show those defaults in the preview.

## 1. Read the project
Read, when present: `README`, the manifest files (`package.json`, `pubspec.yaml`, `pyproject.toml`, `go.mod`, `app.json`, ...), lockfiles, scripts for test, lint, type check and build, CI workflows, git hooks (`.githooks/`, `.husky/`, `lefthook.yml`), and existing AI instructions (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursorrules`, `.cursor/rules/`). If `.beltcrew/config.json` already exists, stop and suggest `/beltcrew:update`.

If the project is empty or new, ask the user which stack they plan to use and go on with that.

## 2. Choose profiles
Match the `detect` hints of every profile against the project. Propose the matching profiles (most specific first, for example `mobile-expo` rather than `node`). If none matches, propose `generic`. In a monorepo, propose one profile per app folder and scope area rules to each folder.

Merge them: apply `extends` first (in order), then the profile itself. Replace every command with what really exists in the project (read the scripts and the package manager from the lockfile). A command that does not exist is marked "none", never invented. The `architecture` command (a check of dependency direction between layers) is set only when the project already has that tool configured; otherwise it is "none", and the report suggests the profile's tool as an improvement (installing it is a new dependency, so it is high risk).

## 3. Ask the open decisions (one question round)
With your question tool, ask together:
- **Language** to talk to the user (default: the language the user is writing in). Code and identifiers default to English.
- **Commit policy**: "the user commits and pushes; the assistant does it only when asked" (default), or "the assistant may commit after each approved task".
- **Plan file** name (default `PLAN.md`) and history file (default `docs/history.md`).
- **Mode**: **auto** (default: the Conductor picks full or lean for each request), or one fixed for the project: `full`, `lean` or `mvp`. Any request can still name another.
- **Cost preset**, which sets the model of each role (see the table below): **balanced** (default), **economy** or **quality**.
- **Other AI tools** used besides Claude Code: Codex, Cursor, GitHub Copilot, Gemini CLI.
- **Pre-push hook**: install one that runs the validate command, if the project has none.
- Values the profiles leave in `<angle brackets>` (main flows, monitoring and analytics tools, dialog component...). "Not yet" is a valid answer: write `<to be defined>`.

### Cost presets
| Role | economy | balanced (default) | quality |
| --- | --- | --- | --- |
| product-owner | haiku | sonnet | inherit |
| architect | sonnet | inherit | inherit |
| tech-lead | sonnet | inherit | inherit |
| developer | sonnet | inherit | inherit |
| qa | haiku | haiku | inherit |

`inherit` means the model of the user's main conversation. Every preset uses `escalation.model: opus` and `escalation.afterFailedChecks: 2`. Write the preset name to `costPreset` and the role models to `models`; the user may edit any single value later.

## 4. Preview and approve
Show the user, in their language: the profiles, the resolved commands and local scripts (which run without approval), the cost preset and the model of each role, the files that will be created or merged, and anything in existing AI instructions that conflicts with Beltcrew's rules. Ask once: "Apply this setup?"

## 5. Write
Fill every `{{PLACEHOLDER}}` from the decisions; none may remain. Merge, never overwrite: when a file exists, keep the project's own rules and add Beltcrew's, then show the diff.

| File | From |
| --- | --- |
| `AGENTS.md` | `core/AGENTS.base.md`. `{{VERSIONING_EXTRA}}`: when a profile has `unique_build_code: true`, add the build code rule from that profile's rules; otherwise remove the line. `{{AREA_RULES_INDEX}}`: one line per installed rule file, "`<paths>` → `.claude/rules/<file>`". `{{PROJECT_DECISIONS}}`: the decisions from step 3, dated. Remove sections that do not apply (for example UI rules in a CLI) and tell the user what was removed. |
| `CLAUDE.md` | `core/adapters/CLAUDE.md` |
| `.claude/settings.json` | `core/adapters/settings.json`; `{{ALLOW_VALIDATION_COMMANDS}}` becomes one `Bash(<command>:*)` entry per existing test, typecheck, lint, architecture and validate command, plus the project's low-risk local scripts (`AGENTS.md` section 2: build, dev server, format, codegen). Never allow scripts that deploy, publish, release, migrate data or install new packages. Merge with existing permissions. |
| `.claude/rules/` | the core area rules the profiles list (`ui.md`, `backend.md`) with their `paths`, plus each profile's `rules` files |
| `.beltcrew/config.json` | `core/adapters/config.json`, with `profiles` filled, `defaultMode`, and `costPreset`, `models` from the chosen cost preset. `{{CMD_PREVIEW}}` and `{{PREVIEW_DIR}}`: for a project with screens, the command that builds a version that opens in a browser, and its folder inside the project, ignored by git; for example `npx expo export -p web --output-dir .beltcrew/logs/web` with `.beltcrew/logs/web` (needs `react-dom` and `react-native-web`; when missing, suggest them as a dependency), or `flutter build web` with `build/web`. Use "none" in both when there are no screens or the product only runs with a server (Next.js, Django): the crew then opens the development server. `{{SQUAD_SETUP}}`: the command that prepares a fresh copy of the project (a git worktree without ignored files) so its tests run, or "none". It installs from the existing lockfile, never new packages: for example `npm ci` in a workspace monorepo, `uv sync` in Python. A single Node package and Go usually need "none", because the copy sits inside the project folder and Node finds the project's `node_modules`. Tests that use one shared database or port need one per task: the variable `BELTCREW_TASK` holds the task id in the setup and in the checks |
| `.beltcrew/templates/` | every file in `core/templates/` (so any AI tool can use them) |
| `.beltcrew/bin/` | `${CLAUDE_PLUGIN_ROOT}/scripts/run-check.sh`, `${CLAUDE_PLUGIN_ROOT}/scripts/squad.sh`, `${CLAUDE_PLUGIN_ROOT}/scripts/look.mjs` and `${CLAUDE_PLUGIN_ROOT}/scripts/lib.sh`, copied unchanged. Then run `sh .beltcrew/bin/run-check.sh lint` (or another fast check) once to prove it works |
| `.beltcrew/work/.gitkeep`, `docs/architecture/decisions/.gitkeep` | empty |
| architecture ADR | not written by init. When the project already has code, the report suggests running the Architect once (`/beltcrew:start document the current architecture`) so reviews have a map to check against, and `/beltcrew:refactor` to see what is worth improving |
| plan file | `core/templates/plan.md`; `{{VERSION_CODES_TABLE}}` becomes a "Version codes" table (code, version, branch, track, content) when a profile has unique build codes, otherwise nothing |
| history file | a title and one line saying the records of closed blocks are added at the end and never rewritten |
| `GEMINI.md` | `core/adapters/GEMINI.md`, only if Gemini CLI was chosen |
| `.github/copilot-instructions.md` | `core/adapters/copilot-instructions.md`, only if Copilot was chosen |

Codex and Cursor read `AGENTS.md` directly. Before writing an adapter, check that tool's current documentation if anything looks outdated.

The pre-push hook, if chosen: write `.githooks/pre-push` running the validate command, then show the command `git config core.hooksPath .githooks` with its effect and run it only after approval.

## 6. Report
List the files created and merged, what was removed or left `<to be defined>`, and the next step: "Describe what you want to build and run `/beltcrew:start <request>`" (or `/beltcrew:start mvp <idea>`). Suggest a commit message; the user commits.

The crew agents come from the plugin (`beltcrew:product-owner`, `beltcrew:architect`, `beltcrew:tech-lead`, `beltcrew:tech-lead-review`, `beltcrew:developer`, `beltcrew:qa`). If the user wants to customize them for this project, copy them to `.claude/agents/` with the same names: the Conductor prefers the project's copies.
