#!/bin/sh
# List the source files where technical debt costs the most: large files that change often.
# Usage: sh hotspots.sh [folder] [since]      (default: the whole project, "12 months ago")
# Read-only: uses only the git history and the size of the files.
path=${1:-.}
since=${2:-12 months ago}
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "hotspots: not a git repository" >&2; exit 2; }
[ -d "$path" ] || { echo "hotspots: folder not found: $path" >&2; exit 2; }

commits=$(git rev-list --count --no-merges --since="$since" HEAD -- "$path")
echo "$commits commits since $since in $path. Score = changes x lines."
[ "$commits" -ge 20 ] || echo "Few commits: the ranking says little about change, read it as size only."
echo "score changes lines file"

# Code only: no tests (they grow with the code they cover), lockfiles, generated, minified, vendored, documentation (docs/), data or binary files.
git -c core.quotePath=off log --no-merges --since="$since" --relative --name-only --format= -- "$path" \
  | grep -Ei '\.(c|cc|cpp|cs|css|dart|ex|exs|go|h|hpp|html|java|js|jsx|kt|kts|m|mjs|cjs|php|py|rb|rs|scala|scss|sh|sql|svelte|swift|ts|tsx|vue)$' \
  | grep -Evi '(^|/)(node_modules|vendor|docs|dist|build|coverage|generated|__generated__|\.next)/|\.min\.|\.gen\.|\.g\.dart$|\.pb\.go$|\.d\.ts$' \
  | grep -Evi '(^|/)(__tests__|tests?|spec|e2e|__mocks__)/|[._-](test|spec)\.[a-z]+$|(^|/)test_[^/]*\.py$' \
  | sort | uniq -c | while read -r changes file; do
      [ -f "$file" ] || continue
      lines=$(wc -l < "$file" | tr -d ' ')
      echo "$((changes * lines)) $changes $lines $file"
    done | sort -rn | head -n 25
