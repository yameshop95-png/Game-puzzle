/* Round 11 check: knobs follow PLAY-1 §2.5 (u = sqrt(cellW x cellH); knob depth .20u on every side), so a rectangular
   cell has knobs of one size on all four sides instead of stretching with each axis. Draws one all-knobs-out piece of
   the board's cell with the draft's own outline (window.PF_PIECE) and measures how far each knob reaches.
   Run on ?s=play&pick=N&pack=1 (4 x 4). */
(function () {
  setTimeout(function () {
    var b = document.getElementById('board'), n = 4, s = b.offsetWidth / n, sy = b.offsetHeight / n, u = Math.sqrt(s * sy);
    var pad = 40, W = Math.ceil(s + 2 * pad), H = Math.ceil(sy + 2 * pad), c = document.createElement('canvas'); c.width = W; c.height = H;
    var g = c.getContext('2d'); g.translate(pad, pad); window.PF_PIECE(g, s, { t: 1, r: 1, b: 1, l: 1 }, sy); g.fillStyle = '#000'; g.fill();
    var d = g.getImageData(0, 0, W, H).data, x0 = W, y0 = H, x1 = 0, y1 = 0;
    for (var y = 0; y < H; y++) for (var x = 0; x < W; x++) if (d[(y * W + x) * 4 + 3] > 127) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    var T = pad - y0, R = x1 + 1 - (pad + s), B = y1 + 1 - (pad + sy), L = pad - x0, all = [T, R, B, L];
    var spread = Math.max.apply(null, all) - Math.min.apply(null, all);
    console.log('T10KNOB board=' + b.offsetWidth + 'x' + b.offsetHeight + ' cell=' + s.toFixed(1) + 'x' + sy.toFixed(1) + ' u=' + u.toFixed(1) +
      ' | knob reach top=' + T.toFixed(1) + ' right=' + R.toFixed(1) + ' bottom=' + B.toFixed(1) + ' left=' + L.toFixed(1) +
      ' | 0.20u=' + (0.2 * u).toFixed(1) + ' same on all sides=' + (spread <= 1.5) + ' | stretched per axis would be top/bottom ' + (0.2 * sy).toFixed(1) + ', left/right ' + (0.2 * s).toFixed(1));
  }, 900);
})();
