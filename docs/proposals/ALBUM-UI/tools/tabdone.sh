#!/bin/bash
# The finished screen at a tablet's full width (test only: the frame widened by a style injected before the page):
# tabdone.sh PORT W H PICK SKIN OUTDIR LABEL
TD=$(cd "$(dirname "$0")" && pwd); P=${PORT:-8781}   # the draft served by splsrv.py on this port
PORT=$1; W=$2; H=$3; K=$4; SK=$5; O=$6; LB=$7; mkdir -p "$O"; p=$(mktemp -d)
INJ="(function(){var s=document.createElement('style');s.textContent='#stage{width:100%!important}';(document.head||document.documentElement).appendChild(s);})();" \
XDG_DATA_HOME=$p/d XDG_CACHE_HOME=$p/c ACTS="900:window.T15LONG=0;$(cat $TD/t15_done.js | tr '\n' ' ');;6300:var t=document.getElementById('s-text'),n=document.getElementById('s-title'),s=document.getElementById('story');var f=document.getElementById('full'),m=(f&&!f.hidden)?f:document.getElementById('mat'),r=m.getBoundingClientRect(),pt=getComputedStyle(document.getElementById('p-title'));console.log('TDONE text '+getComputedStyle(t).fontSize+' name '+getComputedStyle(n).fontSize+' panel '+s.offsetHeight+' of '+document.getElementById('stage').clientHeight+' print '+Math.round(r.width)+'x'+Math.round(r.height)+' top name '+(pt.visibility==='hidden'||+pt.opacity===0?'gone':'SHOWN')+' tab-up '+document.getElementById('stage').classList.contains('tab-up'))" \
  timeout 40 xvfb-run -a /usr/bin/python3.12 $TD/shot3.py "http://127.0.0.1:$PORT/index.html?still=1&pick=$K&pack=1&skin=$SK" $W $H "$O/done-$LB-${W}x$H-$K-$SK" 6500 2>&1 | grep -a "T15 \|TDONE\|JS ERROR" | sed "s/^.*CONSOLE LOG //; s/^/[$LB ${W}x$H $K $SK] /" | cut -c1-420
rm -rf $p
