---
name: update
description: Update a project's Beltcrew files to the installed plugin version, showing a diff for approval before changing anything.
disable-model-invocation: true
---

1. Read `.beltcrew/config.json` and compare its `beltcrewVersion` with `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`. Read `${CLAUDE_PLUGIN_ROOT}/CHANGELOG.md` for the versions in between.
2. For each generated file (`AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.claude/rules/`, `.beltcrew/templates/`, `.beltcrew/bin/` (copies of `${CLAUDE_PLUGIN_ROOT}/scripts/run-check.sh`, `${CLAUDE_PLUGIN_ROOT}/scripts/squad.sh`, `${CLAUDE_PLUGIN_ROOT}/scripts/look.mjs` and `${CLAUDE_PLUGIN_ROOT}/scripts/lib.sh`), adapters, and project copies of crew agents in `.claude/agents/`), rebuild what the new version would generate with the project's current config, and compare it with the file in the project.
3. Separate the differences into: changes from the new Beltcrew version (proposed), and changes the project made itself (always kept). Never drop a project rule or decision.
   When the new version adds config keys the project does not have (for example `costPreset`, `models` and `escalation` in 0.3), propose them with their defaults (the **balanced** preset from `/beltcrew:init`) and ask the user's choice in the same approval. For 0.4: `defaultMode` (`auto`; when the project's decisions show the user keeps choosing one mode, propose that one), `planMaxBytes` (8000) and `contextWarnTokens` (150000).
   When the plan file is above `planMaxBytes`, propose the 0.4 plan layout: current state and one line per closed block stay; longer records move, unchanged, to the end of the history file. Show the sizes before and after. Blocks in progress keep their task format.
   For 0.5: when the project has its own `.claude/agents/tech-lead.md`, its review instructions are no longer used, because reviewing moved to `tech-lead-review`. Show the user the project's own review rules and propose a `.claude/agents/tech-lead-review.md` that keeps them.
   For 0.6: `squad.maxDevelopers` (3) and `squad.setup` (see `{{SQUAD_SETUP}}` in `/beltcrew:init`), plus the permission for `squad.sh`. A project copy of `.claude/agents/developer.md` or `tech-lead.md` needs the new Squad part; without it, Squad mode must not be used.
   For 0.7, in projects with screens: `commands.preview` and `previewDir` (see `{{CMD_PREVIEW}}` in `/beltcrew:init`; run the command once to prove it), the permission for `look.mjs` and rule U13. Project copies of `qa.md` or `tech-lead-review.md` need the new visual proof part.
   For 0.8: the two new rules in `AGENTS.md` (sections 2 and 15) and the template `ops-status.md`. When the plan holds setup steps of external services, say that `/beltcrew:connect` can move them to `docs/ops-status.md`; do not move them here.
   For 0.9: sections 5 and 6 of `AGENTS.md` and the templates `block-proposal.md` and `tasks-index.md`. Project copies of `architect.md`, `tech-lead.md` or `qa.md` need the new part about planning only the next delivery. A block in progress keeps the plan and the tasks it already has.
   For 0.10: nothing changes in the project; `/beltcrew:panel` comes with the plugin.
   For 0.11: the line **Value:** in the template `task.md`, and in project copies of `tech-lead.md` the part about it. When a block is in progress, also propose that line, in the user's language, for each of its tasks that does not have one: one sentence for someone who is not technical, taken from the task and the story, added above its goal and changing nothing else.
4. Show the user a summary per file and the diffs, with the changelog entries that explain them. Ask once for approval; the user may accept per file.
5. Apply the approved changes, bump `beltcrewVersion` in the config, and list what changed. Do not commit.
