// The Restart button of the play screen asks first ("Start this puzzle again?"): Keep playing keeps the game, Restart clears it.
// The box's last row, Settings, is checked by t9_settings.js.
// The Back button leaves for the room. Open with ?s=play&place=3.
(function () {
  var L = [], st = document.getElementById('stage');
  function q(s) { return document.querySelector(s); }
  function placed() { return (q('#badge-say') || {}).textContent; }
  function open() { return !document.getElementById('menu-play').hidden; }
  L.push('start ' + placed() + ' top bar: back=' + !!q('#p-back') + ' restart=' + !!q('#p-restart') + ' menu=' + !!q('#p-menu') + ' sound row=' + /Sound/.test(document.getElementById('mp-ask').textContent));   /* Sound sits inside Settings, not in the question */
  q('#p-restart').click();
  L.push('asked=' + open() + ' text=' + q('#mp-ask .note').textContent + ' still ' + placed());
  if (window.__stopAtAsk) { console.log('T6RESTART ' + L.join(' | ')); return; }
  q('[data-act="keep"]').click();
  L.push('keep: closed=' + !open() + ' ' + placed());
  q('#p-restart').click(); q('#mp-ask [data-act="again"]').click();
  setTimeout(function () { L.push('restart: closed=' + !open() + ' ' + placed() + ' slots=' + document.querySelectorAll('#well .slot').length); q('#p-back').click(); }, 900);
  setTimeout(function () { L.push('back -> screen=' + st.dataset.screen); console.log('T6RESTART ' + L.join(' | ')); }, 1800);
})();
