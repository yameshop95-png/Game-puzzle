#!/bin/bash
# Turning the tablet keeps the game (chat 24/12, 21:06): rotgame.sh W H — play with 5 pieces placed, one hint used and
# one more piece placed, turned to H×W and back; then the finished screen after Skip, turned and back. Each step logs
# the pieces left in the tray, the counter, the hints left, the frame's class, and on the finished screen whether the
# end of the story still shows and the time played.
TD=$(cd "$(dirname "$0")" && pwd); P=${PORT:-8781}; W=$1; H=$2; M=$(( W > H ? W : H ))
ST="var d=document.getElementById('f').contentWindow.document,s=d.getElementById('stage');console.log('RG',TAG,s.clientWidth+'x'+s.clientHeight,s.classList.contains('tab-land')?'land':s.classList.contains('tab-up')?'up':'phone','tray='+d.querySelectorAll('#well .slot').length,'|'+d.getElementById('badge-say').textContent+'|','hints='+d.getElementById('hint-n').textContent,'rev='+d.getElementById('story').classList.contains('rev'),'time='+d.getElementById('s-time').textContent,'shown='+(d.getElementById('story').style.visibility||'-'))"
rot() { echo "var F=document.getElementById('f');F.style.width='$1px';F.style.height='$2px'"; }
run() { local n=$1 q=$2 a=$3 p; p=$(mktemp -d)
  XDG_DATA_HOME=$p/d XDG_CACHE_HOME=$p/c ACTS="$a" timeout 40 xvfb-run -a /usr/bin/python3.12 $TD/shot3.py "http://127.0.0.1:$P/zz-rot.html?w=$W&h=$H&q=$q" $M $M "/tmp/rotgame-$n-${W}x$H" 7600 2>&1 | grep -a "RG\|JS ERROR\|jsErr" | sed "s/^.*CONSOLE LOG //" | cut -c1-300; rm -rf $p; }
C="var d=document.getElementById('f').contentWindow.document"
run play "s=play%26pick=8%26place=5" "2500:var TAG='before';$ST;;2600:$C;d.getElementById('b-hint').click();;3000:$C;d.querySelector('#well .slot').click();;3600:var TAG='placed6';$ST;;3700:$(rot $H $W);;5000:var TAG='turned';$ST;;5200:$(rot $W $H);;6500:var TAG='back';$ST"
run done "s=done%26reveal=1%26pick=8" "3300:$C;d.getElementById('skip').click();;3900:var TAG='skipped';$ST;;4000:$(rot $H $W);;5300:var TAG='turned';$ST;;5500:$(rot $W $H);;6800:var TAG='back';$ST"
