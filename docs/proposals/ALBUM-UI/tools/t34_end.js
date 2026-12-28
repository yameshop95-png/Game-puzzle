/* The foot of the finished screen: for each painting from pick window.T34A to window.T34B - 1, opens the finished
   screen, waits for the end's own animation to be over, and checks, without scrolling:
   - a way on is in view: Skip is visible, or Time played and all three buttons are whole inside the panel;
   - nothing in view is under the fade (its opacity is 0 whenever the buttons are in view).
   Then it presses Skip if Skip is there, waits, and checks that the three buttons are whole and clear of the fade.
   Run on ?still=1&pick=landscapes_1_13&pack=1 with a wait of at least 3000 ms per painting. No "T34END" line = the run failed.
   Round 17 (review 25/12): it waits for the state, not for a fixed time: the finished screen on (data-screen "done"),
   its story panel ready and, when the story fits, its end shown; then 900 ms for the end's own rise. After Skip it waits
   for the panel to reach its foot. A state not reached in 12 s is a FAIL; the time each wait took is logged. */
(function () {
  var $ = function (i) { return document.getElementById(i); }, pk = $('pick'), a = window.T34A || 1, b = window.T34B || 6, out = [], bad = 0;
  function op(e) { return parseFloat(getComputedStyle(e).opacity); }
  function look() {
    var p = $('s-body').getBoundingClientRect(), f = document.querySelector('.s-fade'), fr = f.getBoundingClientRect(), fo = op(f);
    var els = [].slice.call($('s-end').querySelectorAll('button')), end = getComputedStyle($('s-end')).visibility === 'visible';
    var inside = els.filter(function (e) { var r = e.getBoundingClientRect(); return end && r.height > 0 && r.top >= p.top - 1 && r.bottom <= p.bottom + 1; }).length;
    var under = els.filter(function (e) { var r = e.getBoundingClientRect(); return end && fo > 0.05 && r.bottom > fr.top + 2 && r.top < p.bottom; }).length;
    var sb = $('s-body');
    return { n: els.length, inside: inside, under: under, fade: fo, skip: op($('skip')) > 0.5, left: Math.round(sb.scrollHeight - sb.clientHeight - sb.scrollTop) };
  }
  function say(x) { return x.inside + ' of ' + x.n + ' buttons whole, ' + x.under + ' under the fade (' + x.fade + '), Skip ' + (x.skip ? 'shown' : 'gone') + ', ' + x.left + ' px below'; }
  function until(test, max, then) { var t0 = performance.now(); (function poll() { var el = performance.now() - t0;
    if (test()) then(true, Math.round(el)); else if (el > max) then(false, Math.round(el)); else setTimeout(poll, 100); })(); }
  function opened() { var st = $('story'); return $('stage').dataset.screen === 'done' && st.classList.contains('ready') && (!st._fits || st.classList.contains('rev')); }
  function atFoot() { var sb = $('s-body'); return $('story').classList.contains('rev') && sb.scrollTop + sb.clientHeight >= sb.scrollHeight - 1; }
  function one(k) {
    if (k >= b) { console.log('T34END stage ' + $('stage').clientWidth + 'x' + $('stage').clientHeight + ' skin ' + $('stage').dataset.skin + ' faults=' + bad + ' | ' + out.join(' | ')); return; }
    pk.value = pk.options[k - 1].value; pk.dispatchEvent(new Event('change'));
    setTimeout(function () { var g = $('go'); g.value = 'done'; g.dispatchEvent(new Event('change')); }, 300);
    setTimeout(function () {
      until(opened, 12000, function (ok, ms) {
        if (!ok) { bad++; out.push(pk.value + ': finished screen not open after ' + ms + ' ms (screen ' + $('stage').dataset.screen + ') FAIL'); one(k + 1); return; }
        setTimeout(function () {
          var x = look(), all = x.inside === x.n, ok1 = (x.skip || all) && !(all && x.under);
          if (!x.skip) { if (!ok1) bad++; out.push(pk.value + ': open after ' + ms + ' ms; on opening ' + say(x) + (ok1 ? ' ok' : ' FAIL')); one(k + 1); return; }
          $('skip').click();
          until(atFoot, 12000, function (ok2a, ms2) {
            setTimeout(function () {
              var y = look(), ok2 = ok2a && y.inside === y.n && !y.under;
              if (!ok1 || !ok2) bad++;
              out.push(pk.value + ': open after ' + ms + ' ms; on opening ' + say(x) + (ok1 ? ' ok' : ' FAIL') + '; after Skip (at the foot after ' + ms2 + ' ms' + (ok2a ? '' : ', never') + ') ' + say(y) + (ok2 ? ' ok' : ' FAIL'));
              one(k + 1);
            }, 300);
          });
        }, 900);
      });
    }, 600);
  }
  setTimeout(function () { one(a); }, 300);
})();
