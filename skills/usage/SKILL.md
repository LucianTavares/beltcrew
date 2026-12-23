---
name: usage
description: Show how many tokens this project used and their approximate cost, per crew role and per block, from the local Claude Code logs.
disable-model-invocation: true
argument-hint: "[block id | since YYYY-MM-DD]"
---

Filter requested: $ARGUMENTS (empty means everything).

1. From the project root, run `python3 -I "${CLAUDE_PLUGIN_ROOT}/scripts/usage.py" --project .`, adding `--block <id>` or `--since <date>` when asked. It reads only token counts from the local logs and sends nothing anywhere. It needs Python 3; if it is missing, say so and stop.
2. Show the tables of cost per role and per block in the user's language, at most the 10 most expensive blocks. For blocks where the crew worked in parallel, add the time: "crew time" is the sum of what each subagent worked, "elapsed" is the clock, and "at once" is one divided by the other. In a Squad block, "at once" near 1 means the split did not pay off.
3. Add up to three observations that follow from the numbers, each with what to do. Typical ones: the conductor above half of the cost, or with a peak context above 150k → one session per block, heavy work delegated; a role with many runs per block → tasks too small or too many returned rounds; one block far above the others → scope too large.
4. State the limits in one line: dollars are API list prices from the table in the script, not the user's bill or subscription usage; a block is recognized by the files of `.beltcrew/work/<id>/` that were touched, so its boundaries are approximate; logs Claude Code already deleted are not counted.
