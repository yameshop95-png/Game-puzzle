/* Round 15, part 5 (chat 24/12, 14:34, "Kiểu 3"): the PaperFox wordmark on the wooden plate is Berkshire Swash, 32 px
   where it fits, its ink (not its letter box) centred on the plate with at least 12% of the plate clear at each side.
   Part 6 (16:32): a small line "Jigsaw Puzzles" under it. Logs the faces in use, the sizes, the plate, the clear room
   left and right of each line's ink, and above and below the pair. Run on ?still=1. */
(function () {
  var wm = document.getElementById('wm'), r = wm.getBoundingClientRect(), k = (wm.dataset.ink || '').split(',').map(Number);
  var pct = function (v) { return Math.round(v / r.width * 100) + '%'; };
  var f1 = document.fonts && document.fonts.check ? document.fonts.check('400 32px "Berkshire Swash"') : 'n/a';
  var f2 = document.fonts && document.fonts.check ? document.fonts.check('700 9px Atkinson') : 'n/a';
  var even = function (a, b) { return Math.abs(a - b) <= 0.6; };
  console.log('T21MARK stage ' + document.getElementById('stage').clientWidth + 'x' + document.getElementById('stage').clientHeight +
    ' | plate ' + Math.round(r.width) + 'x' + Math.round(r.height) +
    ' | PaperFox face loaded=' + f1 + ' ' + k[0] + 'px, clear left ' + k[1] + ' right ' + k[2] + ' (' + pct(k[1]) + ' each), even=' + even(k[1], k[2]) + ', at least 12%=' + (k[1] / r.width >= .119 && k[2] / r.width >= .119) +
    ' | Jigsaw Puzzles face loaded=' + f2 + ' ' + k[3] + 'px, clear left ' + k[4] + ' right ' + k[5] + ', even=' + even(k[4], k[5]) + ', narrower than PaperFox=' + (k[4] > k[1]) +
    ' | pair clear above ' + k[6] + ' below ' + k[7] + ', even=' + even(k[6], k[7]));
})();
