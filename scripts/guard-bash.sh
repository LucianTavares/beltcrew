#!/bin/sh
# PreToolUse(Bash): optional approval for scripted file edits (off by default since 0.3: they are low risk on tracked files);
# `git push` runs the project's validation first.
. "$(dirname "$0")/lib.sh"
is_beltcrew_project || exit 0

input=$(cat)
cmd=$(json_get "$input" "tool_input.command")
[ -n "$cmd" ] || exit 0

# 1. File edits by script, only when the project turned blockScriptEdits on.
if [ "$(config_get blockScriptEdits)" = "true" ]; then
  if printf '%s' "$cmd" | grep -Eq '(^|[;&| ])(sed|gsed)[[:space:]]([^;&|]*[[:space:]])?-[a-zA-Z]*i|(^|[;&| ])perl[[:space:]]([^;&|]*[[:space:]])?-[a-zA-Z]*i'; then
    decide ask "Beltcrew: this project asks before editing files by script (blockScriptEdits in .beltcrew/config.json). Prefer the editing tools, or run it with the user's approval of this exact command."
  fi
fi

# 2. Validation before push (AGENTS.md section 3).
if printf '%s' "$cmd" | grep -Eq '(^|[;&| ])git([[:space:]]+-[^[:space:]]+)*[[:space:]]+push([[:space:]]|$)'; then
  if [ "$(config_get validateBeforePush)" != "false" ]; then
    validate=$(config_get commands.validate)
    case "$validate" in ""|none|"<"*) exit 0 ;; esac
    out=$(cd "$PROJECT_DIR" && sh -c "$validate" 2>&1)
    status=$?
    if [ $status -ne 0 ]; then
      printf 'Beltcrew: push blocked because the validation failed (`%s`, exit %s). Fix it before pushing. Last lines:\n%s\n' \
        "$validate" "$status" "$(printf '%s' "$out" | tail -n 40)" >&2
      exit 2
    fi
  fi
fi
exit 0
