#!/bin/sh
# Shared helpers for Beltcrew hooks. POSIX sh; reads JSON with jq, python3 or node, whichever exists.

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
CONFIG="$PROJECT_DIR/.beltcrew/config.json"

# json_get <json-string> <dot.path>  -> prints the value, or nothing
json_get() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$1" | jq -r ".$2 | if . == null then empty else . end" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$1" | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
for k in sys.argv[1].split("."):
    d = d.get(k) if isinstance(d, dict) else None
    if d is None: break
if d is not None:
    print(str(d).lower() if isinstance(d, bool) else d)
' "$2" 2>/dev/null
  elif command -v node >/dev/null 2>&1; then
    printf '%s' "$1" | node -e '
let s="";process.stdin.on("data",c=>s+=c).on("end",()=>{try{let d=JSON.parse(s);
for(const k of process.argv[1].split(".")){d=d&&typeof d==="object"?d[k]:undefined}
if(d!==undefined&&d!==null)console.log(String(d))}catch(e){}})' "$2" 2>/dev/null
  fi
}

# Not a Beltcrew project: hooks do nothing.
is_beltcrew_project() { [ -f "$CONFIG" ]; }

config_get() { json_get "$(cat "$CONFIG")" "$1"; }

# number_or <value> <default> -> the value when it is a whole number, else the default
number_or() { case "$1" in ""|*[!0-9]*) echo "$2" ;; *) echo "$1" ;; esac; }

json_escape() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

# plan_warning <file> -> a warning when the plan is larger than planMaxBytes (default 8000; 0 turns it off)
plan_warning() {
  [ -f "$1" ] || return 0
  max=$(number_or "$(config_get planMaxBytes)" 8000)
  size=$(wc -c < "$1" | tr -d ' ')
  [ "$max" -gt 0 ] && [ "$size" -gt "$max" ] || return 0
  history=$(config_get historyFile)
  echo "Beltcrew: the plan has $size bytes (limit $max) and is loaded in every session. When closing the block, move the records of closed blocks, unchanged, to the end of ${history:-the history file} and leave one line per closed block."
}

# block_warning <file> -> a warning when a block proposal is larger than blockMaxBytes (default 12000; 0 turns it off)
block_warning() {
  [ -f "$1" ] || return 0
  max=$(number_or "$(config_get blockMaxBytes)" 12000)
  size=$(wc -c < "$1" | tr -d ' ')
  [ "$max" -gt 0 ] && [ "$size" -gt "$max" ] || return 0
  echo "Beltcrew: block.md has $size bytes (limit $max) and every role reads it. Keep one line per scenario and cite the story and ADRs by ID instead of copying them."
}

# Emit a PreToolUse decision (allow|deny|ask) with a reason, then exit 0.
decide() {
  reason=$(json_escape "$2")
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"%s"}}\n' "$1" "$reason"
  exit 0
}
