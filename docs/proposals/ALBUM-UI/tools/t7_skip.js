// Finished screen: Skip shows from the start, and a tap on Skip shows "Time played" and the three buttons at once.
// Open with ?s=play&place=10&pick=8 (one piece left); the script places it.
(function () {
  var L = [];
  function vis(sel) { var e = document.querySelector(sel); if (!e) return sel + '=MISSING'; var b = e.getBoundingClientRect(), h = document.getElementById('s-body').getBoundingClientRect(), cs = getComputedStyle(e); return Math.round(+cs.opacity * 100) / 100 + (b.top >= h.top - 1 && b.bottom <= h.bottom + 1 ? ' in view' : ' out of view'); }
  setTimeout(function () {
    document.querySelector('#well .slot').click();
    setTimeout(function () { var k = document.getElementById('skip'), b = k.getBoundingClientRect(); L.push('700ms: story=' + getComputedStyle(document.getElementById('story')).opacity.slice(0, 4) + ' skip opacity=' + getComputedStyle(k).opacity + ' ' + Math.round(b.width) + 'x' + Math.round(b.height) + ' buttons=' + getComputedStyle(document.querySelector('.story')).getPropertyValue('--x') + (document.getElementById('story').classList.contains('rev') ? 'shown' : 'hidden')); }, 700);
    setTimeout(function () {
      document.getElementById('skip').click();
      var t = performance.now();
      requestAnimationFrame(function () { requestAnimationFrame(function () { L.push('skip +2 frames: time ' + vis('.time') + ', Next painting ' + vis('#s-end [data-act="next"]') + ', pair ' + vis('.s-pair')); }); });
      setTimeout(function () { L.push('skip +250ms: time ' + vis('.time') + ', Next painting ' + vis('#s-end [data-act="next"]') + ', pair ' + vis('.s-pair') + ', skip ' + getComputedStyle(document.getElementById('skip')).opacity); console.log('T7SKIP ' + L.join(' | ')); }, 250);
    }, 1500);
  }, 900);
})();
