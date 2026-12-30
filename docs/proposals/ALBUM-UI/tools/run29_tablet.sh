#!/bin/bash
# Tablet checks (upright, the frame fills the width: chat 24/12, "Rộng hết màn"), the phone checks of run7.sh at tablet sizes, run from the tools folder with shot.py beside it.
# Usage: run29_tablet.sh BASE_URL OUT_DIR [SERVER_LOG]   (BASE_URL ends with /index.html; OUT_DIR an absolute path)
B="$1"; O="$2"; LOG="$3"; mkdir -p "$O"; cd "$(dirname "$0")"
run() { # name url wait script [width height]   (default 440x821; 440x767 gives the A23's 384x729 game frame)
  local c; c=$(mktemp -d)   # a fresh browser cache for each run, so no run sees an older file
  XDG_CACHE_HOME="$c/cache" XDG_DATA_HOME="$c/data" xvfb-run -a /usr/bin/python3.12 shot.py "$2" "${5:-440}" "${6:-821}" "$O/$1.png" "$3" "$4" > "$O/$1.log" 2>&1; rm -rf "$c"
  local e; e=$(grep -cE "jsErr|JS ERROR|TypeError|ReferenceError" "$O/$1.log")
  echo "== $1 (script errors: $e)"; grep -aoE "(FLOW|SEAM|T6[A-Z]*|T7[A-Z]*|T8[A-Z]*|T9[A-Z]*|T10[A-Z]*|T14[A-Z]*|T15[A-Z]*|T19[A-Z]*|T21[A-Z]*|T24[A-Z]*|MEASURE|seam).*" "$O/$1.log" | cut -c1-1500 | tail -4
}
S5="$(cat seam5.js; echo ';')"
for wh in "600 960" "800 1280" "1024 1366"; do set -- $wh
  run "tlong$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1" 13000 "$(cat t8_long.js)" $1 $2
  run "tlongd$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1&skin=dark" 13000 "$(cat t8_long.js)" $1 $2
  run "tnames$1x$2" "$B?s=done&still=1&pack=1" 3500 "$(cat t15_names.js)" $1 $2
  for k in 1:landscapes_1_13 5:space_1_11 8:landmarks_1_02; do id=${k#*:}; k=${k%%:*}; run "tdone$1x$2-$k" "$B?still=1&pick=$id&pack=1" 12000 "window.T15LONG=0;$(cat t15_done.js)" $1 $2; done
  run "tdonelong$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1" 14000 "window.T15LONG=1;$(cat t15_done.js)" $1 $2
  run "tdonelongd$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1&skin=dark" 14000 "window.T15LONG=1;$(cat t15_done.js)" $1 $2
  for k in 1:landscapes_1_13 5:space_1_11; do id=${k#*:}; k=${k%%:*}; run "tscroll$1x$2-$k" "$B?still=1&pick=$id&pack=1" 6000 "window.T15LONG=0;$(cat t19_scroll.js)" $1 $2; done
  run "tscrolllong$1x$2" "$B?still=1&pick=landscapes_1_13&pack=1" 8000 "window.T15LONG=1;$(cat t19_scroll.js)" $1 $2
  run "tmark$1x$2" "$B?still=1&pick=8" 600 "$(cat t21_mark.js)" $1 $2
  for k in 1:landscapes_1_13 3:landmarks_1_11 5:space_1_11 8:landmarks_1_02 10:space_1_25; do id=${k#*:}; k=${k%%:*}; run "thome$1x$2-$k" "$B?still=1&pick=$id" 2600 "$(cat t8_home.js)" $1 $2; done
done
