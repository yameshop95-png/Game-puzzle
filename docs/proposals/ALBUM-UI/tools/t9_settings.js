/* Round 9 check: the Restart box asks first, its rows are Keep playing, Restart, Settings (in that order);
   Settings shows the play settings in the same box (Sound inside); Done closes it and the game is where it was;
   opening Restart again shows the question, not the settings. Open with ?s=play&place=3&pick=N&pack=1. */
(function () {
  var L = [], st = document.getElementById('stage');
  function q(s) { return document.querySelector(s); }
  function placed() { return (q('#badge-say') || {}).textContent; }
  function open() { return !document.getElementById('menu-play').hidden; }
  function rows(sel) { return [].map.call(document.querySelectorAll(sel + ' .row'), function (r) { return r.textContent.replace(/\s+/g, ' ').trim(); }); }
  function tall(sel) { return [].every.call(document.querySelectorAll(sel + ' .row button'), function (b) { return b.getBoundingClientRect().height >= 48; }); }
  setTimeout(function () {
    var before = placed(), bar = [].map.call(document.querySelectorAll('#play > button, #play > .disc'), function (b) { return b.getAttribute('aria-label'); }).filter(Boolean);
    L.push('top bar=' + bar.join(',') + ' ' + before);
    q('#p-restart').click();
    L.push('asked=' + open() + ' rows=' + rows('#mp-ask').join(' / ') + ' all 48px=' + tall('#mp-ask') + ' sound in question view=' + /Sound/.test(q('#mp-ask').textContent));
    q('#mp-ask [data-act="settings"]').click();
    var r = q('#menu-play').getBoundingClientRect();
    L.push('settings: open=' + open() + ' question hidden=' + q('#mp-ask').hidden + ' rows=' + rows('#mp-set').join(' / ') + ' box=' + Math.round(r.width) + 'x' + Math.round(r.height) + ' inside screen=' + (r.left >= 0 && r.right <= innerWidth && r.bottom <= innerHeight) + ' ' + placed());
    q('#mp-set [data-act="keep"]').click();
    L.push('done: closed=' + !open() + ' screen=' + st.dataset.screen + ' ' + placed() + ' same game=' + (placed() === before));
    q('#p-restart').click();
    L.push('reopen: question shown=' + !q('#mp-ask').hidden + ' settings hidden=' + q('#mp-set').hidden);
    q('#mp-ask [data-act="keep"]').click();
    L.push('keep: closed=' + !open() + ' ' + placed());
    console.log('T9SET ' + L.join(' | '));
  }, 900);
})();
