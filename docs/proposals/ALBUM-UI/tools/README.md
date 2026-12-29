# Checks of the draft page

Every check runs the draft in WebKitGTK on a desktop, hidden (`shot.py`, or `shot3.py` for the shell scripts that step
through a page), never on a real phone. Serve
`../prototype/` first (`python3 -m http.server`, or `splsrv.py` where the opening logo's video is needed) and pass its
`index.html` as BASE_URL. Most scripts say how to call them in their first lines; `t6_hint.js`, `t6_measure.js`,
`t6_reduce.js` and `t6_swipe.js` run from `run7.sh`, and the helpers are loaded by other scripts (`seam5.js` by the runners,
`spl_log.js` by `scn.sh`, `taudit.js` by `tab.sh` and `rot.sh`, `vshim.js` by `shot3.py`). `../../ALBUM-UI.md` section 7 and the
section of each round give the sizes, the results and what was run again.

Runners (several checks in one go):

- `run7.sh BASE_URL OUT_DIR [SERVER_LOG]`: the phone checks at 440x821 (round 7 on).
- `run29_tablet.sh BASE_URL OUT_DIR [SERVER_LOG]`: the phone checks at tablet sizes, held upright.
- `run30_land.sh BASE_URL OUT_DIR [SERVER_LOG]`: the tablet checks held sideways.
- `run27_intro.sh OUT_DIR`: the opening logo, every case in section 18 (needs ffmpeg).
- `t34run.sh OUT_DIR [light|dark]`: two checks from a review of 24/12 (second line of this script): `t34_d1.js` (quick
  second taps, the counter, Preview, the note for a phone on its side) and `t34_end.js` (the foot of the finished screen).
- `t36run.sh OUT_DIR [PROTOTYPE_DIR]`: the painting swap with the new home picture held back 4 s.
- `run38_rig.sh BASE_URL OUT_DIR`: the test-rig checks of rounds 22 and 23 (`t41_zero`, `t39_clock`, `t42_menuclock`,
  `t38_keys`, `t40_read`). A run with too few result lines, a script error or a FAULT line counts as FAILED; the script
  ends with the count and exits 1 if any run failed.

Single cases: `midmove.sh`, `rot.sh`, `rotgame.sh`, `scn.sh`, `tab.sh`, `tabdone.sh` (these drive `shot3.py`), and the
`t*.js` scripts run one at a time through `shot.py URL W H out.png [wait_ms] [js]`. The start-up checks are in `boot/` (its own README).
