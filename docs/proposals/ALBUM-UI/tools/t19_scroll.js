/* Round 15, part 4 (chat 24/12, 13:32): on the finished screen the head of the story panel (No. line, name, artist,
   the 16/16 badge) is the start of the scrolling story, for short and long names. Checks, on ?still=1&pick=N&pack=1:
   at open the head is whole at the top and the badge sits 10 from the inner line at the top and right; scrolled, the
   head and the badge move up with the words by the same amount and are cut at the inner line (the scroller's edge),
   never over the painting and never over a word; Skip shows Time played and the three buttons whole at once; scrolled
   back, all is as at open. A story that fits whole, head included, gets no run-out and shows its end by itself (then
   the check scrolls to the foot instead of pressing Skip). window.T19FLY = 1 scrolls during the badge's flight and checks where it lands.
   window.T15LONG = 1 puts the longest name first. window.T19SHOT = 'open' | 'mid' | 'skip' leaves that state for a
   picture and logs nothing else. */
(function () {
  var $ = function (id) { return document.getElementById(id); }, D = window.PF_DATA, stg = $('stage'), pk = $('pick');
  var id = pk.value, name = D[id].title, pre = window.T15LONG ? 2600 : 600;
  if (window.T15LONG) { var L = Object.keys(D).sort(function (a, b) { return D[b].title.length - D[a].title.length; })[0]; name = D[L].title; D[id].title = name;
    var other = [].map.call(pk.options, function (o) { return o.value; }).filter(function (v) { return v !== id; })[0];
    pk.value = other; pk.dispatchEvent(new Event('change')); setTimeout(function () { pk.value = id; pk.dispatchEvent(new Event('change')); }, 300); }
  setTimeout(function () { var g = $('go'); g.value = 'done'; g.dispatchEvent(new Event('change')); }, pre);
  var sb = function () { return $('s-body'); }, R = function (el) { var r = el.getBoundingClientRect(); return { l: r.left, t: r.top, r: r.right, b: r.bottom, w: r.width, h: r.height }; };
  var cut = function (a, b) { return !(a.r <= b.l || a.l >= b.r || a.b <= b.t || a.t >= b.b); };
  var seal = function () { var cp = $('s-badge'), fl = $('badge'), el = cp.hidden ? fl : cp, r = R(el), k = r.h / 92; return { el: el.id, l: r.l + 14 * k, t: r.t + 14 * k, r: r.r - 14 * k, b: r.b - 14 * k }; };
  var words = function () { var out = []; ['s-eyebrow', 's-title', 's-by', 's-text'].forEach(function (i) { var rg = document.createRange(); rg.selectNodeContents($(i)); [].forEach.call(rg.getClientRects(), function (q) { if (q.width > 0) out.push({ l: q.left, t: q.top, r: q.right, b: q.bottom }); }); }); return out; };
  var pic = function () { var f = $('full'); return R(f && !f.hidden ? f : $('mat')); };
  var M = function (tag) {
    var b = R(sb()), s = seal(), p = pic(), vis = { l: s.l, r: s.r, t: Math.max(s.t, b.t), b: s.b };
    var hit = s.b <= b.t ? 0 : words().filter(function (w) { return w.b > b.t && w.t < b.b && cut(w, vis); }).length;
    var ti = R($('s-title')), fl = $('badge');
    return tag + ' scroll ' + Math.round(sb().scrollTop) + ' badge(' + s.el + ') gap top ' + (s.t - b.t).toFixed(1) + ' right ' + (b.r - s.r).toFixed(1) +
      ' seen ' + Math.max(0, Math.round(s.b - Math.max(s.t, b.t))) + ' of 64 | name top ' + (ti.t - b.t).toFixed(1) + ' | over painting=' + (s.b > b.t && vis.t < p.b) + ' over words=' + hit +
      (s.el === 'badge' ? ' flying clip=' + (fl.style.clipPath || 'none') : '');
  };
  var log = function (t) { console.log('T19 stage ' + stg.clientWidth + 'x' + stg.clientHeight + ' ' + id + ' (' + name.length + ' ch) ' + t); };
  if (window.T19FLY) {
    setTimeout(function () { sb().scrollTop = 40; }, pre + 200);
    setTimeout(function () { sb().scrollTop = 90; }, pre + 450);
    setTimeout(function () { log('FLY ' + M('600ms')); }, pre + 600);
    setTimeout(function () { log('FLY ' + M('1300ms')); }, pre + 1300);
    setTimeout(function () { log('FLY ' + M('3200ms docked')); sb().scrollTop = 0; }, pre + 3200);
    setTimeout(function () { log('FLY ' + M('back')); }, pre + 3500);
    return;
  }
  var at = pre + 3300, sh = window.T19SHOT;
  setTimeout(function () {
    var e = sb(), max = e.scrollHeight - e.clientHeight, room = e.clientHeight, head = document.querySelector('.s-head').offsetHeight;
    if (sh) { if (sh === 'mid') e.scrollTop = Math.max(0, Math.min(max - 20, Math.round(head * .7)));   /* short of the foot, so the end does not show yet */ if (sh === 'skip') $('skip').click(); return; }
    var self = $('story').classList.contains('rev');   /* a story that fits whole shows its end by itself, no Skip, no run-out */
    var out = ['open ' + M('open') + ' | panel room ' + room + ', head ' + head + ', can scroll ' + max + (self ? ', fits whole: end shown by itself, Skip gone=' + (getComputedStyle($('skip')).opacity === '0') : '')];
    e.scrollTop = Math.min(max, 90);
    setTimeout(function () {
      out.push(M('mid'));
      if (self) sb().scrollTop = sb().scrollHeight; else $('skip').click();
      setTimeout(function () {
        var b = R(sb()), en = R($('s-end')), bt = [].slice.call($('s-end').querySelectorAll('button')).map(R), tm = R(document.querySelector('#s-end .time'));
        var inside = function (q) { return q.t >= b.t - .5 && q.b <= b.b + .5; };
        out.push((self ? 'end (scrolled) ' : 'skip ') + M('') + ' | end whole=' + inside(en) + ' time seen=' + inside(tm) + ' buttons ' + bt.filter(inside).length + '/3');
        sb().scrollTop = 0;
        setTimeout(function () { out.push(M('back')); log(out.join(' || ')); }, 250);
      }, 450);
    }, 200);
  }, at);
})();
