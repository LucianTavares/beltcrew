# Changelog

Format based on [Keep a Changelog](https://keepachangelog.com/). Versions follow [SemVer](https://semver.org/). `/pitcrew:update` reads this file to explain what changes in a project.

## [0.1.0] - 2026-12-04

### Added
- Core rules (`core/AGENTS.base.md`) generalized from a working method used on mobile apps: blocks approved once, command approval by side effect, test scenarios before code, evidence before claims, lean plan, ADRs.
- New core rules: the crew and per-task mode (full or lean, confirmed by the user), Definition of Ready and Done, operating what we ship, security baseline.
- Crew subagents: product-owner, architect, tech-lead, developer, qa.
- Skills: init, start, close-block, release, update, test-scenarios.
- Hooks: scripted edits go to approval, `git push` blocked when validation fails, secret files protected, plan state injected at session start.
- Profiles: generic, node, mobile, mobile-expo, mobile-flutter, web-next, api-node, python, go.
- Templates: block proposal and closing, task, ADR, plan, PR, incident, release notes, walkthrough, command approval.
- Adapters for Claude Code, Gemini CLI and GitHub Copilot; Codex and Cursor read `AGENTS.md` directly.
- Documentation in English, Portuguese (Brazil) and Spanish.
