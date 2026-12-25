/* Round 16 (coordinator, 24/12 22:35): the gallery wall's room sign. For each of the five rooms, press its button, wait for
   the slide, and measure the drawn letters of the big numeral against the theme name and the solved line beside it, and
   the numeral against the name in the room list. A gap under 6 px, or letters past the sign's right edge, is a fault.
   Read-only apart from the room presses. Run on ?s=wall&pack=1. */
(function () {
  var $ = function (s) { return document.querySelector(s); }, out = [], bad = 0;
  function glyphs(el) { var r = document.createRange(); r.selectNodeContents(el); var b = r.getBoundingClientRect(); return b; }
  function measure() {
    var num = $('#w-sign .w-num'), h2 = $('#w-sign h2'), p = $('#w-sign p'), sg = $('#w-sign').getBoundingClientRect();
    var n = glyphs(num), nb = num.getBoundingClientRect(), t = glyphs(h2), q = glyphs(p);
    var gap = Math.min(t.left, q.left) - n.right, past = Math.max(t.right, q.right) - sg.right;
    var cur = $('#rooms [aria-current="true"]'), rb = cur && cur.querySelector('b'), rs = cur && cur.querySelector('span');
    var lg = NaN, lk = '';   /* the list: side by side sideways (gap across), numeral over name upright and on phones (gap down) */
    if (rb && rs) { var gb = glyphs(rb), gs = glyphs(rs); if (gs.top < gb.bottom && gs.bottom > gb.top) { lg = gs.left - gb.right; lk = 'across'; } else { lg = gs.top - gb.bottom; lk = 'down'; } }
    var ok = gap >= 6 && past <= 0.5 && !(lg < (lk === 'down' ? 2 : 6));
    if (!ok) bad++;
    out.push(num.textContent + ' ' + h2.textContent + ': sign gap ' + gap.toFixed(1) + (n.width > nb.width + .5 ? ' (numeral wider than its box ' + n.width.toFixed(1) + '>' + nb.width.toFixed(1) + ')' : '') +
      ', text left ' + t.left.toFixed(1) + ', past edge ' + past.toFixed(1) + ', name ' + getComputedStyle(h2).fontSize + ', list gap ' + (isNaN(lg) ? '-' : lg.toFixed(1) + ' ' + lk) + (ok ? '' : ' FAULT'));
  }
  var btns = function () { return document.querySelectorAll('#rooms button'); }, i = 0;
  function next() {
    var b = btns()[i]; if (!b) { console.log('T31SIGN stage ' + Math.round($('#stage').getBoundingClientRect().width) + 'x' + Math.round($('#stage').getBoundingClientRect().height) + ' faults=' + bad + ' | ' + out.join(' | ')); return; }
    b.click(); setTimeout(function () { measure(); i++; next(); }, 800);
  }
  next();
})();
