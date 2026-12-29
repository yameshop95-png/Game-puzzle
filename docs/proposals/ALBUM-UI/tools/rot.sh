#!/bin/bash
# Turn the tablet: rot.sh W H OUTDIR — the draft in a W×H frame, turned to H×W at 2.6 s (audit and picture at 4.2 s),
# turned back at 4.6 s (audit and picture at 6.2 s). The frame is an iframe, so the page sees a real resize.
TD=$(cd "$(dirname "$0")" && pwd); P=${PORT:-8781}   # the draft served by splsrv.py on this port
W=$1; H=$2; O=$3; mkdir -p "$O"; M=$(( W > H ? W : H ))
AU=$(grep -v "^//" $TD/taudit.js | tr '\n' ' ' | sed "s/'/\\\\'/g")
IN="var F=document.getElementById('f');F.contentWindow.eval('$AU')"
for u in "home0|still=1%26pick=landmarks_1_02|" "home1|still=1%26pack=1%26pick=landscapes_1_13|" "wall|s=wall%26pack=1|" "view|s=view%26pick=8|" "play|s=play%26pick=8%26place=5|" "pmenu|s=play%26pick=8%26place=5|2000:document.getElementById('f').contentWindow.document.getElementById('p-menu').click();;" "done|s=done%26reveal=1%26pick=8|"; do
  IFS='|' read n q a <<< "$u"; p=$(mktemp -d)
  XDG_DATA_HOME=$p/d XDG_CACHE_HOME=$p/c ACTS="${a}2600:var F=document.getElementById('f');F.style.width='${H}px';F.style.height='${W}px';;4050:$IN;;4600:var F=document.getElementById('f');F.style.width='${W}px';F.style.height='${H}px';;6050:$IN" \
    timeout 40 xvfb-run -a /usr/bin/python3.12 $TD/shot3.py "http://127.0.0.1:$P/zz-rot.html?w=$W&h=$H&q=$q" $M $M "$O/rot-$n-${W}x$H" 2400,4200,6200 2>&1 | grep -a "TLOG\|JS ERROR\|jsErr" | sed "s/^.*CONSOLE LOG //; s/^/[$n] /" | cut -c1-330; rm -rf $p
done
