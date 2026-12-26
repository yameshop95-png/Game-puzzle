// Round 15 (chat 24/12, 10:28 and 11:27): the play screen's one menu button (three lines) opens Back to Home, Keep
// Playing, Restart, Settings. Restart asks first ("Start this puzzle again?"): Keep Playing keeps the game, Restart
// clears it. Back to Home leaves for the home screen. Settings is checked by t9_settings.js. Open with ?s=play&place=3.
(function () {
  var L = [], st = document.getElementById('stage');
  function q(s) { return document.querySelector(s); }
  function placed() { return (q('#badge-say') || {}).textContent; }
  function open() { return !document.getElementById('menu-play').hidden; }
  function rows(sel) { return [].map.call(document.querySelectorAll(sel + ' .row'), function (r) { return r.textContent.replace(/\s+/g, ' ').trim(); }).join(' / '); }
  /* each step 360 ms after the last: the box ignores taps for 300 ms after it opens, changes or closes */
  var steps = [
    function () { L.push('start ' + placed() + ' top bar: menu=' + !!q('#p-menu') + ' back=' + !!q('#p-back') + ' restart=' + !!q('#p-restart')); q('#p-menu').click(); },
    function () { L.push('menu open=' + open() + ' expanded=' + q('#p-menu').getAttribute('aria-expanded') + ' rows=' + rows('#mp-menu')); q('#mp-menu [data-act="ask-restart"]').click(); },
    function () { L.push('asked=' + open() + ' rows=' + rows('#mp-ask') + ' menu list hidden=' + q('#mp-menu').hidden + ' still ' + placed());
      if (window.__stopAtAsk) { console.log('T6RESTART ' + L.join(' | ')); return true; } q('#mp-ask [data-act="keep"]').click(); },
    function () { L.push('keep: closed=' + !open() + ' ' + placed()); q('#p-menu').click(); },
    function () { q('#mp-menu [data-act="keep"]').click(); },
    function () { L.push('menu Keep Playing: closed=' + !open() + ' ' + placed()); q('#p-menu').click(); },
    function () { q('#mp-menu [data-act="ask-restart"]').click(); },
    function () { q('#mp-ask [data-act="again"]').click(); },
    function () { L.push('restart: closed=' + !open() + ' ' + placed() + ' slots=' + document.querySelectorAll('#well .slot').length); q('#p-menu').click(); },
    function () { q('#mp-menu [data-act="home"]').click(); },
    function () { L.push('Back to Home -> screen=' + st.dataset.screen); console.log('T6RESTART ' + L.join(' | ')); return true; }
  ];
  var wait = [0, 360, 360, 360, 360, 360, 360, 360, 900, 360, 1000];
  (function next(i) { setTimeout(function () { if (steps[i]() !== true && i + 1 < steps.length) next(i + 1); }, wait[i]); })(0);
})();
