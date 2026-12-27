#!/usr/bin/env python3
"""Token use and approximate cost of a project, per role and per block.

Reads the logs Claude Code keeps on this machine. Prints only totals: never the text of a
conversation, and nothing leaves the machine.
Usage: python3 -I usage.py [--project DIR] [--since YYYY-MM-DD] [--block ID] [--json]
"""
import argparse
import collections
import datetime
import glob
import json
import os
import re
import sys

# US$ per million tokens: input, cache read, output. List prices of the API, checked on 2026-12-22 at
# https://platform.claude.com/docs/en/about-claude/pricing. The first entry whose name is in the model id wins,
# a model that is not here is reported apart, never guessed.
PRICES = [
    ("fable-5-2", 8, 0.20, 40), ("fable-5-1", 10, 0.25, 50), ("fable-5", 10, 1, 50),
    ("opus-5-6", 4, 0.20, 20), ("opus-5-5", 4, 0.20, 20), ("opus-5", 5, 0.50, 25),
    ("sonnet-5-6", 2, 0.10, 10), ("sonnet-5-5", 2, 0.10, 10), ("sonnet-5", 2, 0.20, 10),
    ("haiku-5-5", 0.10, 0.01, 0.50),
]
HAIKU_LONG_PROMPT, HAIKU_LONG_FACTOR = 100_000, 5  # Haiku 5.5 costs 5x when the prompt passes 100k tokens
CACHE_WRITE_5M, CACHE_WRITE_1H = 1.25, 2  # times the input price
BLOCK_PATH = re.compile(r"\.beltcrew/work/([A-Za-z0-9][\w.-]*)/")
NO_BLOCK = "(no block)"
MAX_PAUSE = 15 * 60  # seconds between two calls of a subagent; a longer gap is waiting, not work


def log_dir(project):
    base = os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude")
    return os.path.join(base, "projects", re.sub(r"[^A-Za-z0-9]", "-", os.path.abspath(project)))


def price_of(model):
    return next((entry for entry in PRICES if re.search(re.escape(entry[0]) + r"(?!-?\d(?!\d))", model)), None)


def tokens(usage):
    write = usage.get("cache_creation_input_tokens") or 0
    hour = (usage.get("cache_creation") or {}).get("ephemeral_1h_input_tokens") or 0
    return {
        "input": usage.get("input_tokens") or 0,
        "cache_read": usage.get("cache_read_input_tokens") or 0,
        "cache_write": write,
        "cache_write_1h": min(hour, write),
        "output": usage.get("output_tokens") or 0,
    }


def cost(t, model):
    price = price_of(model)
    if price is None:
        return 0.0
    name, price_in, price_read, price_out = price
    short = t["cache_write"] - t["cache_write_1h"]
    usd = (price_in * (t["input"] + CACHE_WRITE_5M * short + CACHE_WRITE_1H * t["cache_write_1h"])
           + price_read * t["cache_read"] + price_out * t["output"]) / 1e6
    prompt = t["input"] + t["cache_read"] + t["cache_write"]
    return usd * HAIKU_LONG_FACTOR if name.startswith("haiku") and prompt > HAIKU_LONG_PROMPT else usd


def role_of(path):
    if os.sep + "subagents" + os.sep not in path:
        return "conductor"
    try:
        with open(path[:-len(".jsonl")] + ".meta.json", encoding="utf-8") as f:
            return json.load(f).get("agentType", "other").split(":")[-1]
    except (OSError, ValueError):
        return "other"


def named_blocks(entry):
    """Blocks whose work folder this entry names: in what was asked (a prompt), and in its tool calls."""
    content = (entry.get("message") or {}).get("content")
    asked, used = [], []
    if isinstance(content, str):
        asked.append(content)
    elif isinstance(content, list):
        for part in content:
            if not isinstance(part, dict):
                continue
            if part.get("type") == "tool_use":
                used.append(json.dumps(part.get("input"), ensure_ascii=False))
            elif part.get("type") == "text" and entry.get("type") == "user":
                asked.append(part.get("text") or "")
    find = lambda texts: [m for text in texts for m in BLOCK_PATH.findall(text)]
    return find(asked), find(used)


def read_calls(path):
    """One record per API call. A call spans several log lines with the same message id."""
    calls, block = {}, None
    subagent, assigned = os.sep + "subagents" + os.sep in path, False
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            try:
                entry = json.loads(line)
            except ValueError:
                continue
            if not isinstance(entry, dict):
                continue
            asked, used = named_blocks(entry)
            if subagent and asked:  # works for the block of its prompt, even when it reads files of another one
                block, assigned = collections.Counter(asked).most_common(1)[0][0], True
            elif not assigned and asked + used:
                block = (asked + used)[-1]
            message = entry.get("message") or {}
            if entry.get("type") != "assistant" or not message.get("usage"):
                continue
            if message.get("model") == "<synthetic>":
                continue
            calls[message.get("id")] = {
                "day": (entry.get("timestamp") or "")[:10], "at": seconds(entry.get("timestamp")), "model": message.get("model") or "",
                "block": block or NO_BLOCK, "tokens": tokens(message["usage"])}
    return calls


def seconds(timestamp):
    try:
        return datetime.datetime.fromisoformat((timestamp or "").replace("Z", "+00:00")).timestamp()
    except ValueError:
        return None


def collect(folder, since=None, only_block=None):
    seen, rows = set(), []
    for path in sorted(glob.glob(os.path.join(glob.escape(folder), "**", "*.jsonl"), recursive=True)):
        role = role_of(path)
        for key, call in read_calls(path).items():
            if key in seen:  # a resumed session repeats earlier calls
                continue
            seen.add(key)
            if (since and call["day"] < since) or (only_block and call["block"] != only_block):
                continue
            rows.append(dict(call, role=role, run=path, cost=cost(call["tokens"], call["model"])))
    return rows


def summarize(rows, field):
    groups = collections.defaultdict(list)
    for row in rows:
        groups[row[field]].append(row)
    total = sum(r["cost"] for r in rows) or 1
    result = []
    for name, items in groups.items():
        add = lambda k: sum(r["tokens"][k] for r in items)
        result.append({
            field: name, "runs": len({r["run"] for r in items}), "calls": len(items),
            "peak_context": max(r["tokens"]["input"] + r["tokens"]["cache_read"]
                                + r["tokens"]["cache_write"] for r in items),
            "input": add("input") + add("cache_write"), "cache_read": add("cache_read"),
            "output": add("output"), "usd": round(sum(r["cost"] for r in items), 2),
            "share": round(100 * sum(r["cost"] for r in items) / total, 1)})
    return sorted(result, key=lambda g: -g["usd"])


def times(rows):
    """Per block, minutes the subagents worked: added up, and on the clock (overlaps counted once)."""
    runs = collections.defaultdict(list)
    for row in rows:
        if row["role"] != "conductor" and row["at"] is not None:
            runs[row["block"], row["run"]].append(row["at"])
    spans = collections.defaultdict(list)
    for (block, _), moments in runs.items():
        moments.sort()
        spans[block] += [(a, b) for a, b in zip(moments, moments[1:]) if 0 < b - a <= MAX_PAUSE]
    result = []
    for block, items in spans.items():
        elapsed, end = 0, float("-inf")
        for a, b in sorted(items):
            elapsed += max(0, b - max(a, end))
            end = max(end, b)
        if elapsed:
            crew = sum(b - a for a, b in items)
            result.append({"block": block, "crew_minutes": round(crew / 60, 1),
                           "elapsed_minutes": round(elapsed / 60, 1), "at_once": round(crew / elapsed, 1)})
    return sorted(result, key=lambda g: -g["crew_minutes"])


def table(groups, field):
    k = lambda n: f"{n / 1000:,.0f}k"
    print(f"| {field} | runs | calls | peak context | new input | cache read | output | approx. US$ | share |")
    print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for g in groups:
        print(f"| {g[field]} | {g['runs']} | {g['calls']} | {k(g['peak_context'])} | {k(g['input'])} "
              f"| {k(g['cache_read'])} | {k(g['output'])} | {g['usd']:.2f} | {g['share']}% |")


def main():
    parser = argparse.ArgumentParser(description="Token use per role and per block")
    parser.add_argument("--project", default=".")
    parser.add_argument("--since", help="YYYY-MM-DD")
    parser.add_argument("--block", help="only this block id")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    folder = log_dir(args.project)
    if not os.path.isdir(folder):
        sys.exit(f"No Claude Code logs for this project: {folder}")
    rows = collect(folder, args.since, args.block)
    if not rows:
        sys.exit("No usage found with these filters.")

    unknown = sorted({r["model"] for r in rows if price_of(r["model"]) is None})
    result = {"from": min(r["day"] for r in rows), "to": max(r["day"] for r in rows),
              "usd": round(sum(r["cost"] for r in rows), 2), "roles": summarize(rows, "role"),
              "blocks": summarize(rows, "block"), "times": times(rows), "models_without_price": unknown}
    if args.json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return
    print(f"{result['from']} to {result['to']}: about US$ {result['usd']:.2f} at list prices\n")
    table(result["roles"], "role")
    print()
    table(result["blocks"], "block")
    if result["times"]:
        print("\n| block | crew time (min) | elapsed (min) | at once |\n| --- | --- | --- | --- |")
        for t in result["times"]:
            print(f"| {t['block']} | {t['crew_minutes']} | {t['elapsed_minutes']} | {t['at_once']} |")
    if unknown:
        print("\nCounted as US$ 0, no known price: " + ", ".join(unknown))


if __name__ == "__main__":
    main()
