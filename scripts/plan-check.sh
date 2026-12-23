#!/bin/sh
# PostToolUse(Edit|Write): warn when the plan file outgrows its limit, so it stays the current state only.
. "$(dirname "$0")/lib.sh"
is_beltcrew_project || exit 0

path=$(json_get "$(cat)" "tool_input.file_path")
plan=$(config_get planFile); [ -n "$plan" ] || plan="PLAN.md"
case "$path" in "$PROJECT_DIR/$plan"|"$plan") ;; *) exit 0 ;; esac

warning=$(plan_warning "$PROJECT_DIR/$plan")
[ -n "$warning" ] || exit 0
printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$(json_escape "$warning")"
exit 0
