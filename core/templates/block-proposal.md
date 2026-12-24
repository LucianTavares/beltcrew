## Block X: <name>

**Mode:** full | lean | refactor | squad, because <one line> (assumed by the Conductor, or fixed by you or the project; change it when approving)

**Value:** <2 to 4 lines: what changes for users or for the product>

**Deliveries**
1. X1 — <verifiable goal> (planned in detail below)
2. X2 — <goal, criteria it covers, main risks> · expects: <permissions, dependencies, high-risk decisions, or "nothing high risk"> (sketch: detailed when its turn comes)

**Waves** (Squad mode only)
| Wave | Tasks | Owns |
| --- | --- | --- |
| 1 foundation | <contract, types, schema> | <files> |
| 2 together | <task> + <task> | <files of each> |
| 3 integration | <what connects them> | <files> |

**Acceptance criteria**
- A1: given <state with real values>, when <action>, then <observable result>

**Out of scope:** <what is not included and why>

**Test scenarios** (of the delivery planned in detail; Refactor and Squad: of the whole block)
| ID | Scenario | How to verify |
| --- | --- | --- |
| S1 | A1, happy path: <...> | automated test |
| S2 | No network | automated test |
| S3 | Corrupted data | automated test |
| S4 | First run | automated test |
| S5 | Upgrade from the released version with data preserved | real-environment proof |
| S6 | <platform / version> | real-environment proof |
| S7 | Changed screens, two sizes, compared with <design file> | visual proof |
| S8 | Dark theme, languages, screen reader | manual test by the user |

**Validation:** targeted tests per delivery; full suite, type check and lint at closing; real-environment proof at milestone <...>.

**Questions for you:** <only high-risk items (AGENTS.md section 2), each with the crew's recommendation; answered together with this approval. "None" when there are none>

**Assumed so far:** <low-risk decisions already taken while planning, also in `decisions.md`>

**Stop points:** <high-risk commands or decisions expected during the block>
