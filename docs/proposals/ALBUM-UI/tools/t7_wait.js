// Hint and Skip again, but each step waits for the page, not a fixed clock (review 25/12: on a slow test machine a
// flight of 340 ms can take seconds, so t6_hint's 0.6 s look and t7_skip's +250 ms look can come before the page has
// moved, on the page before round 17 too). Open with ?s=play&place=10&pick=8 (one piece left).
// T7WAIT=hint: Hint, then the last piece; waits for the finished painting, then checks 2.5 s later that the hint
// outline is gone. T7WAIT=skip: the last piece; waits for the finished screen to open, taps Skip, then waits for
// "Time played" and both buttons in the story box and Skip gone. Each wait is logged; over 12 s counts as a FAULT.
(function () {
  var $ = function (id) { return document.getElementById(id); }, mode = window.T7WAIT || 'skip', L = [];
  function until(test, max, then) { var t0 = performance.now(); (function poll() { var el = performance.now() - t0; if (test()) then(Math.round(el), true); else if (el > max) then(Math.round(el), false); else setTimeout(poll, 50); })(); }
  function hintAlpha() { var c = $('hintc'), d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data, n = 0; for (var i = 3; i < d.length; i += 4) if (d[i]) n++; return n; }
  function inBox(sel) { var e = document.querySelector(sel); if (!e) return false; var b = e.getBoundingClientRect(), h = $('s-body').getBoundingClientRect(); return +getComputedStyle(e).opacity > 0.9 && b.top >= h.top - 1 && b.bottom <= h.bottom + 1; }
  function opened() { return $('play').classList.contains('is-done') && $('story').classList.contains('ready'); }   /* the last piece placed: the play screen turns into the finished screen (is-done), the story is ready 900 ms later */
  function end(ok) { console.log('T7WAIT ' + mode + ' ' + L.join(' | ') + (ok ? '' : ' FAULT')); }
  setTimeout(function () {
    if (mode === 'hint') {
      $('b-hint').click(); L.push('hint px=' + hintAlpha());
      document.querySelector('#well .slot').click();
      until(function () { return $('play').classList.contains('is-done'); }, 12000, function (ms, ok) {
        L.push('finished painting after ' + ms + ' ms');
        if (!ok) { end(false); return; }
        setTimeout(function () { var n = hintAlpha(); L.push('2.5 s later hint px=' + n); end(n === 0); }, 2500);
      });
    } else {
      document.querySelector('#well .slot').click();
      until(opened, 12000, function (ms, ok) {
        L.push('finished screen open after ' + ms + ' ms, skip shown=' + !$('skip').hidden);
        if (!ok) { end(false); return; }
        setTimeout(function () {
          $('skip').click();
          until(function () { return inBox('.time') && inBox('#s-end [data-act="next"]') && inBox('.s-pair') && +getComputedStyle($('skip')).opacity < 0.1; }, 12000, function (ms2, ok2) {
            L.push('after Skip, time and both buttons in the box and Skip gone after ' + ms2 + ' ms');
            end(ok2);
          });
        }, 900);
      });
    }
  }, 900);
})();
