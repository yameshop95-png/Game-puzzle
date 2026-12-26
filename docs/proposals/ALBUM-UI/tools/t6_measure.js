// Measured sizes (CSS px = dp) of the things the review compares with the contracts. Read-only.
(function () {
  function r(sel) { var e = document.querySelector(sel); if (!e) return sel + '=MISSING'; var b = e.getBoundingClientRect(); return sel + '=' + Math.round(b.width * 10) / 10 + 'x' + Math.round(b.height * 10) / 10; }
  var st = document.getElementById('stage').getBoundingClientRect();
  var L = ['screen=' + document.getElementById('stage').dataset.screen, 'stage=' + Math.round(st.width) + 'x' + Math.round(st.height)];
  (window.__sel || []).forEach(function (s) { L.push(r(s)); });
  console.log('T6SIZE ' + L.join(' | '));
})();
