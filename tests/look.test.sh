#!/bin/sh
# Tests for scripts/look.mjs. Usage: sh tests/look.test.sh
ROOT=$(cd "$(dirname "$0")/.." && pwd)
node -e 'process.exit(typeof WebSocket === "undefined" ? 1 : 0)' 2>/dev/null || { echo "skip look: needs Node 22 or newer"; exit 0; }
TMP=$(mktemp -d)
trap 'rm -rf "${TMP:?}"' EXIT
P="$TMP/my project"; mkdir -p "$P/.beltcrew/bin" "$P/good" "$P/bad"; cp "$ROOT/scripts/look.mjs" "$P/.beltcrew/bin/"
bar='<nav style="position:fixed;bottom:0;left:0;right:0;height:60px;background:#ccc">bar</nav>'
# Good: a long list that scrolls under a bar, with room at the end.
{ echo '<meta name="viewport" content="width=device-width"><body style="margin:0;padding-bottom:80px"><h1>Good</h1><label>Name <input id="n" oninput="o.textContent=this.value"></label><p id="o"></p>'
  i=0; while [ $i -lt 30 ]; do echo "<button style=\"display:block;height:44px\" onclick=\"document.title='x';o.textContent='tapped $i'\">Item $i</button>"; i=$((i+1)); done; echo "$bar"; } > "$P/good/index.html"
# Bad: every defect the tool knows.
{ echo '<meta name="viewport" content="width=device-width"><body style="margin:0"><h1>Bad</h1><button style="height:640px">Giant card</button><img src="gone.png" alt="Lost photo">'
  echo '<div style="height:300px"></div><button style="display:block;height:50px">Last button</button>'"$bar"'<script>console.error("boom");setTimeout(()=>{throw new Error("late crash")},50)</script>'; } > "$P/bad/index.html"
mkdir "$P/wide"; echo '<meta name="viewport" content="width=device-width"><body style="margin:0"><div style="width:900px">wide</div>' > "$P/wide/index.html"
fail=0
look() { out=$(node "$P/.beltcrew/bin/look.mjs" "$@" 2>&1); code=$?; }
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1: exit $code, $out"; fail=1; fi; }
has() { printf '%s' "$out" | grep -q -- "$1"; }

look http://example.com/;   ok "look: only local pages"   '[ $code -eq 2 ] && has "only pages of this machine"'
look shot:../../x;          ok "look: refuses a path as name" '[ $code -eq 2 ] && has "names use"'
echo '{"previewDir":"none"}' > "$P/.beltcrew/config.json"
look;                       ok "look: says what to configure" '[ $code -eq 2 ] && has previewDir'
echo '{"previewDir":"../"}' > "$P/.beltcrew/config.json"
look;                       ok "look: folder stays in the project" '[ $code -eq 2 ] && has "inside the project"'
echo '{"previewDir":"good"}' > "$P/.beltcrew/config.json"
look --name good --size 390x844,360x640 shot:one "type:Name=Ana" "tap:Item 29" scroll:up shot:two
if [ $code -eq 2 ] && has "no Chrome"; then echo "skip look: no browser on this machine"; exit $fail; fi
ok "look: clean page has no finding" '[ $code -eq 0 ] && has "not a pass" && ! has COVERED'
ok "look: one screenshot per shot and size" '[ "$(ls "$P/.beltcrew/logs/look/good" | wc -l)" -eq 4 ]'
echo '{"previewDir":"bad"}' > "$P/.beltcrew/config.json"
look --name bad shot:one "tap:Nowhere"
ok "look: finds the known defects" '[ $code -eq 1 ] && has "TALL: \"Giant card\"" && has "BROKEN IMAGE: Lost photo" && has "COVERED: \"Last button\"" && has "NOT FOUND: tap \"Nowhere\"" && has "boom" && has "late crash" && has "404:"'
echo '{"previewDir":"wide"}' > "$P/.beltcrew/config.json"
look;                       ok "look: finds a page wider than the screen" '[ $code -eq 1 ] && has "WIDE: the page is 510px"'
exit $fail
