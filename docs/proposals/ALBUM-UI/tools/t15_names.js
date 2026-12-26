/* Round 15, rewritten in round 18: every name of the collection in the finished screen's story panel. Run on
   ?s=done&still=1&pack=1 at a window size.
   The expected sizes come from the tables written out below, not from the formula the page uses (review of 4bea8e4,
   C-01: the page and this test once shared a wrong formula, so the test could not see it).
   - Story size (chat 25/12, in 8052304288, item 1, and 8052178511, item 2): upright with the window 600 or more wide,
     17 under 677, 18 from 677, 19 from 713, 20 from 749, 21 from 785; upright under 600, 17; sideways on a large tablet
     (short side 700 or more, long side 1000 or more), 21; sideways on another tablet (short side 600 or more), 16.
   - Name sizes, largest and least, for each story size (8052304288, item 2): 17: 21 and 18; 18: 22 and 19; 19: 23 and
     20; 20: 25 and 21; 21: 26 and 22; 16 (sideways): 21 and 18.
   - The rule (PR #205's titleSizeFor): the largest size, stepping down by 1 until the name fits two lines with every word
     whole (a word is split again at an em dash); at the least size it may take more lines. Under the least size only while a
     word is wider than the line, and never under the story's size (8055136060, item 1). The name stays whole.
   It also reads the story text's size on the page and checks it against the table. */
(function () {
  var D = window.PF_DATA, t = document.getElementById('s-title'), keep = t.textContent, out = [], bad = 0;
  var st = document.getElementById('stage'), vw = document.documentElement.clientWidth, vh = innerHeight;
  var upright = vh >= vw, big = Math.min(vw, vh) >= 700 && Math.max(vw, vh) >= 1000;
  var STORY_UP = [[785, 21], [749, 20], [713, 19], [677, 18], [600, 17]];
  var NAMES = { 16: [21, 18], 17: [21, 18], 18: [22, 19], 19: [23, 20], 20: [25, 21], 21: [26, 22] };
  var fs = 17, k;
  if (upright) { for (k = 0; k < STORY_UP.length; k++) if (vw >= STORY_UP[k][0]) { fs = STORY_UP[k][1]; break; } }
  else if (big) fs = 21;
  else if (Math.min(vw, vh) >= 600) fs = 16;
  var top = NAMES[fs][0], low = NAMES[fs][1];
  var sText = document.getElementById('s-text'), onPage = sText ? parseFloat(getComputedStyle(sText).fontSize) : 0;
  var lines = function () { var r = document.createRange(); r.selectNodeContents(t); return [].filter.call(r.getClientRects(), function (q) { return q.width > 0; }).length; };
  var meas = document.createElement('span'); meas.style.cssText = 'position:absolute;visibility:hidden;white-space:nowrap;left:-9999px;top:0';
  var widest = function () {
    var cs = getComputedStyle(t); meas.style.font = cs.font; meas.style.letterSpacing = cs.letterSpacing; t.parentNode.appendChild(meas);
    var most = 0; (t.textContent || '').split(/\s+/).forEach(function (w) { if (!w) return; w.split('\u2014').forEach(function (part, i) { var pc = i ? '\u2014' + part : part; if (!pc) return; meas.textContent = pc; most = Math.max(most, meas.getBoundingClientRect().width); }); });
    meas.remove(); return most;
  };
  Object.keys(D).forEach(function (id) {
    var n = D[id].title;
    t.textContent = n; window.PF_FST();
    var now = parseFloat(getComputedStyle(t).fontSize), l = lines(), set = t.style.fontSize, ok;
    t.style.fontSize = (now + 1) + 'px'; var lUp = lines(), brokeUp = widest() > t.clientWidth - 1; t.style.fontSize = set;
    var brokeNow = widest() > t.clientWidth - 1, last = Math.min(low, fs);
    if (now > low) ok = now <= top && l <= 2 && !brokeNow && (now === top || lUp > 2 || brokeUp);
    else if (now === low) ok = !brokeNow && (low === top || lUp > 2 || brokeUp);
    else ok = now >= last && brokeUp && (!brokeNow || now === last);   /* under the least size: only for a word too wide, down to the story's size */
    ok = ok && t.textContent === n;
    if (!ok) bad++;
    out.push({ id: id, len: n.length, now: now, l: l, ok: ok, under: now < low });
  });
  t.textContent = keep; window.PF_FST();
  var g = {}; out.forEach(function (o) { var key = 'now ' + o.now + ' px'; g[key] = (g[key] || 0) + 1; });
  Object.keys(g).sort().forEach(function (key) { console.log('T15N ' + key + ' : ' + g[key] + ' names'); });
  var long = out.filter(function (o) { return o.now === low && o.l > 2; }).map(function (o) { return o.id + ' ' + o.len + 'ch ' + o.l + ' lines'; });
  var under = out.filter(function (o) { return o.under; }).map(function (o) { return o.id + ' ' + o.now + 'px'; });
  console.log('T15N window ' + vw + 'x' + vh + ' (' + (upright ? 'upright' : 'sideways') + (big ? ', large' : '') + ') stage ' + st.clientWidth + 'x' + st.clientHeight +
    ' story table ' + fs + ' page ' + onPage + (onPage === fs ? ' ok' : ' STORY OFF') + ', names ' + top + ' to ' + low + ' | total ' + out.length +
    ', smallest ' + Math.min.apply(null, out.map(function (o) { return o.now; })) + ' px, at ' + low + ' px on more than two lines: ' + long.length + ' (' + long.join(', ') +
    '), under ' + low + ' for a word too wide: ' + under.length + (under.length ? ' (' + under.join(', ') + ')' : '') + ', names off the rule ' + bad);
  out.filter(function (o) { return !o.ok; }).forEach(function (o) { console.log('T15N OFF ' + o.id + ' ' + o.len + ' ch, now ' + o.now + ' px, ' + o.l + ' lines'); });
})();
