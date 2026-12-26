/* Round 22 (the user's test rig, 26/12, fault 3): Time played counts only while the page is in view. Starts a game on
   ?s=play, sends the page to the background for 5 s (the page is told it is hidden, as a phone does when the app goes to
   the background), brings it back, then places every piece and reads Time played. It should be about the time the page
   was in view, not the whole time (the game starts a little before this script, so up to 2 s more is allowed); FAULT when
   the background time is still in it. The script itself stores nothing, but the page it runs on keeps its usual
   localStorage key pf-home-turn (the next home painting, js/app.js setNow), so a run changes which painting the next
   open of the draft shows in that browser profile; the runners give each run a fresh profile. */
(function () {
  var $ = function (id) { return document.getElementById(id); }, vis = 'visible', t0 = Date.now(), away = 5000, hidAt = 0, back = 0;
  Object.defineProperty(document, 'visibilityState', { configurable: true, get: function () { return vis; } });
  Object.defineProperty(document, 'hidden', { configurable: true, get: function () { return vis === 'hidden'; } });
  function set(v) { vis = v; document.dispatchEvent(new Event('visibilitychange')); }
  function tap() { var s = document.querySelector('#well .slot'); if (!s) return; s.click(); setTimeout(tap, 250); }
  setTimeout(function () { hidAt = Date.now(); set('hidden'); setTimeout(function () { set('visible'); back = Date.now() - hidAt; tap(); }, away); }, 1000);
  (function wait() {
    if (!$('play').classList.contains('is-done')) { if (Date.now() - t0 < 30000) setTimeout(wait, 200); else console.log('CLOCK never finished FAULT'); return; }
    var total = (Date.now() - t0) / 1000, txt = $('s-time').textContent, m = txt.split(':').map(Number), s = m.length === 3 ? m[0] * 3600 + m[1] * 60 + m[2] : m[0] * 60 + m[1];
    var inView = total - back / 1000;
    console.log('CLOCK page open ' + total.toFixed(1) + ' s, of it in the background ' + (back / 1000).toFixed(1) + ' s | Time played ' + txt + ' (' + s + ' s) | in view about ' + inView.toFixed(1) + ' s | ' + (s <= inView + 2 && s >= inView - 3 ? 'background left out' : 'FAULT'));
  })();
})();
