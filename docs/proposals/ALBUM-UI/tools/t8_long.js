/* Round 11 check of the longest painting name in the whole collection (answer of 23/12: whole names everywhere).
   Puts that name on the painting now on the table, turns to it with the draft's own picker, then checks the home label
   (whole name, every line inside the label, label between the frame and the archive strip, clear of the fox) and,
   after Continue, the play header (whole name, inside its box, clear of Back and Restart, above the board's frame).
   Run on ?still=1&pick=landscapes_1_13 (add &pack=1 for the unlocked label, &skin=dark for dark). */
(function () {
  var L = [], $ = function (id) { return document.getElementById(id); }, D = window.PF_DATA;
  function lines(el) { var r = document.createRange(); r.selectNodeContents(el); return [].filter.call(r.getClientRects(), function (q) { return q.width > 0; }); }
  function inside(el, box) { var b = box.getBoundingClientRect(), lh = parseFloat(getComputedStyle(el).lineHeight) || 0;
    return lines(el).every(function (q) { var v = Math.max(1, (q.height - lh) / 2 + 1); return q.left >= b.left - 1 && q.right <= b.right + 1 && q.top >= b.top - v && q.bottom <= b.bottom + v; }) ? 'inside' : 'SPILLS'; }
  function apart(a, b) { return a.right <= b.left || a.left >= b.right || a.bottom <= b.top || a.top >= b.bottom; }
  function clearOf(el, sel) { var o = document.querySelector(sel); if (!o || !o.offsetParent) return true; var b = o.getBoundingClientRect(); return lines(el).every(function (q) { return apart(q, b); }); }
  var longest = Object.keys(D).sort(function (a, b) { return D[b].title.length - D[a].title.length; })[0], name = D[longest].title;
  var id = 'landscapes_1_13'; D[id].title = name;   /* without the pack the turn to landscapes_1_21 falls on a free painting, and the turn back finds this one again, locked:
     the home label is checked and Continue reads Store, so play does not open */
  var pk = $('pick'); pk.value = 'landscapes_1_21'; pk.dispatchEvent(new Event('change'));
  setTimeout(function () { pk.value = id; pk.dispatchEvent(new Event('change')); }, 300);
  setTimeout(function () {
    var t = $('h-title'), lab = t.closest('.lab'), fr = $('frame').getBoundingClientRect(), ar = document.querySelector('#home .archive').getBoundingClientRect();
    var lc = getComputedStyle(lab), lr = lab.getBoundingClientRect();
    L.push('longest name ' + name.length + ' characters (' + longest + ')');
    L.push('home: whole name=' + (t.textContent === name) + ' ' + getComputedStyle(t).fontSize + ' weight ' + getComputedStyle(t).fontWeight + ' [' + inside(t, lab) +
      ', below frame=' + (lr.top + parseFloat(lc.paddingTop) >= fr.bottom) + ', above archive=' + (lr.bottom - parseFloat(lc.paddingBottom) <= ar.top) +
      ', clear of fox=' + clearOf(t, '.foxbtn') + ', ellipsis=' + (getComputedStyle(t).textOverflow === 'ellipsis') + ']');
    var cta = document.querySelector('#home .cta'), word = cta.textContent.trim(), t0 = performance.now(); cta.click();
    if (word === 'Store') { setTimeout(function () { var sc = document.getElementById('stage').dataset.screen; L.push('play: not opened, the painting is not bought (the button read "Store"), screen=' + sc + (sc === 'home' ? '' : ' FAULT')); console.log('T8LONG ' + L.join(' | ')); }, 1500); return; }
    /* round 17 (review 25/12): wait for the play screen, up to 8 s, instead of a fixed 1.8 s; say what was really there */
    (function poll() { var sc = document.getElementById('stage').dataset.screen, el = Math.round(performance.now() - t0);
      if (sc !== 'play' && el < 8000) { setTimeout(poll, 100); return; }
      if (sc !== 'play') { L.push('play: not opened after ' + el + ' ms, screen=' + sc + ', the button read "' + word + '" FAULT'); console.log('T8LONG ' + L.join(' | ')); return; }
      setTimeout(function () {
      L.push('play opened after ' + el + ' ms');
      var nm = $('p-name'), box = $('p-title'), br = box.getBoundingClientRect(), mr = $('mat').getBoundingClientRect();
      L.push('play: screen=' + document.getElementById('stage').dataset.screen + ' stage ' + document.getElementById('stage').clientWidth + 'x' + document.getElementById('stage').clientHeight + ' whole name=' + (nm.textContent === name) + ' ' + getComputedStyle(nm).fontSize + (box.classList.contains('nosub') ? ', line under the name dropped' : '') + ' [' + inside(nm, box) +
        ', clear of the menu button=' + clearOf(nm, '#p-menu') + ', header ends ' + Math.round(br.bottom) + ' board frame starts ' + Math.round(mr.top) +
        ' clear of board=' + (document.getElementById('stage').classList.contains('tab-land') ? (br.right <= mr.left) + ' (sideways: the name column is left of the board)' : br.bottom <= mr.top) + ']');
      console.log('T8LONG ' + L.join(' | '));
      }, 600); })();
  }, 3400);
})();
