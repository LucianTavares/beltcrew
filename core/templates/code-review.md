### Review of task X1.2: <short title>

**Verdict:** approved | changes requested
**Diff read:** <files, or "all N files">  ·  **Rules checked:** section 19 (Q*), <area rule files: backend.md (B*), ui.md (U*), profile rules>  ·  **Architecture ADR:** <NNN, or "none yet">
**Tests:** <the Developer's reported summary line, or the output you ran and why>

| # | Rule | File:line | Severity | Problem | Why it matters |
| --- | --- | --- | --- | --- | --- |
| 1 | BUG | `src/api/coupons.ts:18` | blocking | Two requests at the same time use the same single-use coupon twice | Read and write are not in one transaction: money lost |
| 2 | B3 | `src/api/orders.ts:42` | blocking | Discount rule computed in the route handler | Next channel (queue, CLI) will copy it; untestable without HTTP |
| 3 | Q5 | `src/core/OrderFactory.ts` | suggestion | Factory with one product and no rules | Extra indirection for every reader |

Order: `BUG`, `SEC`, then rules. A `BUG` or `SEC` names the input or state and the wrong result.

**Accepted findings:** <finding numbers the crew decided to keep, each also a line in `decisions.md`; or "none">
