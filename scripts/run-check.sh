#!/bin/sh
# Run one validation command from .beltcrew/config.json, keep the full log in a file and print only what matters.
# Usage: sh .beltcrew/bin/run-check.sh <test|typecheck|lint|architecture|validate|preview> [extra arguments for the command]
# It runs only the commands named in the config, never an arbitrary one, so it is safe to allow without a prompt.
# squad.sh calls it with BELTCREW_RUN_IN and BELTCREW_TASK to check the copy of one task, with a log of its own.
# /beltcrew:init copies this file and lib.sh to .beltcrew/bin/.
here=$(cd "$(dirname "$0")" && pwd)
. "$here/lib.sh"
# The project is where this copy lives, so a git worktree checks its own code.
PROJECT_DIR=$(cd "$here/../.." && pwd)
CONFIG="$PROJECT_DIR/.beltcrew/config.json"

key=$1
case "$key" in
  test|typecheck|lint|architecture|validate|preview) shift ;;
  *) echo "Usage: run-check.sh <test|typecheck|lint|architecture|validate|preview> [arguments]" >&2; exit 2 ;;
esac
[ -f "$CONFIG" ] || { echo "run-check: $CONFIG not found" >&2; exit 2; }

cmd=$(config_get "commands.$key")
case "$cmd" in
  none|"<"*) echo "SKIPPED $key: not configured in this project (this is not a pass)"; exit 0 ;;
  "") echo "run-check: could not read commands.$key from $CONFIG" >&2; exit 2 ;;
esac

logs="$PROJECT_DIR/.beltcrew/logs"
mkdir -p "$logs" || exit 2
[ -f "$logs/.gitignore" ] || echo '*' > "$logs/.gitignore"
name="$key${BELTCREW_TASK:+-$BELTCREW_TASK}"
log="$logs/$name.log"

start=$(date +%s)
(cd "${BELTCREW_RUN_IN:-$PROJECT_DIR}" && sh -c "$cmd \"\$@\"" run-check "$@") > "$log" 2>&1
code=$?
secs=$(( $(date +%s) - start ))

# Without colors, blank lines or very long lines.
esc=$(printf '\033')
clean() { sed "s/${esc}\[[0-9;]*[A-Za-z]//g" "$log" | tr -d '\r' | grep -v '^[[:space:]]*$' | cut -c1-300; }

if [ $code -eq 0 ]; then
  echo "PASS $key (exit 0, ${secs}s) log: .beltcrew/logs/$name.log"
  clean | tail -n 8
else
  echo "FAIL $key (exit $code, ${secs}s) log: .beltcrew/logs/$name.log"
  echo "--- lines that look like failures (first 40)"
  clean | grep -nEi 'fail|error|✕|✗|×|not ok|panic|exception|expected|received|assert' | head -n 40
  echo "--- end of the log"
  clean | tail -n 20
fi
exit $code
