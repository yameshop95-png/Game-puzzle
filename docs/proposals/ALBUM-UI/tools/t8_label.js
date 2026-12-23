/* Round 8 check: no painting name or label is cut (no ellipsis, nothing overflows its box), every label has a
   catalogue number, the story shows the full name, and the board keeps its size inside the new frame.
   Run on ?s=play&place=10&pick=N&pack=1 ; it finishes the puzzle with one tap, then reads the story. */
(function () {
  var L = [], $ = function (id) { return document.getElementById(id); };
  function cut(el) {
    if (!el) return 'missing';
    var cs = getComputedStyle(el), over = el.scrollWidth > el.clientWidth + 1 || el.scrollHeight > el.clientHeight + 1;
    var clamp = cs.webkitLineClamp && cs.webkitLineClamp !== 'none';
    return (cs.textOverflow === 'ellipsis' && over) || clamp ? 'CUT' : over && cs.overflow === 'hidden' ? 'HIDDEN' : 'ok';
  }
  function ring(el) { var b = getComputedStyle(el).boxShadow; return /inset/.test(b) ? 'framed' : 'no frame'; }
  setTimeout(function () {
    var D = window.PF_DATA, nm = $('p-name').textContent, sub = $('p-sub').textContent;
    L.push('play name=' + nm + ' [' + cut($('p-name')) + ', ' + getComputedStyle($('p-name')).fontSize + (/(^| )wrap( |$)/.test($('p-name').className) ? ', 2 lines' : '') + ']');
    L.push('sub=' + sub + ' number=' + /NO\. \d+/.test(sub));
    var m = $('mat'), b = $('board'); L.push('mat ' + m.offsetWidth + 'x' + m.offsetHeight + ' ' + ring(m) + ', board ' + b.offsetWidth + 'x' + b.offsetHeight);
    document.querySelector('#well .slot').click();
    setTimeout(function () {
      var id = Object.keys(D).filter(function (k) { return D[k].title === $('s-title').textContent; })[0];
      L.push('story title full=' + !!id + ' [' + cut($('s-title')) + ', ' + getComputedStyle($('s-title')).fontSize + ']');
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
