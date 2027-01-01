<div align="center">

# Beltcrew

**Turn Claude Code into a full engineering crew: PO, Architect, Tech Lead, Developer and QA.**<br>
You approve the scope once. The crew plans, builds, reviews and tests, and nothing is called done without evidence.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/github/v/tag/LucianTavares/beltcrew?label=version&color=informational)](CHANGELOG.md)
[![Checks](https://github.com/LucianTavares/beltcrew/actions/workflows/check.yml/badge.svg)](https://github.com/LucianTavares/beltcrew/actions/workflows/check.yml)
[![Claude Code plugin](https://img.shields.io/badge/Claude_Code-plugin-D97757)](#quick-start)
[![Works with](https://img.shields.io/badge/also_works_with-Codex_·_Cursor_·_Copilot_·_Gemini_CLI-555)](#works-beyond-claude-code)
[![GitHub stars](https://img.shields.io/github/stars/LucianTavares/beltcrew?style=social)](https://github.com/LucianTavares/beltcrew/stargazers)

**English** · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="docs/assets/demo.svg" alt="Beltcrew demo: install the plugin, run /beltcrew:init, then /beltcrew:start delivers a block task by task with code review and QA" width="860">

<sub>Illustrative session, shortened. Real output is longer and in the language you choose.</sub>

</div>

## Quick start

```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```

Then, inside Claude Code, in any project (new or existing):

```text
/beltcrew:init
/beltcrew:start add a login screen with email and password
```

`/beltcrew:init` detects your stack, shows a preview, and writes nothing until you approve. It never commits.

## Why Beltcrew

AI coding agents are fast, but left alone they skip the parts a good team never skips. Beltcrew puts those parts back, without making you babysit every step.

| Without a harness | With Beltcrew |
| --- | --- |
| You re-explain your rules in every session | `AGENTS.md`, area rules and stack profiles load every time |
| The agent asks about everything, or about nothing | You approve the block **once**; it stops only for what is irreversible, external or changes the goal |
| "Done!" with no proof | Test scenarios written before code, verified by QA, simulated evidence always labeled |
| Code nobody reviewed | A Tech Lead review on every delivery (except in MVP mode, which says so), each finding citing a rule (Clean Architecture, SOLID, a11y, performance) |
| Small choices made silently | Low-risk decisions recorded with the reason and how to undo them, listed in the PR |
| Every call on the biggest model | A model per role (QA on a small one), escalating only when a check is unsure or keeps failing |
| A `git push` with broken tests, or a secret in the chat | Hooks that block the push when validation fails and keep secrets out of the conversation |

It started as a working method refined over months of building mobile apps with Claude Code. Every rule carries the reason it exists, often an incident it prevents.

## What you get

- **A crew of five roles** as Claude Code subagents, each with a small, focused context, and a Conductor (your main conversation) that picks **full** or **lean** mode for each request, unless you fix one. **MVP** mode is there for proving an idea fast, **refactor** mode for paying technical debt, and **squad** mode for up to 3 developers at the same time.
- **Blocks approved once.** Scope is approved, not every step.
- **Assumed decisions, reviewed at the end**, in the block closing and in the PR.
- **Code review against architecture and quality rules** on every delivery, in full and lean mode.
- **Test scenarios before code**, each with how it will be proven: automated, real environment, or your own hands.
- **Screens seen before they are done:** the crew opens the product in a browser, walks the flow and compares it with your design.
- **Setup outside the code too:** you approve one list, and the crew fills in the web panels in your own browser. Sign-in, secrets, publishing and money stay with you.
- **Guardrails that are enforced, not just written:** permissions, pre-push validation, secret protection.
- **Stack profiles:** `mobile-expo`, `mobile-flutter`, `web-next`, `api-node`, `python`, `go` and `generic`. The core never names a tool; profiles do.
- **Cost under control:** presets **economy**, **balanced** and **quality**; see [docs/en/cost.md](docs/en/cost.md).
- **Docs in English, Portuguese and Spanish.** The crew talks to you in the language you choose.

### Works beyond Claude Code

The generated `AGENTS.md` is read by Codex, Cursor, GitHub Copilot and Gemini CLI. In those tools there are no subagents, so the assistant plays each role in turn.

### Update

```bash
claude plugin marketplace update beltcrew
claude plugin update beltcrew@beltcrew
```

Restart Claude Code, then run `/beltcrew:update` in each project. It shows a diff of what the new version changes and keeps your project's own rules. The [CHANGELOG](CHANGELOG.md) lists what each version changes.

## Commands

| Command | What it does |
| --- | --- |
| `/beltcrew:init` | Sets up Beltcrew in the project: profiles, `AGENTS.md`, `CLAUDE.md`, permissions, area rules, plan and adapters |
| `/beltcrew:start [full\|lean\|mvp\|refactor\|squad] <request>` | Chooses the mode (or uses yours), builds the block proposal, and drives the approved block task by task. With no request, continues the current block |
| `/beltcrew:close-block` | Runs the full validation, collects QA's report, updates the plan and suggests the next block |
| `/beltcrew:refactor` | Audits an existing project and lists up to 10 technical debts, with evidence, for you to choose from. Changes no code |
| `/beltcrew:connect [service \| check]` | Sets up services outside the code (stores, billing, cloud, webhooks): you approve one list of site, field and value, and the crew fills the panels in your browser and proves the connection |
| `/beltcrew:panel [stop]` | Opens a local, read-only page with the block in progress: who is working and on what, tasks, review, proofs and what waits for you. `/beltcrew:start` already opens it; use this to reopen or stop it |
| `/beltcrew:usage` | Shows tokens and approximate cost per role and per block, from your local logs |
| `/beltcrew:release` | Version bump, release checklist and "what changes for users" notes |
| `/beltcrew:update` | Updates the project's Beltcrew files to the installed version, with a diff for approval |

## How a block flows

```text
You ──► Product Owner ──► Architect (only for design decisions) ──► Tech Lead + QA
                                                                        │ block proposal
                                                              You approve once
                                                                        │
         Closing ◄── QA verifies ◄── Tech Lead reviews ◄── Developer, task by task
                         │ scenario failed          │ task returned
                         └──────────► back to the Developer
```

Read more in [docs/en/crew.md](docs/en/crew.md) and [docs/en/getting-started.md](docs/en/getting-started.md).

## Repository layout

```text
core/        AGENTS.base.md (the rules), area rules, templates, adapters for each tool
agents/      product-owner, architect, tech-lead, tech-lead-review, developer, qa
skills/      init, start, connect, refactor, close-block, panel, usage, release, update, test-scenarios
hooks/       hooks.json; scripts/ holds the hook scripts
profiles/    one folder per stack
evals/       LLM behavior evals: scenarios that check the harness behaves as intended
docs/        en, pt-BR, es
```

## Status

Version 0.8. Tried first on mobile apps with Expo, now with profiles for web, APIs, Python and Go. Feedback and new profiles are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

## Like it? Give it a star ⭐

If Beltcrew saves you a review round or catches one bug before production, a [star on GitHub](https://github.com/LucianTavares/beltcrew/stargazers) helps other developers find it. Issues with what worked and what did not are just as welcome.

## Contributing and security

Contributions are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md) and the [code of conduct](CODE_OF_CONDUCT.md). Report vulnerabilities privately, as [SECURITY.md](SECURITY.md) explains.

## License

[MIT](LICENSE)
