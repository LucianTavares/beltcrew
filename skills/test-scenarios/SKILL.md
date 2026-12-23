---
name: test-scenarios
description: Beltcrew checklist of test scenarios and verification means. Reference for planning and verifying any block or task.
user-invocable: false
---

# Test scenarios checklist

Every scenario has an ID, a description, and **one verification means**:
- **automated test** — unit, integration or end-to-end, run by the validation commands;
- **visual proof** — the running screen opened and looked at, with screenshots (`AGENTS.md` section 7). Every block that changes a screen has one;
- **real-environment proof** — the real build in the real environment (device, browser, staging), recorded with version and environment;
- **manual test by the user** — a step-by-step walkthrough the user runs; the assistant checks the result.

Cover, when relevant:

| Area | Scenarios |
| --- | --- |
| Happy path | the main flow of each acceptance criterion |
| Failures | network down or slow; storage full or unavailable; permission denied; external service down or erroring; invalid, missing or corrupted data |
| Limits | empty, one, many; maximum sizes; extreme and boundary values; time zones and dates |
| First run | empty state, first launch, no account, no data |
| Upgrade | from the currently released version, with existing data preserved; migrations forward and back |
| Platforms | supported platforms and versions in the profile; at least the newest one |
| Experience | light and dark theme, every supported language, screen reader, large text |
| Security | unauthorized access, input injection, secrets never logged |
| Operations | rollback works; errors reach monitoring; feature flag off and on |

## What does not count as proof
- Component tests do not prove layout: they do not measure sizes, overlap or what fits on the screen.
- A mock does not prove durability, atomicity, storage recovery or native permissions.
- Checking a configuration file does not prove the build runs: native or build-config changes need the real build in the real environment.
- Simulated evidence is valid between milestones, but it is always labeled **simulated**.

## Reporting
For each scenario: ✅ covered / ⏳ pending / ❌ failed, the means, and the evidence (test name, command output, screenshot, environment and version).
