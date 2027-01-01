# Cost and models

Beltcrew spends tokens in two ways: the **model** each role runs on, and the **context** each role carries. Most of the cost is in the second one, and in one place: your main conversation.

## Where the tokens go (measured)

Two real mobile projects, November and December 2026 (Beltcrew 0.1 to 0.3; most of project B is from before it adopted Beltcrew), token counts from the local logs at list prices:

| Project | Conductor (main conversation) | Developer | Tech Lead + QA | PO + Architect |
| --- | --- | --- | --- | --- |
| A: 25 blocks, most of them without Tech Lead and QA | 60% | 26% | 12% | 2% |
| B: mostly a plain conversation, without the crew | 96% | 2% | 2% | 0% |

- **Turning the reviewers off moves the cost more than it cuts it.** In the days project A worked with only Conductor and Developer, the Conductor was 92% of the cost: it took over the tests and the emulator.
- **Long sessions are expensive.** They lasted days and passed 360k tokens, all re-read at every step. Re-reading above 100k tokens alone was 11% of the cost in A and 27% in B.

What 0.4 does about it:

| Before (0.3) | Now (0.4) |
| --- | --- |
| Blocks chained in the same conversation | Closing ends with `/clear` and the line to start the next block; `/beltcrew:start` alone resumes; a warning appears above 150k tokens |
| Test, build and emulator output in the main conversation | `run-check.sh` keeps the log in a file; QA runs the proofs and returns a short report |
| Plan file without a limit (37 KB in project A), read in almost every review | Touched twice per block, with a warning above 8 KB |
| One `tasks.md` with every task | One file per task, naming where the work starts |
| Lean mode with two checkers | One combined check |

These changes have not been measured yet. Compare your own blocks with `/beltcrew:usage`.

**Planning (0.9).** In one full-mode block with four deliveries (about $16.20), planning and writing tasks took 49%, and only the first delivery was built. A second round of plan review, about $3.10, was mostly about the other three. Now only the next delivery is planned in detail, and the plan gets one round of review. This is one block, and the saving has not been measured.

## Model per role

`.beltcrew/config.json` sets one model per role. `/beltcrew:init` asks for a preset; edit any value later.

| Role | economy | balanced (default) | quality |
| --- | --- | --- | --- |
| product-owner | haiku | sonnet | inherit |
| architect | sonnet | inherit | inherit |
| tech-lead | sonnet | sonnet | inherit |
| developer | sonnet | sonnet | inherit |
| qa | haiku | haiku | inherit |

`tech-lead` covers both of its files, planning and review. `inherit` is the model of your main conversation. The Conductor passes the configured model each time it calls a role.

```json
"costPreset": "balanced",
"models": { "product-owner": "sonnet", "architect": "inherit", "tech-lead": "sonnet", "developer": "sonnet", "qa": "haiku" },
"escalation": { "model": "opus", "afterFailedChecks": 2 }
```

**Why QA can run on a small model:** most of QA's work is reading a diff, running tests and matching results to scenarios. It never decides alone when it is unsure: every QA report ends with `Confidence: high | medium | low`.

## Escalation to the stronger model

The Conductor switches one call to `escalation.model` when:

| Signal | What runs on the stronger model |
| --- | --- |
| QA says `Confidence: low`, or could not run a scenario it should | QA again, before anyone acts on the report |
| The same task fails a check twice (QA failure or "changes requested") | The next Developer round and the next check |
| High-risk block (identity, billing, data migration, backup, permissions) | QA's final report at block closing |

Each escalation is written in the task's evidence and in the block closing, so whoever reviews the PR sees where the cheap path was not trusted.

## Less context, same checks (0.3)

| Before (0.2) | Now (0.3) |
| --- | --- |
| Every role was told to read `AGENTS.md`, which Claude Code already loads into every subagent: the rules were paid twice per call | Roles are told the rules are already in context |
| The Tech Lead, QA and the Developer each ran the same tests for every task | The Developer runs them, QA runs them independently, the Tech Lead reviews using that output |
| One review and one QA call per task | Tasks of the same delivery are checked together, unless a later task depends on one or it is high risk |
| Full test logs carried between roles | Quiet reporters; only the summary and the failures are quoted |
| Library docs fetched again by every task | Fetched once per block; what was checked goes in the task's evidence |
| Role memory files could grow to 25 KB, loaded on every run | Kept under 40 lines |
| Files pasted into delegation prompts | Paths and IDs only |

## Estimated savings

An **estimate, not a measurement**, made for 0.3. It counts only the crew calls, not the main conversation, so the real saving on the total is smaller: one full-mode block with 4 tasks in 2 deliveries, all on Claude Opus 5.5 in 0.2, list API prices ($4/$20 per million input/output tokens for Opus 5.5, $2/$10 for Sonnet 5.5, $0.10/$0.50 for Haiku 5.5). Assumptions per call: about 15k tokens of fixed startup (system prompt, tools, `AGENTS.md`), Developer 60k in / 15k out per task, Tech Lead review 15k in, QA verification 20k in, test output 10k before and 3k after. Prompt caching lowers every row by a similar factor, so the percentages hold better than the dollars.

| Setup | Calls per block | Estimated cost per block | Versus 0.2 |
| --- | --- | --- | --- |
| 0.2, everything on Opus | 16 | about $5.20 | — |
| 0.3 **quality** (context changes only) | 12 | about $4.40 | about 15% less |
| 0.3 **balanced** | 12 | about $3.50 | about 35% less |
| 0.3 **economy** | 12 | about $1.70 | about 65% less |

Escalations add cost back when they happen; expect them on a minority of tasks. On a Claude subscription the same ratios apply to your usage limits instead of dollars.

To check on your own project, run `/beltcrew:usage`: it reads the token counts in your local logs and shows the cost per role and per block. Dollars are list prices, not your bill.

## Trade-offs

- **balanced** keeps design decisions (the architect) on your main model and runs planning, review and implementation on Sonnet; high-risk reviews and repeated failures go to the escalation model. The risk sits with QA on Haiku: it may miss a subtle failure. The confidence line, the escalation rules, the Tech Lead's own review and the full validation at closing are the safety nets.
- **economy** puts the Developer on Sonnet. Good for routine work in a well-tested codebase; expect more "changes requested" rounds on hard tasks, and each repeated failure escalates to Opus. Avoid it for high-risk epics.
- **quality** is 0.2's behavior with only the context savings. Use it for a critical epic, or to compare.
- Batching checks per delivery means a problem in the first task of a delivery is found a little later. Tasks that others depend on, and high-risk tasks, are still checked on their own.
- In full mode the Tech Lead does not re-run tests: QA does. In lean mode the Tech Lead runs them, because it is the only checker. One pair of eyes misses more than two; use full mode when that matters.
- MVP mode trades review for speed. Use it to learn whether an idea makes sense, not to maintain a product people depend on.
- Squad mode trades tokens for time: more context is loaded at once, plus a contract and an integration task. In the first trial (a small new app, one wave of 3 short tasks, about $4.20) the wave took 1.3 minutes instead of about 3, in a block of 25: planning, review and QA took the rest. It pays off only when each task of the wave is long. `/beltcrew:usage` shows, per block, the time the crew worked and the time on the clock: if they are almost equal, the split did not pay off.
