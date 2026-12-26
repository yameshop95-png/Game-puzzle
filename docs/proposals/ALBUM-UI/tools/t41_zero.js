/* Round 22 (review 8078602530, J-07 and J-05): a window so low that the board comes to 0 (cells of 0, as at 360x360 and
   360x400). Every piece left in the tray is tapped in, one at a time, 400 ms apart: the game must still reach the
   finished screen with no error thrown (J-07: the flying piece used to throw and leave the tray empty, the game unfinished).
   On the finished screen the whole painting is not drawn when the mat is 0 wide, as PR #205 at 4c83326 draws nothing
   then (J-05; issue #2, 8079232870, Q4), and every size and the mat's transform are finite numbers (PR208H-02). On a
   board above 0 it logs the same lines with the painting drawn. Run on ?s=play&pick=N&pack=1. FAULT on any miss. */
(function () {
  var errs = [], $ = function (id) { return document.getElementById(id); }, taps = 0;
  window.addEventListener('error', function (e) { errs.push(String(e.message || e)); });
  function tap() { var s = document.querySelector('#well .slot'); if (!s) return; try { s.click(); taps++; } catch (e) { errs.push('click: ' + e.message); } setTimeout(tap, 400); }
  var G0;
  setTimeout(function () { G0 = window.PF_G(); tap(); }, 1200);
  setTimeout(function () {
    var G = window.PF_G(), st = $('stage').getBoundingClientRect(), m = $('mat'), f = $('full'), fr = f.getBoundingClientRect(), tf = m.style.transform || '';
    var fin = function (v) { return typeof v === 'number' && isFinite(v); }, zero = !(G.matW > 0 && G.matH > 0), done = $('play').classList.contains('is-done');
    var bad = [G.matW, G.matH, G.dW, G.dH, fr.width, fr.height].some(function (v) { return !fin(v); }) || /NaN|Infinity/.test(tf + f.style.cssText);
    var ok = done && !errs.length && !bad && (zero ? f.hidden : !f.hidden);
    console.log('ZERO stage ' + Math.round(st.width) + 'x' + Math.round(st.height) + ' cell ' + G0.cw + 'x' + G0.ch + ' | taps ' + taps + ', slots left ' + document.querySelectorAll('#well .slot').length +
      ' | finished ' + done + ' | errors ' + (errs.length ? errs.join(' / ') : 'none') + ' | mat ' + Math.round(G.matW) + 'x' + Math.round(G.matH) + ' | whole painting ' + (f.hidden ? 'not drawn' : Math.round(fr.width) + 'x' + Math.round(fr.height)) +
      (bad ? ' | NOT FINITE' : ' | finite') + (ok ? '' : ' FAULT'));
  }, 11500);
})();
