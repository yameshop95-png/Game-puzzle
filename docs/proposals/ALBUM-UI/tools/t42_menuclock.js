/* Round 23 (as PR #205's AssemblyClock, ClockHold.menu): Time played does not count while the play screen's menu box is
   open. Starts a game on ?s=play, opens the box with the menu key, keeps it open about 4 s (it shows its menu, then its
   Settings: the clock stays held through the box's lists), closes it with Settings' Done, then places
   every piece and reads Time played. It should be about the time the box was closed (the game starts a little before
   this script, so up to 2 s more is allowed); FAULT when the time with the box open is still in it, or when the box did
   not open. The script itself stores nothing; the page keeps its usual localStorage key pf-home-turn (js/app.js setNow),
   as with t39_clock.js. */
(function () {
  var $ = function (id) { return document.getElementById(id); }, t0 = Date.now(), open = 0, opened = 0, boxSeen = false;
  function act(sel) { var b = document.querySelector(sel); if (b) b.click(); return !!b; }
  function tap() { var s = document.querySelector('#well .slot'); if (!s) return; s.click(); setTimeout(tap, 250); }
  setTimeout(function () {
    $('p-menu').click(); opened = Date.now(); boxSeen = !$('menu-play').hidden;
    /* the box takes no tap for 300 ms after it opens or changes (section 1.5), so each step waits longer */
    setTimeout(function () { act('#mp-menu [data-act="settings"]'); }, 1500);
    setTimeout(function () { act('#mp-set [data-act="keep"]'); setTimeout(function () { open = Date.now() - opened; if (!$('menu-play').hidden) { boxSeen = false; console.log('MENUCLOCK the box did not close FAULT'); } tap(); }, 50); }, 4000);
  }, 1000);
  (function wait() {
    if (!$('play').classList.contains('is-done')) { if (Date.now() - t0 < 30000) setTimeout(wait, 200); else console.log('MENUCLOCK never finished FAULT'); return; }
    var total = (Date.now() - t0) / 1000, txt = $('s-time').textContent, m = txt.split(':').map(Number), s = m.length === 3 ? m[0] * 3600 + m[1] * 60 + m[2] : m[0] * 60 + m[1];
    var shut = total - open / 1000;
    console.log('MENUCLOCK page open ' + total.toFixed(1) + ' s, of it with the menu box open ' + (open / 1000).toFixed(1) + ' s (box opened: ' + boxSeen + ') | Time played ' + txt + ' (' + s + ' s) | box closed about ' + shut.toFixed(1) + ' s | ' + (boxSeen && s <= shut + 2 && s >= shut - 3 ? 'menu time left out' : 'FAULT'));
  })();
})();
