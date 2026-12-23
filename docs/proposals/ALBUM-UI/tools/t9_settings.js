/* Round 9 and 10 check: the Restart box asks first, its rows are Keep playing, Restart, Settings (in that order);
   Settings shows the play settings in the same box (Sound inside); Done closes it and the game is where it was;
   opening Restart again shows the question, not the settings.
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
  setTimeout(function () {
    var before = placed(), bar = [].map.call(document.querySelectorAll('#play > button, #play > .disc'), function (b) { return b.getAttribute('aria-label'); }).filter(Boolean);
    L.push('top bar=' + bar.join(',') + ' ' + before);
    q('#p-restart').click();
    L.push('asked=' + open() + ' rows=' + rows('#mp-ask').join(' / ') + ' all 48px=' + tall('#mp-ask') + ' sound in question view=' + /Sound/.test(q('#mp-ask').textContent) + ' skin=' + st.dataset.skin + ' ' + colours('#mp-ask'));
    q('#mp-ask [data-act="settings"]').click();
    var r = q('#menu-play').getBoundingClientRect();
    L.push('settings: open=' + open() + ' question hidden=' + q('#mp-ask').hidden + ' rows=' + rows('#mp-set').join(' / ') + ' box=' + Math.round(r.width) + 'x' + Math.round(r.height) + ' inside screen=' + (r.left >= 0 && r.right <= innerWidth && r.bottom <= innerHeight) + ' ' + placed() + ' ' + colours('#mp-set'));
    q('#mp-set [data-act="keep"]').click();
    L.push('done: closed=' + !open() + ' screen=' + st.dataset.screen + ' ' + placed() + ' same game=' + (placed() === before));
    q('#p-restart').click();
    L.push('reopen: question shown=' + !q('#mp-ask').hidden + ' settings hidden=' + q('#mp-set').hidden);
    q('#mp-ask [data-act="keep"]').click();
    L.push('keep: closed=' + !open() + ' ' + placed());
    console.log('T9SET ' + L.join(' | '));
  }, 900);
})();
