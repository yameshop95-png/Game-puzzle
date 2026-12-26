/* Round 9, 10 and 15 check: the menu button opens Back to Home, Keep Playing, Restart, Settings (in that order; chat
   24/12, 10:28 and 11:27); Restart asks "Start this puzzle again?" with Restart and Keep Playing; Settings shows the play
   settings in the same box (Sound inside); Done closes it and the game is where it was; opening the menu again shows
   the menu, not the settings.
   Round 10: prints the box's ground colour and the lowest text contrast (the box turns dark with the dark skin). Open with ?s=play&place=3&pick=N&pack=1. */
(function () {
  var L = [], st = document.getElementById('stage');
  function q(s) { return document.querySelector(s); }
  function placed() { return (q('#badge-say') || {}).textContent; }
  function open() { return !document.getElementById('menu-play').hidden; }
  function rows(sel) { return [].map.call(document.querySelectorAll(sel + ' .row'), function (r) { return r.textContent.replace(/\s+/g, ' ').trim(); }); }
  // contrast of every text in the box against the box's own background (WCAG ratio), and the ground colour
  function lum(c) { var m = c.match(/\d+(\.\d+)?/g).slice(0, 3).map(Number).map(function (v) { v /= 255; return v <= .03928 ? v / 12.92 : Math.pow((v + .055) / 1.055, 2.4); }); return .2126 * m[0] + .7152 * m[1] + .0722 * m[2]; }
  function ratio(a, b) { var x = lum(a), y = lum(b); return (Math.max(x, y) + .05) / (Math.min(x, y) + .05); }
  function colours(sel) {
    var bg = getComputedStyle(document.getElementById('menu-play')).backgroundColor, min = 99;
    [].forEach.call(document.querySelectorAll(sel + ' .row, ' + sel + ' .row *'), function (e) { if (!e.textContent.trim() || e.tagName === 'svg' || e.tagName === 'path') return; min = Math.min(min, ratio(getComputedStyle(e).color, bg)); });
    return 'ground=' + bg + ' lowest text contrast=' + min.toFixed(1) + ':1';
  }
  function tall(sel) { return [].every.call(document.querySelectorAll(sel + ' .row button'), function (b) { return b.getBoundingClientRect().height >= 48; }); }
  /* each step 360 ms after the last: the box ignores taps for 300 ms after it opens, changes or closes */
  var before;
  var steps = [
    function () { before = placed(); var bar = [].map.call(document.querySelectorAll('#play > button, #play > .disc'), function (b) { return b.getAttribute('aria-label'); }).filter(Boolean);
      L.push('top bar=' + bar.join(',') + ' ' + before); q('#p-menu').click(); },
    function () { var b = q('#menu-play').getBoundingClientRect(), m = q('#p-menu').getBoundingClientRect();
      L.push('menu=' + open() + ' rows=' + rows('#mp-menu').join(' / ') + ' all 48px=' + tall('#mp-menu') + ' under the button=' + (b.top >= m.bottom - 1 && b.left < m.right) + ' skin=' + st.dataset.skin + ' ' + colours('#mp-menu'));
      q('#mp-menu [data-act="ask-restart"]').click(); },
    function () { L.push('asked=' + open() + ' rows=' + rows('#mp-ask').join(' / ') + ' all 48px=' + tall('#mp-ask') + ' sound in question view=' + /Sound/.test(q('#mp-ask').textContent) + ' ' + colours('#mp-ask'));
      q('#mp-ask [data-act="keep"]').click(); },
    function () { q('#p-menu').click(); },
    function () { q('#mp-menu [data-act="settings"]').click(); },
    function () { var r = q('#menu-play').getBoundingClientRect();
      L.push('settings: open=' + open() + ' menu and question hidden=' + (q('#mp-menu').hidden && q('#mp-ask').hidden) + ' rows=' + rows('#mp-set').join(' / ') + ' box=' + Math.round(r.width) + 'x' + Math.round(r.height) + ' inside screen=' + (r.left >= 0 && r.right <= innerWidth && r.bottom <= innerHeight) + ' ' + placed() + ' ' + colours('#mp-set'));
      q('#mp-set [data-act="keep"]').click(); },
    function () { L.push('done: closed=' + !open() + ' screen=' + st.dataset.screen + ' ' + placed() + ' same game=' + (placed() === before)); q('#p-menu').click(); },
    function () { L.push('reopen: menu shown=' + !q('#mp-menu').hidden + ' settings hidden=' + q('#mp-set').hidden); q('#mp-menu [data-act="keep"]').click(); },
    function () { L.push('keep: closed=' + !open() + ' ' + placed()); console.log('T9SET ' + L.join(' | ')); return true; }
  ];
  var wait = [900, 360, 360, 360, 360, 360, 360, 360, 360];
  (function next(i) { setTimeout(function () { if (steps[i]() !== true && i + 1 < steps.length) next(i + 1); }, wait[i]); })(0);
})();
