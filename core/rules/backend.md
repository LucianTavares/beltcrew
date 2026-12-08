---
paths:
{{BACKEND_PATHS}}
---

# Backend rules

Each rule has an ID. The Tech Lead's review cites the IDs it finds broken (`AGENTS.md` section 19). The project's architecture ADR (layers, folders, dependency direction) wins over the defaults below where they differ.

## Architecture
- **B1. Dependencies point inward.** Domain (entities, value objects, business rules) depends on nothing outside itself. Application (use cases) depends only on the domain and on interfaces it owns (ports). Frameworks, HTTP, database, queues, environment and providers live in the outer layer (adapters) and depend inward, never the reverse.
- **B2. The domain has no framework.** No HTTP types, ORM models, request objects, environment reads or provider SDKs inside domain or application code. They are wrapped behind a port and injected.
- **B3. One use case, one entry point.** Each user or system action is one application service or handler with a clear input and output. Controllers, routes and consumers only translate the outside format into that input, call it, and translate the result back. No business rule lives in a controller, a route or a database query.
- **B4. Map at the boundary.** Persistence models and API payloads are not the domain model. Convert them at the adapter, so a schema or contract change does not ripple into business rules.
- **B5. Transactions and consistency belong to the use case.** The application layer decides what is atomic. A change that must be all-or-nothing is not split across calls that can half succeed.

## Design (SOLID and patterns)
- **B6. SOLID where it pays.** One reason to change per class or module; extend through new implementations instead of `if` chains on type; depend on interfaces at layer boundaries; keep interfaces small and owned by the code that uses them.
- **B7. Patterns solve a named problem, or they are not used.** Typical fits: **Repository** for persistence behind a port; **Adapter** for each external provider; **Strategy** for behavior that varies by type, plan or region; **Factory** when building an object needs rules; **Decorator** or middleware for cross-cutting concerns (retry, cache, metrics, authorization); **Observer** or domain events when other parts must react without being called directly. Avoid global mutable state and singletons holding state; inject instead. A pattern, layer or abstraction with a single implementation and no test or change that needs it is over-engineering: name the problem it solves, or remove it.

## Robustness
- **B8. Validate external input at runtime, return explicit errors, never fake success.** Errors are typed or coded, mapped to the right status at the adapter, and never swallowed.
- **B9. External calls have timeouts, bounded retries and idempotency** where a retry could repeat an effect (payment, message, write).
- **B10. Data access is efficient by construction:** no query inside a loop (N+1), pagination for lists that grow, indexes for the filters the change adds.
- **B11. Never log secrets or sensitive data**, in logs, analytics or examples.
- **B12. Database migrations are backward compatible** with the version currently running, and come with a rollback plan.
- **B13. High-risk changes** (identity, billing, data migration, backup) need a written plan and explicit approval.

**Why:** business rules tied to frameworks cannot be tested or replaced, and a migration without a way back turns a bad deploy into an outage. Code that runs and passes tests can still be wrong for the next change: a rule inside a controller gets copied to the next controller, and an abstraction nobody needs costs every reader. Numbered rules let the reviewer point at the exact problem instead of a vague "clean this up".
