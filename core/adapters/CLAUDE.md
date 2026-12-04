@AGENTS.md

# Claude Code specifics

- Talk to the user in {{LANGUAGE}}.
- Ask questions and approvals with the AskUserQuestion tool.
- The crew lives in `.claude/agents/` (product-owner, architect, tech-lead, developer, qa). The main conversation is the Conductor: it proposes the mode, talks to the user and delegates to the crew.
- Start a new piece of work with `/beltcrew:start`, close a block with `/beltcrew:close-block`, prepare a production release with `/beltcrew:release`.
