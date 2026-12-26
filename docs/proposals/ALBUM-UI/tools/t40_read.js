/* Round 22 (the user's test rig, 26/12, fault 1): on the finished screen, Time played and the three buttons come once the
   story has been read, at every size, also where the words alone would have fitted the panel; Skip shows from the start
   while they are not there. Reads the story to its end as a finger would (the panel scrolled to the bottom, six times,
   250 ms apart; the end then gets up to 6 s on the busy test machine) and logs the room it had to scroll at the start, whether Skip was there at the start, and whether the end
   came; FAULT when it did not, or when neither the end nor Skip was there at the start. Run on ?s=done&pick=N&pack=1. */
(function () {
  var $ = function (id) { return document.getElementById(id); };
  var seen = function (e) { var c = getComputedStyle(e); return c.display !== 'none' && c.visibility !== 'hidden' && +c.opacity > .05; };
  /* on the busy test machine the opening of the finished screen can stand at 0 ms for seconds, and a scroll then does
     nothing; the reader starts once the screen has opened (the test t15_done waits the same way: story panel ready and
     shown, the play screen's name block gone, no animation standing at 0 ms), at most 12 s more, as a person reads once
     they see the story */
  function settled() { var st = $('story'), top = getComputedStyle($('p-title')); return $('stage').dataset.screen === 'done' && st.classList.contains('ready') && st.style.visibility === 'visible' && (top.visibility === 'hidden' || +top.opacity === 0) && !document.getAnimations().some(function (a) { return a.playState === 'running' && a.currentTime === 0; }); }
  var w0 = Date.now(); (function ready() { if (!settled() && Date.now() - w0 < 12000) return setTimeout(ready, 100); setTimeout(function () { read(Date.now() - w0); }, 400); })();
  function read(waited) {
    var st = $('story'), sb = $('s-body'), over0 = sb.scrollHeight - sb.clientHeight, fits = !!st._fits, rev0 = st.classList.contains('rev'), skip0 = seen($('skip'));
    var n = 0, tick = function () {
      sb.scrollTop = sb.scrollHeight; n++;
      if (n < 6) return setTimeout(tick, 250);
      /* the busy test machine can take seconds to handle the scroll; the end gets up to 6 s to come, and the log says how
         long it took. Where the fault was, it never came */
      var r0 = Date.now(); (function look() {
        var rev = st.classList.contains('rev'), end = getComputedStyle($('s-end')).display !== 'none';
        if (!(rev && end) && Date.now() - r0 < 6000) return setTimeout(look, 150);
        var ok = rev && end && (rev0 || skip0);
        console.log('READ ' + window.PF_G().W + 'x' + window.PF_G().H + ' ' + new URLSearchParams(location.search).get('pick') + ' ' + $('stage').dataset.skin + ' | words fit ' + fits + ' | room to scroll ' + Math.round(over0) + ' | at the start: end ' + (rev0 ? 'shown' : 'not yet') + ', Skip ' + (skip0 ? 'there' : 'not there') + ' | after reading: end ' + (rev && end ? 'shown, ' + (Date.now() - r0) + ' ms after the last scroll' : 'NOT SHOWN') + ' | started ' + waited + ' ms after the first look' + (ok ? '' : ' FAULT'));
      })();
    };
    tick();
  }
})();
