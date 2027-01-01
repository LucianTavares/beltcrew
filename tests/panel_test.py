"""Tests for scripts/panel.py. Usage: python3 -I tests/panel_test.py"""
import http.client
import importlib.util
import json
import os
import sys
import tempfile
import threading
import time
import unittest

sys.dont_write_bytecode = True  # leave no __pycache__ in scripts/
HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("panel", os.path.join(HERE, "..", "scripts", "panel.py"))
panel = importlib.util.module_from_spec(spec)
spec.loader.exec_module(panel)

BLOCK = """## Bloco B7: Cupom no checkout

**Modo:** completo, porque envolve cobrança

| ID | Cenário | Como verificar |
| --- | --- | --- |
| S1 | Falha de rede avisa | teste |
| S2 | Passar o cupom | teste |
| S3 | Cupom vencido | teste |
| S4 | Duas compras | teste |
"""
TASKS = """<!-- | X9 | not | a | task | - | done | -->
| Task | Entrega | Objetivo | Depende de | Onda | Status |
| --- | --- | --- | --- | --- | --- |
| [X1.1](tasks/X1.1.md) | X1 | Validar `a\\|b` | nenhuma | - | concluída |
| [X1.2](tasks/X1.2.md) | X1 | Aplicar | X1.1 | - | devolvida pela revisão |
| [X1.3](tasks/X1.3.md) | X1 | Tela | X1.2 | - | não iniciada |
"""
REVIEW = """### Review of task {}: x

**Verdict:** {}
| # | Rule | File:line | Severity | Problem | Why it matters |
| --- | --- | --- | --- | --- | --- |
| 1 | BUG | `a.ts:{}` | blocking | wrong | hurts |
| 2 | Q5 | `b.ts` | suggestion | extra | reading |
"""
QA = """| Scenario | What | Result | Evidence |
| --- | --- | --- | --- |
| S1 | Falha de rede avisa | coberto | teste |
| S2 | Passar o cupom | não coberto | - |
| S3 | Cupom vencido | failed | log |

- ✅ S4 Duas compras — teste
"""


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def stamp(at):
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(at))


def said(at, text, stop="end_turn"):
    return {"type": "assistant", "timestamp": stamp(at), "message": {"content": [{"type": "text", "text": text}], "stop_reason": stop}}


def used(at, name, **given):
    return {"type": "assistant", "timestamp": stamp(at), "message": {
        "content": [{"type": "tool_use", "id": name + str(at), "name": name, "input": given}], "stop_reason": "tool_use"}}


def answered(at, name, call_at):
    return {"type": "user", "timestamp": stamp(at), "message": {"content": [{"type": "tool_result", "tool_use_id": name + str(call_at), "content": "x"}]}}


def asked(at, text):
    return {"type": "user", "timestamp": stamp(at), "message": {"content": text}}


class PanelTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.project = os.path.join(temp.name, "shop")
        before = os.environ.get("CLAUDE_CONFIG_DIR")
        os.environ["CLAUDE_CONFIG_DIR"] = os.path.join(temp.name, "claude")
        self.addCleanup(lambda: os.environ.pop("CLAUDE_CONFIG_DIR") if before is None else os.environ.update(CLAUDE_CONFIG_DIR=before))
        write(f"{self.project}/.beltcrew/config.json", '{"language": "pt-BR", "planFile": "PLANO.md"}')
        write(f"{self.project}/PLANO.md", "**Bloco em andamento:** B7, `.beltcrew/work/B7/`\n")
        for name, text in (("block.md", BLOCK), ("tasks.md", TASKS), ("qa-report.md", QA)):
            self.file(name, text)
        self.crew, self.now = panel.Crew(self.project), int(time.time())

    def file(self, name, text, block="B7"):
        write(f"{self.project}/.beltcrew/work/{block}/{name}", text)

    def log(self, entries, agent=None, role="beltcrew:developer", tail=""):
        base = os.path.join(panel.usage.log_dir(self.project), "s1")
        path = f"{base}/subagents/agent-{agent}" if agent else base
        write(path + ".jsonl", "".join(json.dumps(e) + "\n" for e in entries) + tail)
        if agent:
            write(path + ".meta.json", json.dumps({"agentType": role}))

    def stage(self, state, role):
        return next(s["state"] for s in state["block"]["stages"] if s["role"] == role)

    def test_reads_the_block_in_the_users_language(self):
        block = self.crew.state()["block"]
        self.assertEqual((block["title"], block["mode"], block["in_progress"]), ("Cupom no checkout", "full", True))
        self.assertEqual([(t["id"], t["status"]) for t in block["tasks"]], [("X1.1", "done"), ("X1.2", "returned"), ("X1.3", "todo")])
        self.assertEqual(block["tasks"][0]["goal"], "Validar a|b")

    def test_the_description_of_a_scenario_is_not_its_result(self):
        states = [s["state"] for s in self.crew.state()["block"]["scenarios"]]
        self.assertEqual(states, ["proven", "pending", "failed", "proven"])

    def test_only_the_last_review_of_a_task_counts(self):
        self.file("reviews.md", REVIEW.format("X1.1", "changes requested", 1) + REVIEW.format("X1.1", "approved", 2)
                  + REVIEW.format("X1.2", "changes requested", 3))
        state = self.crew.state()
        self.assertEqual([(f["task"], f["where"]) for f in state["block"]["findings"]], [("X1.2", "a.ts:3")])
        self.assertEqual(self.stage(state, "tech-lead-review"), "returned")

    def test_the_value_comes_in_plain_language(self):
        self.file("block.md", BLOCK.replace("**Modo", "**Valor:** Quem compra usa cupom\nsem chamar o suporte.\n\n**Modo"))
        self.file("tasks/X1.1.md", "### Task X1.1\n\n**Valor:** Cupom vencido não passa.\n**Objetivo:** `validate()`\n")
        self.file("tasks/X1.2.md", "**Value:** <one sentence>\n**Goal:** x\n")
        block = self.crew.state()["block"]
        self.assertEqual(block["value"], "Quem compra usa cupom sem chamar o suporte.")
        self.assertEqual([t["value"] for t in block["tasks"]], ["Cupom vencido não passa.", "", ""])

    def test_mvp_shows_the_build_order(self):
        self.file("brief.md", "## MVP M1: Idea\n\n- [x] 1. Foundation\n- [ ] 2. Star flow\n", "M1")
        block = self.crew.state("M1")["block"]
        self.assertEqual((block["mode"], [t["status"] for t in block["tasks"]]), ("mvp", ["done", "todo"]))

    def test_follows_an_agent_until_it_ends(self):
        t = self.now - 60
        self.log([asked(t, "go"), said(t, "Agent running.")])  # the conversation may end its turn while an agent works
        prompt = asked(t, "Do .beltcrew/work/B7/tasks/X1.2.md")
        call = used(t + 5, "Edit", file_path=f"{self.project}/src/a.ts")
        self.log([prompt, call], "a", tail='{"type": "assist')
        state = self.crew.state()
        agent = state["agents"][0]
        self.assertEqual((agent["role"], agent["task"], agent["state"]), ("developer", "X1.2", "working"))
        self.assertEqual((agent["doing"]["kind"], agent["doing"]["target"]), ("edit", os.path.join("src", "a.ts")))
        self.assertEqual((state["conductor"]["state"], self.stage(state, "developer")), ("working", "working"))
        self.log([prompt, call, answered(t + 6, "Edit", t + 5), said(t + 9, "Done.")], "a")
        self.log([asked(t, "go"), said(t, "Agent running."), asked(t + 10, "agent finished"), said(t + 11, "May I run it?")])
        state = self.crew.state()
        self.assertEqual(state["agents"][0]["state"], "done")
        self.assertEqual((state["conductor"]["state"], state["conductor"]["text"]), ("waiting", "May I run it?"))
        self.assertEqual(self.stage(state, "you"), "waiting")

    def test_shows_who_works_on_a_block_the_plan_does_not_name_yet(self):
        self.file("story.md", "## Story B8: Refund", "B8")
        os.utime(f"{self.project}/.beltcrew/work/B8/story.md", (1, 1))  # not the last one touched
        self.log([asked(self.now, "Plan .beltcrew/work/B8/story.md")], "a", "beltcrew:tech-lead")
        state = self.crew.state()
        self.assertEqual((state["block"]["id"], self.stage(state, "tech-lead")), ("B8", "working"))
        chosen = self.crew.state("B7")  # another block chosen by hand: the work is still in sight
        self.assertEqual([(a["role"], a["block"]) for a in chosen["agents"]], [("tech-lead", "B8")])
        self.assertNotEqual(self.stage(chosen, "tech-lead"), "working")

    def test_a_prompt_that_cites_another_block_stays_in_its_own(self):
        self.file("story.md", "x", "B6")
        self.log([asked(self.now, "Plan .beltcrew/work/B7/block.md from .beltcrew/work/B7/story.md, like .beltcrew/work/B6/block.md")],
                 "a", "beltcrew:tech-lead")
        state = self.crew.state()
        self.assertEqual((state["block"]["id"], self.stage(state, "tech-lead")), ("B7", "working"))

    def test_a_role_outside_the_mode_gets_its_step_while_it_works(self):
        self.file("block.md", BLOCK.replace("completo", "enxuto"))
        self.log([asked(self.now, "Look at .beltcrew/work/B7/block.md")], "a", "beltcrew:tech-lead")
        self.assertEqual(self.stage(self.crew.state(), "tech-lead"), "working")

    def test_an_agent_without_news_is_not_shown_as_working(self):
        t = self.now - panel.QUIET - 60
        self.log([asked(t, "Do .beltcrew/work/B7/tasks/X1.2.md"), used(t, "Bash", command="x")], "a")
        self.assertEqual(self.crew.state()["agents"][0]["state"], "quiet")

    def session(self, **given):
        write(os.path.join(os.environ["CLAUDE_CONFIG_DIR"], "sessions", "1.json"), json.dumps({"pid": os.getpid(), "sessionId": "s1", **given}))

    def test_a_permission_waits_until_it_is_answered(self):
        self.log([asked(self.now, "go"), said(self.now, "Agent running.")])
        self.log([asked(self.now, "Do .beltcrew/work/B7/tasks/X1.2.md"), used(self.now, "Bash", command="npm i x", description="Install x")], "a")
        self.session(status="waiting", waitingFor="permission prompt", statusUpdatedAt=self.now * 1000)
        state = self.crew.state()
        conductor = state["conductor"]
        self.assertEqual((conductor["state"], conductor["why"], conductor["since"]), ("waiting", "permission", self.now))
        self.assertEqual((conductor["call"]["role"], conductor["call"]["task"], conductor["call"]["doing"]["target"]), ("developer", "X1.2", "Install x"))
        self.assertEqual((self.stage(state, "you"), self.stage(state, "developer")), ("waiting", "held"))
        self.log([asked(self.now, "Do .beltcrew/work/B7/tasks/X1.3.md"), used(self.now, "Edit", file_path="/x")], "b")
        self.assertIsNone(self.crew.state()["conductor"]["call"])  # two calls open: it does not guess
        self.session(status="busy", statusUpdatedAt=self.now * 1000)
        self.assertEqual(self.crew.state()["conductor"]["state"], "working")
        self.session(status="waiting", waitingFor="permission prompt", pid=2 ** 30)  # left by a process that is gone
        self.assertEqual(self.crew.state()["conductor"]["state"], "working")

    def test_a_question_waits_even_with_the_turn_open(self):
        self.log([asked(self.now, "go"), used(self.now, "AskUserQuestion", questions=[{"question": "Which one?"}])])
        self.assertEqual(self.crew.state()["conductor"]["text"], "Which one?")

    def test_commands_never_show_their_arguments(self):
        run = lambda command: panel.doing({"name": "Bash", "input": {"command": command}}, "/p")["target"]
        self.assertEqual(run("TOKEN=abc curl -H 'Authorization: abc' https://x"), "curl")
        self.assertEqual(run("sh .beltcrew/bin/run-check.sh test --key=abc"), "run-check.sh test")
        self.assertEqual(run("$(cat secret)"), "")

    def test_server_answers_only_to_this_machine(self):
        server = panel.Server(("127.0.0.1", 0), panel.Handler)
        server.crew, server.seen = self.crew, 0
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self.addCleanup(server.server_close)
        self.addCleanup(server.shutdown)

        def ask(path, host=None, method="GET"):
            connection = http.client.HTTPConnection("127.0.0.1", server.server_port, timeout=5)
            connection.request(method, path, headers={"Host": host or f"localhost:{server.server_port}"})
            answer = connection.getresponse()
            return answer.status, answer.read().decode(), answer.headers
        self.assertEqual(ask("/state", "evil.example")[0], 403)
        self.assertEqual(ask("/state", method="POST")[0], 501)
        self.assertEqual(ask("/../PLANO.md")[0], 404)
        self.assertEqual(json.loads(ask("/state?block=../../x")[1])["block"]["id"], "B7")
        status, page, headers = ask("/")
        self.assertEqual((status, "__NONCE__" in page), (200, False))
        self.assertIn("default-src 'none'", headers["Content-Security-Policy"])


if __name__ == "__main__":
    unittest.main()
