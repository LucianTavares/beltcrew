# Beltcrew

**English** · [Português](README.pt-BR.md) · [Español](README.es.md)

> A crew on the production belt: specialists working in one continuous line, from request to production, with a check at every stage.

An open-source, stack-agnostic harness for LLM coding agents. Start any project with an AI crew that is ready to work the way a good team works.

Beltcrew turns your AI coding assistant into a crew: **Product Owner, Architect, Tech Lead, full-cycle Developer and QA**. You approve the scope of a block of work **once**; the crew plans, splits it into tasks, implements, reviews and verifies, and only stops for what really needs you. Nothing is reported as done without evidence.

It started as a working method refined over months of building mobile apps with Claude Code. Every rule carries the reason it exists, often an incident it prevents.

## What you get

- **Multi-agent LLM orchestration:** a crew of five roles as Claude Code subagents, each with its own small, focused context, and a Conductor (your main conversation) that chooses the mode for each task, **full** or **lean**, and shows it in the block proposal.
- **Blocks approved once.** Scope is approved, not every step. The crew stops only for what is irreversible, external or changes the goal, and failures it cannot solve.
- **Assumed decisions, reviewed at the end.** Low-risk choices (reversible, local, inside the goal) are taken the way the crew would recommend and recorded with the reason and how to reverse them. You review the list at the block closing and in the PR, instead of answering each one along the way.
- **Code review against architecture and quality rules** on every task, in both modes: Clean Architecture and SOLID on the backend, componentization, state, accessibility and performance on the UI, design patterns only where they solve a named problem. Findings cite a rule ID; blocking ones are fixed or listed for your review.
- **Test scenarios before code**, each with how it will be proven (automated, real environment, or your own hands), and simulated evidence always labeled as such.
- **Guardrails that are enforced, not just written:** permissions that let reading and tests run freely, hooks that block a push when validation fails, and keep secrets out of the conversation.
- **Stack profiles:** `mobile-expo`, `mobile-flutter`, `web-next`, `api-node`, `python`, `go` and `generic`. The core never names a tool; profiles do.
- **Works beyond Claude Code:** the generated `AGENTS.md` is read by Codex, Cursor, GitHub Copilot and Gemini CLI.
- **Cost under control:** each role runs on the LLM set for it (QA on a small model by default), escalating to a stronger one when a check is unsure or fails repeatedly. Presets **economy**, **balanced** and **quality**; see [docs/en/cost.md](docs/en/cost.md).
- **Docs in English, Portuguese and Spanish.** The crew talks to you in the language you choose.

## Quick start (Claude Code)

```bash
# 1. Add the marketplace and install the plugin
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew

# 2. In your project, start Claude Code and run
/beltcrew:init

# 3. Ask for something
/beltcrew:start add a login screen with email and password
```

`/beltcrew:init` detects your stack, shows a preview, and writes nothing until you approve. It never commits.

### Update

```bash
# In your shell
claude plugin marketplace update beltcrew
claude plugin update beltcrew@beltcrew
```

Restart Claude Code, then run `/beltcrew:update` in each project. It shows a diff of what the new version changes and keeps your project's own rules. The [CHANGELOG](CHANGELOG.md) lists what each version changes.

## Commands

| Command | What it does |
| --- | --- |
| `/beltcrew:init` | Sets up Beltcrew in the project: profiles, `AGENTS.md`, `CLAUDE.md`, permissions, area rules, plan and adapters |
| `/beltcrew:start <request>` | Chooses the mode, builds the block proposal with the crew, and drives the approved block task by task |
| `/beltcrew:close-block` | Runs the full validation, collects QA's report, updates the plan and suggests the next block |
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
agents/      product-owner, architect, tech-lead, developer, qa
skills/      init, start, close-block, release, update, test-scenarios
hooks/       hooks.json; scripts/ holds the hook scripts
profiles/    one folder per stack
evals/       LLM behavior evals: scenarios that check the harness behaves as intended
docs/        en, pt-BR, es
```

## Status

Early version (0.1). Tried first on mobile apps with Expo. Feedback and new profiles are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

## Contributing and security

Contributions are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md) and the [code of conduct](CODE_OF_CONDUCT.md). Report vulnerabilities privately, as [SECURITY.md](SECURITY.md) explains.

## License

[MIT](LICENSE)
