#!/bin/bash
# Round 15, part 7 (24/12, 17:51): the game's opening logo before the home screen. Every case in ALBUM-UI.md section 18,
# with pictures in OUT_DIR. Needs ffmpeg, WebKitGTK 4.1 with Python GTK, and xvfb-run. Usage: run27_intro.sh OUT_DIR
# WebKitGTK has no H.264 decoder here, so vshim.js (test only) plays the intro by the frames of the settled file.
cd "$(dirname "$0")"; P=$(cd ../prototype && pwd); export O=${1:-/tmp/intro/s}; mkdir -p "$O" /tmp/intro/frames
[ -f /tmp/intro/frames/f-119.jpg ] || ffmpeg -v error -y -i "$P/intro/paperfoxtail-intro-v11@2x.mp4" -vf fps=15 -q:v 3 /tmp/intro/frames/f-%03d.jpg
python3 splsrv.py "$P" 8781 /dev/null & S1=$!
python3 splsrv.py "$P" 8782 /dev/null '/intro/' & S2=$!               # the still logo is missing
python3 splsrv.py "$P" 8783 /dev/null '' '/intro/.*webp' 6 & S3=$!    # the still logo comes after 6 s
trap 'kill $S1 $S2 $S3' EXIT; sleep 1
B=http://127.0.0.1:8781/index.html; TAP="document.getElementById('spl').dispatchEvent(new PointerEvent('pointerdown',{bubbles:true}))"
CLK1="document.querySelector('[data-spl=first]').click()"; CLK2="document.querySelector('[data-spl=later]').click()"
T6=1500,4500,8200,9500,10600,13500; TL=$(seq -s, 900 150 3600),5500
./scn.sh ip "$B" 440 821 $T6 "8000:LOG;;13300:LOG" 1 Q1 fresh            # first open: whole, then marked
./scn.sh ipd "$B?skin=dark" 440 821 $T6 "13300:LOG" 1 Q2 fresh
./scn.sh a23 "$B" 440 767 $T6 "" 1 P1 fresh; ./scn.sh a23d "$B?skin=dark" 440 767 $T6 "" 1 P2 fresh
./scn.sh w375 "$B" 375 667 $T6 "" 1 P3 fresh; ./scn.sh w360 "$B" 360 740 $T6 "" 1 P4 fresh; ./scn.sh w430 "$B" 430 932 $T6 "" 1 P5 fresh
./scn.sh Liplater "$B" 440 821 $TL "1700:LOG;;3500:LOG" 1 Q1          # later opens: the still logo
./scn.sh Lilaterd "$B?skin=dark" 440 821 $TL "" 1 Q2; ./scn.sh La23later "$B" 440 767 $TL "" 1 P1; ./scn.sh La23laterd "$B?skin=dark" 440 767 $TL "" 1 P2
./scn.sh latertap "$B" 440 821 600,900,1300,2000 "700:$TAP;;900:LOG;;1500:LOG" 1 Q1
./scn.sh firsttap "$B" 440 821 1900,2400,10500 "2000:$TAP;;2300:LOG;;10300:LOG" 1 B fresh
./scn.sh gesture "$B" 440 821 1500,9500,10500 "1200:LOG;;10300:LOG" 1,__GESTURE C fresh
./scn.sh blockall "$B" 440 821 700,1500,2600,4000 "1200:LOG;;2500:LOG" 1,__BLOCKALL D fresh
./scn.sh fail "$B" 440 821 900,3000 "1200:LOG;;2800:LOG" 1,__FAIL E fresh                      # fails, and again from memory
./scn.sh failonce "$B" 440 821 1500,9500,10500 "1200:LOG;;10300:LOG" 1,__FAILONCE R fresh       # fails, then plays from memory
./scn.sh failoncer "$B" 440 821 1500,9500,10500 "1200:LOG;;10300:LOG" 1,__FAILONCE,__REJECTFIRST R2 fresh   # the other order (review 24/12, 1.7)
./scn.sh hidden "$B" 440 821 4000,14000,16500 "3800:LOG;;16300:LOG" 1,__SLOW,__HIDDEN H1 fresh   # never shown as visible: straight on at 15 s (1.8)
./scn.sh failonce404 "http://127.0.0.1:8782/index.html" 440 821 1500,2500 "1200:LOG;;2300:LOG" 1,__FAILONCE S fresh
./scn.sh slow "$B" 440 821 2000,4300,5200,7000 "3500:LOG;;5000:LOG" 1,__SLOW F fresh
./scn.sh stall "$B" 440 821 3000,6500,7500,9000 "5000:LOG;;7300:LOG" 1,__STALL G fresh
./scn.sh novideo "$B" 440 821 900,1500,2500 "1200:LOG" 1,__NOVIDEO H fresh
RM=1 ./scn.sh rm "$B" 440 821 900,2000,3000,5000 "1200:LOG;;2700:LOG" 1 I fresh
./scn.sh rmoff "$B" 440 821 900,1500 "1200:LOG" 1 I
./scn.sh still404 "http://127.0.0.1:8782/index.html?intro=later" 440 821 900,1500 "1200:LOG;;1400:LOG" 1 J fresh
./scn.sh stillslow "http://127.0.0.1:8783/index.html?intro=later" 440 821 2000,4800,5500 "3000:LOG;;5200:LOG" 1 K fresh
./scn.sh replay "$B?s=wall" 440 821 1400,1800,4000,9500,10100,10800,13500 "1200:LOG;;1500:$CLK1;;1700:LOG;;9300:LOG;;13300:LOG" 1 Q1
./scn.sh replay2 "$B?s=done&pick=8" 440 821 1400,1800,2600,3400,4200,6500 "1500:$CLK2;;1700:LOG;;3300:LOG;;6300:LOG" 1 Q1
./scn.sh gocut "$B" 440 821 2400,2700,3500 "2500:var g=document.getElementById('go');g.value='wall';g.dispatchEvent(new Event('change'));;2700:LOG;;3400:LOG" 1 M fresh
./scn.sh swapcut "$B" 440 821 2400,2700,5500 "2500:document.getElementById('replay').click();;2700:LOG;;5300:LOG" 1 N fresh
