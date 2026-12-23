# MVP mode

For an idea that still has to prove it makes sense: one developer (you), one page of decisions, the shortest path to something real people can use. It is fast because the scope is closed and the stack is locked before the first line of code, not because care is dropped where a mistake is expensive.

## 1. Brief (the only approval)
Write `.beltcrew/work/<block-id>/brief.md` with the template `${CLAUDE_PLUGIN_ROOT}/core/templates/mvp-brief.md` (or the project's copy). Fill it with **your recommendations**; do not interview the user. Rules for a good brief:
- **One star flow.** The single path that proves the idea, polished; everything else goes to "Not now".
- **Locked stack.** The simplest one that fits, preferring what the user already masters and what the project already has. Name every dependency and external service: approving the brief approves installing them.
- **Golden rules.** 3 to 8 rules specific to this product that must never break, mostly about money, access and people's data.
- Before writing against an external API (payment, login, storage), read its current official documentation.

Present it and ask once: "Do you approve this MVP?" Put in it at most three questions, each with your recommendation.

When the project already has real users, say so in the proposal: MVP mode has fewer checks and a mistake reaches them. Recommend lean or full, and follow what the user decides.

## 2. Build
You write the code in this conversation, without subagents: an MVP changes with every look the user takes at it.
- Follow the build order of the brief: a thin foundation, then the star flow with fake data until it feels right, then real data, then money, then launch. Each step ends with something the user can open.
- When a step changes a screen, look at it yourself before saying it is ready: `run-check.sh preview` and `node .beltcrew/bin/look.mjs`, or the address of the running server, and open the screenshots.
- After each step, tell the user in one or two lines what to look at, and go on. Do not wait for an answer unless the step needs one.
- Take the product decisions the brief leaves open the way you would recommend, and record the ones the user may want to change in `decisions.md`.
- **Code rules that apply:** `Q2`, `Q5`, `Q6`, `Q8` (`AGENTS.md` section 19) and, when the area has them, `B8` to `B11` and `U6`, `U7`. Layers, ports, use-case classes and other architecture rules (`Q1`, `B1` to `B7`) do not: simple modules, direct code.
- **Tests that are required:** what handles money, access, people's data or data loss, plus one test of the star flow. The rest is optional.
- **Shortcuts are written down.** Each one that will cost later is a line in `decisions.md` starting with `Debt:`, with what it costs and when to pay it.
- High-risk rules do not change (`AGENTS.md` section 2): deploy, publish, paid services, real messages, production data, commit and push still ask first.
- Update the "Build order" of the brief as steps close, so a new session can continue from it. Suggest `/clear` between steps when the conversation gets long.

## 3. Launch check
Before the first deploy or anyone outside the project uses it:
1. Run `sh .beltcrew/bin/run-check.sh` for every configured check, and walk the star flow in the running app.
2. **If the MVP touches payment, login, personal data or uploads,** delegate one launch check to `tech-lead-review` on `escalation.model`: golden rules, access control, input validation, secrets, webhooks and payment amounts, data loss. Blocking findings are fixed before launch. This check is not optional.
3. Otherwise no one else reviewed the code: say it in the closing.

Then run `/beltcrew:close-block`.

## 4. When the idea proves itself
The way out is part of the mode. When the user says the product goes on, suggest: change `defaultMode` to `auto`, run `/beltcrew:refactor` (it collects the `Debt:` lines and measures where change costs the most), and pay the first debts with `/beltcrew:start refactor <ids>` before the next large feature.
