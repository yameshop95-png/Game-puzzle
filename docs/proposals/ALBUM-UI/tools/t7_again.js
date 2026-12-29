// After the whole painting is shown, "Play again" brings back the board as it was: no whole painting left over it.
// Open with ?s=done&reveal=1&pick=landscapes_1_13&pack=1.
(function () {
  setTimeout(function () {
    var f = document.getElementById('full'), L = ['finished: whole painting shown=' + !f.hidden];
    document.querySelector('#s-end [data-act="again"]').click();
    setTimeout(function () {
      var m = document.getElementById('mat'), b = document.getElementById('board').getBoundingClientRect();
      L.push('Play again: whole painting shown=' + !f.hidden + ' board opacity=' + getComputedStyle(m).opacity + ' board=' + Math.round(b.width) + 'x' + Math.round(b.height) + ' ' + document.getElementById('badge-say').textContent + ' tray pieces=' + document.querySelectorAll('#well .slot').length);
      console.log('T7AGAIN ' + L.join(' | '));
    }, 900);
  }, 2200);
})();
