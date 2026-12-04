---
paths:
{{BACKEND_PATHS}}
---

# Backend rules

- Clean Architecture, SOLID and Clean Code: domain and application layers know nothing about HTTP, environment or providers.
- Validate external input at runtime, return explicit errors, never fake success.
- Never log secrets or sensitive data, in logs, analytics or examples.
- Database migrations are backward compatible with the version currently running, and come with a rollback plan.
- High-risk changes (identity, billing, data migration, backup) need a written plan and explicit approval.

**Why:** business rules tied to frameworks cannot be tested or replaced, and a migration without a way back turns a bad deploy into an outage.
