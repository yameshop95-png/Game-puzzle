#!/bin/bash
# Round 7 checks at 440x821, run from the tools folder with shot.py beside it.
# Usage: run7.sh BASE_URL OUT_DIR [SERVER_LOG]   (BASE_URL ends with /index.html; OUT_DIR an absolute path)
B="$1"; O="$2"; LOG="$3"; mkdir -p "$O"; cd "$(dirname "$0")"
run() { # name url wait script
  xvfb-run -a /usr/bin/python3.12 shot.py "$2" 440 821 "$O/$1.png" "$3" "$4" > "$O/$1.log" 2>&1
  local e; e=$(grep -cE "jsErr|JS ERROR|TypeError|ReferenceError" "$O/$1.log")
  echo "== $1 (script errors: $e)"; grep -oE "(FLOW|SEAM|T6[A-Z]*|T7[A-Z]*|MEASURE|seam)[^\"]*" "$O/$1.log" | cut -c1-1500 | tail -4
}
S5="$(cat seam5.js; echo ';')"
run flow   "$B?still=1&pick=8"                 27000 "$(cat flow7.js)"
run lock   "$B?still=1&pick=1"                 6300  "$(cat t7_lock.js)"
run next-a "$B?s=done&reveal=1&pick=8"         3600  "$(cat t7_next.js)"
run next-b "$B?s=done&reveal=1&pick=8&pack=1"  3600  "$(cat t7_next.js)"
run next-c "$B?s=done&reveal=1&pick=10&pack=1" 3600  "$(cat t7_next.js)"
run restart "$B?s=play&place=3"                2600  "$(cat t6_restart.js)"
run seam4  "$B?s=done&pick=8"                  2600  "$S5 $(cat t6_seam.js)"
run seam4d "$B?s=done&pick=8&skin=dark"        2600  "$S5 $(cat t6_seam.js)"
run seam6  "$B?s=view&pick=8"                  9500  "window.__grid=6; $S5 $(cat t6_seam.js)"
run seam6d "$B?s=view&pick=8&skin=dark"        9500  "window.__grid=6; $S5 $(cat t6_seam.js)"
run seam3  "$B?s=view&pick=8"                  5000  "window.__grid=3; $S5 $(cat t6_seam.js)"
run swipe  "$B?still=1&pick=8"                 6500  "$(cat t6_swipe.js)"
run hint   "$B?s=play&place=10&pick=8"         4500  "$S5 $(cat t6_hint.js)"
run reduce "$B?still=1&pick=8&pack=1"          17500  "$S5 $(cat t6_reduce.js)"
run measure "$B?s=play&pick=8"                 2000  "window.__sel=['#p-back','#p-restart','#p-back svg','#b-hint','#mat','#board','#well .slot']; $(cat t6_measure.js)"
run skip   "$B?s=play&place=10&pick=8"         3000  "$(cat t7_skip.js)"
if [ -n "$LOG" ]; then echo "== missing files"; grep -a '" 404 ' "$LOG" | sed 's/.*GET //' | sort | uniq -c; fi
