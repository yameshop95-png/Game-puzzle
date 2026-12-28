#!/bin/bash
# Tablet pictures of every screen: tab.sh W H SKIN OUTDIR   (SKIN light|dark)
TD=$(cd "$(dirname "$0")" && pwd); P=${PORT:-8781}   # the draft served by splsrv.py on this port
W=$1; H=$2; K=$3; O=$4; mkdir -p "$O"; B=http://127.0.0.1:$P/index.html
D=""; [ "$K" = dark ] && D="&skin=dark"
one() { # name url time acts   (a picture taken too early is taken again later, at most twice: a picture still loading, a
  # piece still flying to its place, a picture or the story panel mid-fade, a finished screen not yet finished; the first-open
  # video short of its held 7.6 s, the end not shown after Skip, the longest-name play picture still on the home screen)
  local tries=${5:-0} out; out=$(one1 "$@"); echo "$out"
  local early="unloaded [0-9]|flying [0-9]|fading [0-9]|complete no"
  case "$1" in intro1) early="$early|video ([0-6]\.|7\.[0-5])";; doneskip) early="$early|end no";; plong) early="$early|TLOG home";; esac
  if [ "$tries" -lt 2 ] && echo "$out" | grep -qE "$early"; then
    echo "[$1 ${W}x$H $K] taken too early at $3 ms, again 2500 ms later (its steps too)"
    one "$1" "$2" $(( $3 + 2500 )) "$(echo "$4" | /usr/bin/python3 -c 'import sys; a=sys.stdin.read().rstrip("\n"); print(";;".join(("%d:%s" % (int(x.split(":",1)[0]) + 2500, x.split(":",1)[1])) if x.split(":",1)[0].strip().isdigit() else x for x in a.split(";;")) if a else "")')" $(( tries + 1 ))
  elif echo "$out" | grep -qE "$early"; then echo "[$1 ${W}x$H $K] STILL EARLY after two retakes"; fi
}
one1() {
  local p; p=$(mktemp -d)
  local A="$4"; [ -n "$A" ] && A="$A;;"; A="$A$(( $3 - 150 )):$(grep -v "^//" $TD/taudit.js | tr '\n' ' ')"
  XDG_DATA_HOME=$p/d XDG_CACHE_HOME=$p/c SHIM=${SHIMF:-1} ACTS="$A" timeout 40 xvfb-run -a /usr/bin/python3.12 $TD/shot3.py "$2" $W $H "$O/$1-${W}x$H-$K" "$3" 2>&1 | grep -a -E "JS ERROR|jsErr|TLOG" | sed "s/^.*CONSOLE LOG //; s/^/[$1 ${W}x$H $K] /" | cut -c1-400
  rm -rf "$p"; [ -f "$O/$1-${W}x$H-$K-$3.png" ] && mv "$O/$1-${W}x$H-$K-$3.png" "$O/$1-${W}x$H-$K.png"
}
SHIMF=1,__HOLD one intro1 "$B?intro=first$D" 8600 ""   # the video held at 7.6 s (tools/vshim.js __HOLD): the PaperFoxtail lettering is in from 6.6 s
one intro2 "$B?intro=later$D" 1100 ""
one boot "$B?still=1&pick=landmarks_1_02$D" 2600 "2200:document.getElementById('stage').classList.add('booting')"
one home0 "$B?still=1&pick=landmarks_1_02$D" 3500 ""
one home1 "$B?still=1&pack=1&pick=landscapes_1_13$D" 3500 ""
one hmenu "$B?still=1&pick=landmarks_1_02$D" 3600 "3000:document.getElementById('hm-menu').click()"
one wall "$B?s=wall&pack=1$D" ${WALLT:-6500} ""   # long enough for every tile; a tile still blank shows as "unloaded" in the audit
one view "$B?s=view&pick=8$D" 3800 ""
one play "$B?s=play&pick=8&place=5$D" 3000 ""
one pmenu "$B?s=play&pick=8&place=5$D" 3200 "2600:document.getElementById('p-menu').click()"
one pset "$B?s=play&pick=8&place=5$D" 3800 "2400:document.getElementById('p-menu').click();;3200:document.querySelector('#mp-menu [data-act=settings]').click()"
one done "$B?s=done&reveal=1&pick=8$D" 3800 ""
one done0 "$B?s=done&pick=8$D" 4500 ""   # the finished screen as it opens, Skip shown (a story that fits shows its end by itself soon after)
one doneskip "$B?s=done&pick=8$D" 6000 "4200:(function(){var k=document.getElementById('skip');if(getComputedStyle(k).opacity>0.5&&getComputedStyle(k).visibility!=='hidden')k.click();else{var b=document.getElementById('s-body');b.scrollTo({top:b.scrollHeight,behavior:'auto'});}})()"   # the end: press Skip, or where the end already showed in place, scroll to it
one hopen "$B?intro=later&pick=landmarks_1_02$D" 7300 ""   # the home's own opening: the lights on, the pieces turning
# the longest name of the collection (landscapes_1_10, 145 characters) in the play screen's name column and in the finished
# screen's story panel: put on landscapes_1_13 (which has a story in the draft), as tools/t8_long.js does
LONG="var D=window.PF_DATA,L=Object.keys(D).sort(function(a,b){return D[b].title.length-D[a].title.length})[0]"
one plong "$B?still=1&pick=landscapes_1_13&pack=1$D" 7000 "1000:(function(){$LONG;D['landscapes_1_13'].title=D[L].title;var pk=document.getElementById('pick');pk.value='landscapes_1_21';pk.dispatchEvent(new Event('change'));setTimeout(function(){pk.value='landscapes_1_13';pk.dispatchEvent(new Event('change'))},300)})();;4400:document.querySelector('#home .cta').click()"
one dlong "$B?s=done&pick=landscapes_1_13&pack=1$D" 6500 "4400:(function(){$LONG;document.getElementById('s-title').textContent=D[L].title;window.PF_FST()})()"
