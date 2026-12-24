## MVP X: <name>

**The idea:** <who has which problem, and what this gives them, in 2 to 4 lines>
**What it must prove:** <the one question this MVP answers, and the sign that the answer is yes (for example: 10 people pay in the first week)>
**Proof result:** pending <after the user tries it: yes, no or partly; date; what happened>

**Star flow:** <step> → <step> → <step>

**In (closed scope)**
1. <what must exist for the star flow to work>

**Not now:** <what was tempting and is left out>

**Locked stack:** <language, framework, database, hosting>
**Dependencies and external services:** <each one with its reason and cost; approving this brief approves installing them>

**Golden rules**
1. <for example: the price is computed only on the server>
2. <for example: only the payment webhook marks an order as paid>

**Build order**
- [ ] 1. Foundation: <runs locally, health check>
- [ ] 2. Star flow with fake data: <what the user can open>
- [ ] 3. Real data: <...>
- [ ] 4. Money or access, with tests: <...>
- [ ] 5. Launch check and deploy: <where>

**Required tests:** <money, access, personal data, data loss, star flow>
**Launch check by a second reviewer:** yes, because <payment, login, personal data, uploads> | no

**Questions for you:** <at most three, each with a recommendation; "None" when there are none>
