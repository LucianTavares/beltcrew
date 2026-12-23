#!/bin/sh
# SessionStart: give the Conductor the current state of the plan.
. "$(dirname "$0")/lib.sh"
is_beltcrew_project || exit 0

plan=$(config_get planFile)
[ -n "$plan" ] || plan="PLAN.md"
lang=$(config_get language)

if [ -f "$PROJECT_DIR/$plan" ]; then
  state=$(head -c 6000 "$PROJECT_DIR/$plan")
else
  state="(the plan file $plan does not exist yet)"
fi

text="This is a Beltcrew project. The user's language is ${lang:-not set}. New work starts with /beltcrew:start. Current plan ($plan):
$state"
warning=$(plan_warning "$PROJECT_DIR/$plan")
[ -z "$warning" ] || text="$text

$warning"

if command -v python3 >/dev/null 2>&1; then
  printf '%s' "$text" | python3 -I -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.stdin.read()}}))'
elif command -v node >/dev/null 2>&1; then
  printf '%s' "$text" | node -e 'let s="";process.stdin.on("data",c=>s+=c).on("end",()=>console.log(JSON.stringify({hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:s}})))'
elif command -v jq >/dev/null 2>&1; then
  printf '%s' "$text" | jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
fi
exit 0
