# Technical debt

What is worth improving in this project, found by `/beltcrew:refactor`. Pay with `/beltcrew:start refactor <ids>`. IDs are never reused.

**Last audit:** YYYY-MM-DD, block X, <whole project | focus>
**What is good and stays:** <2 to 4 lines>
**Not looked at:** <areas left out, or "nothing">

## Bugs found on the way
Not debt: fix them apart and first, with `/beltcrew:start <bug>`. Remove the line when fixed; write "none" when there are none.

| Bug | Where | What happens to whom | How sure |
| --- | --- | --- | --- |
| <one line> | `path:line` | <input or state → wrong result> | reproduced / read in the code |

## Debts, in the order to pay

| ID | Debt | Where | What it costs today (evidence) | Gain when paid | Effort | Risk | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T1 | <one line> | `path:line` | <fact: changes, repeated bug, failing check, time lost> | <what gets faster, safer or cheaper> | S / M / L | low / medium / high | open |

Effort: **S** one task, **M** one delivery, **L** a whole block or more.
Status: open | in progress (block) | paid (block) | partly paid (block, what is left) | dropped (reason).
