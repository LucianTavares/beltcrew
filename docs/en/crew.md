# The crew

The value of a crew is not "more AI". It is that **whoever writes is not whoever verifies**: the Product Owner does not defend the code, QA does not defend the implementation, and the Tech Lead reviews a diff they did not write.

| Role | Joins when | Produces |
| --- | --- | --- |
| Conductor (main conversation) | Always | Mode choice, block proposal, decision log, status, closing. The only one who talks to you |
| Product Owner | Every new request in full mode | `story.md`: value, acceptance criteria, out of scope, weight |
| Architect | Only for design decisions or high risk | ADRs with alternatives and when to revisit |
| Tech Lead | After the story; after approval; after each task | `block.md`, `tasks.md`, the plan, a code review of every task (`reviews.md`), in both modes |
| Developer (full-cycle) | For each task | Code, tests, release, rollback and monitoring notes, evidence |
| QA | Before (scenarios) and after (verification) | `qa-report.md`, manual walkthroughs for you |

## Modes
There is no default. For each request the Conductor chooses one and records it, with the reason, as the first assumed decision. The block proposal shows it, and you can change it when you approve:
- **Full:** new feature or epic, architecture decision, high-risk change, or several areas.
- **Lean:** a fix or small delivery in one area. Conductor + Developer + QA, plus the Tech Lead's code review of each task.

## Code quality
Every task gets a code review from the Tech Lead, who did not write it, in full and in lean mode. The review checks the project's architecture ADR, the general quality rules (`AGENTS.md` section 19: naming, small units, no duplication, simple over clever, explicit errors, no debris) and the area rules: backend (`B*`: layers and dependency direction, use cases, mapping at the boundary, SOLID and design patterns only where they solve a named problem) and UI (`U*`: componentization, state, accessibility, performance). Each finding cites a rule ID and is blocking or a suggestion; a blocking finding is fixed or recorded as an assumed decision for you to review. When the project has a tool that checks dependencies between layers, it runs with the lint.

## Tasks
After you approve a block, the Tech Lead splits it into tasks. A task says **what** to deliver and **how to verify it**, never the step-by-step: implementation is the Developer's call, as in the [full-cycle model](https://netflixtechblog.com/full-cycle-developers-at-netflix-a08c31f83249). Independent tasks can run in parallel, each in its own git worktree. The Developer may send a task back; if that changes the approved scope, it comes back to you.

## Customizing a role
Copy `agents/<role>.md` from the plugin to your project's `.claude/agents/` and edit it. The Conductor prefers the project's copy.
