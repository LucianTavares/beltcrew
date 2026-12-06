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
exit $fail
