// Review intro note: Hint, then the last piece at once. The hint outline must not stay on the finished painting.
(function () {
  setTimeout(function () {
  var L = [];
  function hintAlpha() { var c = document.getElementById('hintc'), d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data, n = 0; for (var i = 3; i < d.length; i += 4) if (d[i]) n++; return n; }
  var left = document.querySelectorAll('#well .slot').length;
  L.push('left=' + left);
  document.getElementById('b-hint').click();
  L.push('hint px=' + hintAlpha());
  var s = document.querySelector('#well .slot'); s.click();
  setTimeout(function () { L.push('0.6s hint px=' + hintAlpha() + ' done=' + document.getElementById('play').classList.contains('is-done')); }, 600);
  setTimeout(function () { __seam('2.5s'); L.push('2.5s hint px=' + hintAlpha()); console.log('T6HINT ' + L.join(' | ')); }, 2500);
  }, 1500);
})();
