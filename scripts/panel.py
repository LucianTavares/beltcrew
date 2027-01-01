#!/usr/bin/env python3
"""Local, read-only panel of a Beltcrew project: who is working, on what, and what waits for the user.

Reads the block's files in .beltcrew/work/ and the logs Claude Code keeps on this machine. It writes nothing to
the project, calls no model, and answers only to this machine.
Usage: python3 -I panel.py [--project DIR] [--port N] [--no-open] [--foreground] | --stop | --json
"""
import argparse
import collections
import glob
import http.server
import importlib.util
import json
import os
import re
import secrets
import signal
import subprocess
import sys
import threading
import time
import urllib.parse
import urllib.request
import webbrowser

HERE = os.path.dirname(os.path.abspath(__file__))
PORT, PORTS = 4777, 20           # the first free port from 4777 on
QUIET = 15 * 60                  # seconds without a new log line before an unfinished agent counts as silent
RECENT = 24 * 3600               # older logs are not read
IDLE_EXIT = 30 * 60              # a panel nobody has open stops by itself
COST_EVERY = 60                  # seconds between two readings of the cost
TEXT_LIMIT = 700
PAGE_HEADERS = {"Cache-Control": "no-store", "X-Content-Type-Options": "nosniff", "Referrer-Policy": "no-referrer"}

sys.dont_write_bytecode = True   # leave no __pycache__ in the plugin
_spec = importlib.util.spec_from_file_location("usage", os.path.join(HERE, "usage.py"))
usage = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(usage)


# --- the block's files

def read(*parts):
    try:
        with open(os.path.join(*parts), encoding="utf-8", errors="replace") as f:
            return re.sub(r"<!--.*?-->", "", f.read(), flags=re.S)
    except OSError:
        return ""


def plain(text):
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    return re.sub(r"\*\*|`", "", text).replace("\\|", "|").strip()


def tables(text):
    """Every Markdown table of the text, as (header, rows) of plain cells."""
    result, current = [], []
    for line in text.splitlines() + [""]:
        if line.strip().startswith("|"):
            current.append([plain(c) for c in re.split(r"(?<!\\)\|", line.strip().strip("|"))])
        elif current:
            if len(current) > 1 and all(re.fullmatch(r":?-+:?", c) for c in current[1]):
                result.append((current[0], current[2:]))
            current = []
    return result


def column(header, words, default):
    """Files follow the user's language, so a column is found by name in three languages, then by its place."""
    for i, name in enumerate(header):
        if re.search(words, name, re.I):
            return i
    return default


def cell(row, i):
    return row[i] if -len(row) <= i < len(row) else ""


def task_status(text):
    text = text.lower()
    if re.match(r"\W*(not|não|nao|no|sem|sin)\b", text):
        return "todo"
    for status, words in (("returned", "return|devol"), ("done", "done|conclu|pronta|feit|hech|complet|terminad|finaliz|✅"),
                          ("review", "review|revis"), ("progress", "progress|andamento|curso|proceso")):
        if re.search(words, text):
            return status
    return "todo"


def value_of(text):
    """What people gain, in plain language: the line the crew writes for who is not technical."""
    said = re.search(r"^\*\*(?:Value|Valor|The idea|A ideia|La idea)\b[^*\n]*\*\*:?[ \t]*(.+(?:\n(?![\s*#|-]).+)*)", text, re.M | re.I)
    value = plain(" ".join(said[1].split())) if said else ""
    return "" if value.startswith("<") else value[:TEXT_LIMIT]


def read_tasks(folder):
    found = []
    for header, rows in tables(read(folder, "tasks.md")):
        status = column(header, r"^(status|estado|situa)", None)
        if status is None:
            continue
        goal, depends = column(header, r"goal|objetivo|meta", 2), column(header, r"depend", 3)
        found += [{"id": cell(r, 0), "goal": cell(r, goal), "value": value_of(read(folder, "tasks", cell(r, 0) + ".md")), "depends": cell(r, depends), "status": task_status(cell(r, status))}
                  for r in rows if re.fullmatch(r"\w[\w.-]*", cell(r, 0))]
    if not found:  # MVP: the build order of the brief
        found = [{"id": n, "goal": plain(goal), "value": "", "depends": "", "status": "done" if mark in "xX" else "todo"}
                 for mark, n, goal in re.findall(r"^\s*- \[([ xX])\] (\d+)\. (.+)$", read(folder, "brief.md"), re.M)]
    return found


VERDICTS = (("pending", r"⏳|not covered|não cobert|nao cobert|no cubiert|pending|pendent|pendient"),
            ("failed", r"❌|failed\b|fails?\b|falhou|fall[oó]\b|reprovad"),
            ("proven", r"✅|covered|cobert[oa]\b|cubiert[oa]\b|pass(ed|es)?\b|passou|pas[oó]\b|aprovad|aprobad|ok\b"))


def verdict(text):
    """What a cell says of a scenario. Only how it begins counts: the description may talk about failures."""
    for name, words in VERDICTS:
        if re.match(r"\W*(" + words + ")", text, re.I):
            return name
    return None


def read_scenarios(folder):
    found = {}
    for header, rows in tables(read(folder, "block.md")):
        for r in rows:
            if re.fullmatch(r"S\d+\w*", cell(r, 0)):
                found[cell(r, 0)] = {"id": cell(r, 0), "what": cell(r, 1), "how": cell(r, 2), "state": "pending"}
    for name in ("reviews.md", "qa-report.md"):  # the last word on each scenario wins
        for line in read(folder, name).splitlines():
            cells = [plain(c) for c in line.strip().strip("|").split("|")]
            bullet = re.match(r"\s*[-*]\s*(\W*)\s*(S\d+\w*)\b[\s:.—–-]*(.*)", plain(line))
            if len(cells) > 1 and cells[0] in found:
                key = cells[0]
                said = [v for v in (verdict(c) for c in cells[1:] if c != found[key]["what"]) if v]
            elif bullet and bullet[2] in found:
                said, key = [v for v in (verdict(bullet[1] or "-"), verdict(bullet[3])) if v], bullet[2]
            else:
                continue
            if said:
                found[key]["state"] = "failed" if "failed" in said else said[0]
    return list(found.values())


def read_findings(folder):
    """Blocking findings still open: those of the last review of each task, when it did not approve."""
    last = {}
    for part in re.split(r"^(?=#{2,4} )", read(folder, "reviews.md"), flags=re.M):
        ids = re.findall(r"\b[A-Za-z]+\d+(?:\.\d+)+\b", part.split("\n", 1)[0])
        if ids:
            for task in ids:
                last.pop(task, None)
                last[task] = part
    found, seen = [], set()
    for task, part in last.items():
        said = re.search(r"\*\*(?:Verdict|Vere[a-z]+)[^*]*\*\*:?\s*(.*)", part, re.I)
        if said and re.match(r"\W*(approved|aprovad|aprobad)", said[1], re.I):
            continue
        for header, rows in tables(part):
            severity = column(header, r"sever|gravid", None)
            if severity is None:
                continue
            for r in rows:
                row = {"rule": cell(r, column(header, r"rule|regra|regla", 1)), "where": cell(r, column(header, r"file|arquivo|archivo", 2)),
                       "problem": cell(r, column(header, r"problem", 4)), "why": cell(r, column(header, r"why|por ?qu", 5))}
                key = (row["where"], row["problem"])
                if re.match(r"\W*(block|bloq)", cell(r, severity), re.I) and key not in seen:
                    seen.add(key)
                    found.append(dict(row, task=task))
    return found


def read_decisions(folder):
    return [{"id": cell(r, 0), "what": cell(r, 1), "why": cell(r, 2), "undo": cell(r, column(header, r"revers|desfaz|deshac|revert", 4))}
            for header, rows in tables(read(folder, "decisions.md")) for r in rows if re.fullmatch(r"D\d+", cell(r, 0))]


MODES = (("lean", "lean|enxut|ligero"), ("mvp", "mvp"), ("refactor", "refactor|refator"), ("squad", "squad"), ("full", "full|complet"))


def read_mode(folder, decisions):
    line = re.search(r"\*\*(?:Mode|Modo)[^*]*\*\*:?\s*(\S+)", read(folder, "block.md"), re.I)
    for text in ([line[1]] if line else []) + [d["what"] for d in decisions if d["id"] == "D1"]:
        for mode, words in MODES:
            if re.search(words, text, re.I):
                return mode
    return "mvp" if os.path.exists(os.path.join(folder, "brief.md")) else "full"


def block_ids(project):
    """Blocks with a work folder, the one touched last first."""
    def touched(folder):
        return max((os.path.getmtime(f) for f in glob.glob(os.path.join(glob.escape(folder), "**"), recursive=True)), default=0)
    folders = [f for f in glob.glob(os.path.join(glob.escape(project), ".beltcrew", "work", "*")) if os.path.isdir(f)]
    return [os.path.basename(f) for f in sorted(folders, key=touched, reverse=True)]


def read_block(project, block, planned):
    folder = os.path.join(project, ".beltcrew", "work", block)
    head = re.search(r"^#+ [^:\n]*:\s*(.+)$", read(folder, "block.md") or read(folder, "brief.md") or read(folder, "story.md"), re.M)
    decisions = read_decisions(folder)
    return {"id": block, "title": plain(head[1]) if head else "", "value": value_of(read(folder, "block.md") or read(folder, "brief.md")), "mode": read_mode(folder, decisions), "in_progress": block == planned,
            "files": sorted(f for f in os.listdir(folder) if f.endswith(".md")), "tasks": read_tasks(folder),
            "scenarios": read_scenarios(folder), "findings": read_findings(folder), "decisions": decisions}


# --- Claude Code's logs

def program(command):
    """Only the program a command runs: its arguments may hold a secret."""
    words = [w for w in command.split() if not re.match(r"\w+=", w)]
    names = [os.path.basename(w.strip("\"'")) for w in words[:3] if not w.startswith("-")]
    if len(names) > 1 and re.fullmatch(r"(ba|z)?sh|node|python3?", names[0]) and re.fullmatch(r"[\w.-]+\.\w+", names[1]):
        return " ".join(names[1:]) if names[1] == "run-check.sh" else names[1]
    return names[0] if names and re.fullmatch(r"[\w.+-]+", names[0]) else ""


def doing(tool, project):
    """What a tool call does, as a kind the page translates and a short target."""
    name, given = tool.get("name") or "", tool.get("input") or {}
    path = given.get("file_path") or given.get("notebook_path")
    if path:
        path = str(path)
        inside = path.startswith(project + os.sep)
        return {"kind": "read" if name == "Read" else "edit", "target": os.path.relpath(path, project) if inside else os.path.basename(path)}
    if name in ("Bash", "PowerShell"):
        if given.get("description"):  # already a sentence
            return {"kind": "step", "target": str(given["description"])[:160]}
        return {"kind": "run", "target": program(str(given.get("command") or ""))}
    if name in ("Grep", "Glob"):
        return {"kind": "search", "target": str(given.get("pattern") or "")[:80]}
    if name in ("Agent", "Task"):
        return {"kind": "delegate", "target": str(given.get("description") or "")[:160]}
    if name in ("WebSearch", "WebFetch"):
        return {"kind": "web", "target": ""}
    return {"kind": "tool", "target": name}


def alive(pid):
    if os.name == "nt":  # there, asking would end the process
        return True
    try:
        os.kill(int(pid), 0)
        return True
    except PermissionError:
        return True
    except (OSError, TypeError, ValueError):
        return False


def open_sessions():
    """What Claude Code says of each conversation open now: busy, idle, or waiting (and since when)."""
    base, found = os.path.dirname(os.path.dirname(usage.log_dir("."))), {}
    for path in glob.glob(os.path.join(glob.escape(base), "sessions", "*.json")):
        try:
            entry = json.loads(read(path))
        except ValueError:
            continue
        if isinstance(entry, dict) and alive(entry.get("pid")):
            found[entry.get("sessionId")] = {"status": entry.get("status"), "for": str(entry.get("waitingFor") or ""),
                                             "since": (entry.get("statusUpdatedAt") or 0) / 1000}
    return found


class Log:
    """One conversation, read as it grows: each update parses only the new lines."""

    def __init__(self, path):
        self.path, self.offset = path, 0
        self.subagent = os.sep + "subagents" + os.sep in path
        self.start = self.last = None
        self.pending, self.text, self.ended, self.prompt = {}, "", True, ""
        self.task = self.block = None

    def update(self):
        if os.path.getsize(self.path) < self.offset:
            self.__init__(self.path)
        with open(self.path, "rb") as f:
            f.seek(self.offset)
            for line in f:
                if not line.endswith(b"\n"):  # still being written
                    break
                self.offset += len(line)
                try:
                    entry = json.loads(line)
                except ValueError:
                    continue
                if isinstance(entry, dict) and entry.get("type") in ("user", "assistant") and not entry.get("isMeta"):
                    self.add(entry)
        return self

    def add(self, entry):
        message = entry.get("message") or {}
        content = message.get("content")
        parts = [{"type": "text", "text": content}] if isinstance(content, str) else [p for p in content or [] if isinstance(p, dict)]
        text = "\n".join(p.get("text") or "" for p in parts if p.get("type") == "text").strip()
        if entry["type"] == "user" and re.match(r"<command-name>|<local-command", text):  # /clear, /model: not work
            return
        at = usage.seconds(entry.get("timestamp"))
        if at:
            self.start, self.last = self.start or at, at
        asked, used = usage.named_blocks(entry)
        if asked or (used and not self.subagent):
            # a prompt may cite another block as an example: the one it names most is its own
            self.block = collections.Counter(asked).most_common(1)[0][0] if asked else used[-1]
        if entry["type"] == "assistant":
            for p in parts:
                if p.get("type") == "tool_use":
                    self.pending[p.get("id")] = (p, at)
            self.text = text or self.text
            self.ended = message.get("stop_reason") in ("end_turn", "stop_sequence", "max_tokens", "refusal")
            return
        for p in parts:
            if p.get("type") == "tool_result":
                self.pending.pop(p.get("tool_use_id"), None)
        if text:
            self.pending = {}
            if self.subagent and not self.prompt:
                self.prompt = text
                named = re.findall(r"/tasks/([\w.-]+)\.md", text)
                self.task = ", ".join(dict.fromkeys(named)) or None
        self.ended = text.startswith("[Request interrupted")

    def now(self, project):
        """The oldest tool call still without an answer, or None when the model is thinking."""
        for tool, at in self.pending.values():
            return dict(doing(tool, project), since=at)
        return None


class Crew:
    def __init__(self, project):
        self.project, self.logs, self.lock = project, {}, threading.Lock()
        self.cost, self.cost_at = None, 0

    def recent(self, now):
        folder = usage.log_dir(self.project)
        for pattern in ("*.jsonl", os.path.join("*", "subagents", "**", "*.jsonl")):
            for path in glob.glob(os.path.join(glob.escape(folder), pattern), recursive=True):
                try:
                    if now - os.path.getmtime(path) < RECENT:
                        yield self.logs.setdefault(path, Log(path)).update()
                except OSError:
                    continue

    def conversations(self, now):
        agents, mains, calls, sessions = [], [], {}, open_sessions()
        for log in self.recent(now):
            if log.last is None:
                continue
            session = os.path.basename(log.path.split(os.sep + "subagents" + os.sep)[0]).removesuffix(".jsonl")
            role = usage.role_of(log.path)
            for tool, _ in log.pending.values():
                if tool.get("name") not in ("Agent", "Task"):
                    calls.setdefault(session, []).append({"role": role, "task": log.task, "doing": doing(tool, self.project), "last": log.last})
            if not log.subagent:
                mains.append((session, log))
                continue
            state = "done" if log.ended else "quiet" if now - log.last > QUIET else "working"
            agents.append({"role": role, "state": state, "block": log.block, "task": log.task, "since": log.start,
                           "last": log.last, "doing": log.now(self.project) if state == "working" else None,
                           "session": session})
        agents.sort(key=lambda a: -a["last"])
        if not mains:
            return agents, None
        asks = lambda session: sessions.get(session, {}).get("status") == "waiting"
        mine, main = max(mains, key=lambda m: (asks(m[0]), max([m[1].last] + [a["last"] for a in agents if a["session"] == m[0]])))
        busy = any(a["state"] == "working" for a in agents if a["session"] == mine)
        question = next((t for t, _ in main.pending.values() if t.get("name") in ("AskUserQuestion", "ExitPlanMode")), None)
        text = main.text
        if question:
            asked = (question.get("input") or {}).get("questions") or []
            text = "\n".join(str(q.get("question") or "") for q in asked if isinstance(q, dict)) or str((question.get("input") or {}).get("plan") or text)
        if asks(mine) and not question:  # a dialog is open: a permission, almost always
            call = calls.get(mine, [])
            for a in agents:
                if len(call) == 1 and a["session"] == mine and (a["role"], a["last"]) == (call[0]["role"], call[0]["last"]):
                    a["state"] = "held"
            return agents, {"state": "waiting", "why": "permission" if "permission" in sessions[mine]["for"] else "dialog", "text": "",
                            "since": sessions[mine]["since"] or main.last, "block": main.block, "doing": None, "known": True,
                            "call": call[0] if len(call) == 1 else None}  # with more than one open, the logs do not say which
        if question or (main.ended and not busy):
            state = "waiting"
        elif main.ended or now - main.last <= QUIET or busy:
            state = "working"
        else:
            state = "quiet"
        return agents, {"state": state, "why": "answer", "call": None, "known": mine in sessions, "since": main.last, "block": main.block, "text": plain(text)[-TEXT_LIMIT:] if state == "waiting" else "",
                        "doing": main.now(self.project) if state == "working" else None}

    def state(self, wanted=None):
        now = time.time()
        try:
            config = json.loads(read(self.project, ".beltcrew", "config.json"))
        except ValueError:
            config = {}
        plan = read(self.project, str(config.get("planFile") or "PLAN.md"))
        current = re.search(r"\*\*(?:Block in progress|Bloco em (?:andamento|progresso)|Bloque en (?:curso|progreso))[^\n]*", plan, re.I)
        with self.lock:
            agents, conductor = self.conversations(now)
        ids = block_ids(self.project)
        named = usage.BLOCK_PATH.findall(current[0]) if current else []
        planned = next((b for b in named if b in ids), None)
        # The plan names a block only after the approval, so whoever works comes first: planning is work too.
        at_work = [a["block"] for a in agents if a["state"] == "working"]
        if conductor and conductor["block"] in ids[:1]:
            at_work.append(conductor["block"])
        chosen = next((b for b in [wanted] + at_work + [planned] + ids if b in ids), None)
        block = read_block(self.project, chosen, planned) if chosen else None
        if block:
            here = lambda work: work["block"] in (chosen, None)
            block["stages"] = stages(block, [a for a in agents if here(a)], conductor if conductor and here(conductor) else None)
            agents = [a for a in agents if here(a) or a["state"] == "working"]  # work in another block stays in sight
        return {"now": now, "project": os.path.basename(self.project), "language": str(config.get("language") or ""), "blocks": ids,
                "block": block, "agents": agents[:40], "conductor": conductor}

    def costs(self):
        with self.lock:
            if self.cost is None or time.time() - self.cost_at > COST_EVERY:
                rows = usage.collect(usage.log_dir(self.project))
                self.cost = {b["block"]: b["usd"] for b in usage.summarize(rows, "block")}
                self.cost_at = time.time()
            return self.cost


# --- where the block is

LINE = {"full": ["product-owner", "architect", "tech-lead", "you", "developer", "tech-lead-review", "qa", "closing"],
        "refactor": ["qa", "architect", "tech-lead", "you", "developer", "tech-lead-review", "closing"],
        "lean": ["conductor", "you", "developer", "tech-lead-review", "closing"],
        "mvp": ["you", "conductor", "tech-lead-review", "closing"]}
LINE["squad"] = LINE["full"]


def stages(block, agents, conductor):
    """State of each step: done, working, waiting (for the user), returned, held (until the
    user answers), started, optional or todo."""
    files, tasks, scenarios = block["files"], block["tasks"], block["scenarios"]
    finished = bool(tasks) and all(t["status"] == "done" for t in tasks)
    begun = any(t["status"] != "todo" for t in tasks)
    planned = "block.md" in files or "brief.md" in files
    waiting = bool(conductor) and conductor["state"] == "waiting"
    ran = {a["role"] for a in agents if a["state"] == "done"}
    proven = bool(scenarios) and all(s["state"] == "proven" for s in scenarios)
    pick = lambda done, started=False: "done" if done else "started" if started else "todo"
    mvp = block["mode"] == "mvp"
    known = {
        "product-owner": pick("story.md" in files or planned),
        "architect": pick("architect" in ran) if "architect" in ran else "optional",
        "tech-lead": pick(planned),
        "conductor": pick(finished, begun) if mvp else pick(planned),
        "you": pick(bool(tasks) and (not mvp or begun)),
        "developer": pick(finished, begun),
        "tech-lead-review": "returned" if block["findings"] else pick(finished and "reviews.md" in files, "reviews.md" in files),
        "qa": "returned" if any(s["state"] == "failed" for s in scenarios) else pick(proven, "qa-report.md" in files),
        "closing": pick(finished and not block["in_progress"])}
    if waiting and (block["in_progress"] or not finished):
        known["you"] = "waiting"
    known.update({a["role"]: "held" for a in agents if a["state"] == "held"})
    working = {a["role"] for a in agents if a["state"] == "working"}
    if conductor and conductor["state"] == "working" and not working:
        working.add("conductor")
    everyone = LINE["full"][:3] + ["conductor"] + LINE["full"][3:]
    shown = LINE[block["mode"]]
    for role in everyone:  # a role the mode does not foresee gets its step while it works, next to its neighbours
        if (role in working or known[role] == "held") and role not in shown and (role != "conductor" or not planned):
            before = [r for r in everyone[:everyone.index(role)] if r in shown]
            at = shown.index(before[-1]) + 1 if before else 0
            shown = shown[:at] + [role] + shown[at:]
    return [{"role": role, "state": "working" if role in working else known[role]} for role in shown]


# --- the local server

class Handler(http.server.BaseHTTPRequestHandler):
    server_version, sys_version = "BeltcrewPanel", ""

    def log_message(self, *_):
        pass

    def send(self, code, body, kind="application/json", headers=()):
        data = body if isinstance(body, bytes) else json.dumps(body, ensure_ascii=False).encode()
        self.send_response(code)
        for name, value in {"Content-Type": kind + "; charset=utf-8", "Content-Length": str(len(data)), **PAGE_HEADERS, **dict(headers)}.items():
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        # Another site can point its own name at this machine. Its requests carry that name, and get nothing.
        if self.headers.get("Host") not in (f"127.0.0.1:{self.server.server_port}", f"localhost:{self.server.server_port}"):
            return self.send(403, {"error": "local only"})
        url = urllib.parse.urlsplit(self.path)
        if url.path == "/ping":
            return self.send(200, {"panel": self.server.crew.project, "pid": os.getpid(), "from": HERE})
        self.server.seen = time.time()
        try:
            if url.path == "/state":
                return self.send(200, self.server.crew.state(urllib.parse.parse_qs(url.query).get("block", [None])[0]))
            if url.path == "/cost":
                return self.send(200, self.server.crew.costs())
        except (BrokenPipeError, ConnectionResetError):
            return None
        except Exception as error:  # a file in an unexpected format must not take the panel down
            return self.send(500, {"error": f"{type(error).__name__}: {error}"})
        if url.path != "/":
            return self.send(404, {"error": "not found"})
        nonce = secrets.token_urlsafe(16)
        with open(os.path.join(HERE, "panel.html"), encoding="utf-8") as f:
            page = f.read().replace("__NONCE__", nonce)
        policy = f"default-src 'none'; script-src 'nonce-{nonce}'; style-src 'nonce-{nonce}'; connect-src 'self'; worker-src blob:; img-src data:; base-uri 'none'; form-action 'none'; frame-ancestors 'none'"
        return self.send(200, page.encode(), "text/html", {"Content-Security-Policy": policy})


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = os.name != "nt"  # on Windows it would let two panels share a port


def ping(port):
    try:
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        with opener.open(f"http://127.0.0.1:{port}/ping", timeout=1) as answer:
            found = json.load(answer)
            return found if isinstance(found, dict) and "panel" in found else None
    except (OSError, ValueError):
        return None


def running(project, first):
    for port in range(first, first + PORTS):
        found = ping(port)
        if found and found["panel"] == project:
            return port, found
    return None, {}


def serve(project, first):
    for port in range(first, first + PORTS):
        try:
            server = Server(("127.0.0.1", port), Handler)
            break
        except OSError:
            continue
    else:
        sys.exit(f"panel: no free port from {first} to {first + PORTS - 1}")
    server.crew, server.seen = Crew(project), time.time()

    def watch():
        while time.time() - server.seen < IDLE_EXIT:
            time.sleep(30)
        server.shutdown()
    threading.Thread(target=watch, daemon=True).start()
    print(f"http://localhost:{port}", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass


def main():
    parser = argparse.ArgumentParser(description="Local, read-only panel of a Beltcrew project")
    parser.add_argument("--project", default=".")
    parser.add_argument("--port", type=int, default=PORT)
    parser.add_argument("--no-open", action="store_true", help="do not open the browser")
    parser.add_argument("--foreground", action="store_true", help="stay in this terminal")
    parser.add_argument("--stop", action="store_true")
    parser.add_argument("--json", action="store_true", help="print the state once and exit")
    args = parser.parse_args()

    project = os.path.abspath(args.project)
    if not os.path.isfile(os.path.join(project, ".beltcrew", "config.json")):
        sys.exit("panel: this project is not set up with Beltcrew. Run /beltcrew:init first.")
    if args.json:
        print(json.dumps(Crew(project).state(), ensure_ascii=False, indent=2))
        return
    port, found = running(project, args.port)
    if port and not args.stop and found.get("from") != HERE:  # left open by another version of the plugin
        os.kill(found["pid"], signal.SIGTERM)
        time.sleep(0.5)
        port = None
    if args.stop:
        if port:
            os.kill(found["pid"], signal.SIGTERM)
        print("Panel stopped." if port else "No panel was running for this project.")
        return
    if not port and args.foreground:
        serve(project, args.port)
        return
    if not port:
        quiet = {"stdin": subprocess.DEVNULL, "stdout": subprocess.DEVNULL, "stderr": subprocess.DEVNULL}
        apart = {"creationflags": 0x00000208} if os.name == "nt" else {"start_new_session": True}  # outlives this command
        subprocess.Popen([sys.executable, "-I", os.path.abspath(__file__), "--project", project, "--port", str(args.port), "--foreground"],
                         cwd=project, **quiet, **apart)
        for _ in range(50):
            time.sleep(0.1)
            port, _ = running(project, args.port)
            if port:
                break
        else:
            sys.exit("panel: it did not start. Run it again with --foreground to see why.")
    address = f"http://localhost:{port}"
    print(address)
    if not args.no_open:
        webbrowser.open(address)


if __name__ == "__main__":
    main()
