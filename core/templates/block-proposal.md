## Block X: <name>

**Mode:** full | lean (confirmed by the user on <date>)

**Value:** <2 to 4 lines: what changes for users or for the product>

**Deliveries**
1. X1 — <verifiable goal>
2. X2 — <verifiable goal>

**Acceptance criteria**
- <criterion>

**Out of scope:** <what is not included and why>

**Test scenarios**
| ID | Scenario | How to verify |
| --- | --- | --- |
| S1 | Happy path: <...> | automated test |
| S2 | No network | automated test |
| S3 | Corrupted data | automated test |
| S4 | First run | automated test |
| S5 | Upgrade from the released version with data preserved | real-environment proof |
| S6 | <platform / version> | real-environment proof |
| S7 | Dark theme, languages, screen reader | manual test by the user |

**Validation:** targeted tests per delivery; full suite, type check and lint at closing; real-environment proof at milestone <...>.

**Stop points:** <decisions that belong to the user, build commands>
