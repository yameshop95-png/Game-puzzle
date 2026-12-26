/* Review 25/12, the painting-swap fault: the picker (or Swap painting) waited for the new home picture, then sent the
   page home, even if the player had moved on meanwhile, so a finished or play screen was covered by home. Run with
   the new home picture held back by the test server (t36run.sh: splsrv.py ... '' '/img/h-landmarks_1_02' 4; the page opens on pick=1, landscapes_1_13).
   window.T36 picks what the player does 700 ms after the swap: 'play' or 'done' (the draft's screen picker), 'cta'
   (Continue on home), 'stay' (nothing). At 6.5 s it logs the screen; then, for the cases that moved on, it goes home
   with the screen picker and logs whether the home puzzle was built again for the new painting. */
(function () {
  var $ = function (id) { return document.getElementById(id); }, stg = $('stage'), pk = $('pick'), what = window.T36 || 'stay', want = 'landmarks_1_02';
  var mark = function () { var c = $('puz').firstElementChild; if (c) c.setAttribute('data-zz', 'old'); };
  var fresh = function () { var c = $('puz').firstElementChild; return !!c && !c.hasAttribute('data-zz'); };
  var L = ['case ' + what];
  pk.value = want; pk.dispatchEvent(new Event('change'));
  setTimeout(function () {
    mark();
    if (what === 'play' || what === 'done') { var g = $('go'); g.value = what; g.dispatchEvent(new Event('change')); }
    else if (what === 'cta') document.querySelector('#home .cta').click();
  }, 700);
  setTimeout(function () {
    var sc = stg.dataset.screen, expect = what === 'cta' ? 'play' : what === 'stay' ? 'home' : what;
    L.push('at 6.5 s screen=' + sc + ' (expected ' + expect + ')' + (sc === expect ? '' : ' FAULT'));
    L.push('play name=' + ($('p-name').textContent === window.PF_DATA[want].title.slice(0, 20) || $('p-name').textContent.indexOf(window.PF_DATA[want].title.slice(0, 20)) === 0));
    if (what === 'stay') { L.push('home puzzle built again=' + fresh() + (fresh() ? '' : ' FAULT')); console.log('T36 ' + L.join(' | ')); return; }
    var g = $('go'); g.value = 'home'; g.dispatchEvent(new Event('change'));
    setTimeout(function () {
      L.push('back home: screen=' + stg.dataset.screen + ', home puzzle built again for the new painting=' + fresh() + (fresh() ? '' : ' FAULT') + ', label=' + ($('h-title').textContent.slice(0, 24)));
      console.log('T36 ' + L.join(' | '));
    }, 900);
  }, 6500);
})();
