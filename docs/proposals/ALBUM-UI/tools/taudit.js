// Tablet audit: in the screen that shows, list controls and text that fall outside the game frame and cannot be scrolled
// to, text cut by its box, and controls that overlap each other; then pictures on the screen that have not loaded (a blank
// tile counts as a fault), text whose letters spill out of their own box sideways (a flex item squeezed under its words),
// pieces still flying to their places, and how far the opening video has played.
(function () {
  var st = document.getElementById('stage'), S = st.getBoundingClientRect(), scr = st.dataset.screen;
  var root = document.getElementById(scr) || st;
  function vis(e) { var c = getComputedStyle(e); if (c.display === 'none' || c.visibility === 'hidden' || +c.opacity === 0) return false;
    for (var p = e; p && p !== st; p = p.parentElement) { var pc = getComputedStyle(p); if (pc.display === 'none' || p.hidden || +pc.opacity === 0) return false; } var r = e.getBoundingClientRect(); return r.width > 1 && r.height > 1; }
  function scroller(e) { for (var p = e.parentElement; p && p !== st; p = p.parentElement) { var c = getComputedStyle(p); if ((/(auto|scroll)/.test(c.overflowY) && p.scrollHeight > p.clientHeight + 1) || (/(auto|scroll)/.test(c.overflowX) && p.scrollWidth > p.clientWidth + 1)) return p; } return null; }
  var out = [], cut = [], ov = [];
  var ctr = [].filter.call(root.querySelectorAll('button, a, select, [role=button], .row'), vis);
  var txt = [].filter.call(root.querySelectorAll('h1,h2,h3,p,span,b,i,em,small,label,li,button,div'), function (e) { return vis(e) && [].some.call(e.childNodes, function (n) { return n.nodeType === 3 && n.textContent.trim().length > 1; }); });
  function nm(e) { return (e.id ? '#' + e.id : e.tagName.toLowerCase() + (e.className && typeof e.className === 'string' ? '.' + e.className.split(' ')[0] : '')) + '"' + (e.textContent || e.getAttribute('aria-label') || '').replace(/\s+/g, ' ').trim().slice(0, 18) + '"'; }
  ctr.concat(txt).forEach(function (e) { var r = e.getBoundingClientRect();
    var o = r.bottom > S.bottom + 1 || r.top < S.top - 1 || r.right > S.right + 1 || r.left < S.left - 1;
    if (!o) return; var sc = scroller(e); if (sc) { var sr = sc.getBoundingClientRect(); if (sr.left >= S.left - 1 && sr.right <= S.right + 1 && sr.bottom <= S.bottom + 1 && sr.top >= S.top - 1) return; }
    if (out.indexOf(nm(e)) < 0) out.push(nm(e) + '@x' + Math.round(r.left - S.left) + '-' + Math.round(r.right - S.left) + ',y' + Math.round(r.top - S.top) + '-' + Math.round(r.bottom - S.top)); });
  txt.forEach(function (e) { var c = getComputedStyle(e); if ((c.overflow === 'hidden' || c.textOverflow === 'ellipsis' || c.overflowX === 'hidden') && (e.scrollWidth > e.clientWidth + 1 || e.scrollHeight > e.clientHeight + 2)) cut.push(nm(e)); });
  for (var i = 0; i < ctr.length; i++) for (var j = i + 1; j < ctr.length; j++) { var a = ctr[i], b = ctr[j]; if (a.contains(b) || b.contains(a)) continue;
    var ra = a.getBoundingClientRect(), rb = b.getBoundingClientRect(), w = Math.min(ra.right, rb.right) - Math.max(ra.left, rb.left), h = Math.min(ra.bottom, rb.bottom) - Math.max(ra.top, rb.top);
    if (w > 2 && h > 2) ov.push(nm(a) + ' x ' + nm(b)); }
  /* shown, its opacity aside: a picture that waits for its load before it fades in is not 'visible' to vis() */
  function shown(e) { if (e.hidden || e.closest('[hidden]')) return false; for (var p = e; p && p !== st.parentElement; p = p.parentElement) { if (getComputedStyle(p).display === 'none') return false; } var r = e.getBoundingClientRect(); return r.width > 1 && r.height > 1 && r.right > S.left && r.left < S.right && r.bottom > S.top && r.top < S.bottom; }
  var unl = [].filter.call(root.querySelectorAll('img'), function (im) { return shown(im) && !(im.complete && im.naturalWidth > 0); }).map(function (im) { return (im.getAttribute('src') || '').split('/').pop(); });
  /* mid-fade: a picture under 0.85 (the home's leaf shadow is 0.9 by design) or the story panel under 0.99 */
  var fad = [].filter.call(root.querySelectorAll('img, #story'), function (e) { var o = +getComputedStyle(e).opacity; return shown(e) && o > .01 && o < (e.id === 'story' ? .99 : .85); }).length
    + [].filter.call(document.querySelectorAll('#stage > .screen'), function (e) { var o = +getComputedStyle(e).opacity; return shown(e) && o > .01 && o < .99; }).length;   /* and a screen still crossfading to the next */
  var fin = '';   /* the finished screen: is the game finished, and does its end (Time played and the three buttons) show */
  if (scr === 'done' || document.getElementById('play').classList.contains('is-done')) { var se = document.getElementById('s-end'); fin = ' | complete ' + (/complete/.test(document.getElementById('badge-say').textContent) ? 'yes' : 'no') + ' | end ' + (se && getComputedStyle(se).display !== 'none' ? 'yes' : 'no'); }
  var spill = []; txt.forEach(function (e) { var r = e.getBoundingClientRect(), g = document.createRange(); g.selectNodeContents(e); var q = g.getBoundingClientRect();
    if (q.width > 0 && (q.right > r.right + 2 || q.left < r.left - 2)) spill.push(nm(e) + ' ' + Math.round(q.width) + '>' + Math.round(r.width)); });
  var fl = [].filter.call(document.querySelectorAll('#play .fly'), vis).length;   /* a piece still on its way to its place: the picture is too early */
  var vd = document.querySelector('#stage video, video'), vt = vd ? ' | video ' + (+vd.currentTime || 0).toFixed(2) + (vd.ended ? ' ended' : '') : '';
  console.log('TLOG ' + scr + ' stage ' + Math.round(S.width) + 'x' + Math.round(S.height) + ' | out ' + (out.join('; ') || 'none') + ' | cut ' + (cut.join('; ') || 'none') + ' | overlap ' + (ov.join('; ') || 'none') + ' | unloaded ' + (unl.length ? unl.length + ' ' + unl.slice(0, 6).join(',') : 'none') + ' | spill ' + (spill.join('; ') || 'none') + ' | flying ' + (fl || 'none') + ' | fading ' + (fad || 'none') + fin + vt);
})();
