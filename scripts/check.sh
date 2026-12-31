#!/bin/sh
# Repository checks for Beltcrew. Usage: sh scripts/check.sh
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1
fail=0
err() { echo "FAIL $1"; fail=1; }

# JSON files parse
for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json hooks/hooks.json core/adapters/settings.json core/adapters/config.json; do
  python3 -I -c 'import json,sys; json.load(open(sys.argv[1]))' "$f" 2>/dev/null || err "invalid JSON: $f"
done

# Plugin and marketplace names match
pn=$(python3 -I -c 'import json; print(json.load(open(".claude-plugin/plugin.json"))["name"])')
mn=$(python3 -I -c 'import json; print(json.load(open(".claude-plugin/marketplace.json"))["plugins"][0]["name"])')
[ "$pn" = "$mn" ] || err "plugin name ($pn) differs from marketplace entry ($mn)"

# Agents: frontmatter with name and description
for f in agents/*.md; do
  head -1 "$f" | grep -q '^---$' || err "$f: missing frontmatter"
  grep -q '^name: ' "$f" || err "$f: missing name"
  grep -q '^description: ' "$f" || err "$f: missing description"
done

# Agents: model is an alias Claude Code accepts
for f in agents/*.md; do
  m=$(sed -n 's/^model: //p' "$f")
  case "$m" in ""|inherit|opus|sonnet|haiku|fable) ;; *) err "$f: unknown model '$m'" ;; esac
done

# Config: every crew role has a model entry; escalation is set
python3 -I - <<'PY' || err "core/adapters/config.json: models or escalation incomplete"
import json, os, sys
c = json.load(open("core/adapters/config.json"))
roles = {os.path.splitext(f)[0] for f in os.listdir("agents") if f.endswith(".md")}
# "tech-lead-review" is a second seat of "tech-lead" and uses its model
missing = {r for r in roles if r.removesuffix("-review") not in c.get("models", {})}
esc = c.get("escalation", {})
if missing or "model" not in esc or "afterFailedChecks" not in esc:
    print("missing:", sorted(missing), "escalation:", esc); sys.exit(1)
PY

# Skills: one SKILL.md per folder with a description
for d in skills/*/; do
  [ -f "$d/SKILL.md" ] || { err "$d: missing SKILL.md"; continue; }
  grep -q '^description: ' "$d/SKILL.md" || err "$d/SKILL.md: missing description"
done

# Profiles: id matches folder; listed rule files exist
for f in profiles/*/profile.yaml; do
  dir=$(basename "$(dirname "$f")")
  grep -q "^id: $dir\$" "$f" || err "$f: id must be '$dir'"
  for r in $(sed -n 's/^rules: \[\(.*\)\]$/\1/p' "$f" | tr ',' ' '); do
    [ -f "profiles/$dir/$r" ] || err "$f: rule file not found: $r"
  done
done

# Files a skill points to exist
for r in $(grep -rhoE '\$\{CLAUDE_PLUGIN_ROOT\}/[A-Za-z0-9_./-]+\.(md|sh|py|mjs|json)' skills agents | sed 's/^[^/]*\///' | sort -u); do
  [ -f "$r" ] || err "skills point to a missing file: $r"
done

# Hook scripts exist and are executable
for s in $(grep -o 'scripts/[a-z-]*\.sh' hooks/hooks.json | sort -u); do
  [ -x "$s" ] || err "$s: missing or not executable"
done

# Translations exist for every English doc
for f in README.md; do
  [ -f README.pt-BR.md ] && [ -f README.es.md ] || err "README translations missing"
done
n_en=$(ls docs/en | wc -l); n_pt=$(ls docs/pt-BR | wc -l); n_es=$(ls docs/es | wc -l)
[ "$n_en" = "$n_pt" ] && [ "$n_en" = "$n_es" ] || err "docs: en has $n_en files, pt-BR $n_pt, es $n_es"

# Tests
sh tests/hooks.test.sh || err "hook tests"
sh tests/look.test.sh || err "look tests"
python3 -I tests/usage_test.py || err "usage tests"
python3 -I tests/panel_test.py || err "panel tests"

[ $fail -eq 0 ] && echo "All checks passed."
exit $fail
