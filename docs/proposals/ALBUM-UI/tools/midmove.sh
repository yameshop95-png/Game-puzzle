#!/bin/bash
# A piece still flying to its place when the menu opens or the tablet turns (coordinator note 24/12 23:11):
# midmove.sh W H [skin]. Play with 5 placed; tap a tray piece and 80 ms later (the flight takes 340 ms) open the
# three-line menu, or turn the frame to H×W. Logs the pieces still flying, the counter and the tray, takes a picture with
# every piece meant to be seated, then turns back or closes the menu and places the rest one by one: the game must still
# finish (the finished screen opens), which it would not if a flight were lost on the way. Last: the last piece tapped
# and the frame turned while it flies; the finished screen must open (before the fix of round 16c it never did).
TD=$(cd "$(dirname "$0")" && pwd); P=${PORT:-8781}; W=$1; H=$2; K=${3:-light}; M=$(( W > H ? W : H )); D=""; [ "$K" = dark ] && D="%26skin=dark"
C="var d=document.getElementById('f').contentWindow.document"
ST="$C,s=d.getElementById('stage');console.log('MM',TAG,s.clientWidth+'x'+s.clientHeight,s.classList.contains('tab-land')?'land':s.classList.contains('tab-up')?'up':'phone','flying='+d.querySelectorAll('.fly').length,'tray='+d.querySelectorAll('#well .slot').length,'|'+d.getElementById('badge-say').textContent+'|','screen='+s.dataset.screen,'done='+d.getElementById('play').classList.contains('is-done'))"
rot() { echo "var F=document.getElementById('f');F.style.width='$1px';F.style.height='$2px'"; }
tap="$C;var q=d.querySelector('#well .slot');if(q)q.click()"
rest="6200:$tap;;6700:$tap;;7200:$tap;;7700:$tap;;8200:$tap;;8700:$tap;;10600:var TAG='all placed';$ST"
run() { local n=$1 a=$2 t=$3 pl=${4:-5} p; p=$(mktemp -d)
  XDG_DATA_HOME=$p/d XDG_CACHE_HOME=$p/c ACTS="$a" timeout 60 xvfb-run -a /usr/bin/python3.12 $TD/shot3.py "http://127.0.0.1:$P/zz-rot.html?w=$W&h=$H&q=s=play%26pick=8%26place=$pl$D" $M $M "/tmp/midmove-$n-${W}x$H-$K" $t 2>&1 | grep -a "MM\|JS ERROR\|jsErr" | sed "s/^.*CONSOLE LOG //" | cut -c1-300; rm -rf $p; }
run menu "2400:var TAG='before';$ST;;2500:$tap;;2580:$C;d.getElementById('p-menu').click();;2700:var TAG='menu open, mid-flight';$ST;;4000:var TAG='menu open, 1.5 s later';$ST" 4200
run turn "2400:var TAG='before';$ST;;2500:$tap;;2580:$(rot $H $W);;2700:var TAG='turned, mid-flight';$ST;;4000:var TAG='turned, 1.5 s later';$ST" 4200
run menuend "2500:$tap;;2580:$C;d.getElementById('p-menu').click();;4000:$C;d.getElementById('p-menu').click();;$rest" 11000
# menuwait: menuend again, but each step waits for the page instead of a fixed clock. On a slow test machine a
# flight can take 3 s instead of 340 ms and the fixed-clock steps bunch, so the second menu press can land inside
# the 300 ms hold that eats a quick second press on purpose (review 24/12, 1.5), and menuend then stops at 14 or 15
# of 16 on the page before round 17 too (review 25/12). menuwait checks the same thing: the game still finishes.
SEQ="$C;var dd=d,Wt=t=>new Promise(r=>setTimeout(r,t)),fl=()=>dd.querySelectorAll('.fly').length,ex=()=>dd.getElementById('p-menu').getAttribute('aria-expanded');(async()=>{dd.querySelector('#well .slot').click();await Wt(80);dd.getElementById('p-menu').click();await Wt(60);console.log('MM','opened mid-flight: expanded='+ex()+' flying='+fl());await Wt(1400);var n=0;do{dd.getElementById('p-menu').click();n++;await Wt(600);}while(ex()==='true'&&n<5);console.log('MM','menu closed='+(ex()==='false')+' after '+n+' press(es), flying='+fl());await Wt(400);for(var k=0;k<8;k++){var s=dd.querySelector('#well .slot');if(!s)break;var t0=performance.now();while(fl()&&performance.now()-t0<5000)await Wt(50);console.log('MM','tap '+k+' after waiting '+Math.round(performance.now()-t0)+' ms, flying='+fl());s.click();await Wt(150);}var t1=performance.now();while(fl()&&performance.now()-t1<6000)await Wt(50);await Wt(900);var TAG='all placed (waits for the page)';$ST})();0"
run menuwait "2400:$SEQ" 32000
run turnend "2500:$tap;;2580:$(rot $H $W);;4000:$(rot $W $H);;$rest" 11000
run turnlast "2400:var TAG='before';$ST;;2500:$tap;;2560:$(rot $H $W);;5000:var TAG='last piece, turned in flight, 2.5 s later';$ST;;8000:var TAG='5.5 s later';$ST" 8200 10
