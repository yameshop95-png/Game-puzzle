#!/bin/bash
# Round 7 checks at 440x821, run from the tools folder with shot.py beside it.
# Usage: run7.sh BASE_URL OUT_DIR [SERVER_LOG]   (BASE_URL ends with /index.html; OUT_DIR an absolute path)
B="$1"; O="$2"; LOG="$3"; mkdir -p "$O"; cd "$(dirname "$0")"
run() { # name url wait script [width height]   (default 440x821; 440x767 gives the A23's 384x729 game frame)
  local c; c=$(mktemp -d)   # a fresh browser cache for each run, so no run sees an older file
  XDG_CACHE_HOME="$c/cache" XDG_DATA_HOME="$c/data" xvfb-run -a /usr/bin/python3.12 shot.py "$2" "${5:-440}" "${6:-821}" "$O/$1.png" "$3" "$4" > "$O/$1.log" 2>&1; rm -rf "$c"
  local e; e=$(grep -cE "jsErr|JS ERROR|TypeError|ReferenceError" "$O/$1.log")
  echo "== $1 (script errors: $e)"; grep -aoE "(FLOW|SEAM|T6[A-Z]*|T7[A-Z]*|T8[A-Z]*|T9[A-Z]*|T10[A-Z]*|T14[A-Z]*|T15[A-Z]*|T19[A-Z]*|T21[A-Z]*|T24[A-Z]*|MEASURE|seam).*" "$O/$1.log" | cut -c1-1500 | tail -4
}
S5="$(cat seam5.js; echo ';')"
run flow   "$B?still=1&pick=8"                 27000 "$(cat flow7.js)"
run lock   "$B?still=1&pick=landscapes_1_19"                 6300  "$(cat t7_lock.js)"
run next-a "$B?s=done&reveal=1&pick=8"         3600  "$(cat t7_next.js)"
run next-b "$B?s=done&reveal=1&pick=8&pack=1"  3600  "$(cat t7_next.js)"
run next-c "$B?s=done&reveal=1&pick=space_1_25&pack=1" 3600  "$(cat t7_next.js)"
run restart "$B?s=play&place=3"                5600  "$(cat t6_restart.js)"
run seam4  "$B?s=done&pick=8"                  6000  "$S5 $(cat t6_seam.js)"
run seam4d "$B?s=done&pick=8&skin=dark"        6000  "$S5 $(cat t6_seam.js)"
run seam6  "$B?s=view&pick=8"                  12000  "window.__grid=6; $S5 $(cat t6_seam.js)"
run seam6d "$B?s=view&pick=8&skin=dark"        12000  "window.__grid=6; $S5 $(cat t6_seam.js)"
run seam3  "$B?s=view&pick=8"                  8000  "window.__grid=3; $S5 $(cat t6_seam.js)"
run swipe  "$B?still=1&pick=8"                 6500  "$(cat t6_swipe.js)"
run hint   "$B?s=play&place=10&pick=8"         4500  "$S5 $(cat t6_hint.js)"
run reduce "$B?still=1&pick=8&pack=1"          17500  "$S5 $(cat t6_reduce.js)"
run measure "$B?s=play&pick=8"                 2000  "window.__sel=['#p-menu','#p-menu svg','#b-hint','#mat','#board','#well .slot']; $(cat t6_measure.js)"
run skip   "$B?s=play&place=10&pick=8"         3000  "$(cat t7_skip.js)"
# answers of 23 Dec: the whole painting at 100%; the original-ratio prints on a rectangle
run full1  "$B?s=play&place=10&pick=landscapes_1_13&pack=1"  9000  "$(cat t7_full.js)"
run full4  "$B?s=play&place=10&pick=4&pack=1"  9000  "$(cat t7_full.js)"
run full5  "$B?s=play&place=10&pick=space_1_11&pack=1"  9000  "$(cat t7_full.js)"
run again  "$B?s=done&reveal=1&pick=landscapes_1_13&pack=1"  3600  "$(cat t7_again.js)"
run seam4w "$B?s=done&pick=4&pack=1"           6000  "$S5 $(cat t6_seam.js)"
run seam6p "$B?s=view&pick=space_1_11&pack=1"           12000  "window.__grid=6; $S5 $(cat t6_seam.js)"
run hint5  "$B?s=play&place=10&pick=space_1_11&pack=1"  4500  "$S5 $(cat t6_hint.js)"
run size5  "$B?s=play&pick=space_1_11&pack=1"           2000  "window.__sel=['#mat','#board','#well .slot canvas']; $(cat t6_measure.js)"
run size4  "$B?s=play&pick=4&pack=1"           2000  "window.__sel=['#mat','#board','#well .slot canvas']; $(cat t6_measure.js)"
# identity documents (commit 6fac6f8): no name cut with an ellipsis, a catalogue number on each label, the framed board
for k in 1 2 3 4 5 6 7 8 9 10; do run "label$k" "$B?s=play&place=10&pick=$k&pack=1" 4200 "$(cat t8_label.js)"; done
for k in 1 2 3 4 5 6 7 8 9 10; do run "home$k" "$B?still=1&pick=$k" 2600 "$(cat t8_home.js)"; done
run long    "$B?still=1&pick=landscapes_1_13&pack=1"            13000 "$(cat t8_long.js)"
run longl   "$B?still=1&pick=landscapes_1_13"                   13000 "$(cat t8_long.js)"
run longd   "$B?still=1&pick=landscapes_1_13&pack=1&skin=dark"  13000 "$(cat t8_long.js)"
run longa23 "$B?still=1&pick=landscapes_1_13&pack=1"            13000 "$(cat t8_long.js)" 440 767
run longs   "$B?still=1&pick=landscapes_1_13&pack=1"            13000 "$(cat t8_long.js)" 360 740
run long375 "$B?still=1&pick=landscapes_1_13&pack=1"            13000 "$(cat t8_long.js)" 375 667
for k in 4:4 5:space_1_11 8:8; do id=${k#*:}; k=${k%%:*}; run "knob$k" "$B?s=play&pick=$id&pack=1" 1600 "$(cat t10_knob.js)"; done
run label5d "$B?s=play&place=10&pick=space_1_11&pack=1&skin=dark" 4200 "$(cat t8_label.js)"
# Restart box (chat 23/12): Keep playing, Restart, Settings; Settings opens the play settings in the same box
run set     "$B?s=play&place=3&pick=landscapes_1_13&pack=1"            4400 "$(cat t9_settings.js)"
run setd    "$B?s=play&place=3&pick=space_1_11&pack=1&skin=dark"  4400 "$(cat t9_settings.js)"
# Round 14 (24/12): a painting's name never below 17 px (17 as seen); the board gives way, past 10% when needed (chat, 9:50);
# the home painting gives up a row. The test window closes at 30 s, so each run takes three of the ten paintings.
for wh in "440 821" "440 767" "375 667" "360 740"; do set -- $wh; for r in "0 3" "3 6" "6 8" "8 10"; do set -- $1 $2 $r
  run "floor$1x$2-$3" "$B?still=1&pick=landscapes_1_19&pack=1" 28000 "window.T14A=$3;window.T14B=$4;$(cat t14_floor.js)" $1 $2; done; done
for wh in "440 767" "375 667" "360 740"; do set -- $wh; run "longd$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1&skin=dark" 13000 "$(cat t8_long.js)" $1 $2; done
run turn "$B?still=1" 1500 "console.log('T14TURN shown=' + (getComputedStyle(document.getElementById('turn')).display !== 'none') + ' ' + document.getElementById('turn').textContent)" 821 440
# Round 15 (24/12, 10:43 and 11:27): the finished screen has no name block and no buttons at the top; the whole print
# is bigger, at the top of the frame; the name shows only in the story panel, as in PR #205: 21 px shrinking to 18 px to fit two lines, and
# 18 px, wrapped, when it needs more than two lines even at 18 px; whole, never smaller than the story text.
for wh in "440 821" "440 767" "375 667" "360 740" "430 932"; do set -- $wh; run "names$1x$2" "$B?s=done&still=1&pack=1" 3500 "$(cat t15_names.js)" $1 $2
  for k in 1 2 3 4 5 6 7 8 9 10; do run "done$1x$2-$k" "$B?still=1&pick=$k&pack=1" 12000 "window.T15LONG=0;$(cat t15_done.js)" $1 $2; done; done
for wh in "440 821" "440 767" "360 740"; do set -- $wh; run "donelong$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1" 14000 "window.T15LONG=1;$(cat t15_done.js)" $1 $2
  run "donelongd$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1&skin=dark" 14000 "window.T15LONG=1;$(cat t15_done.js)" $1 $2; done
# Round 15, part 4 (24/12, 13:32): the head of the story panel (No. line, name, artist, the badge) scrolls with the story,
# short and long names alike: at open, scrolled, after Skip and scrolled back; scrolling during the badge's flight.
for wh in "440 821" "440 767" "375 667" "360 740" "430 932"; do set -- $wh
  for k in 1:landscapes_1_13 3:landmarks_1_11 5:space_1_11 7:a1p18 9:maps_1_16; do id=${k#*:}; k=${k%%:*}; run "scroll$1x$2-$k" "$B?still=1&pick=$id&pack=1" 6000 "window.T15LONG=0;$(cat t19_scroll.js)" $1 $2; done
  run "scrolllong$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1" 8000 "window.T15LONG=1;$(cat t19_scroll.js)" $1 $2
  run "scrolllongd$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1&skin=dark" 8000 "window.T15LONG=1;$(cat t19_scroll.js)" $1 $2
  run "scrollfly$1x$2" "$B?still=1&pick=space_1_11&pack=1" 6000 "window.T15LONG=0;window.T19FLY=1;$(cat t19_scroll.js)" $1 $2
  run "scrollshort$1x$2-a" "$B?still=1&pick=landscapes_1_13&pack=1" 14000 "window.T19A=1;window.T19B=6;$(cat t19_short.js)" $1 $2
  run "scrollshort$1x$2-b" "$B?still=1&pick=landscapes_1_13&pack=1" 14000 "window.T19A=6;window.T19B=11;$(cat t19_short.js)" $1 $2; done
# Round 15, part 5 (24/12, 14:34): the PaperFox wordmark, Berkshire Swash, its ink centred with room each side.
for wh in "440 821" "440 767" "375 667" "360 740"; do set -- $wh; run "mark$1x$2" "$B?still=1&pick=8" 600 "$(cat t21_mark.js)" $1 $2; done
# Round 15, part 6 (24/12, 16:31): without the pack only the two free paintings take turns; the Bought switch both ways.
run turns "$B?still=1&pick=landscapes_1_02" 23500 "$(cat t24_turns.js)"
if [ -n "$LOG" ]; then echo "== missing files"; grep -a '" 404 ' "$LOG" | sed 's/.*GET //' | sort | uniq -c; fi
