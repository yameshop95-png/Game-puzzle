/* Round 15 (chat 24/12, 10:43 and 11:27): the finished screen has no name block and no buttons at the top; the whole
   print is bigger, at the top of the frame, full width where the height allows, above the story panel. The name shows
   only in the story panel, whole: 21 px shrinking to 18 px to fit two lines, else 18 px wrapped (the same rule as
   PR #205). Logs the reading room (the scroller, which since 24/12 13:32 starts with the head: No. line, name,
   artist and badge scroll with the story). Set window.T15LONG = 1 to put the longest name
   of the collection on the painting first. Run on ?still=1&pick=N&pack=1 (it turns to the finished screen with the
   draft's own screen picker). */
(function () {
  var $ = function (id) { return document.getElementById(id); }, D = window.PF_DATA, stg = $('stage'), pk = $('pick');
  var id = pk.value, name = D[id].title;
  if (window.T15LONG) { var L = Object.keys(D).sort(function (a, b) { return D[b].title.length - D[a].title.length; })[0]; name = D[L].title; D[id].title = name;
    var other = [].map.call(pk.options, function (o) { return o.value; }).filter(function (v) { return v !== id; })[0];
    pk.value = other; pk.dispatchEvent(new Event('change')); setTimeout(function () { pk.value = id; pk.dispatchEvent(new Event('change')); }, 300); }
  setTimeout(function () { var g = $('go'); g.value = 'done'; g.dispatchEvent(new Event('change')); }, window.T15LONG ? 2600 : 600);
  /* review 25/12: on the slow test machine the opening of the finished screen can stand at 0 ms for seconds (the story
     panel 40 px low, the play screen's name block not yet faded), so the look waits for the screen, at most 12 s more,
     and logs how long it waited; a screen still not open then is reported as it stands, with FAULT. */
  function settled() { var top = $('p-title'), cs = getComputedStyle(top); return stg.dataset.screen === 'done' && $('story').classList.contains('ready') && (cs.visibility === 'hidden' || +cs.opacity === 0) && !document.getAnimations().some(function (a) { return a.playState === 'running' && a.currentTime === 0; }); }
  function waitThen(f) { var t0 = performance.now(); (function poll() { var el = performance.now() - t0; if (settled() || el > 12000) f(Math.round(el), settled()); else setTimeout(poll, 100); })(); }
  setTimeout(function () { waitThen(function (waited, ok) {
    var R = function (el) { var r = el.getBoundingClientRect(); return { l: r.left, t: r.top, r: r.right, b: r.bottom, w: r.width, h: r.height }; };
    var apart = function (a, b) { return a.r <= b.l || a.l >= b.r || a.b <= b.t || a.t >= b.b; };
    var full = $('full'), pic = R(full && !full.hidden ? full : $('mat')), sto = R($('story')), mv = getComputedStyle($('p-menu')).visibility;
    var ti = $('s-title'), top = $('p-title'), tv = getComputedStyle(top).visibility, op = getComputedStyle(top).opacity;
    var lines = (function () { var r = document.createRange(); r.selectNodeContents(ti); return [].filter.call(r.getClientRects(), function (q) { return q.width > 0; }).length; })();
    var st0 = stg.getBoundingClientRect();
    console.log('T15 stage ' + stg.clientWidth + 'x' + stg.clientHeight + ' ' + id + ' (' + name.length + ' ch) screen=' + stg.dataset.screen +
      ' | top name block ' + (tv === 'hidden' || +op === 0 ? 'gone' : 'SHOWN') +
      ' | painting ' + Math.round(pic.w) + 'x' + Math.round(pic.h) + ' at y ' + Math.round(pic.t - st0.top) + ', slot ' + Math.round(window.PF_G().dW) + 'x' + Math.round(window.PF_G().dH) + ' full width=' + (window.PF_G().dW >= window.PF_G().w - .5) + ', above story=' + (pic.b <= sto.t) + ' | top buttons ' + (mv === 'hidden' ? 'none' : 'SHOWN') +
      ' | story panel ' + Math.round(sto.h) + ' high at y ' + Math.round(sto.t - st0.top) + ', reading room ' + $('s-body').clientHeight + ' (the head, ' + document.querySelector('.s-head').offsetHeight + ' high, scrolls with the story)' +
      ' | story name ' + parseFloat(getComputedStyle(ti).fontSize) + 'px, ' + lines + ' lines' + (ti.dataset.lines21 ? ' (' + ti.dataset.lines21 + ' at 21px)' : '') + ', whole=' + (ti.textContent === name) + ', ellipsis=' + (getComputedStyle(ti).textOverflow === 'ellipsis') + ' | looked ' + waited + ' ms after the first look' + (ok ? '' : ', screen still not open FAULT'));
  }); }, window.T15LONG ? 6200 : 4200);
})();
