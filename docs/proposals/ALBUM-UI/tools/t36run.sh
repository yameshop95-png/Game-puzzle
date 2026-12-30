#!/bin/bash
# The painting-swap check (t36_late.js) with the new home picture held back 4 s by the test server, 2 sizes x 4 cases.
# Usage: t36run.sh OUT_DIR [PROTOTYPE_DIR]. A shot that prints no result line counts as FAILED.
cd "$(dirname "$0")"; O=$1; mkdir -p "$O"; D=${2:-../prototype}; P=${PORT:-8786}
/usr/bin/python3.12 splsrv.py "$D" $P /tmp/intro/test/test.webm '' '/img/h-landmarks_1_02' 4 > "$O/server.log" 2>&1 & S=$!; trap "kill $S" EXIT; sleep 1
for wh in "440 821" "1280 800"; do set -- $wh
  for k in play done cta stay; do c=$(mktemp -d)
    XDG_CACHE_HOME=$c/c XDG_DATA_HOME=$c/d timeout 60 xvfb-run -a /usr/bin/python3.12 shot.py "http://127.0.0.1:$P/index.html?still=1&pick=landscapes_1_13&pack=1" $1 $2 "$O/late-$k-$1x$2.png" 9000 "window.T36='$k';$(cat t36_late.js)" > "$O/late-$k-$1x$2.log" 2>&1; rm -rf "$c" 2>/dev/null
    r=$(grep -a "T36 " "$O/late-$k-$1x$2.log" | sed 's/^.*CONSOLE LOG //'); [ -z "$r" ] && echo "== late-$k-$1x$2 FAILED (no result)" || { echo "== late-$k-$1x$2"; echo "$r"; }
  done; done
