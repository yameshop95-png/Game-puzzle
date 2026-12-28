#!/bin/bash
# The test-rig checks of rounds 22 and 23 (t41_zero, t39_clock, t42_menuclock, t38_keys, t40_read), the sizes the PR's
# doc gives for each, run with shot.py from this folder. A run fails when it prints fewer result lines than it should
# (one, or three for t38_keys: top, mid and end), when its log shows a script error, or when a line says FAULT; the
# script ends with the count of failed runs and exits 1 if there is any.
# Usage: run38_rig.sh BASE_URL OUT_DIR   (BASE_URL ends with /index.html; OUT_DIR is made if missing)
# Each run gets a fresh browser profile under OUT_DIR/profiles, so no run sees another run's files or stored painting;
# the profiles stay there for a look afterwards.
if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
  echo "usage: $0 BASE_URL OUT_DIR   (BASE_URL ends with /index.html)" >&2; exit 2
fi
B="$1"
mkdir -p "$2/profiles" || { echo "cannot make $2" >&2; exit 2; }
O="$(cd "$2" && pwd)"          # absolute before the cd below
cd "$(dirname "$0")" || exit 2
bad=0
one() { # name url W H wait script [result lines needed]
  local c r n e f need="${7:-1}"
  c="$(mktemp -d "$O/profiles/XXXXXX")"
  XDG_CACHE_HOME="$c/c" XDG_DATA_HOME="$c/d" timeout 90 xvfb-run -a /usr/bin/python3.12 shot.py "$2" "$3" "$4" \
    "$O/$1.png" "$5" "$(cat "$6")" > "$O/$1.log" 2>&1
  r="$(grep -aoE "(KEYS|CLOCK|MENUCLOCK|READ|ZERO) .*" "$O/$1.log" | cut -c1-400)"
  n="$(printf '%s\n' "$r" | grep -c .)"
  e="$(grep -cE 'jsErr|JS ERROR|TypeError|ReferenceError' "$O/$1.log")"
  f="$(grep -c 'FAULT' "$O/$1.log")"
  if [ "$n" -lt "$need" ] || [ "$e" -gt 0 ] || [ "$f" -gt 0 ]; then
    bad=$((bad + 1)); echo "== $1 FAILED (result lines $n of $need, script errors $e, FAULT lines $f)"
  else
    echo "== $1 (script errors: 0)"
  fi
  [ -n "$r" ] && echo "$r"
  return 0
}
echo "### t41_zero"
for wh in "360 360" "360 400" "440 821" "1280 800"; do set -- $wh; one "zero-$1x$2" "$B?s=play&pick=2&pack=1" "$1" "$2" 12500 t41_zero.js; done
echo "### t39_clock"
for wh in "440 821" "375 667" "800 1280" "1280 800"; do set -- $wh; one "clock-$1x$2" "$B?s=play&pick=2&pack=1" "$1" "$2" 16000 t39_clock.js; done
echo "### t42_menuclock"
for wh in "440 821" "375 667" "673 841" "800 1280" "1280 800" "841 673"; do set -- $wh; one "menuclock-$1x$2" "$B?s=play&pick=landscapes_1_13&pack=1" "$1" "$2" 21000 t42_menuclock.js; done
echo "### t38_keys"
n=0
for wh in "375 647" "375 548" "360 676" "412 640" "384 740" "440 821" "440 956" "673 841" "744 1133" "820 1180" "1133 744" "1180 710" "1280 800"; do set -- $wh
  for id in space_1_02 landscapes_1_10 landmarks_1_08 landscapes_1_02; do n=$((n + 1)); sk=light; [ $((n % 2)) = 0 ] && sk=dark
    # the script looks at 2.5 s, 2.9 s and 3.3 s; 4.5 s leaves room for all three on a busy machine
    one "keys-$1x$2-$id-$sk" "$B?s=view&id=$id&skin=$sk" "$1" "$2" 4500 t38_keys.js 3; done; done
echo "### t40_read"
n=0
for wh in "440 821" "440 956" "744 1133" "1133 634" "1133 744" "820 1180" "1180 710" "924 1370" "876 1400" "876 1290" "626 890" "924 1224" "375 647" "1280 800"; do set -- $wh
  for p in 1 2 3 4 5 6 7 8 9 10 landscapes_1_02; do n=$((n + 1)); sk=light; [ $((n % 2)) = 0 ] && sk=dark
    # the script waits up to 12 s for the screen to open, waits 0.4 s, reads for about 1.3 s and gives the end up to 6 s: about 20 s at worst
    one "read-$1x$2-$p" "$B?s=done&pick=$p&pack=1&skin=$sk" "$1" "$2" 21000 t40_read.js; done; done
echo "### end: $bad failed"
[ "$bad" -eq 0 ]
