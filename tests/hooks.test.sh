#!/bin/sh
# Tests for the hook scripts. Usage: sh tests/hooks.test.sh
ROOT=$(cd "$(dirname "$0")/.." && pwd)
S="$ROOT/scripts"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/proj/.beltcrew" "$TMP/plain"
printf '{"commands":{"validate":"exit 1"},"planFile":"PLAN.md","language":"pt-BR","blockScriptEdits":true}' > "$TMP/proj/.beltcrew/config.json"
echo "# plan" > "$TMP/proj/PLAN.md"

fail=0
check() { # name, dir, script, input, expected substring ("" = no output), expected exit
  out=$(printf '%s' "$4" | CLAUDE_PROJECT_DIR="$2" sh "$S/$3" 2>&1); code=$?
  if [ "$code" != "$6" ]; then echo "FAIL $1: exit $code, expected $6"; fail=1; return; fi
  if [ -z "$5" ]; then [ -z "$out" ] || { echo "FAIL $1: unexpected output: $out"; fail=1; return; }
  else printf '%s' "$out" | grep -q "$5" || { echo "FAIL $1: missing '$5' in: $out"; fail=1; return; }; fi
  echo "ok   $1"
}
P="$TMP/proj"
check "sed -i asks"            "$P" guard-bash.sh '{"tool_input":{"command":"sed -i s/a/b/ f"}}' '"ask"' 0
check "sed -E -i asks"         "$P" guard-bash.sh '{"tool_input":{"command":"cd x && sed -E -i s/a/b/ f"}}' '"ask"' 0
check "perl -pi asks"          "$P" guard-bash.sh '{"tool_input":{"command":"perl -pi -e s/a/b/ f"}}' '"ask"' 0
check "sed -n passes"          "$P" guard-bash.sh '{"tool_input":{"command":"sed -n 1,5p f"}}' '' 0
check "push blocked"           "$P" guard-bash.sh '{"tool_input":{"command":"npm test && git push origin main"}}' 'push blocked' 2
check "git status passes"      "$P" guard-bash.sh '{"tool_input":{"command":"git status"}}' '' 0
check "read .env denied"       "$P" protect-secrets.sh '{"tool_name":"Read","tool_input":{"file_path":"/a/.env.local"}}' '"deny"' 0
check "read .env.example ok"   "$P" protect-secrets.sh '{"tool_name":"Read","tool_input":{"file_path":"/a/.env.example"}}' '' 0
check "write key denied"       "$P" protect-secrets.sh '{"tool_name":"Write","tool_input":{"file_path":"/a/server.key"}}' '"deny"' 0
check "cat .env asks"          "$P" protect-secrets.sh '{"tool_name":"Bash","tool_input":{"command":"cat .env"}}' '"ask"' 0
check "cat .env.example ok"    "$P" protect-secrets.sh '{"tool_name":"Bash","tool_input":{"command":"cat .env.example"}}' '' 0
check "session context"        "$P" session-start.sh '{}' 'additionalContext' 0
check "plain project: no-op"   "$TMP/plain" guard-bash.sh '{"tool_input":{"command":"sed -i x f"}}' '' 0
check "plain project: secrets" "$TMP/plain" protect-secrets.sh '{"tool_name":"Read","tool_input":{"file_path":"/a/.env"}}' '' 0

printf '{"commands":{"validate":"true"}}' > "$P/.beltcrew/config.json"
check "push passes when valid" "$P" guard-bash.sh '{"tool_input":{"command":"git push"}}' '' 0
check "sed -i passes by default" "$P" guard-bash.sh '{"tool_input":{"command":"sed -i s/a/b/ f"}}' '' 0

printf '{"commands":{"validate":"exit 1"},"validateBeforePush":false,"protectSecrets":false}' > "$P/.beltcrew/config.json"
check "push validation off"      "$P" guard-bash.sh '{"tool_input":{"command":"git push"}}' '' 0
check "secret protection off"    "$P" protect-secrets.sh '{"tool_name":"Read","tool_input":{"file_path":"/a/.env"}}' '' 0

# Plan size
plan_input='{"tool_name":"Edit","tool_input":{"file_path":"'$P'/PLAN.md"}}'
check "small plan: quiet"        "$P" plan-check.sh "$plan_input" '' 0
head -c 9000 /dev/zero | tr '\0' 'x' > "$P/PLAN.md"
check "large plan warns"         "$P" plan-check.sh "$plan_input" '"PostToolUse".*9000 bytes' 0
check "other file: quiet"        "$P" plan-check.sh '{"tool_input":{"file_path":"/a/README.md"}}' '' 0
check "session start warns"      "$P" session-start.sh '{}' 'limit 8000' 0
printf '{"planMaxBytes":0}' > "$P/.beltcrew/config.json"
check "plan limit off"           "$P" plan-check.sh "$plan_input" '' 0

# Context size
TMPDIR="$TMP"; export TMPDIR
call() { printf '{"type":"assistant","isSidechain":%s,"message":{"usage":{"input_tokens":10,"cache_creation_input_tokens":990,"cache_read_input_tokens":%s,"output_tokens":5}}}\n' "$2" "$1"; }
ctx_input='{"session_id":"s1","transcript_path":"'$TMP'/log.jsonl"}'
printf '{"language":"pt-BR"}' > "$P/.beltcrew/config.json"
call 90000 false > "$TMP/log.jsonl"
check "small context: quiet"     "$P" context-check.sh "$ctx_input" '' 0
call 160000 false >> "$TMP/log.jsonl"; call 1000 true >> "$TMP/log.jsonl"
check "large context warns"      "$P" context-check.sh "$ctx_input" 'cerca de 161 mil' 0
check "same band: warns once"    "$P" context-check.sh "$ctx_input" '' 0
call 210000 false >> "$TMP/log.jsonl"
check "next band warns again"    "$P" context-check.sh "$ctx_input" 'cerca de 211 mil' 0
check "no transcript: quiet"     "$P" context-check.sh '{"session_id":"s2"}' '' 0

# run-check, from the project's own copy
mkdir -p "$P/.beltcrew/bin"; cp "$S/lib.sh" "$S/run-check.sh" "$P/.beltcrew/bin/"
cat > "$P/.beltcrew/config.json" <<'J'
{"commands":{"test":"printf '%s\\n' noise noise noise noise noise noise noise noise noise noise; echo args:","typecheck":"echo 'src/a.ts: error TS1'; exit 3","lint":"none"}}
J
run() { # name, expected text, expected exit, arguments...
  name=$1; want=$2; exp=$3; shift 3
  out=$(cd "$TMP" && sh "$P/.beltcrew/bin/run-check.sh" "$@" 2>&1); code=$?
  if [ "$code" = "$exp" ] && printf '%s' "$out" | grep -q -- "$want"; then echo "ok   $name"
  else echo "FAIL $name: exit $code (expected $exp), output: $out"; fail=1; fi
}
run "check passes, exit kept"     'PASS test (exit 0' 0 test
run "check forwards arguments"    'args: a b;c'       0 test 'a b;c'
run "check failure shows error"   'error TS1'         3 typecheck
run "check not configured"        'not a pass'        0 lint
run "check missing command"       'could not read'    2 validate
run "check refuses other command" 'Usage'             2 'git push'
[ "$(sh "$P/.beltcrew/bin/run-check.sh" test | wc -l)" -le 9 ] && [ "$(wc -l < "$P/.beltcrew/logs/test.log")" -eq 11 ] \
  && echo "ok   check output is short, log is full" || { echo "FAIL check output is short, log is full"; fail=1; }

# Hotspots
G="$TMP/git"; mkdir -p "$G/src" "$G/node_modules"; (
  cd "$G" && git init -q . && git config user.email t@example.com && git config user.name t
  printf '1\n2\n3\n' > "src/big file.ts"; echo 1 > src/small.ts; echo 1 > node_modules/x.js; echo 1 > README.md; echo 1 > src/small.test.ts; echo 1 > src/small_test.go; echo 1 > src/gone.ts
  git add -A && git commit -qm a && echo 4 >> "src/big file.ts" && git rm -q src/gone.ts && git commit -qam b ) >/dev/null
out=$(cd "$G" && sh "$S/hotspots.sh"); want='8 2 4 src/big file.ts
1 1 1 src/small.ts'
[ "$(printf '%s\n' "$out" | tail -n 2)" = "$want" ] && ! printf '%s' "$out" | grep -qE 'node_modules|README|gone|test' \
  && echo "ok   hotspots rank code only" || { echo "FAIL hotspots rank code only: $out"; fail=1; }
(cd "$TMP/plain" && sh "$S/hotspots.sh" >/dev/null 2>&1); [ $? -eq 2 ] && echo "ok   hotspots outside git" || { echo "FAIL hotspots outside git"; fail=1; }
exit $fail
