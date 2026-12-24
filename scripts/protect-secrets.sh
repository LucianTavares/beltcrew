#!/bin/sh
# PreToolUse(Read|Edit|Write|Bash): keep secrets out of the conversation unless the user asks.
. "$(dirname "$0")/lib.sh"
is_beltcrew_project || exit 0
[ "$(config_get protectSecrets)" = "false" ] && exit 0

input=$(cat)
tool=$(json_get "$input" "tool_name")

is_secret_path() {
  case "$(basename "$1")" in
    .env.example|.env.sample|.env.template) return 1 ;;
    .env|.env.*|*.pem|*.key|*.p12|*.keystore|*.jks|id_rsa*|id_ed25519*|credentials.json|*service-account*.json|*service_account*.json|*.p8) return 0 ;;
  esac
  case "$1" in */secrets/*) return 0 ;; esac
  return 1
}

case "$tool" in
  Read|Edit|Write)
    path=$(json_get "$input" "tool_input.file_path")
    if [ -n "$path" ] && is_secret_path "$path"; then
      decide deny "Beltcrew: $path looks like a secret (AGENTS.md section 15). Ask the user before reading or changing it; they can approve it or edit it themselves."
    fi ;;
  Bash)
    cmd=$(json_get "$input" "tool_input.command")
    if printf '%s' "$cmd" | grep -Eq '(cat|less|more|head|tail|bat|source|\.)[[:space:]]+[^;&|]*\.env([[:space:]]|$|\.[a-z]+)' \
       && ! printf '%s' "$cmd" | grep -Eq '\.env\.(example|sample|template)'; then
      decide ask "Beltcrew: this command reads an .env file (AGENTS.md section 15). Run it only if the user asked to see it."
    fi
    if printf '%s' "$cmd" | grep -Eiq '(^|[;&|(]|[[:space:]])(cat|less|more|head|tail|bat|jq|base64|strings|xxd)[[:space:]]+[^;&|]*(service[-_]account[^;&|[:space:]]*\.json|\.(pem|p8|p12|keystore|jks|key)([^a-z0-9_]|$))'; then
      decide ask "Beltcrew: this command reads a key file (AGENTS.md section 15). Run it only if the user asked to see it."
    fi ;;
esac
exit 0
