#!/bin/bash
# The review's two checks (24/12, tools/t34_d1.js and tools/t34_end.js) over the sizes and paintings, one shot each.
# Usage: t34run.sh OUT_DIR [light|dark]. A shot that prints no result line counts as FAILED.
cd "$(dirname "$0")"; O=$1; K=${2:-light}; mkdir -p "$O"; B=http://127.0.0.1:${PORT:-8781}/index.html; D=""; [ "$K" = dark ] && D="&skin=dark"
shot() { # name url W H wait script tag
  local c; c=$(mktemp -d); XDG_CACHE_HOME=$c/c XDG_DATA_HOME=$c/d timeout 60 xvfb-run -a /usr/bin/python3.12 shot.py "$2" $3 $4 "$O/$1.png" $5 "$6" > "$O/$1.log" 2>&1; rm -rf "$c"
  local r; r=$(grep -a "$7" "$O/$1.log" | sed 's/^.*CONSOLE LOG //'); if [ -z "$r" ]; then echo "== $1 FAILED (no result)"; else echo "== $1"; echo "$r"; fi; }
[ -z "$ONLY" -o "$ONLY" = d1 ] && for wh in "440 821" "800 1280" "1280 800"; do set -- $wh; shot "d1-$1x$2-$K" "$B?s=play&pick=8&place=10$D" $1 $2 14000 "$(cat t34_d1.js)" T34D1; done
[ -z "$ONLY" -o "$ONLY" = d1 ] && shot "d1-821x440-$K" "$B?still=1$D" 821 440 2500 "$(cat t34_d1.js)" T34D1
[ -z "$ONLY" -o "$ONLY" = end ] && for wh in ${SIZES:-440x821 440x767 430x932 375x667 800x1280 600x960 960x600 1280x800 1366x1024}; do set -- ${wh/x/ }
  for r in "1 3" "3 5" "5 7" "7 9" "9 11"; do set -- $1 $2 $r; shot "end-$1x$2-$3-$K" "$B?still=1&pick=landscapes_1_13&pack=1$D" $1 $2 26000 "window.T34A=$3;window.T34B=$4;$(cat t34_end.js)" T34END; done; done
