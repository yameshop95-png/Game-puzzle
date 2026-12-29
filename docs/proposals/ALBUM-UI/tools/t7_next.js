// "Next painting" on the finished screen. Open with ?s=done&reveal=1&pick=N (add &pack=1 for a player who bought the pack).
//   pick=8 without the pack: the next print is not bought -> the Store note, the screen stays
//   pick=8 with the pack:    the next print opens on its own page (title, Grid size, Jigsaw)
//   pick=space_1_25 with the pack:   space_1_25 is the last of its theme -> no rule yet, back to the room
(function () {
  var st = document.getElementById('stage');
  setTimeout(function () {
    var b = document.querySelector('#s-end [data-act="next"]'), L = ['button shown=' + (b.getBoundingClientRect().height > 0)];
    b.click();
    setTimeout(function () {
      L.push('screen=' + st.dataset.screen + ' view title=' + (document.getElementById('v-title').textContent || '').slice(0, 40) + ' toast=' + ((document.getElementById('toast') || {}).textContent || '').slice(0, 70));
      console.log('T7NEXT ' + L.join(' | '));
    }, 900);
  }, 2200);
})();
