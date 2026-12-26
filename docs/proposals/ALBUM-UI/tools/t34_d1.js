/* D1 review, 24/12 (copied from the review's goc/thu-pr208/; the menu step waits for the finish, see below): quick second taps, the count-up, Preview and the note for a phone on its side. Style of t33_box.js.
   Run with shot.py:
     python3.12 shot.py "$B?s=play&pick=8&place=10" 440 821 /tmp/t34.png 9000 "$(cat t34_d1.js)"      (upright phone; also 800 1280, 1280 800)
     python3.12 shot.py "$B?still=1" 821 440 /tmp/t34s.png 2500 "$(cat t34_d1.js)"                    (phone on its side)
   Every tap is a click on the element under the middle of the spot, as a finger would hit it. */
(function () {
  var L = [], bad = 0, st = document.getElementById('stage');
  function q(s) { return document.querySelector(s); }
  function check(n, ok) { if (!ok) bad++; L.push(n + (ok ? ' ok' : ' FAIL')); }
  function at(x, y) { return document.elementFromPoint(x, y); }
  function end() { console.log('T34D1 stage ' + st.clientWidth + 'x' + st.clientHeight + ' faults=' + bad + ' | ' + L.join(' | ')); }
  if (innerWidth > innerHeight && innerHeight < 600) {
    setTimeout(function () { var e = at(innerWidth / 2, innerHeight / 2); check('the turn note is on top (found ' + (e && (e.id || e.className)) + ')', !!e && !!e.closest('#turn')); end(); }, 600); return;
  }
  /* the gold ring of the counter at its left (three quarters round): gold only if 12 or more of 16 are counted */
  function ring() { var c = q('#badge'), d = c.width / 92, p = c.getContext('2d').getImageData(Math.round((46 - 27.5) * d), Math.round(46 * d), 1, 1).data; return p[0] > 140 && p[0] - p[2] > 90; }
  var pv = q('#b-prev'); function pe(t) { pv.dispatchEvent(new PointerEvent(t, { bubbles: true, pointerId: 1 })); }
  var T0;
  setTimeout(function () { pe('pointerdown'); q('#well .slot').click(); T0 = performance.now(); }, 900);      /* the last piece, Preview held */
  setTimeout(function () { pe('pointerup'); }, 1500);
  /* everything after the finish runs from the finish itself (this machine's page clock runs slow, more so sideways, so the
     review's fixed times could press the menu or Skip before the finish): the menu key 60 ms after it, then the review's
     steps at the review's spacing; a step never reached is a fault */
  var menuDone = false;
  var iv = setInterval(function () { if (!q('#play').classList.contains('is-done')) return; clearInterval(iv); var f = function (ms, fn) { setTimeout(fn, ms); };
    f(60, function () { q('#p-menu').click(); check('no menu on the finished screen', q('#menu-play').hidden); menuDone = true; });
    f(400, function () { if (!q('#menu-play').hidden) q('#mp-menu [data-act="keep"]').click(); });
    f(750, function () { q('#skip').click(); });
    /* Play again while the counter still runs (until about 2.8 s after the last tap). Since round 18 a story that fits shows
       its end by itself 900 ms after the finish and the buttons answer 800 ms after that (PR #205's footDelay); when the page
       got there before the Skip tap, the tap waits until they answer */
    f(1450, function () { (function tap() { var w = (q('#story')._arm || 0) - performance.now(); if (w > 0) setTimeout(tap, w + 20); else q('#s-end [data-act="again"]').click(); })(); });
    f(3650, function () { check('new game: ' + q('#badge-say').textContent, /^0 of/.test(q('#badge-say').textContent)); check('the counter shows 0, not 16 of 16', !ring()); check('Preview is off the board', q('#peek').hidden);
      q('#p-menu').click(); });
    f(4150, function () { var r = q('#mp-menu [data-act="home"]').getBoundingClientRect(), x = r.left + r.width / 2, y = r.top + r.height * .75; at(x, y).click();
      setTimeout(function () { var e = at(x, y); if (e) e.click(); L.push('second tap fell on ' + (e && (e.id || e.className))); }, 120); });
    f(6650, function () { check('double tap on Back to Home stays on the home screen (now ' + st.dataset.screen + ')', st.dataset.screen === 'home'); end(); });
  }, 10);
  setTimeout(function () { if (!menuDone) { check('the game reached the finished screen within 9 s', false); end(); } }, 9000);
})();
