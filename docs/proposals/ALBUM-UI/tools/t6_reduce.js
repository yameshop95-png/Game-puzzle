// Review item 14 and the Reduce Motion case of the finish. Reduce Motion is emulated by overriding matchMedia
// (the page asks matchMedia every time, so the override takes effect at once).
(function () {
  var L = [], st = document.getElementById('stage');
  window.matchMedia = function (q) { return { matches: /prefers-reduced-motion/.test(q), media: q, addEventListener: function () {}, removeEventListener: function () {}, addListener: function () {}, removeListener: function () {} }; };
  function introOn() { return st.classList.contains('intro-0') || st.classList.contains('intro-1'); }
  L.push('reduce asked=' + matchMedia('(prefers-reduced-motion: reduce)').matches);
  document.getElementById('replay').click();           // "Mo buc ke": plays the opening once, on request
  setTimeout(function () { L.push('0.6s intro=' + introOn() + ' force=' + st.classList.contains('force')); }, 600);
  setTimeout(function () {
    L.push('7s intro=' + introOn() + ' force=' + st.classList.contains('force') + ' home=' + document.getElementById('h-title').textContent);
    document.querySelector('.cta').click();              // Continue: with Reduce Motion there is no last-piece flight
    L.push('continue at once=' + st.dataset.screen + ' fly=' + document.querySelectorAll('.lastfly').length);
  }, 7000);
  setTimeout(function () {
    var n = 0, iv = setInterval(function () {
      var s = document.querySelector('#well .slot');
      if (s) { s.click(); n++; }
      else { clearInterval(iv); setTimeout(function () { __seam('reduce: 450 ms after the last piece, placed=' + n); }, 450); setTimeout(function () { __seam('reduce: 1.5 s after'); L.push('story shown=' + (getComputedStyle(document.getElementById('story')).visibility) + ' end buttons hidden=' + document.getElementById('s-end').hidden); console.log('T6REDUCE ' + L.join(' | ')); }, 1500); }
    }, 420);
  }, 7600);
})();
