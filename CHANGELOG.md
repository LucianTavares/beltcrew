# Changelog

Format based on [Keep a Changelog](https://keepachangelog.com/). Versions follow [SemVer](https://semver.org/). `/beltcrew:update` reads this file to explain what changes in a project.

## [Unreleased]

## [0.12.0] - 2027-01-01

**Updating a project from 0.11:** update the plugin and restart Claude Code. `/beltcrew:update` adds `"panel": true` to the config; without the key the panel opens too.

### Changed
- The panel opens by itself: `/beltcrew:start` opens it when a block begins or continues, so it no longer has to be called. It opens no second tab while the page is open, and `"panel": false` in `.beltcrew/config.json` turns this off. `/beltcrew:panel` still opens it again or stops it.

## [0.11.0] - 2027-01-01

**Updating a project from 0.10:** update the plugin, restart Claude Code and run `/beltcrew:update`: it proposes the new models of the balanced preset.

### Changed
- The **balanced** preset runs `tech-lead` and `developer` on Sonnet instead of the main model. The architect stays on the main model, and reviews of high-risk blocks run on the escalation model.
- One developer call does one task, never a whole delivery, and fixes go to a new call instead of waking a finished one. Measured on a real project: a developer given a whole delivery grew to 350k tokens and cost about 20% of that project's subagent spend in one run.

### Fixed
- The warning about a heavy main conversation only appeared when the user typed, so it stayed silent during an approved block. It now also appears when a subagent returns.
- `block.md` grew to 36 KB and was read by every role. A write above `blockMaxBytes` (12000) now gets a warning.

## [0.10.1] - 2026-12-31

**Updating a project from 0.10.0:** update the plugin, restart Claude Code and run `/beltcrew:panel` again: it replaces a panel left open by the older version. No project file changes.

### Fixed
- `/beltcrew:panel` did not always show who was working, the Tech Lead above all: a new block was hidden until the plan named it, an agent whose prompt cited another block as an example was left out, and a role the mode does not foresee had no step. The panel now follows the block where the work is, and work in another block stays in sight.

### Changed
- The two seats of the Tech Lead, planning and review, both carry the name in the panel, with what each one is doing.

## [0.10.0] - 2026-12-31

**Updating a project from 0.9:** update the plugin and restart Claude Code; `/beltcrew:panel` is ready to use, also in the middle of a block. No project file changes: `/beltcrew:update` only records the new version.

### Added
- **`/beltcrew:panel`**: a page on your own machine that follows the block while the crew works: which agent is active and what it is doing now, the tasks, what the review sent back, which scenarios are proven, the decisions taken without asking, the approximate cost, and a highlight when the conversation waits for you. Read only: it changes nothing, calls no model, and answers only to this machine. It needs Python 3. Behavior scenarios E79–E81.

### Changed
- New product presentation in Portuguese, rebuilt from scratch and up to date with 0.9 (`docs/apresentacao/beltcrew-apresentacao.pdf`). It replaces `beltcrew-visao-de-produto.pptx`, which was removed.

## [0.9.0] - 2026-12-24

**Updating a project from 0.8:** update the plugin, restart Claude Code and run `/beltcrew:update`. It proposes new text in sections 5 and 6 of `AGENTS.md` and in two templates. Blocks in progress keep their plan. Project copies of `architect.md`, `tech-lead.md` or `qa.md` need the new part.

### Changed
- **Full mode plans in detail only the next delivery.** The others are a short sketch with the permissions, dependencies and decisions they expect, detailed when their turn comes. Still one approval per block; something high risk it did not name is asked on its own. Choices that are expensive to undo, such as the format of stored data, are still made up front. Refactor and Squad blocks are planned whole.
- **One round of plan review.** After the fixes, QA rechecks only the points that were open. Behavior scenarios E75–E78.

### Fixed
- `/beltcrew:usage` counted part of a subagent's work in another block when it read that block's files. It now stays in the block of its prompt.

## [0.8.0] - 2026-12-24

**Updating a project from 0.7:** update the plugin, restart Claude Code and run `/beltcrew:update`. It proposes two new rules in `AGENTS.md` (sections 2 and 15) and the `ops-status.md` template. To let the crew fill in web panels, connect a browser tool such as Claude in Chrome.

### Added
- **`/beltcrew:connect`**: sets up services outside the code. It finds what is missing and names that do not match between services, shows one list of site, field and value for a single approval, fills the panels in the user's browser, and proves the connection. Sign-in, secrets and card data stay with the user; selling, publishing, money, deletion and access always ask again.
- `docs/ops-status.md` in the project (from a template): state and proof of each connection, names that must match, where each key lives and the cleanup due. Never a value. `/beltcrew:release` reads it.
- First recipe: Google Play subscriptions with RevenueCat.
- Behavior scenarios E64–E70.

### Fixed
- `protect-secrets.sh` did not recognize service account files with a name before `service-account`, nor `.p8` keys, and let shell commands print key files without asking.

### Changed
- Product presentation (`docs/apresentacao/beltcrew-visao-de-produto.pptx`) updated for 0.7: three new slides (the five modes, visual proof, measured cost per role), and the roles, review, guarantees, example and roadmap slides brought up to date.
- **MVP mode, after its first real block:** steps are built one at a time, each one looked at, fixed and handed over before the next; the product stays open from the first screen, with an address checked by the crew; a defect in the star flow is fixed, not turned into debt; decisions are written when they are taken; the project's own architecture checks keep passing.
- The MVP brief has a "Proof result" and the closing says the proof is pending until the user tries it. `/beltcrew:close-block` no longer looks for `tasks.md` and `reviews.md` in an MVP. Behavior scenarios E71–E74.

## [0.7.0] - 2026-12-23

**Updating a project from 0.6:** update the plugin, restart Claude Code and run `/beltcrew:update`. In projects with screens it proposes `commands.preview` and `previewDir`, `.beltcrew/bin/look.mjs` with its permission, and the new rules. Project copies of `qa.md` or `tech-lead-review.md` need the new visual proof part.

### Added
- **Screens are seen before they are done:** a block that changes a screen closes only after someone opened it running, at two sizes, and compared it with the design (`AGENTS.md` section 7, rule U13). QA does it in full mode, the Tech Lead in lean mode, the main conversation in MVP mode. When the product does not open in a browser, the user is asked to look.
- **`look.mjs`**, copied to `.beltcrew/bin/`: opens a local page or the built preview in a headless browser, taps and types, saves screenshots and lists giant or covered controls, pages that are too wide, broken images and errors. No dependency to install; needs Node 22 and Chrome, Chromium or Edge.
- `run-check.sh preview`, "Seen running" in the block closing, and behavior scenarios E60–E63.

### Changed
- Opening the project's own screens in a local headless browser no longer needs a request from the user. Devices and emulators still do.

## [0.6.0] - 2026-12-23

**Updating a project from 0.5:** update the plugin, restart Claude Code and run `/beltcrew:update`. It proposes `.beltcrew/bin/squad.sh` with its permission, the `squad` keys in the config, and the new rules and templates. If the project has its own copy of `developer.md` or `tech-lead.md` in `.claude/agents/`, it needs the new Squad part.

### Added
- **Squad mode** (`/beltcrew:start squad <request>`): full mode with up to 3 developers at the same time, for blocks with independent parts. A contract and a foundation come first, each task of the wave owns its files, an integration task connects them, and the checks run on the whole. When the work does not split, the proposal says so. The Conductor may offer it but never picks it on its own.
- **`squad.sh`**, copied to `.beltcrew/bin/`: opens a separate copy of the project per task (uncommitted work included), runs checks in it, brings the changes back all or nothing, and shows files changed by more than one task. It does not touch the branch, the commits or the index, and never removes work without keeping a patch.
- `/beltcrew:usage` shows, per block, the time the subagents worked and the time on the clock.
- Behavior scenarios E52–E59.

### Fixed
- Full mode could run tasks in parallel in git worktrees, which start from the last commit: they missed the block's uncommitted work, and nothing brought the result back. Outside Squad mode, tasks now run one at a time.

## [0.5.0] - 2026-12-22

**Updating a project from 0.4:** update the plugin, restart Claude Code and run `/beltcrew:update`. It proposes the new rules in `AGENTS.md` and the new templates. If the project has its own `.claude/agents/tech-lead.md`, its review rules move to `tech-lead-review.md`.

### Added
- **`/beltcrew:refactor`**: audits an existing project without changing code. The Architect looks at architecture, tools and dependencies, the Tech Lead at code quality, guided by the files that change the most. The result is `docs/architecture/tech-debt.md`, with up to 10 debts, each with evidence of what it costs, and a recommendation of what to pay and what to leave.
- **Refactor mode** (`/beltcrew:start refactor T1 T3`): pays up to 3 chosen debts. QA first writes tests of the current behavior, which the Developer cannot edit; every step leaves the product working.
- `scripts/hotspots.sh`: ranks source files by changes x size, from the git history.
- Behavior scenarios E42–E51.

### Changed
- **Tech Lead in two seats:** `tech-lead` plans and audits, `tech-lead-review` reviews. Each call loads only the instructions it uses. Both run on the model set for `tech-lead`.
- **Reviews look for bugs (`BUG`) and security holes (`SEC`) first**, then architecture, then style. Each one must name the input and the wrong result.
- **Product Owner:** acceptance criteria are numbered and carry a concrete example (given/when/then); the story says which smaller version already delivers the value.
- **Architect:** writes the contract between parts built apart, and says how a machine can check each structural rule.
- **Developer:** a bug fix starts with a failing test; after two different attempts without progress, the task goes back instead of getting a workaround.
- **QA:** tries to break the delivery beyond the listed scenarios, and uses the running product when it runs locally.

## [0.4.0] - 2026-12-22

**Updating a project from 0.3:** update the plugin, restart Claude Code and run `/beltcrew:update`. It proposes `defaultMode`, `planMaxBytes` and `contextWarnTokens` in the config, `.beltcrew/bin/run-check.sh`, the new plan layout (old records move to the history file), the new rules in `AGENTS.md` (section 19), `.claude/rules/backend.md` and `ui.md`, the `code-review.md` template and the `architecture` command. Blocks in progress keep their task format.

### Added
- **MVP mode** (`/beltcrew:start mvp <idea>`), for validating an idea fast: a one-page brief approved once (star flow, closed scope, locked stack, golden rules), the main conversation writes the code without subagents, tests only where a mistake is expensive, shortcuts recorded as `Debt:`, and a mandatory launch check by the Tech Lead when it touches payment, login, personal data or uploads. The Conductor never picks it on its own.
- **The user can fix the mode**, per request (`full`, `lean` or `mvp` as the first word) or per project (`defaultMode`). A high-risk block fixed as lean gets a separate QA check.
- **`/beltcrew:usage`**: tokens and approximate cost per role and per block, from the local Claude Code logs. Reads only counts; sends nothing.
- **`run-check.sh`**, copied to `.beltcrew/bin/`: runs only the validation commands of the config, keeps the full log in `.beltcrew/logs/` and prints the result and the failures.
- **Continue a block:** `/beltcrew:start` with no request resumes the block in progress from its files.
- Hooks that warn when the plan passes `planMaxBytes` (default 8000) and when the main conversation passes `contextWarnTokens` (default 150000).
- `init mvp`: short setup for a new idea.
- Behavior scenarios E31–E41.
- **Code review against architecture and quality rules, in every mode.** New `AGENTS.md` section 19 (`Q1`–`Q8`: follow the architecture ADR, names, small units, no duplicated knowledge, simple over clever, explicit errors, tested behavior, no debris). The Tech Lead reviews every task against it and the area rules with the new `code-review.md` template, writing to `.beltcrew/work/<block-id>/reviews.md`; each finding cites a rule ID and is blocking or a suggestion. A blocking finding is fixed or recorded as an assumed decision.
- Backend rules are now numbered (`B1`–`B13`) and spell out Clean Architecture (dependencies point inward, no framework in the domain, one use case per action, mapping at the boundary, transactions in the use case), SOLID, when to use design patterns (Repository, Adapter, Strategy, Factory, Decorator, Observer) and when a pattern is over-engineering, plus timeouts, idempotency and N+1.
- UI rules are numbered (`U1`–`U12`): componentization, logic out of the markup, design system reuse, state scope and single source of truth, loading/empty/error states, semantic accessibility and keyboard use (WCAG 2.2 AA), and render performance.
- Next.js rules `N4`–`N6`: Server Components by default, small client boundaries, initial data fetched on the server, mutations through the application layer.
- **Architecture baseline ADR:** when a block adds a module and the project has no architecture ADR, the Architect writes one first (layers, boundaries, where rules, adapters, components and state live, recurring patterns).
- Optional `architecture` command (dependency direction between layers) in the config and profiles, run at block closing when the project already has the tool.
- Behavior scenarios E25–E30.

### Changed
- **Lean mode has one independent check instead of two.** The Tech Lead reviews and verifies in the same call, running the tests itself; QA joins only for high risk or for proofs that need a build, an emulator or a browser.
- **The main conversation carries less.** Measured on two real projects, it was 60% and 96% of the cost. The Conductor now delegates builds, emulators and investigations, and block closing ends with `/clear` and the line to start the next block.
- **One file per task** (`tasks/<id>.md`, with the files where the work starts) plus an index with the status, instead of one growing `tasks.md`.
- **The plan is touched twice per block**, at its start and at its closing, and keeps one line per closed block. Longer records go to the end of the history file, which used to be closed to additions.
- QA has a "proof in the running product" routine, so device and build output stays out of the main conversation.
- READMEs (English, Portuguese and Spanish) rewritten for first-time visitors: a one-line pitch, badges, an animated demo of `init` and a delivered block (`docs/assets/demo.svg`), a short quick start, a "Why Beltcrew" comparison table and a closing ask for a star. Getting-started guides no longer say the repository is private.
- **Lean mode now includes the Tech Lead's code review**; before, lean tasks shipped with no code review.
- The Developer checks their own diff against the quality and area rules before handing over, and searches for an existing helper or component before writing one.
- Task Definition of Done, block closing and PR template include the code review result.
- Product presentation (`docs/apresentacao/beltcrew-visao-de-produto.pptx`): new slide on the architecture and quality review (backend rules, design patterns, UI rules, review findings by rule ID); lean mode shows the Tech Lead review; the init table lists the review template and `reviews.md`; the roadmap marks the review as already on main.
- READMEs (English, Portuguese and Spanish) now name what Beltcrew is in plain terms: a harness for LLM coding agents with multi-agent orchestration and LLM behavior evals.
- Product presentation (`docs/apresentacao/beltcrew-visao-de-produto.pptx`) updated for 0.3: the Conductor chooses the mode, approvals by risk with a decision log, a new slide on cost (model per role, escalation, leaner context, estimated savings) and the roadmap with 0.3 delivered.

### Fixed
- `validateBeforePush: false` and `protectSecrets: false` were ignored on machines with `jq`: the hooks read `false` as "not set".

## [0.3.0] - 2026-12-06

**Updating a project from 0.2:** run `claude plugin marketplace update beltcrew` and `claude plugin update beltcrew@beltcrew` in your shell, restart Claude Code, then run `/beltcrew:update` in the project.

### Changed
- **Fewer approvals: decide what is low risk, record it, review at the end.** `AGENTS.md` section 2 now classifies every decision and command. Low risk (reversible, local, inside the goal, outside high-risk areas) is decided the way the crew would recommend and recorded in `.beltcrew/work/<block-id>/decisions.md`. High risk (irreversible, external, changes the goal, high-risk areas, new dependencies) still needs approval, batched into the block proposal when known while planning.
- The Conductor chooses the mode instead of asking; it is the first assumed decision and the user can change it when approving the block.
- The Product Owner and the Architect answer low-risk questions themselves; only goal-changing or high-risk ones reach the user, with a recommendation.
- Stop triggers inside a block reduced to: a high-risk item the block approval did not cover, or a failure that cannot be solved within scope. Local builds and project scripts no longer stop the block.
- The block closing and the PR template list the assumed decisions for the reviewer.
- `blockScriptEdits` is now off by default for new projects; the hook asks only when a project turns it on. `/beltcrew:init` allows the project's low-risk local scripts in `.claude/settings.json`. Projects on 0.2 keep their current setting until `/beltcrew:update`.
- Token use: roles no longer re-read `AGENTS.md` (Claude Code already loads it into every subagent); the Tech Lead reviews with the test output from the Developer instead of re-running the same tests, while QA still runs them independently; reviews and QA of tasks in the same delivery are batched, except for tasks others depend on and high-risk tasks; tests run with quiet reporters and only summaries and failures are quoted; library docs are fetched once per block; role memory files stay under 40 lines; delegation passes paths, not file contents.

### Added
- Decision log template (`core/templates/decision-log.md`).
- **Model per role** in `.beltcrew/config.json` (`models`), with presets **economy**, **balanced** (default: Product Owner on Sonnet, QA on Haiku, the rest on your main model) and **quality**. `/beltcrew:init` asks for the preset; `/beltcrew:update` proposes it for existing projects.
- **Escalation** (`escalation`): QA ends every report with a confidence line; on low confidence, on a task that fails a check twice, and for QA's final report on high-risk blocks, the Conductor runs that call on the stronger model and records it in the evidence and the block closing.
- `AGENTS.md` section 18, "Token economy", and `docs/*/cost.md` with estimated savings and trade-offs.
- Security policy, code of conduct, issue templates (bug, new profile, rule proposal) and pull request template.
- Plugin icon: the five crew members on the production belt.
- Product and usage presentation in Portuguese: `docs/apresentacao/beltcrew-visao-de-produto.pptx`.
- README section on updating the plugin and existing projects.

## [0.2.0] - 2026-12-04

### Changed
- Renamed the project from Pitcrew to **Beltcrew**, to avoid a clash with an existing project of the same name. Commands are now `/beltcrew:init`, `/beltcrew:start` and so on; the project folder is `.beltcrew/` and the config key is `beltcrewVersion`. Projects set up with 0.1 should rename `.pitcrew/` to `.beltcrew/` and re-run `/beltcrew:update`.

## [0.1.0] - 2026-12-04

### Added
- Core rules (`core/AGENTS.base.md`) generalized from a working method used on mobile apps: blocks approved once, command approval by side effect, test scenarios before code, evidence before claims, lean plan, ADRs.
- New core rules: the crew and per-task mode (full or lean, confirmed by the user), Definition of Ready and Done, operating what we ship, security baseline.
- Crew subagents: product-owner, architect, tech-lead, developer, qa.
- Skills: init, start, close-block, release, update, test-scenarios.
- Hooks: scripted edits go to approval, `git push` blocked when validation fails, secret files protected, plan state injected at session start.
- Profiles: generic, node, mobile, mobile-expo, mobile-flutter, web-next, api-node, python, go.
- Templates: block proposal and closing, task, ADR, plan, PR, incident, release notes, walkthrough, command approval.
- Adapters for Claude Code, Gemini CLI and GitHub Copilot; Codex and Cursor read `AGENTS.md` directly.
- Documentation in English, Portuguese (Brazil) and Spanish.

[Unreleased]: https://github.com/LucianTavares/beltcrew/compare/v0.5.0...HEAD
[0.5.0]: https://github.com/LucianTavares/beltcrew/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/LucianTavares/beltcrew/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/LucianTavares/beltcrew/releases/tag/v0.3.0
