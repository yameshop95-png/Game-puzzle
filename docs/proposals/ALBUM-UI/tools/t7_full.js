// Answer 4 (chat, 23 Dec): at 100% the finished screen shows the whole painting, not the square board.
// Open with ?s=play&place=10&pick=N (one piece left); the script places it.
// It checks that the square opens out from exactly where the board was, and ends on the whole print, uncut.
// Since round 18 the open runs on one clock as PR #205 (no Web Animation): the script holds it at its first widening
// frame (window.PF_HOLD_OPEN = 0) to measure that frame, then lets it go. window.__mode = 'freeze' keeps it held.
// The whole painting first shows about 770 ms after the finish (550 ms, then 30% of the open), so the script waits up to
// 6 s for it on this slow machine and looks at the end 1.4 s after it showed.
(function () {
  var L = [], mode = window.__mode || '';
  function R(el) { var b = el.getBoundingClientRect(); return [b.left, b.top, b.width, b.height]; }
  function f1(a) { return a.map(function (v) { return Math.round(v * 10) / 10; }).join(','); }
  function near(a, b, t) { for (var i = 0; i < 4; i++) if (Math.abs(a[i] - b[i]) > t) return false; return true; }
  setTimeout(function () {
    var f = document.getElementById('full'), im = document.getElementById('full-img'), board = document.getElementById('board');
    window.PF_HOLD_OPEN = 0;
    document.querySelector('#well .slot').click();
    setTimeout(function () { L.push('300ms full shown=' + !f.hidden); }, 300);
    var t0 = performance.now(), iv = setInterval(function () {
      if (f.hidden && performance.now() - t0 < 6000) return;
      clearInterval(iv);
      L.push('opened ' + Math.round(performance.now() - t0) + 'ms after the last tap, shown=' + !f.hidden + ' animations=' + f.getAnimations().concat(im.getAnimations()).length);
      if (!f.hidden) {
        var c = f.dataset.crop.split(',').map(Number), w = R(f), i = R(im), b = R(board);
        var cut = [i[0] + c[0] * i[2], i[1] + c[1] * i[3], (c[2] - c[0]) * i[2], (c[3] - c[1]) * i[3]];
        L.push('first frame: window=' + f1(w) + ' board=' + f1(b) + ' same=' + near(w, b, 1) + '; cut of the print=' + f1(cut) + ' same as board=' + near(cut, b, 1));
      }
      if (mode === 'freeze') { console.log('T7FULL ' + L.join(' | ')); return; }
      delete window.PF_HOLD_OPEN;
      if (!mode) setTimeout(last, 1400);
    }, 8);
    if (mode) return;
    function last() {
      var w = R(f), i = R(im), st = R(document.getElementById('story')), pl = R(document.getElementById('play'));
      var arImg = im.naturalWidth / im.naturalHeight, arWin = w[2] / w[3];
      L.push('end: whole print in view=' + near(w, i, 0.6) + ' window=' + f1(w) + ' print ' + im.naturalWidth + 'x' + im.naturalHeight + ' shape ' + arImg.toFixed(3) + ' window shape ' + arWin.toFixed(3) +
        ' above story=' + (w[1] + w[3] <= st[1]) + ' inside screen=' + (w[0] >= pl[0] && w[0] + w[2] <= pl[0] + pl[2]) + ' mat opacity=' + getComputedStyle(document.getElementById('mat')).opacity);
      console.log('T7FULL ' + L.join(' | '));
    }
  }, 900);
})();
