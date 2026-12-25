// Finished painting has no piece lines: run after seam5.js. window.__grid = 3|4|6 picks the grid from the view screen;
// without it the page is expected to be opened at ?s=done (4x4, finished as the page opens).
// Since round 18 the cut lines fade over the first 30% of the open (550 to about 770 ms after the finish, as PR #205), and
// this machine's page clock can run slow, so the "after" look waits for the whole painting to show (the lines are gone
// from that frame on), at most 6 s, and says how long it waited.
(function () {
  var n = window.__grid;
  function whenOpen(tag) { var t0 = performance.now(); (function poll() { var f = document.getElementById('full'), el = performance.now() - t0;
    if ((f && !f.hidden) || el > 6000) __seam(tag + ' (whole painting shown after ' + Math.round(el) + ' ms more' + (f && !f.hidden ? '' : ', NOT SHOWN') + ')'); else setTimeout(poll, 50); })(); }
  if (!n) { setTimeout(function () { whenOpen('4x4 opened finished'); }, 1500); return; }
  document.querySelector('[data-n="' + n + '"]').click();
  document.querySelector('[data-act="jigsaw"]').click();
  setTimeout(function () {
    var k = 0, iv = setInterval(function () {
      var s = document.querySelector('#well .slot');
      if (s) { s.click(); k++; }
      else { clearInterval(iv); setTimeout(function () { __seam(n + 'x' + n + ' placed=' + k + ', 200 ms after the last piece'); }, 200); setTimeout(function () { whenOpen(n + 'x' + n + ', 1.6 s after'); }, 1600); }
    }, 110);
  }, 900);
})();
