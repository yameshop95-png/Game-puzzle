/* Round 15: every name of the collection in the finished screen's story panel. The rule (same as PR #205): 21 px,
   shrinking to 18 px until the name fits two lines; a name that needs more than two lines even at 18 px stays at
   18 px, wrapped, so it is never smaller than the story text (17 px). For each name it logs the size it had before (by length: over 40 characters 18 px, over 80
   17 px), the size now, and whether the size keeps the rule; names stay whole. Run on ?s=done&still=1&pack=1.
   Tablets with a story over 17 px scale both numbers by size / 17, as PR #205's titleSizeFor: 26 and 22 over 21 (chat 24/12,
   19:28 and 22:40; the large-tablet rule of round 17). */
(function () {
  var D = window.PF_DATA, t = document.getElementById('s-title'), keep = t.textContent, out = [], bad = 0;
  /* the expected sizes worked out here from the window, not read from the page (round 17, one rule for both PRs): a large
     tablet is a window with its short side 700 or more and its long side 1000 or more; the story's size is 17 on a phone,
     upright on a tablet (the frame at least 600 wide and taller than wide) (width - 3 - 28) / 36 rounded, 17 to 21,
     sideways 21 on a large tablet and 16 otherwise; names 21 and 18 times size / 17 when the size is over 17 */
  var st = document.getElementById('stage'), vw = document.documentElement.clientWidth, vh = innerHeight,
      big = Math.min(vw, vh) >= 700 && Math.max(vw, vh) >= 1000, up = st.classList.contains('tab-up'), land = st.classList.contains('tab-land'),
      fs = up ? Math.min(21, Math.max(17, Math.round((vw - 31) / 36))) : land ? (big ? 21 : 16) : 17, gr = fs > 17 ? fs / 17 : 1,
      top = Math.round(21 * gr), low = Math.round(18 * gr);
  var lines = function () { var r = document.createRange(); r.selectNodeContents(t); return [].filter.call(r.getClientRects(), function (q) { return q.width > 0; }).length; };
  Object.keys(D).forEach(function (id) {
    var n = D[id].title, old = n.length > 80 ? 17 : n.length > 40 ? 18 : 21;
    t.textContent = n; window.PF_FST();
    var now = parseFloat(getComputedStyle(t).fontSize), l = lines(), set = t.style.fontSize;
    t.style.fontSize = (now + 1) + 'px'; var lUp = lines(); t.style.fontSize = set;
    var ok = t.textContent === n && now >= low && now <= top && (now === low || (l <= 2 && (now === top || lUp > 2)));
    if (!ok) bad++;
    out.push({ id: id, len: n.length, old: old, now: now, l: l, ok: ok });
  });
  t.textContent = keep; window.PF_FST();
  var g = {}; out.forEach(function (o) { var k = 'was ' + o.old + ' now ' + o.now + ' (' + Math.round((1 - o.now / o.old) * 1000) / 10 + '% smaller)'; g[k] = (g[k] || 0) + 1; });
  Object.keys(g).sort().forEach(function (k) { console.log('T15N ' + k + ' : ' + g[k] + ' names'); });
  var long = out.filter(function (o) { return o.now === low && o.l > 2; }).map(function (o) { return o.id + ' ' + o.len + 'ch ' + o.l + ' lines'; });
  console.log('T15N stage ' + document.getElementById('stage').clientWidth + ' total ' + out.length + ', smallest ' + Math.min.apply(null, out.map(function (o) { return o.now; })) + ' px, at ' + low + ' px on more than two lines: ' + long.length + ' (' + long.join(', ') + '), names off the rule ' + bad);
  out.filter(function (o) { return !o.ok; }).forEach(function (o) { console.log('T15N OFF ' + o.id + ' ' + o.len + ' ch, now ' + o.now + ' px, ' + o.l + ' lines'); });
})();
