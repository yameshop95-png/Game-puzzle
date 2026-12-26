/* Round 16 (PR #205 review A.1, A.2, A.4; coordinator note 24/12): the play screen's box. Checks that the Restart
   question puts Keep Playing where Keep Playing was in the menu, and that taps are ignored for 300 ms after the box
   opens, changes or closes: a quick second tap on the old Keep Playing spot, a double tap on Restart, a double tap
   on Settings, and a tap on the tray right after Keep Playing all leave the game as it was. Each tap is a click on
   the element under the middle of the spot, as a finger would hit it. Open with ?s=play&place=3 (and &pick, &pack). */
(function () {
  var L = [], bad = 0, st = document.getElementById('stage');
  function q(s) { return document.querySelector(s); }
  function placed() { return (q('#badge-say') || {}).textContent; }
  function open() { return !q('#menu-play').hidden; }
  function list() { return ['mp-menu', 'mp-ask', 'mp-set'].filter(function (i) { return !q('#' + i).hidden; })[0] || 'none'; }
  function mid(r) { return [r.left + r.width / 2, r.top + r.height / 2]; }
  function tapAt(p) { var e = document.elementFromPoint(p[0], p[1]); if (e) e.click(); return e ? (e.closest('button') || e).textContent.replace(/\s+/g, ' ').trim().slice(0, 20) : 'nothing'; }
  function ov(p, r) { var x = Math.max(0, Math.min(p.right, r.right) - Math.max(p.left, r.left)), y = Math.max(0, Math.min(p.bottom, r.bottom) - Math.max(p.top, r.top)); return Math.round(100 * x * y / (p.width * p.height)); }
  function check(name, ok) { if (!ok) bad++; L.push(name + (ok ? ' ok' : ' FAIL')); }
  var keepR, restR, setR, game0, skin0;
  var steps = [
    function () { game0 = placed(); skin0 = st.dataset.skin; q('#p-menu').click(); q('#mp-menu [data-act="keep"]').click();
      check('Keep Playing tapped as the menu opens is ignored: ' + list(), open() && list() === 'mp-menu'); },
    function () { keepR = q('#mp-menu [data-act="keep"]').getBoundingClientRect(); restR = q('#mp-menu [data-act="ask-restart"]').getBoundingClientRect(); setR = q('#mp-menu [data-act="settings"]').getBoundingClientRect();
      q('#mp-menu [data-act="ask-restart"]').click(); var hit = tapAt(mid(keepR));
      check('quick tap on the old Keep Playing spot after Restart (' + hit + ') is ignored: ' + list() + ', ' + placed(), list() === 'mp-ask' && placed() === game0);
      var ag = q('#mp-ask [data-act="again"]').getBoundingClientRect(), kp = q('#mp-ask [data-act="keep"]').getBoundingClientRect();
      check('question order: Keep Playing covers ' + ov(keepR, kp) + '% of the old Keep Playing spot, Restart ' + ov(keepR, ag) + '%; Restart covers ' + ov(restR, ag) + '% of the old Restart spot', ov(keepR, kp) >= 90 && ov(keepR, ag) === 0); },
    function () { var hit = tapAt(mid(keepR)); check('tap on the old Keep Playing spot 360 ms later hits ' + hit + ': closed=' + !open() + ', ' + placed(), !open() && placed() === game0 && /Keep Playing/.test(hit));
      var n = document.querySelectorAll('#well .slot').length, s = q('#well .slot'); if (s) s.click();
      check('tray tap right after the box closed is ignored: ' + placed() + ', tray ' + document.querySelectorAll('#well .slot').length + ' of ' + n, placed() === game0 && document.querySelectorAll('#well .slot').length === n); },
    function () { q('#p-menu').click(); },
    function () { var hit = tapAt(mid(restR)); setTimeout(function () { var hit2 = tapAt(mid(restR));
      check('double tap on Restart (' + hit + ', then ' + hit2 + ' 120 ms later) asks and keeps the game: ' + list() + ', ' + placed(), list() === 'mp-ask' && placed() === game0); }, 120); },
    function () { q('#mp-ask [data-act="keep"]').click(); },
    function () { q('#p-menu').click(); },
    function () { var hit = tapAt(mid(setR)); setTimeout(function () { var hit2 = tapAt(mid(setR));
      check('double tap on Settings (' + hit + ', then ' + hit2 + ' 120 ms later) opens the settings and changes nothing: ' + list() + ', skin ' + st.dataset.skin, list() === 'mp-set' && st.dataset.skin === skin0 && placed() === game0); }, 120); },
    function () { var hit = tapAt(mid(setR)); check('a later tap on that spot hits ' + hit + ' (a line of text): skin ' + st.dataset.skin + ', ' + list(), st.dataset.skin === skin0 && placed() === game0); q('#mp-set [data-act="keep"]').click(); },
    function () { var n = document.querySelectorAll('#well .slot').length, s = q('#well .slot'); if (s) s.click();
      setTimeout(function () { check('tray tap 360 ms after the box closed places a piece: ' + placed(), placed() !== game0);
        console.log('T33BOX stage ' + st.clientWidth + 'x' + st.clientHeight + ' ' + (st.classList.contains('tab-land') ? 'land' : st.classList.contains('tab-up') ? 'up' : 'phone') + ' skin ' + skin0 + ' faults=' + bad + ' | ' + L.join(' | ')); }, 700); return true; }
  ];
  var wait = [900, 360, 360, 360, 360, 500, 360, 360, 500, 360];
  (function next(i) { setTimeout(function () { if (steps[i]() !== true && i + 1 < steps.length) next(i + 1); }, wait[i]); })(0);
})();
