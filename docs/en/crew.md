# The crew

The value of a crew is not "more AI". It is that **whoever writes is not whoever verifies**: the Product Owner does not defend the code, QA does not defend the implementation, and the Tech Lead reviews a diff they did not write.

| Role | Joins when | Produces |
| --- | --- | --- |
| Conductor (main conversation) | Always | Mode choice, block proposal, decision log, status, closing. The only one who talks to you |
| Product Owner | Every new request in full mode | `story.md`: value, acceptance criteria with concrete examples, out of scope, weight |
| Architect | Only for design decisions or high risk | ADRs with alternatives and when to revisit; contracts between parts; the architecture audit |
| Tech Lead | After the story; after approval; after each delivery | `block.md`, the tasks, the plan, a code review of every delivery (`reviews.md`); in lean mode, the single combined check |
| Developer (full-cycle) | For each task | Code, tests, release, rollback and monitoring notes, evidence |
| QA | Full mode and high risk: before (scenarios) and after (verification). Any mode: proofs on a build, emulator or browser | `qa-report.md`, with attempts to break the delivery; manual walkthroughs for you |

## Modes
You can fix the mode in the request (`/beltcrew:start lean ...`) or for the whole project (`defaultMode` in `.beltcrew/config.json`). Otherwise the Conductor chooses full or lean and records the choice, with the reason, as the first assumed decision. The block proposal shows it, and you can change it when you approve.

| Mode | For | Who works | Who checks |
| --- | --- | --- | --- |
| **Full** | New feature or epic, architecture decision, high risk, several areas | The whole crew | Tech Lead reviews the code, QA verifies the scenarios |
| **Lean** | A fix or small delivery in one area | Conductor + Developer | Tech Lead, in one combined check. QA joins for high risk |
| **MVP** | Proving that an idea makes sense, fast | The main conversation, alone | Nobody, except a mandatory launch check when there is payment, login, personal data or uploads |
| **Refactor** | Paying technical debt in a product that works | The whole crew | QA protects today's behavior with tests before the first change; the Tech Lead reviews |
| **Squad** | Finishing sooner a large block with independent parts | The whole crew, with up to 3 developers at the same time | As in full mode, on the parts already together |

### MVP mode
`/beltcrew:start mvp <idea>` writes one page for you to approve: the flow that proves the idea, a closed scope, a locked stack and the golden rules that must never break. Then it builds one step at a time. From the first screen on, the product stays open for you to try, and each step is looked at and fixed before the next one. Tests are required only where a mistake is expensive, and every shortcut is recorded as `Debt:`. The Conductor never picks this mode by itself. Closing the block does not mean the idea was proven: try it, say how it went, and the answer is kept in the same page. When the idea proves itself, go back to `auto` and pay the debts first where the product will change most.

### Refactor mode
`/beltcrew:refactor` audits the project without changing anything. The Architect looks at architecture, tools and dependencies; the Tech Lead looks at the code, starting with the files that change the most, because debt in code nobody touches costs nothing. You get up to 10 debts in `docs/architecture/tech-debt.md`, each with evidence of what it costs, and choose what to pay: `/beltcrew:start refactor T1 T3`. What users see does not change. Bugs found on the way are reported, not fixed silently.

### Squad mode
`/beltcrew:start squad <request>` is full mode with up to 3 developers working at the same time. It buys time, not tokens: expect the same cost or a little more. The block goes in waves: a **foundation** first (the contract between the parts, types, schema), then 2 or 3 tasks **together**, each owning its files, then an **integration** that connects them. Each developer works in a separate copy of the project (a git worktree that includes your uncommitted work), and the results come back without touching your branch, your commits or your index. Reviews and QA run on the whole. If the request does not split into independent tasks, the proposal says so and recommends full mode. The Conductor may offer this mode, but never picks it by itself.

## Code quality
Every delivery gets a code review from the Tech Lead, who did not write it, in full and in lean mode. The review checks the project's architecture ADR, the general quality rules (`AGENTS.md` section 19: naming, small units, no duplication, simple over clever, explicit errors, no debris) and the area rules: backend (`B*`: layers and dependency direction, use cases, mapping at the boundary, SOLID and design patterns only where they solve a named problem) and UI (`U*`: componentization, state, accessibility, performance). Bugs and security come first, each with the input that triggers it; then the rules, each finding with its ID. A finding is blocking or a suggestion; a blocking finding is fixed or recorded as an assumed decision for you to review. When the project has a tool that checks dependencies between layers, it runs with the lint.

## Screens seen running
Tests of components do not measure layout. So a block that changes a screen closes only after someone opened it and looked, at two sizes, next to your design when there is one. The crew does it with `look.mjs`, which opens the product in a local headless browser (Chrome, Chromium or Edge; Node 22 or newer), taps through the flow, saves the screenshots in `.beltcrew/logs/look/` and lists controls that are giant or covered, pages that are too wide, broken images and errors. When the product does not open in a browser, you are asked to look. For a mobile app this proves layout and flow, not the device.

## Services outside the code
`/beltcrew:connect` configures what lives in web panels: stores, billing, ads, cloud, webhooks. It reads the project, looks at the panels and compares the names between them, because a name that differs breaks the product without an error. Then you get one table, "site, field, value", and approve it once. The crew fills it in using a browser tool such as [Claude in Chrome](https://code.claude.com/docs/en/chrome), with the accounts you are already signed in to, and checks the screen before and after each save. Without a browser tool, you get a step by step.

Signing in, codes, passwords, secret keys and card data stay with you. Activating a sale, publishing, spending money, deleting and giving access always ask again. The state is kept in `docs/ops-status.md`, without secrets or account IDs, so you can stop and continue later; `/beltcrew:connect check` only verifies. The first recipe covers Google Play subscriptions with RevenueCat; for other services, the crew reads the official documentation.

## Tasks
After you approve a block, the Tech Lead splits it into tasks. Each task is one file that names where the work starts. It opens with its value in plain language, what people gain when it is ready, and that is the first thing `/beltcrew:panel` shows. A task says **what** to deliver and **how to verify it**, never the step-by-step: implementation is the Developer's call, as in the [full-cycle model](https://netflixtechblog.com/full-cycle-developers-at-netflix-a08c31f83249). Tasks run one at a time, except in Squad mode. The Developer may send a task back, and must do so after two attempts without progress; if that changes the approved scope, it comes back to you.

In a block with several deliveries, only the next one is planned in detail. The others stay as a short sketch, with the permissions and dependencies they expect, and get their scenarios and tasks when their turn comes. You approve the block once; you are asked again only if a later delivery needs something high risk that the approval did not name.

## Customizing a role
The Tech Lead has two files: `tech-lead.md` plans, `tech-lead-review.md` reviews. Copy `agents/<role>.md` from the plugin to your project's `.claude/agents/` and edit it. The Conductor prefers the project's copy.
