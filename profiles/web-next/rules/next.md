---
paths: ["app/**", "pages/**", "middleware.*", "next.config.*"]
---

# Next.js rules

- **N1. Know which side code runs on:** never import server-only modules (database, secrets) into client components.
- **N2. Environment variables exposed to the browser (`NEXT_PUBLIC_*`) are public.** Never put secrets there.
- **N3. Caching and revalidation are behavior:** every data-fetching change states its caching and has a scenario for stale data.
- **N4. Server Components by default.** Add `"use client"` only to the smallest leaf that needs state, effects or browser APIs; do not mark a whole page client-side to make one button interactive.
- **N5. Fetch initial data on the server** (Server Components, route handlers or server actions), not in a client effect after the page loads. Mutations go through server actions or route handlers that call the application layer (backend rule B3), not straight to the database from the component.
- **N6. Use the framework's primitives** for images, fonts, links and metadata, and add `loading` and `error` boundaries for routes that fetch (UI rule U6).

**Why:** a page marked client-side ships its whole tree as JavaScript and fetches after render, which costs load time and Core Web Vitals; data access inside components mixes UI with business rules and cannot be reused by an API or a job.
