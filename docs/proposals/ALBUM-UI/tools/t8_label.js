/* Round 8 check: no painting name or label is cut (no ellipsis, nothing overflows its box), every label has a
   catalogue number, the story shows the full name, and the board keeps its size inside the new frame.
   Run on ?s=play&place=10&pick=N&pack=1 ; it finishes the puzzle with one tap, then reads the story.
   Since round 10 it also measures the painted text of each name against its box ("inside" or "SPILLS") and checks that the
   play-screen name and line stay clear of the Back and Restart buttons; the home label is checked by t8_home.js. */
(function () {
  var L = [], $ = function (id) { return document.getElementById(id); };
  function cut(el) {
    if (!el) return 'missing';
    var cs = getComputedStyle(el), over = el.scrollWidth > el.clientWidth + 1 || el.scrollHeight > el.clientHeight + 1;
    var clamp = cs.webkitLineClamp && cs.webkitLineClamp !== 'none';
    return (cs.textOverflow === 'ellipsis' && over) || clamp ? 'CUT' : over && cs.overflow === 'hidden' ? 'HIDDEN' : 'ok';
  }
  // painted text against its box: every line box of the text must sit inside the box it belongs to (a clipped or
  // spilling name fails here even when the element itself reports no scroll overflow)
  function spill(el, box) {
    if (!el) return 'missing';
    var r = document.createRange(); r.selectNodeContents(el);
    var rs = [].filter.call(r.getClientRects(), function (q) { return q.width > 0; }); if (!rs.length) return 'empty';
    var b = (box || el).getBoundingClientRect(), lh = parseFloat(getComputedStyle(el).lineHeight) || 0; // a glyph's inline box may rise past a tight line height; that half-leading is not a spill
    return rs.some(function (q) { var v = Math.max(1, (q.height - lh) / 2 + 1); return q.left < b.left - 1 || q.right > b.right + 1 || q.top < b.top - v || q.bottom > b.bottom + v; }) ? 'SPILLS' : 'inside';
  }
  function clear(el, ids) {
    var r = document.createRange(); r.selectNodeContents(el);
    return [].every.call(r.getClientRects(), function (a) { return ids.every(function (i) { var c = $(i); if (!c || !c.offsetParent) return true; var b = c.getBoundingClientRect(); return a.right <= b.left || a.left >= b.right || a.bottom <= b.top || a.top >= b.bottom; }); });
  }
  function ring(el) { var b = getComputedStyle(el).boxShadow; return /inset/.test(b) ? 'framed' : 'no frame'; }
  setTimeout(function () {
    var D = window.PF_DATA, nm = $('p-name').textContent, sub = $('p-sub').textContent;
    L.push('play name=' + nm + ' [' + cut($('p-name')) + ', ' + spill($('p-name'), $('p-title')) + ', clear of Back and Restart=' + clear($('p-name'), ['p-back', 'p-restart']) + ', ' + getComputedStyle($('p-name')).fontSize + (function () { var r = document.createRange(); r.selectNodeContents($('p-name')); var t = {}; [].forEach.call(r.getClientRects(), function (q) { if (q.width) t[Math.round(q.top)] = 1; }); var k = Object.keys(t).length; return k > 1 ? ', ' + k + ' lines' : ''; })() + ']');
    L.push('sub=' + sub + ' number=' + /NO\. \d+/.test(sub) + ' [' + spill($('p-sub'), $('p-title')) + ', clear=' + clear($('p-sub'), ['p-back', 'p-restart']) + ']');
    L.push('whole name=' + Object.keys(D).some(function (k) { return D[k].title === nm; }) + ' header above board=' + ($('p-title').getBoundingClientRect().bottom <= $('mat').getBoundingClientRect().top));
    var m = $('mat'), b = $('board'); L.push('mat ' + m.offsetWidth + 'x' + m.offsetHeight + ' ' + ring(m) + ', board ' + b.offsetWidth + 'x' + b.offsetHeight);
    document.querySelector('#well .slot').click();
    setTimeout(function () {
      var id = Object.keys(D).filter(function (k) { return D[k].title === $('s-title').textContent; })[0];
      L.push('story title full=' + !!id + ' [' + cut($('s-title')) + ', ' + spill($('s-title')) + ', in panel ' + spill($('s-title'), $('s-title').parentElement) + ', ' + getComputedStyle($('s-title')).fontSize + ']');
      L.push('story eyebrow=' + $('s-eyebrow').textContent + ' number=' + /No\. \d+/.test($('s-eyebrow').textContent));
      var f = $('full'); L.push('whole painting ' + (f.hidden ? 'hidden' : /var\(--frame-wood\)|rgb/.test(getComputedStyle(f).boxShadow) && getComputedStyle(f).boxShadow.split('rgb').length >= 5 ? 'framed' : 'check frame'));
      var bad = [].filter.call(document.querySelectorAll('#stage *'), function (e) {
        var cs = getComputedStyle(e); return e.offsetParent && cs.textOverflow === 'ellipsis' && e.scrollWidth > e.clientWidth + 1;
      }).map(function (e) { return e.id || e.className; });
      L.push('cut anywhere on stage=' + (bad.length ? bad.join(',') : 'none'));
      console.log('T8LABEL ' + L.join(' | '));
    }, 2600);
  }, 900);
})();
