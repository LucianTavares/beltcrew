### Review of task X1.2: <short title>

**Verdict:** approved | changes requested
**Diff read:** <files, or "all N files">  ·  **Rules checked:** section 19 (Q*), <area rule files: backend.md (B*), ui.md (U*), profile rules>  ·  **Architecture ADR:** <NNN, or "none yet">
**Tests:** <the Developer's reported summary line, or the output you ran and why>

| # | Rule | File:line | Severity | Problem | Why it matters |
| --- | --- | --- | --- | --- | --- |
| 1 | B3 | `src/api/orders.ts:42` | blocking | Discount rule computed in the route handler | Next channel (queue, CLI) will copy it; untestable without HTTP |
| 2 | Q5 | `src/core/OrderFactory.ts` | suggestion | Factory with one product and no rules | Extra indirection for every reader |

**Accepted findings:** <finding numbers the crew decided to keep, each also a line in `decisions.md`; or "none">
