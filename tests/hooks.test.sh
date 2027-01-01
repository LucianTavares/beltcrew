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
check "named service account"  "$P" protect-secrets.sh '{"tool_name":"Read","tool_input":{"file_path":"/a/myapp-service-account.json"}}' '"deny"' 0
check "cat service account asks" "$P" protect-secrets.sh '{"tool_name":"Bash","tool_input":{"command":"cat ~/Downloads/myapp-service-account.json"}}' '"ask"' 0
check "jq key file asks"       "$P" protect-secrets.sh '{"tool_name":"Bash","tool_input":{"command":"cd x && head -5 AuthKey.p8"}}' '"ask"' 0
check "cat package.json ok"    "$P" protect-secrets.sh '{"tool_name":"Bash","tool_input":{"command":"cat package.json src/keyboard.ts i18n.keys.json"}}' '' 0
check "env names only ok"      "$P" protect-secrets.sh '{"tool_name":"Bash","tool_input":{"command":"sed -n s/=.*//p .env"}}' '' 0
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
mkdir -p "$P/.beltcrew/work/B1"; head -c 13000 /dev/zero | tr '\0' 'x' > "$P/.beltcrew/work/B1/block.md"
check "large block warns"        "$P" plan-check.sh '{"tool_input":{"file_path":"'"$P"'/.beltcrew/work/B1/block.md"}}' 'block.md has 13000 bytes' 0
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
call 260000 false >> "$TMP/log.jsonl"
check "warns after a subagent too" "$P" context-check.sh '{"hook_event_name":"PostToolUse","session_id":"s1","transcript_path":"'$TMP'/log.jsonl"}' '"hookEventName":"PostToolUse"' 0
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
  cd "$G" && git init -q . && git config user.email t@example.com && git config user.name t && git config commit.gpgsign false
  printf '1\n2\n3\n' > "src/big file.ts"; echo 1 > src/small.ts; echo 1 > node_modules/x.js; echo 1 > README.md; echo 1 > src/small.test.ts; echo 1 > src/small_test.go; echo 1 > src/gone.ts
  git add -A && git commit -qm a && echo 4 >> "src/big file.ts" && git rm -q src/gone.ts && git commit -qam b ) >/dev/null
out=$(cd "$G" && sh "$S/hotspots.sh"); want='8 2 4 src/big file.ts
1 1 1 src/small.ts'
[ "$(printf '%s\n' "$out" | tail -n 2)" = "$want" ] && ! printf '%s' "$out" | grep -qE 'node_modules|README|gone|test' \
  && echo "ok   hotspots rank code only" || { echo "FAIL hotspots rank code only: $out"; fail=1; }
(cd "$TMP/plain" && sh "$S/hotspots.sh" >/dev/null 2>&1); [ $? -eq 2 ] && echo "ok   hotspots outside git" || { echo "FAIL hotspots outside git"; fail=1; }

# Squad: separate copies for parallel tasks. The project is a folder of a larger repository, with uncommitted work.
R="$TMP/mono repo"; A="$R/app"; mkdir -p "$A/.beltcrew/bin" "$A/src"; cp "$S/lib.sh" "$S/run-check.sh" "$S/squad.sh" "$A/.beltcrew/bin/"
printf '{"commands":{"test":"cat src/a.txt; echo task:$BELTCREW_TASK"},"squad":{"maxDevelopers":9,"setup":"echo made > setup.txt"}}' > "$A/.beltcrew/config.json"
( cd "$R" && git init -q . && git config user.email t@example.com && git config user.name t && git config commit.gpgsign false
  printf '1\n2\n3\n4\n5\n6\n7\n8\n9\n' > app/src/a.txt; echo old > app/src/gone.txt; echo 'secret.env' > .gitignore; git add -A && git commit -qm a
  echo uncommitted > app/src/new.txt; echo staged > app/src/staged.txt; git add app/src/staged.txt; echo x > app/secret.env
  mkdir -p app/.beltcrew/work/B1/tasks; for t in T1 T2 T3; do echo "Evidence: empty" > app/.beltcrew/work/B1/tasks/$t.md; done )
squad() { sh "$A/.beltcrew/bin/squad.sh" "$@" 2>&1; }
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1: exit $code, $out"; fail=1; fi; } # name, condition ($code, $out)
state() { (cd "$R" && git rev-parse HEAD && git diff --cached --name-status && git branch --list); }
Q="$A/.beltcrew/squad"; initial=$(state)
out=$(squad open T1 T2 T3 T4); code=$?; ok "squad: never more than 3"    '[ $code -eq 2 ] && [ ! -e "$Q/T1" ]'
out=$(squad open ../x); code=$?;        ok "squad: refuses a path as id" '[ $code -eq 2 ] && printf "%s" "$out" | grep -q "invalid task id"'
out=$(squad open T1 T2 T3); code=$?;    ok "squad: copy has uncommitted work, not ignored files" \
  '[ $code -eq 0 ] && [ -f "$Q/T1/app/src/new.txt" ] && [ -f "$Q/T1/app/src/staged.txt" ] && [ ! -e "$Q/T1/app/secret.env" ]'
out=$(squad open T4); code=$?;          ok "squad: open copies count"    'printf "%s" "$out" | grep -q "limit is 3"'
sed 's/^1$/one/' "$A/src/a.txt" > "$Q/T1/app/src/a.txt"; rm "${Q:?}/T1/app/src/gone.txt"
echo t1 > "$Q/T1/app/src/file one.txt"; printf 'a\000b' > "$Q/T1/app/src/bin"; echo note > "$Q/T1/app/.beltcrew/note.md"
echo "Evidence: T1 copy" > "$Q/T1/app/.beltcrew/work/B1/tasks/T1.md"
echo "Evidence: T2 copy" > "$Q/T2/app/.beltcrew/work/B1/tasks/T2.md"; echo "Evidence: T2 project" > "$A/.beltcrew/work/B1/tasks/T2.md"
sed 's/^9$/nine/' "$A/src/a.txt" > "$Q/T2/app/src/a.txt"
sed 's/^1$/uno/' "$A/src/a.txt" > "$Q/T3/app/src/a.txt"; echo t3 > "$Q/T3/app/src/t3.txt"
out=$(squad check T1 test); code=$?;    ok "squad: check runs in the copy, own log" \
  '[ $code -eq 0 ] && printf "%s" "$out" | grep -q "task:T1" && grep -q "^one" "$A/.beltcrew/logs/test-T1.log"'
out=$(squad diff T1); code=$?;          ok "squad: diff has new files, not the setup" \
  'printf "%s" "$out" | grep -q "^+t1" && ! printf "%s" "$out" | grep -qE "setup.txt|note.md"'
out=$(squad status); code=$?;           ok "squad: status shows shared files" 'printf "%s" "$out" | grep -A1 "MORE THAN ONE" | grep -q "app/src/a.txt"'
out=$(squad close T1); code=$?;         ok "squad: close keeps uncollected work" '[ $code -eq 1 ] && [ -d "$Q/T1" ]'
out=$(squad collect T1); code=$?;       ok "squad: collect brings edits, new, binary and deleted files" \
  '[ $code -eq 0 ] && grep -q "^one" "$A/src/a.txt" && [ -f "$A/src/file one.txt" ] && cmp -s "$Q/T1/app/src/bin" "$A/src/bin" && [ ! -e "$A/src/gone.txt" ] && [ ! -e "$A/setup.txt" ] && [ ! -e "$A/.beltcrew/note.md" ]'
out=$(cat "$A/.beltcrew/work/B1/tasks/T1.md"); code=0; ok "squad: evidence written in the copy comes back" '[ "$out" = "Evidence: T1 copy" ]'
out=$(squad collect T1); code=$?;       ok "squad: second collect has nothing" 'printf "%s" "$out" | grep -q "^NOTHING"'
out=$(squad collect T2); code=$?;       ok "squad: same file, other lines" \
  '[ $code -eq 0 ] && grep -q "^one" "$A/src/a.txt" && grep -q "^nine" "$A/src/a.txt" && ! printf "%s" "$out" | grep -q WARNING'
ok "squad: two task files are both kept" '[ "$(cat "$A/.beltcrew/work/B1/tasks/T2.md")" = "Evidence: T2 project" ] && [ "$(cat "$Q/.state/T2.task.md")" = "Evidence: T2 copy" ]'
echo stray > "$A/src/stray.txt"
out=$(squad collect T3); code=$?;       ok "squad: conflict changes nothing, stray edit shown" \
  '[ $code -eq 1 ] && printf "%s" "$out" | grep -q "^CONFLICT" && printf "%s" "$out" | grep -q "stray.txt" && [ ! -e "$A/src/t3.txt" ]'
out=$(squad close T3 --discard; squad close T1; squad close T2); code=$?; ok "squad: close removes copies, discarded patch kept" \
  '[ $code -eq 0 ] && [ ! -e "$Q/T1" ] && [ ! -e "$Q/T3" ] && grep -q t3 "$Q/.state/T3.discarded.patch" && [ "$(git -C "$R" worktree list | wc -l)" -eq 1 ]'
out=$(state); code=$?;                  ok "squad: branch, commits and index untouched" '[ "$out" = "$initial" ]'
out=$(cd "$R" && git status --short); code=$?; ok "squad: git status shows no copies" '! printf "%s" "$out" | grep -q squad'
out=$(squad status); code=$?;           ok "squad: nothing open"         '[ "$out" = "No open copies." ]'
exit $fail
