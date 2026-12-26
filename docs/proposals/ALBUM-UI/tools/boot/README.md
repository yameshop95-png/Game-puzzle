# Start-up checks (24/12)

Ways the draft's home screen could start broken, and the pages that reproduce them on a desktop WebKit.

- `host.html?mode=…&src=URL`: puts the draft in a frame that starts hidden (`none`), at no size (`zero`), narrow
  (`w&w=300`) or short and growing like a sheet (`short`), then shows it whole after `t` ms.
- `host-hold.html?v=DIR`: same-origin; holds the draft's stage narrow while the page starts, then lets go with no
  resize event at all (the frame's own size never changes), the way an app's viewer can lay a page out early.
- `slowsrv.py DIR PORT SLOW_RE DELAY FAIL_RE`: serves the draft with chosen files late (`fonts/|img/h-`, 7 s) or
  missing (`img/h-`, 404).
- `shot2.py URL W H prefix t1,t2,…`: pictures at fixed times from the start of the load, without waiting for it to
  finish (a frame that never finishes loading still gets its pictures).
