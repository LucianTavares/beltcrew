# Security policy

Beltcrew runs on developers' machines: its hooks execute shell scripts, and its rules decide which commands an AI assistant may run without asking. A flaw here can expose secrets or let a command run without approval, so we take reports seriously.

## Reporting a vulnerability

**Please do not open a public issue.** Report it privately through GitHub: on the repository page, open **Security > Report a vulnerability**.

Include what you found, how to reproduce it, and the impact you expect. You may write in English, Portuguese or Spanish.

You will get an answer within 7 days. Once a fix is released, we credit you in the changelog unless you prefer otherwise.

## In scope

- Hook scripts in `scripts/` and `hooks/hooks.json`: bypassing the secrets protection, the scripted-edit approval or the push validation; command injection through tool input.
- Generated permissions (`core/adapters/settings.json`) that allow more than they should.
- Rules, agents or skills that lead the assistant to leak secrets or run commands without approval.

## Out of scope

- Behavior of Claude Code, Codex, Cursor, Copilot or Gemini CLI themselves: report those to their vendors.
- A project's own edits to the files Beltcrew generated.

## Supported versions

Only the latest released version receives fixes.
