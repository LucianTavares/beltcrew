---
name: release
description: Prepare a production release with the Beltcrew checklist - version bump, release checklist in the test environment, and notes on what changes for users.
disable-model-invocation: true
argument-hint: "[version]"
---

Prepare release $ARGUMENTS following `AGENTS.md` sections 10 and 11.

1. Read `.beltcrew/config.json`, the plan and the profile rules. Find the last released version (tag or plan).
   If `docs/ops-status.md` exists, list what it has pending, waiting or not proven, and the cleanup due: the user decides whether it blocks the release.
2. **Version.** Propose the new version for the version file named in `AGENTS.md`. If the profile requires unique build codes, reserve the next code in the plan's "Version codes" table (highest code + 1) before any build. Show the change and ask for approval.
3. **What changes for users.** Read `git log <last-release>..HEAD` and the block closings since then. Write the notes with the release-notes template: what people see, under the hood, not in this version, and store/changelog text within the limit.
4. **Build.** Show the exact build or deploy command with goal and effects (command approval template) and wait for approval. Never build without it.
5. **Release checklist** in the test environment, as a guided walkthrough (repeat the full list ✅ ▶️ ⏳ in every reply): install or deploy over the released version, cold start, main flows, errors in monitoring and usage in analytics. The user does the hands-on steps; check their screenshots or output.
6. Record the result in the plan. Promotion to production is the user's decision.
