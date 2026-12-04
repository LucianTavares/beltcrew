#!/bin/sh
# Shared helpers for Beltcrew hooks. POSIX sh; reads JSON with jq, python3 or node, whichever exists.

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
CONFIG="$PROJECT_DIR/.beltcrew/config.json"

# json_get <json-string> <dot.path>  -> prints the value, or nothing
json_get() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$1" | jq -r ".$2 // empty" 2>/dev/null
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

# Emit a PreToolUse decision (allow|deny|ask) with a reason, then exit 0.
decide() {
  reason=$(printf '%s' "$2" | sed 's/\\/\\\\/g; s/"/\\"/g')
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"%s"}}\n' "$1" "$reason"
  exit 0
}
