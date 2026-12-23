# Refactor mode

Improves the inside of what already works. The promise to the user is that **nothing they see changes**, so the proof of today's behavior comes before the first edit.

## 1. Proposal
- Read `docs/architecture/tech-debt.md`. If it does not exist, or the request names no debt ID from it, suggest `/beltcrew:refactor` and stop.
- One block pays at most 3 debts, related to each other. If the user asked for more, propose the first block and the order of the rest.
- If a chosen debt changes the architecture, a tool or a dependency, delegate to `architect` first: an ADR with how to get there **in steps that each leave the product working**, and how to go back. Replacing everything at once is not an option to offer. A new dependency goes to the user's questions.
- Delegate to `tech-lead` to plan the block (moment 1). In this mode the acceptance criteria are: the behavior listed for each area stays the same, and a measurable sign that the debt is gone (for example, "no import from `ui` in `domain`", "`OrderService` below 200 lines, with no database call").
- Present it and ask once: "Do you approve block <id>?" Bug fixes, new features and visual changes are out of scope, always.

## 2. Safety net (always the first task)
Delegate to `qa`: write tests of the **current** behavior of the areas that will change, at the level that survives the refactor (through the public entry point, not the internals about to move). They must pass on the code as it is now, before any production file is edited. What cannot be tested automatically becomes a walkthrough for before and after.
- If the area has no way to be tested, the smallest change that makes it testable is the first Developer task, reviewed on its own.
- Behavior that looks wrong is recorded as it is, and reported. It is not fixed here: it goes to `decisions.md` as a finding for another block.

## 3. Drive the block
Follow section 3 of `/beltcrew:start` in full mode, with these differences:
- Small steps: every task leaves all tests green and can be reverted alone.
- The Developer **does not edit the safety net**. If one of its tests has to change, the behavior changed: the task goes back to you.
- `tech-lead-review` also checks that the debt's sign is met and that no debt of the same kind was added elsewhere.
- When the refactor touches UI code, `qa` takes the visual proof **before** the first change too, and compares: the screens must look the same.
- `qa` runs the safety net again after each delivery and compares with the first run: same tests, same results.
- Stop and tell the user if the real cost shows itself much larger than the effort in the list. Stopping with a smaller, finished improvement is better than a half-done large one.

At closing (`/beltcrew:close-block`), mark each debt in `tech-debt.md` as paid, partly paid (what is left) or dropped (why), with the block id.
