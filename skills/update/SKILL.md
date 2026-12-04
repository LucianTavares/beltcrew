---
name: update
description: Update a project's Pitcrew files to the installed plugin version, showing a diff for approval before changing anything.
disable-model-invocation: true
---

1. Read `.pitcrew/config.json` and compare its `pitcrewVersion` with `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`. Read `${CLAUDE_PLUGIN_ROOT}/CHANGELOG.md` for the versions in between.
2. For each generated file (`AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.claude/rules/`, `.pitcrew/templates/`, adapters), rebuild what the new version would generate with the project's current config, and compare it with the file in the project.
3. Separate the differences into: changes from the new Pitcrew version (proposed), and changes the project made itself (always kept). Never drop a project rule or decision.
4. Show the user a summary per file and the diffs, with the changelog entries that explain them. Ask once for approval; the user may accept per file.
5. Apply the approved changes, bump `pitcrewVersion` in the config, and list what changed. Do not commit.
