// Review item 4: Restart asks first ("Start this puzzle again?"), Keep playing keeps the game, Restart clears it.
(function () {
  var L = [];
  function q(s) { return document.querySelector(s); }
  function placed() { return (q('#badge-say') || {}).textContent; }
  function vis(id) { var e = document.getElementById(id); return !e.hidden && !document.getElementById('menu-play').hidden; }
  L.push('start ' + placed());
  q('[data-act="menu-play"]').click();
  L.push('menu rows=' + vis('mp-rows') + ' ask=' + vis('mp-ask'));
  q('[data-act="ask-restart"]').click();
  L.push('asked rows=' + vis('mp-rows') + ' ask=' + vis('mp-ask') + ' text=' + q('#mp-ask .note').textContent + ' still ' + placed());
  if (window.__stopAtAsk) { console.log('T6RESTART ' + L.join(' | ')); return; }
  q('[data-act="keep"]').click();
  L.push('keep: menu hidden=' + document.getElementById('menu-play').hidden + ' ' + placed());
  q('[data-act="menu-play"]').click();
  L.push('reopen rows=' + vis('mp-rows') + ' ask=' + vis('mp-ask'));
  q('[data-act="ask-restart"]').click(); q('#mp-ask [data-act="again"]').click();
  setTimeout(function () { L.push('restart: menu hidden=' + document.getElementById('menu-play').hidden + ' ' + placed() + ' slots=' + document.querySelectorAll('#well .slot').length); console.log('T6RESTART ' + L.join(' | ')); }, 900);
})();
