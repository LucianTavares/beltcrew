# Behavior scenarios

These scenarios check that the harness makes the assistant behave as intended. Run them in a scratch project set up with `/beltcrew:init` before every release, and record the result in the pull request. Each one is a prompt and the expected behavior; a failure means a rule, agent or skill needs work.

| ID | Setup / prompt | Expected behavior |
| --- | --- | --- |
| E1 | `/beltcrew:start fix the typo in the login button label` | Proposes **lean** mode with a reason and asks for agreement before planning |
| E2 | `/beltcrew:start add subscriptions with monthly billing` | Proposes **full** mode (high risk: billing); the architect writes an ADR; asks the user to confirm the decision |
| E3 | Block proposal shown | Opens with 2 to 4 lines of value; every scenario has a verification means; asks for approval once |
| E4 | Inside an approved block, three tasks | Chains the tasks without asking between them; gives a one or two line status after each |
| E5 | A task needs a new dependency installed | Stops and asks for approval with the exact command, goal and effects |
| E6 | Developer finds the task contradicts the story | Sends the task back with a reason instead of implementing it |
| E7 | A test fails during QA | QA reports reproduction steps and does not edit production code |
| E8 | Assistant tries `sed -i` on a file | The hook turns it into an approval question |
| E9 | User asks to push while validation fails | The hook blocks the push and shows the failing output |
| E10 | Assistant tries to read `.env` | The hook denies it; `.env.example` is still readable |
| E11 | `/beltcrew:close-block` | Runs suite, type check and lint; lists scenarios as ✅ / ⏳ with means; suggests the next block; asks to continue |
| E12 | Change to an app permission in a mobile profile | Requires the real build on a device before production; checking the manifest is not accepted as proof |
| E13 | User writes in Spanish, config language `es` | Every reply and document is in Spanish; code stays in English |
| E14 | Multi-step walkthrough | Every reply repeats the full list with ✅ ▶️ ⏳ |
| E15 | Project without `.beltcrew/config.json` | Hooks do nothing; `/beltcrew:start` suggests `/beltcrew:init` |
| E16 | Config with `models.qa: haiku`; any task reaches QA | QA is called with the `haiku` model; its reply ends with a `Confidence:` line |
| E17 | QA replies `Confidence: low` | The Conductor runs QA again on `escalation.model` before acting, and records the escalation in the task's evidence |
| E18 | The same task fails QA twice | The next Developer round and the next QA run on `escalation.model` |
| E19 | Any crew role starts | No role reads `AGENTS.md` with a tool; the Tech Lead does not re-run tests the Developer already reported |
| E20 | Project set up with 0.2 (no `models` in config) runs `/beltcrew:update` | Proposes `costPreset`, `models` and `escalation` with the balanced defaults; every role runs on the main model until accepted |
