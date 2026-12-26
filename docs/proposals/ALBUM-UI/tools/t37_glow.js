/* Round 19 (chat 25/12: 19:03, 19:05, 20:06, 20:09, 20:30 and 20:49, "Tranh tự sáng", recorded on issue #2 in 8066432367,
   item 2; round 20 changes below): on the wall of a room (?s=wall,
   with or without &pack=1) one painting at a time lights up. For about 17 s this logs every painting picked and checks,
   once it has had time to light up: it is not played yet (not restored, not the game in progress) and is not the
   Masterpiece; no painting twice running; it is marked .glowing, its shade is off, its picture is not filtered and no
   other picture lies over it (true colours, as a restored painting: 20:30, "sáng như mấy bức free là dc"); a locked one
   has no veil and shows its lock, an open one has no lock; every other painting not played yet rests under its shade
   (.42 open, .22 locked over its .4 veil, its lock hidden); restored paintings and the one in progress have no shade; no
   other painting is marked; a tap at the lit painting's middle reaches it. A look taken while a fade is still running
   (this machine can be slow to start one) is taken again 0.9 s later and only that one counts. Picks are counted by the
   page (#hang data-glow-n), so the same painting picked twice running is seen (review 8066124983, PR208F-06). At the
   end it taps an open painting and checks that nothing is picked in the 6.5 s after, longer than one turn (about 5.8 s).
   window.T37RM = 1 emulates Reduce Motion and builds the wall again: one painting is lit at once (within 0.6 s, no wait
   for an entrance: PR208F-07) and stays lit. window.T37LEFT = n first marks all but n paintings of the room restored (0:
   none left, nothing lights up and nothing is darker). */
(function () {
  var q = function (s) { return document.querySelector(s); }, out = [], picks = [], faults = [], t0 = performance.now();
  if (window.T37RM) window.matchMedia = function (m) { return { matches: /prefers-reduced-motion/.test(m), media: m, addEventListener: function () {}, removeEventListener: function () {}, addListener: function () {}, removeListener: function () {} }; };
  var stage = q('#stage'), rmAt = null;
  if (window.T37RM) { rmAt = performance.now(); PF_GLOW.wall(); }
  if (window.T37LEFT != null) {
    var ids = [].map.call(document.querySelectorAll('#hang .wt[data-id]:not(.mp)'), function (t) { return t.dataset.id; }).filter(function (id) { return id !== PF_GLOW.now() && !PF_GLOW.solved.has(id); });
    ids.slice(window.T37LEFT).forEach(function (id) { PF_GLOW.solved.add(id); });
    PF_GLOW.wall();
  }
  var ms = function () { return Math.round(performance.now() - t0); };
  var op = function (sel, el) { var e = el.querySelector(sel); return e ? +getComputedStyle(e).opacity : null; };
  var check = function (tag, again) {
    if (PF_GLOW.screen() !== 'wall') return tag + ' skipped: off the wall by then';
    var h = q('#hang'), id = again || h.dataset.glow;
    if (!id) return tag + ' none';
    var t = q('#hang .wt[data-id="' + id + '"]'), r = t.getBoundingClientRect();
    var kind = t.classList.contains('mp') ? 'masterpiece' : t.classList.contains('lit') ? 'open' : 'locked';
    var art = t.querySelector('img.art'), fil = art ? getComputedStyle(art).filter : 'none';
    var sh = op('.shade', t), veil = op('.veil', t), lock = op('.lockdisc.wlock', t);
    var running = [].some.call(t.querySelectorAll('.shade,.veil,.lockdisc.wlock'), function (e) { return e.getAnimations && e.getAnimations().length; });
    var off = sh > .02 || (kind === 'locked' && (veil > .02 || !(lock > .98)));
    if (off && !again) { setTimeout(function () { out.push(check('again(' + (running ? 'fade was running' : 'no fade running') + ')@' + ms() + ' for', id)); }, 900);
      return tag + ' ' + id + ' (' + kind + ') not lit yet: shade ' + sh + ', veil ' + veil + ', lock ' + lock + (running ? ', its fade is running' : ', no fade running') + ', looked at again in 0.9 s'; }
    var mid = document.elementFromPoint((r.left + r.right) / 2, (r.top + r.bottom) / 2), hit = mid && mid.closest('.wt') === t;
    if (PF_GLOW.solved.has(id) || id === PF_GLOW.now()) faults.push(id + ' is played');
    if (kind === 'masterpiece') faults.push(id + ' the Masterpiece was picked');
    if (!t.classList.contains('glowing')) faults.push(id + ' not marked');
    if (sh > .02) faults.push(id + ' shade ' + sh);
    if (fil !== 'none') faults.push(id + ' picture filtered ' + fil);
    if (t.querySelector('img:not(.art):not(.nowleaf)') && !t.querySelector('.seal')) faults.push(id + ' has a picture laid over it');
    if (kind === 'locked' && veil > .02) faults.push(id + ' locked veil in its turn ' + veil);
    if (kind === 'locked' && !(lock > .98)) faults.push(id + ' lock ' + lock);
    if (kind !== 'locked' && lock != null) faults.push(id + ' ' + kind + ' has a lock');
    if (!hit) faults.push(id + ' tap at its middle reaches ' + (mid ? (mid.className || mid.tagName) : 'nothing'));
    var others = 0, bad = [];
    [].forEach.call(document.querySelectorAll('#hang .wt[data-id]'), function (o) { if (o === t) return; others++;
      var oid = o.dataset.id, played = PF_GLOW.solved.has(oid) || oid === PF_GLOW.now();
      if (o.classList.contains('glowing')) bad.push(oid + ' marked');
      if (o.classList.contains('mp')) { if (o.querySelector('.shade')) bad.push(oid + ' masterpiece has a shade'); return; }
      var s2 = op('.shade', o), want = played ? 0 : o.classList.contains('dim') ? .22 : .42;
      if (Math.abs(s2 - want) > .02) bad.push(oid + (played ? ' played' : '') + ' shade ' + s2);
      if (o.classList.contains('dim')) { var v = op('.veil', o), l = op('.lockdisc.wlock', o); if (Math.abs(v - .4) > .02 || l > .02) bad.push(oid + ' veil ' + v.toFixed(2) + ' lock ' + l); } });
    if (bad.length) faults.push(id + ': others ' + bad.join(', '));
    return tag + ' ' + id + ' (' + kind + ', shade ' + sh + ', veil ' + veil + ', lock ' + lock + ', picture ' + (fil === 'none' ? 'plain' : fil) + ', ' + (others - bad.length) + ' of ' + others + ' others as they should be) tap reaches painting=' + hit;
  };
  var count = function () { var h = q('#hang'); return h ? +h.dataset.glowN || 0 : 0; };
  var lastN = count(), settle = 0, first = null, firstRM = null;
  var poll = setInterval(function () {
    var n = count(); if (n === lastN) return;
    var id = q('#hang').dataset.glow || null;
    if (n > lastN + 1) faults.push((n - lastN) + ' picks within 80 ms');
    lastN = n; picks.push(id); if (id && first == null) { first = ms(); if (rmAt != null) firstRM = Math.round(performance.now() - rmAt); }
    settle = setTimeout(function () { out.push(check('rest@' + ms())); }, 2400);
  }, 80);
  var end = window.T37RM || window.T37LEFT != null ? 9000 : 17000;
  setTimeout(function () {
    clearInterval(poll); clearTimeout(settle);
    var runs = 0; for (var i = 1; i < picks.length; i++) if (picks[i] && picks[i] === picks[i - 1]) runs++;
    if (runs) faults.push('twice running ' + runs);
    if (window.T37RM && picks.filter(Boolean).length > 1) faults.push('moved with Reduce Motion');
    if (window.T37RM && !(firstRM != null && firstRM <= 600)) faults.push('Reduce Motion: first lit ' + (firstRM == null ? 'never' : firstRM + ' ms') + ' after the wall');
    if (window.T37LEFT === 0) { if (picks.filter(Boolean).length) faults.push('lit with none left'); var dark = document.querySelectorAll('#hang .wt.fresh').length; if (dark) faults.push(dark + ' paintings dark with none left'); }
    var lit = q('#hang').dataset.glow, litN = count(), open = [].filter.call(document.querySelectorAll('#hang .wt.lit[data-id]'), function () { return true; })[0], opened = null;
    if (open) { open.click(); opened = open.dataset.id; }
    setTimeout(function () {
      var after = q('#hang') ? q('#hang').dataset.glow : null, afterN = count();
      if (afterN !== litN || after !== lit) faults.push((afterN - litN) + ' picked off the wall (' + after + ')');
      if (opened && !window.T37RM && window.T37LEFT == null && document.querySelector('#hang .wt.glowing')) faults.push('a painting still lit off the wall');   /* with Reduce Motion or one left the lit one is still and stays so */
      console.log('T37GLOW stage ' + stage.clientWidth + 'x' + stage.clientHeight + ' pack=' + !!PF_GLOW.pack() + ' reduce=' + !!window.T37RM + (window.T37LEFT != null ? ' left=' + window.T37LEFT : '') +
        ' | first at ' + (first == null ? 'never' : first + ' ms') + (firstRM != null ? ' (' + firstRM + ' ms after the wall was built again)' : '') + ' | picks ' + picks.filter(Boolean).length + ': ' + picks.join(', ') +
        ' | ' + out.join(' | ') + ' | tapped ' + opened + ' -> screen ' + PF_GLOW.screen() + ', picks after 6.5 s ' + (afterN - litN) +
        ' | faults=' + faults.length + (faults.length ? ' ' + faults.join('; ') : ''));
    }, 6500);
  }, end);
})();
