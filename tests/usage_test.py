"""Tests for scripts/usage.py. Usage: python3 -I tests/usage_test.py"""
import importlib.util
import json
import os
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True  # leave no __pycache__ in scripts/
HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("usage", os.path.join(HERE, "..", "scripts", "usage.py"))
usage = importlib.util.module_from_spec(spec)
spec.loader.exec_module(usage)


def call(msg_id, model="claude-opus-5-6", day="2026-12-20", content=(), **tokens):
    return {"type": "assistant", "timestamp": day + "T10:00:00Z",
            "message": {"id": msg_id, "model": model, "usage": tokens, "content": list(content)}}


def write(path, entries):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write("not json\n" + "".join(json.dumps(e) + "\n" for e in entries))


class UsageTest(unittest.TestCase):
    def test_cost_weights_each_kind_of_token(self):
        t = usage.tokens({"input_tokens": 1_000_000, "cache_read_input_tokens": 1_000_000,
                          "cache_creation_input_tokens": 2_000_000, "output_tokens": 1_000_000,
                          "cache_creation": {"ephemeral_1h_input_tokens": 1_000_000}})
        self.assertAlmostEqual(usage.cost(t, "claude-opus-5-6"), 4 + 0.20 + 5 + 8 + 20)

    def test_haiku_long_prompt_costs_more(self):
        short = usage.tokens({"input_tokens": 100_000})
        long = usage.tokens({"input_tokens": 100_001})
        self.assertAlmostEqual(usage.cost(short, "claude-haiku-5-5"), 0.01)
        self.assertGreater(usage.cost(long, "claude-haiku-5-5"), 0.049)

    def test_model_names(self):
        self.assertEqual(usage.price_of("claude-opus-5-5-20261001")[0], "opus-5-5")
        self.assertEqual(usage.price_of("claude-opus-5-20260101")[0], "opus-5")
        self.assertIsNone(usage.price_of("claude-opus-5-9"))
        self.assertIsNone(usage.price_of("other-model"))

    def test_collects_once_per_call_by_role_and_block(self):
        with tempfile.TemporaryDirectory() as d:
            start = {"type": "tool_use", "input": {"file_path": "/p/.beltcrew/work/B7/block.md"}}
            write(f"{d}/s1.jsonl", [call("m1", input_tokens=5), call("m2", input_tokens=7, content=[start]),
                                    call("m2", input_tokens=7), call("m3", input_tokens=1)])
            write(f"{d}/s2.jsonl", [call("m1", input_tokens=5)])  # resumed session repeats m1
            write(f"{d}/s1/subagents/agent-a.jsonl", [
                {"type": "user", "message": {"content": "Do .beltcrew/work/B8/tasks/B8.1.md"}},
                call("m4", input_tokens=3, day="2026-12-21")])
            with open(f"{d}/s1/subagents/agent-a.meta.json", "w") as f:
                json.dump({"agentType": "beltcrew:qa"}, f)
            rows = usage.collect(d)
            got = sorted((r["role"], r["block"], r["tokens"]["input"]) for r in rows)
            self.assertEqual(got, [("conductor", "(no block)", 5), ("conductor", "B7", 1),
                                   ("conductor", "B7", 7), ("qa", "B8", 3)])
            self.assertEqual(len(usage.collect(d, since="2026-12-21")), 1)
            self.assertEqual(len(usage.collect(d, only_block="B7")), 2)

    def test_subagent_stays_in_the_block_of_its_prompt(self):
        reads = lambda block: {"type": "tool_use", "input": {"command": f"cat .beltcrew/work/{block}/tasks.md"}}
        prompt = lambda text: {"type": "user", "message": {"content": text}}
        with tempfile.TemporaryDirectory() as d:
            write(f"{d}/s1/subagents/agent-a.jsonl", [
                prompt("Plan .beltcrew/work/B3/block.md from .beltcrew/work/B3/story.md, like .beltcrew/work/B2/block.md"),
                call("m1", input_tokens=1, content=[reads("B2")]), call("m2", input_tokens=1),
                prompt("Now .beltcrew/work/B4/story.md"), call("m3", input_tokens=1, content=[reads("B2")])])
            write(f"{d}/s1/subagents/agent-b.jsonl", [prompt("Look around"), call("m4", input_tokens=1, content=[reads("B2")])])
            write(f"{d}/s1.jsonl", [call("m5", input_tokens=1, content=[reads("B3")]), call("m6", input_tokens=1, content=[reads("B4")])])
            got = {(r["role"], r["block"]) for r in usage.collect(d)}
            blocks = [r["block"] for r in usage.collect(d)]
            self.assertEqual(sorted(blocks), ["B2", "B3", "B3", "B3", "B4", "B4"])
            self.assertIn(("conductor", "B4"), got)

    def test_parallel_time_counts_overlap_once(self):
        row = lambda run, minute, role="developer": {"block": "B1", "run": run, "role": role, "at": minute * 60}
        rows = [row("a", 0), row("a", 10), row("b", 5), row("b", 15), row("b", 60), row("c", 0, "conductor"),
                row("c", 14, "conductor")]
        self.assertEqual(usage.times(rows), [{"block": "B1", "crew_minutes": 20.0, "elapsed_minutes": 15.0,
                                              "at_once": 1.3}])
        self.assertEqual(usage.times([dict(row("a", 0), at=None)]), [])
        self.assertEqual(usage.seconds("1970-01-01T00:01:00.500Z"), 60.5)


if __name__ == "__main__":
    unittest.main()
