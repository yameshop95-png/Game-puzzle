// Finished painting has no piece lines: run after seam5.js. window.__grid = 3|4|6 picks the grid from the view screen;
// without it the page is expected to be opened at ?s=done (4x4, finished at once).
(function () {
  var n = window.__grid;
  if (!n) { setTimeout(function () { __seam('4x4 opened finished'); }, 1500); return; }
  document.querySelector('[data-n="' + n + '"]').click();
  document.querySelector('[data-act="jigsaw"]').click();
  setTimeout(function () {
    var k = 0, iv = setInterval(function () {
      var s = document.querySelector('#well .slot');
      if (s) { s.click(); k++; }
      else { clearInterval(iv); setTimeout(function () { __seam(n + 'x' + n + ' placed=' + k + ', 200 ms after the last piece'); }, 200); setTimeout(function () { __seam(n + 'x' + n + ', 1.6 s after'); }, 1600); }
    }, 110);
  }, 900);
})();
