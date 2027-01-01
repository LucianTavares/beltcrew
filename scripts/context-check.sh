#!/bin/sh
# UserPromptSubmit and PostToolUse(Agent): warn when the main conversation carries too much context. Every step re-reads all of it.
# The second event covers an approved block, which runs for hours without a new prompt.
# Warns once per 50k tokens above contextWarnTokens (default 150000; 0 turns it off).
. "$(dirname "$0")/lib.sh"
is_beltcrew_project || exit 0
limit=$(number_or "$(config_get contextWarnTokens)" 150000)
[ "$limit" -gt 0 ] || exit 0

input=$(cat)
transcript=$(json_get "$input" "transcript_path")
event=$(json_get "$input" "hook_event_name" | tr -cd 'A-Za-z')
[ -n "$event" ] || event=UserPromptSubmit
session=$(json_get "$input" "session_id" | tr -cd 'A-Za-z0-9-')
[ -f "$transcript" ] && [ -n "$session" ] || exit 0

# Size of the last API call: new input + cache written + cache read.
last=$(tail -c 2000000 "$transcript" | grep '"type":"assistant"' | grep '"cache_read_input_tokens"' | grep -v '"isSidechain":true' | tail -n 1)
field() { number_or "$(printf '%s' "$last" | grep -o "\"$1\":[0-9]*" | tail -n 1 | cut -d: -f2)" 0; }
size=$(( $(field input_tokens) + $(field cache_creation_input_tokens) + $(field cache_read_input_tokens) ))

mark="${TMPDIR:-/tmp}/beltcrew-context-$(id -u)-$session"
if [ "$size" -lt "$limit" ]; then rm -f "$mark"; exit 0; fi
band=$(( (size - limit) / 50000 + 1 ))
[ "$band" -gt "$(number_or "$(cat "$mark" 2>/dev/null)" 0)" ] || exit 0
echo "$band" > "$mark" 2>/dev/null

k=$((size / 1000))
case "$(config_get language)" in
  pt*) msg="Beltcrew: esta conversa já carrega cerca de ${k} mil tokens, relidos a cada passo. No fim da entrega atual, use /clear e depois /beltcrew:start para continuar do ponto salvo." ;;
  es*) msg="Beltcrew: esta conversación ya carga unos ${k} mil tokens, releídos en cada paso. Al terminar la entrega actual, usa /clear y luego /beltcrew:start para seguir desde el punto guardado." ;;
  *)   msg="Beltcrew: this conversation already carries about ${k}k tokens, re-read at every step. When the current delivery ends, use /clear and then /beltcrew:start to continue from the saved point." ;;
esac
ctx="The main conversation carries about ${k}k tokens. Finish what the user asked. At the next delivery boundary, make sure the block's files are up to date and suggest /clear followed by /beltcrew:start."
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"%s","additionalContext":"%s"}}\n' "$(json_escape "$msg")" "$event" "$(json_escape "$ctx")"
exit 0
