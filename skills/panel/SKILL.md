---
name: panel
description: Open a local, read-only page that follows the Beltcrew block while the crew works - who is active and on what, tasks, review, proofs, and what waits for the user.
disable-model-invocation: true
argument-hint: "[stop]"
---

Request: $ARGUMENTS (empty: open the panel)

`/beltcrew:start` already opens the panel when a block begins; this command opens it again or stops it. To turn the automatic opening off, set `"panel": false` in `.beltcrew/config.json`.

1. From the project root, run `python3 -I "${CLAUDE_PLUGIN_ROOT}/scripts/panel.py" --project .`, adding `--stop` when the user asked to stop it. The command returns at once: the page is served by a process of its own, and running it again gives the address of the one already open. It needs Python 3; if it is missing, or the command fails, show its message and stop.
2. Reply in the user's language, in at most three lines: the address; that the page only reads and the answers are still given here in the conversation; that it stops by itself 30 minutes after the page is closed, or with `/beltcrew:panel stop`.
3. Do not open, read or check the page yourself, and do not keep track of it afterwards: following the block there costs no tokens.

When asked what it reads: the files of `.beltcrew/work/`, the plan, and the logs Claude Code keeps on this machine. It shows the last message of the conversation only while it waits for the user, and of a command only its description or the program's name. It answers only to this machine.
