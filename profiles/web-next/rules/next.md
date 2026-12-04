---
paths: ["app/**", "pages/**", "middleware.*", "next.config.*"]
---

# Next.js rules

- Know which side code runs on: never import server-only modules (database, secrets) into client components.
- Environment variables exposed to the browser (`NEXT_PUBLIC_*`) are public. Never put secrets there.
- Caching and revalidation are behavior: every data-fetching change states its caching and has a scenario for stale data.
