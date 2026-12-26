#!/bin/bash
# The test-rig checks of rounds 22 and 23 (t41_zero, t39_clock, t42_menuclock, t38_keys, t40_read), the sizes the PR's
# doc gives for each, run from the tools folder with shot.py beside it. A run that prints no result line counts as FAILED.
# Usage: run38_rig.sh BASE_URL OUT_DIR   (BASE_URL ends with /index.html; OUT_DIR an absolute path)
B="$1"; O="$2"; mkdir -p "$O"; cd "$(dirname "$0")"
one() { # name url W H wait script
  local c; c=$(mktemp -d)   # a fresh browser profile for each run, so no run sees another run's files or stored painting
  XDG_CACHE_HOME="$c/c" XDG_DATA_HOME="$c/d" timeout 90 xvfb-run -a /usr/bin/python3.12 shot.py "$2" $3 $4 "$O/$1.png" $5 "$(cat $6)" > "$O/$1.log" 2>&1; rm -rf "$c"
  local r; r=$(grep -aoE "(KEYS|CLOCK|MENUCLOCK|READ|ZERO) .*" "$O/$1.log" | cut -c1-400)
  if [ -z "$r" ]; then echo "== $1 FAILED (no result)"; else echo "== $1 (script errors: $(grep -cE 'jsErr|JS ERROR|TypeError|ReferenceError' "$O/$1.log"))"; echo "$r"; fi; }
echo "### t41_zero"
for wh in "360 360" "360 400" "440 821" "1280 800"; do set -- $wh; one "zero-$1x$2" "$B?s=play&pick=2&pack=1" $1 $2 12500 t41_zero.js; done
echo "### t39_clock"
for wh in "440 821" "375 667" "800 1280" "1280 800"; do set -- $wh; one "clock-$1x$2" "$B?s=play&pick=2&pack=1" $1 $2 16000 t39_clock.js; done
echo "### t42_menuclock"
for wh in "440 821" "375 667" "673 841" "800 1280" "1280 800" "841 673"; do set -- $wh; one "menuclock-$1x$2" "$B?s=play&pick=1&pack=1" $1 $2 21000 t42_menuclock.js; done
echo "### t38_keys"
n=0
for wh in "375 647" "375 548" "360 676" "412 640" "384 740" "440 821" "440 956" "673 841" "744 1133" "820 1180" "1133 744" "1180 710" "1280 800"; do set -- $wh
  for id in space_1_02 landscapes_1_10 landmarks_1_08 landscapes_1_02; do n=$((n+1)); sk=light; [ $((n%2)) = 0 ] && sk=dark
    one "keys-$1x$2-$id-$sk" "$B?s=view&id=$id&skin=$sk" $1 $2 3450 t38_keys.js; done; done
echo "### t40_read"
n=0
for wh in "440 821" "440 956" "744 1133" "1133 634" "1133 744" "820 1180" "1180 710" "924 1370" "876 1400" "876 1290" "626 890" "924 1224" "375 647" "1280 800"; do set -- $wh
  for p in 1 2 3 4 5 6 7 8 9 10 landscapes_1_02; do n=$((n+1)); sk=light; [ $((n%2)) = 0 ] && sk=dark
    one "read-$1x$2-$p" "$B?s=done&pick=$p&pack=1&skin=$sk" $1 $2 16000 t40_read.js; done; done
echo "### end"
