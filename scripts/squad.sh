#!/bin/sh
# Separate copies of the project (git worktrees) for tasks built at the same time in Squad mode.
# Usage: sh .beltcrew/bin/squad.sh open <task-id>...        one copy per task, all from the current state, uncommitted work included
#        sh .beltcrew/bin/squad.sh check <task-id> <test|typecheck|lint|architecture|validate> [arguments]
#        sh .beltcrew/bin/squad.sh diff <task-id>           what the task changed
#        sh .beltcrew/bin/squad.sh status                   open copies, their files, and files changed by more than one
#        sh .beltcrew/bin/squad.sh collect <task-id>        bring the changes to the project: all of them or, on conflict, none
#        sh .beltcrew/bin/squad.sh close <task-id> [--discard]
# It never commits to a branch, never touches the project's index and never pushes. Before removing a copy it saves its patch.
# /beltcrew:init copies this file to .beltcrew/bin/, next to run-check.sh and lib.sh.
here=$(cd "$(dirname "$0")" && pwd)
. "$here/lib.sh"
PROJECT_DIR=$(cd "$here/../.." && pwd)
CONFIG="$PROJECT_DIR/.beltcrew/config.json"
SQUAD="$PROJECT_DIR/.beltcrew/squad"
STATE="$SQUAD/.state"
LIMIT=3

die() { echo "squad: $1" >&2; exit "${2:-2}"; }

[ -f "$CONFIG" ] || die "$CONFIG not found"
ROOT=$(git -C "$PROJECT_DIR" rev-parse --show-toplevel 2>/dev/null) || die "not a git repository"
git -C "$ROOT" rev-parse -q --verify HEAD >/dev/null || die "the repository needs at least one commit"
PREFIX=$(git -C "$PROJECT_DIR" rev-parse --show-prefix)  # when the project is a folder of a larger repository

valid_id() { case "$1" in ""|.*|-*|*[!A-Za-z0-9._-]*) die "invalid task id: '$1'" ;; esac; }
need_open() { valid_id "$1"; [ -d "$SQUAD/$1" ] && [ -f "$STATE/$1.base" ] || die "no open copy for $1"; }
open_ids() { for f in "$STATE"/*.base; do [ -f "$f" ] && basename "$f" .base; done; }

# tree_of <checkout> -> id of a tree with every file as it is now, ignored files left out. Uses an index of its own.
# The crew's own notes are left out of the comparisons below, not of this tree: the copies need them.
tree_of() {
  index="$STATE/index.$$"
  cp "$(cd "$1" && git rev-parse --path-format=absolute --git-path index)" "$index" 2>/dev/null
  GIT_INDEX_FILE="$index" git -C "$1" add -A 2>/dev/null && GIT_INDEX_FILE="$index" git -C "$1" write-tree
  code=$?
  rm -f "${STATE:?}/index.$$"
  return $code
}
# changes <from-tree> <to-tree> [git diff options]
changes() {
  from=$1; to=$2; shift 2
  git -C "$ROOT" -c core.quotePath=off diff --no-color --no-ext-diff --no-textconv --no-renames "$@" "$from" "$to" -- \
    ":(top)" ":(top,exclude)${PREFIX}.beltcrew" ":(top,exclude)${PREFIX}.claude/agent-memory"
}
task_files() { now=$(tree_of "$SQUAD/$1") && changes "$(cat "$STATE/$1.base")" "$now" --name-only; }
# The developer may have filled the task file of its copy instead of the project's. Bring that file back; when the project's
# file changed too, keep both.
bring_task_file() {
  base=$(cat "$STATE/$1.start")
  for file in "$SQUAD/$1/$PREFIX".beltcrew/work/*/tasks/"$1".md; do
    [ -f "$file" ] || continue
    name=${file#"$SQUAD/$1/$PREFIX"}
    git -C "$ROOT" show "$base:$PREFIX$name" > "$STATE/$1.task" 2>/dev/null || : > "$STATE/$1.task"
    if cmp -s "$file" "$STATE/$1.task" || cmp -s "$file" "$PROJECT_DIR/$name"; then continue; fi
    if [ ! -f "$PROJECT_DIR/$name" ] || cmp -s "$PROJECT_DIR/$name" "$STATE/$1.task"; then
      cp "$file" "$PROJECT_DIR/$name" && echo "Task file brought back: $name"
    else
      cp "$file" "$STATE/$1.task.md" && echo "Both task files changed. The one of the copy is in .beltcrew/squad/.state/$1.task.md"
    fi
  done
}
save_patch() { changes "$1" "$2" --binary --full-index > "$3" || die "could not write $3"; }

open_copies() {
  [ $# -gt 0 ] || die "which tasks?"
  max=$(number_or "$(config_get squad.maxDevelopers)" $LIMIT)
  [ "$max" -le $LIMIT ] || max=$LIMIT
  mkdir -p "$STATE" || exit 2
  echo '*' > "$SQUAD/.gitignore"
  total=$(( $(open_ids | wc -l) + $# ))
  [ "$total" -le "$max" ] || die "$total copies at the same time, the limit is $max"
  for id in "$@"; do valid_id "$id"; [ ! -e "$SQUAD/$id" ] || die "$id is already open"; done

  tree=$(tree_of "$ROOT") || die "could not read the state of the project"
  snapshot=$(GIT_AUTHOR_NAME=beltcrew GIT_AUTHOR_EMAIL=beltcrew@localhost GIT_COMMITTER_NAME=beltcrew GIT_COMMITTER_EMAIL=beltcrew@localhost \
    git -C "$ROOT" commit-tree "$tree" -p HEAD -m "beltcrew squad snapshot") || die "could not create the snapshot"
  echo "$tree" > "$STATE/project.tree"
  setup=$(config_get squad.setup)
  case "$setup" in none|"<"*|"{{"*) setup="" ;; esac
  for id in "$@"; do
    copy="$SQUAD/$id"
    git -C "$ROOT" -c core.hooksPath=/dev/null worktree add -q --detach "$copy" "$snapshot" || die "could not create $copy"
    echo "$tree" > "$STATE/$id.base"
    echo "$tree" > "$STATE/$id.start"
    if [ -n "$setup" ]; then
      if ! (cd "$copy/$PREFIX" && BELTCREW_TASK="$id" sh -c "$setup") > "$STATE/$id.setup.log" 2>&1; then
        tail -n 20 "$STATE/$id.setup.log" >&2
        die "squad.setup failed in $id (log: .beltcrew/squad/.state/$id.setup.log)" 1
      fi
      # What the setup created is not the task's work.
      base=$(tree_of "$copy") || die "could not read $copy"
      echo "$base" > "$STATE/$id.base"
    fi
    echo "OPEN $id $copy/$PREFIX"
  done
}

show_status() {
  [ -n "$(open_ids)" ] || { echo "No open copies."; return; }
  tab=$(printf '\t')
  all=$(for id in $(open_ids); do
    [ -d "$SQUAD/$id" ] || { echo "$id: its folder is missing; run: close $id" >&2; continue; }
    task_files "$id" | sed "s|^|$id$tab|"
  done)
  for id in $(open_ids); do
    echo "$id: $(printf '%s\n' "$all" | grep -c "^$id$tab") files not collected"
    printf '%s\n' "$all" | sed -n "s|^$id$tab|  |p"
  done
  twice=$(printf '%s\n' "$all" | cut -f2- | grep . | sort | uniq -d | sed 's/^/  /')
  [ -z "$twice" ] || printf 'CHANGED BY MORE THAN ONE TASK:\n%s\n' "$twice"
}

collect() {
  need_open "$1"
  bring_task_file "$1"
  before=$(tree_of "$ROOT") || die "could not read the state of the project"
  now=$(tree_of "$SQUAD/$1") || die "could not read the copy of $1"
  outside=$(changes "$(cat "$STATE/project.tree")" "$before" --name-only)
  [ -z "$outside" ] || printf 'WARNING: these files changed in the project itself, not in a copy. Find out who changed them:\n%s\n' "$outside"
  patch="$STATE/$1.patch"
  save_patch "$(cat "$STATE/$1.base")" "$now" "$patch"
  [ -s "$patch" ] || { echo "NOTHING to collect from $1"; return; }
  if ! out=$(git -C "$ROOT" apply --whitespace=nowarn "$patch" 2>&1); then
    printf 'CONFLICT %s: nothing was changed in the project. Patch: .beltcrew/squad/.state/%s.patch\n%s\n' "$1" "$1" "$out"
    exit 1
  fi
  echo "COLLECTED $1"
  changes "$(cat "$STATE/$1.base")" "$now" --stat | tail -n 40
  echo "$now" > "$STATE/$1.base"  # a second collect brings only what is new
  after=$(tree_of "$ROOT") && echo "$after" > "$STATE/project.tree"
}

close_copy() {
  id=$1
  valid_id "$id"
  [ -f "$STATE/$id.base" ] || die "no open copy for $id"
  if [ -d "$SQUAD/$id" ]; then
    now=$(tree_of "$SQUAD/$id") || die "could not read the copy of $id"
    if [ -n "$(changes "$(cat "$STATE/$id.base")" "$now" --name-only)" ]; then
      [ "$2" = "--discard" ] || die "$id has work that was not collected. Collect it, or use --discard (the patch is kept)" 1
      save_patch "$(cat "$STATE/$id.base")" "$now" "$STATE/$id.discarded.patch"
      echo "Discarded work kept in .beltcrew/squad/.state/$id.discarded.patch"
    fi
    bring_task_file "$id"
    git -C "$ROOT" worktree remove --force "$SQUAD/$id" || die "could not remove the copy of $id"
  else
    git -C "$ROOT" worktree prune
  fi
  rm -f "${STATE:?}/${id:?}.base"
  echo "CLOSED $id"
}

action=$1
[ $# -eq 0 ] || shift
case "$action" in
  open) open_copies "$@" ;;
  check)
    need_open "$1"; id=$1; shift
    BELTCREW_TASK="$id" BELTCREW_RUN_IN="$SQUAD/$id/$PREFIX" sh "$here/run-check.sh" "$@" ;;
  diff) need_open "$1"; now=$(tree_of "$SQUAD/$1") && changes "$(cat "$STATE/$1.base")" "$now" ;;
  status) show_status ;;
  collect) collect "$1" ;;
  close) close_copy "$1" "$2" ;;
  *) sed -n '3,8s/^# \{0,1\}//p' "$0" >&2; exit 2 ;;
esac
