# MVP mode

For an idea that still has to prove it makes sense: one developer (you), one page of decisions, the shortest path to something real people can use. It is fast because the scope is closed and the stack is locked before the first line of code, not because care is dropped where a mistake is expensive.

## 1. Brief (the only approval)
Write `.beltcrew/work/<block-id>/brief.md` with the template `${CLAUDE_PLUGIN_ROOT}/core/templates/mvp-brief.md` (or the project's copy). Fill it with **your recommendations**; do not interview the user. Rules for a good brief:
- **One star flow.** The single path that proves the idea, polished; everything else goes to "Not now".
- **Locked stack.** The simplest one that fits, preferring what the user already masters and what the project already has. Name every dependency and external service: approving the brief approves installing them.
- **Golden rules.** 3 to 8 rules specific to this product that must never break, mostly about money, access and people's data.
- Before writing against an external API (payment, login, storage) or changing how a framework is set up (navigation, build, plugins), open its current official documentation and read the page: a search result is not enough.
- **The proof can be answered.** "What it must prove" names a sign the user can see by using the product. Under it, keep the line **Proof result:** `pending` (add it when the project's template does not have it).

Present it and ask once: "Do you approve this MVP?" Put in it at most three questions, each with your recommendation.

When the project already has real users, say so in the proposal: MVP mode has fewer checks and a mistake reaches them. Recommend lean or full, and follow what the user decides.

## 2. Build
First open the panel, as "The panel" in `SKILL.md` says.

You write the code in this conversation, without subagents: an MVP changes with every look the user takes at it.
- Follow the build order of the brief: a thin foundation, then the star flow with fake data until it feels right, then real data, then money, then launch. Skip a step that does not apply and say why in the brief.
- **One step at a time, never two together,** even when the next one is easy. Going on without waiting for an answer does not mean joining steps: the user can only correct early what they can open early. A step ends when all of this is done, in this order:
  1. **Look.** If it changed a screen, look at it yourself: `run-check.sh preview` and `node .beltcrew/bin/look.mjs`, or the address of the running server, and open the screenshots.
  2. **Fix what you saw** and look again. A defect in the star flow is fixed in its step, never turned into `Debt:`; if it cannot be fixed inside the scope, ask the user.
  3. **Write it down:** mark the step in the brief's "Build order", and add its decisions and `Debt:` lines to `decisions.md` now, not at the end.
  4. **Hand it over:** tell the user in one or two lines the address and what to look at. Then go on, unless the step needs an answer.
- **The product stays open from the first step with a screen.** Start the project's development server in the background and give the address for the computer and, in a mobile app, how to open it on the phone. First check that the address answers with this project's current code: an old server may hold the port. Stop only a server you started; if another one is in the way, use a free port. A tunnel or any address open to the internet is external: ask first. When the product cannot be opened this way, say so and give the shortest way to see it.
- Take the product decisions the brief leaves open the way you would recommend, and record the ones the user may want to change in `decisions.md`.
- **Code rules that apply:** `Q2`, `Q5`, `Q6`, `Q8` (`AGENTS.md` section 19) and, when the area has them, `B8` to `B11` and `U6`, `U7`. Layers, ports, use-case classes and other architecture rules (`Q1`, `B1` to `B7`) do not: simple modules, direct code. Exception: what the project already checks by itself (an architecture test, lint) must keep passing. Follow it; do not loosen it for the MVP.
- **Tests that are required:** what handles money, access, people's data or data loss, plus one test of the star flow. The rest is optional. Changing what an existing test expects is a decision: record it with the reason.
- **Shortcuts are written down.** Each one that will cost later is a line in `decisions.md` starting with `Debt:`, with what it costs and when to pay it.
- High-risk rules do not change (`AGENTS.md` section 2): deploy, publish, paid services, real messages, production data, commit and push still ask first.
- Between steps, when the conversation is long (a context warning appeared, or two or more steps were built in it), suggest `/clear` followed by `/beltcrew:start`: the brief and `decisions.md` are enough to continue.

## 3. Launch check
Before the first deploy or anyone outside the project uses it:
1. Run `sh .beltcrew/bin/run-check.sh` for every configured check, and walk the star flow in the running app.
2. **If the MVP touches payment, login, personal data or uploads,** delegate one launch check to `tech-lead-review` on `escalation.model`: golden rules, access control, input validation, secrets, webhooks and payment amounts, data loss. Blocking findings are fixed before launch. This check is not optional.
3. Otherwise no one else reviewed the code: say it in the closing.

Then run `/beltcrew:close-block`, with the product still open: the closing gives the address, not only a script of what to test.

## 4. Did the idea prove itself?
Closing the block means it was built, not that the idea was proven: only the user, or the people using it, can answer that. Leave "MVP <block-id>: proof pending" in the plan's open items. When the user tells you how it went, write the answer in **Proof result** (yes, no or partly, the date and what happened), remove the open item and recommend one of three: go on, change the idea and try again, or drop it.

The way out is part of the mode. When the user says the product goes on, suggest: change `defaultMode` to `auto`, run `/beltcrew:refactor` (it collects the `Debt:` lines and measures where change costs the most), and pay the first debts with `/beltcrew:start refactor <ids>` before the next large feature.
