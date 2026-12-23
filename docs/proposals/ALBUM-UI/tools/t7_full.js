// Answer 4 (chat, 23 Dec): at 100% the finished screen shows the whole painting, not the square board.
// Open with ?s=play&place=10&pick=N (one piece left); the script places it.
// It checks that the square opens out from exactly where the board was, and ends on the whole print, uncut.
// window.__mode = 'freeze' stops the opening at its first frame, 'board' shows the square board instead (for a pixel compare).
(function () {
  var L = [], mode = window.__mode || '';
  function R(el) { var b = el.getBoundingClientRect(); return [b.left, b.top, b.width, b.height]; }
  function f1(a) { return a.map(function (v) { return Math.round(v * 10) / 10; }).join(','); }
  function near(a, b, t) { for (var i = 0; i < 4; i++) if (Math.abs(a[i] - b[i]) > t) return false; return true; }
  setTimeout(function () {
    var f = document.getElementById('full'), im = document.getElementById('full-img'), board = document.getElementById('board');
    document.querySelector('#well .slot').click();
    setTimeout(function () { L.push('300ms full shown=' + !f.hidden); }, 300);
    var t0 = performance.now(), iv = setInterval(function () {
      if (f.hidden && performance.now() - t0 < 3000) return;
      clearInterval(iv);
      var an = f.getAnimations().concat(im.getAnimations());
      L.push('opened ' + Math.round(performance.now() - t0) + 'ms after the last tap, shown=' + !f.hidden + ' animations=' + an.length);
      if (!an.length) return;
      an.forEach(function (a) { a.pause(); a.currentTime = 0; });
      var c = f.dataset.crop.split(',').map(Number), w = R(f), i = R(im), b = R(board);
      var cut = [i[0] + c[0] * i[2], i[1] + c[1] * i[3], (c[2] - c[0]) * i[2], (c[3] - c[1]) * i[3]];
      L.push('first frame: window=' + f1(w) + ' board=' + f1(b) + ' same=' + near(w, b, 1) + '; cut of the print=' + f1(cut) + ' same as board=' + near(cut, b, 1));
      if (mode === 'freeze') { console.log('T7FULL ' + L.join(' | ')); return; }
      if (mode === 'board') { an.forEach(function (a) { a.cancel(); }); f.hidden = true; document.getElementById('mat').style.opacity = 1; console.log('T7FULL ' + L.join(' | ')); return; }
      an.forEach(function (a) { a.play(); });
    }, 8);
    if (mode) return;
    setTimeout(function () {
      var w = R(f), i = R(im), st = R(document.getElementById('story')), pl = R(document.getElementById('play'));
      var arImg = im.naturalWidth / im.naturalHeight, arWin = w[2] / w[3];
      L.push('2s: whole print in view=' + near(w, i, 0.6) + ' window=' + f1(w) + ' print ' + im.naturalWidth + 'x' + im.naturalHeight + ' shape ' + arImg.toFixed(3) + ' window shape ' + arWin.toFixed(3) +
        ' above story=' + (w[1] + w[3] <= st[1]) + ' inside screen=' + (w[0] >= pl[0] && w[0] + w[2] <= pl[0] + pl[2]) + ' mat opacity=' + getComputedStyle(document.getElementById('mat')).opacity);
      console.log('T7FULL ' + L.join(' | '));
    }, 2600);
  }, 900);
})();
