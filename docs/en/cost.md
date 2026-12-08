# Cost and models

Beltcrew spends tokens in two ways: the **model** each role runs on, and the **context** each role carries. Version 0.3 cuts both without removing any check: every task is still reviewed, every scenario still verified, every claim still backed by evidence.

## Model per role

`.beltcrew/config.json` sets one model per role. `/beltcrew:init` asks for a preset; edit any value later.

| Role | economy | balanced (default) | quality |
| --- | --- | --- | --- |
| product-owner | haiku | sonnet | inherit |
| architect | sonnet | inherit | inherit |
| tech-lead | sonnet | inherit | inherit |
| developer | sonnet | inherit | inherit |
| qa | haiku | haiku | inherit |

`inherit` is the model of your main conversation. The Conductor passes the configured model each time it calls a role.

```json
"costPreset": "balanced",
"models": { "product-owner": "sonnet", "architect": "inherit", "tech-lead": "inherit", "developer": "inherit", "qa": "haiku" },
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

## Less context, same checks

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

An **estimate, not a measurement**: one full-mode block with 4 tasks in 2 deliveries, all on Claude Opus 5.5 in 0.2, list API prices ($4/$20 per million input/output tokens for Opus 5.5, $2/$10 for Sonnet 5.5, $0.10/$0.50 for Haiku 5.5). Assumptions per call: about 15k tokens of fixed startup (system prompt, tools, `AGENTS.md`), Developer 60k in / 15k out per task, Tech Lead review 15k in, QA verification 20k in, test output 10k before and 3k after. Prompt caching lowers every row by a similar factor, so the percentages hold better than the dollars.

| Setup | Calls per block | Estimated cost per block | Versus 0.2 |
| --- | --- | --- | --- |
| 0.2, everything on Opus | 16 | about $5.20 | — |
| 0.3 **quality** (context changes only) | 12 | about $4.40 | about 15% less |
| 0.3 **balanced** | 12 | about $3.50 | about 35% less |
| 0.3 **economy** | 12 | about $1.70 | about 65% less |

Lean mode has no Product Owner and calls the Tech Lead only for the code review (about 15k tokens in per task or delivery, since the next version), so QA's share is larger and the balanced preset saves proportionally more there. Escalations add cost back when they happen; expect them on a minority of tasks. On a Claude subscription the same ratios apply to your usage limits instead of dollars.

To check on your own project, compare the cost or usage of two similar blocks before and after, for example with `/cost` in Claude Code or your Console usage page.

## Trade-offs

- **balanced** keeps planning and implementation on your main model. The risk sits with QA on Haiku: it may miss a subtle failure. The confidence line, the escalation rules, the Tech Lead's own review and the full validation at closing are the safety nets.
- **economy** puts the Developer on Sonnet. Good for routine work in a well-tested codebase; expect more "changes requested" rounds on hard tasks, and each repeated failure escalates to Opus. Avoid it for high-risk epics.
- **quality** is 0.2's behavior with only the context savings. Use it for a critical epic, or to compare.
- Batching checks per delivery means a problem in the first task of a delivery is found a little later. Tasks that others depend on, and high-risk tasks, are still checked on their own.
- The Tech Lead no longer re-runs tests. Independence is kept by QA, which still runs them itself.
