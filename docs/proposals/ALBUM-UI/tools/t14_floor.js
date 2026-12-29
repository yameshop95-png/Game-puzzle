/* Round 14: a painting's name never below 17 px (17 as seen, in the game too, about 12.6 sp at a system text size of 1.35:
   chat 25/12, in 8050884949, item 4; the floor first set in 8009455554).
   Puts the longest name of the collection on each of the ten home paintings in turn, then reports the home label
   (size, whole, inside its band between the frame and the archive strip, rows the painting gave up) and, after Continue, the play header
   (size, whole, above the board's frame) and how much the board gave way (more than 10% allowed by the answer of 24/12, 9:50, and reported).
   Run on ?still=1&pick=landscapes_1_19&pack=1 at each phone size. The test window closes after 30 s, so run7.sh sets T14A and T14B
   to take three paintings a run; without them it walks all ten. */
(function () {
  var $ = function (id) { return document.getElementById(id); }, D = window.PF_DATA, out = [];
  var longest = Object.keys(D).sort(function (a, b) { return D[b].title.length - D[a].title.length; })[0], name = D[longest].title;
  var pk = $('pick'), all = [].map.call(pk.options, function (o) { return o.value; }), A = window.T14A || 0, B = window.T14B || all.length, ids = all.slice(A, B), k = 0, stg = $('stage');
  function lines(el) { var r = document.createRange(); r.selectNodeContents(el); return [].filter.call(r.getClientRects(), function (q) { return q.width > 0; }).length; }
  function one() {
    if (k >= ids.length) { console.log('T14 stage ' + stg.clientWidth + 'x' + stg.clientHeight + ' longest ' + name.length + ' chars | ' + out.join(' | ')); return; }
    var id = ids[k++], keep = D[id].title; D[id].title = name;
    pk.value = all[(all.indexOf(id) + 1) % all.length]; pk.dispatchEvent(new Event('change'));
    setTimeout(function () { pk.value = id; pk.dispatchEvent(new Event('change')); }, 300);
    setTimeout(function () {
      var t = $('h-title'), lab = t.closest('.lab'), lc = getComputedStyle(lab), lr = lab.getBoundingClientRect(), fr = $('frame').getBoundingClientRect(), ar = document.querySelector('#home .archive').getBoundingClientRect();
      var top = lr.top + parseFloat(lc.paddingTop), bot = lr.bottom - parseFloat(lc.paddingBottom);
      var HG = window.PF_HG(), h = 'home ' + parseFloat(getComputedStyle(t).fontSize) + 'px rows ' + HG.rows + (HG.rows < HG.full ? ' (gave up ' + (HG.full - HG.rows) + ' of ' + HG.full + ')' : '') + ' ' + lines(t) + ' lines whole=' + (t.textContent === name) + ' band=' + (top >= fr.bottom ? 'ok' : 'OVER FRAME ' + Math.round(fr.bottom - top)) + '/' + (bot <= ar.top ? 'ok' : 'OVER ARCHIVE ' + Math.round(bot - ar.top));
      document.querySelector('#home .cta').click();
      setTimeout(function () {
        var s = id + ': ' + h;
        if (stg.dataset.screen === 'play') {
          var nm = $('p-name'), br = $('p-title').getBoundingClientRect(), mr = $('mat').getBoundingClientRect(), G = window.PF_G();
          s += '; play ' + parseFloat(getComputedStyle(nm).fontSize) + 'px ' + lines(nm) + ' lines whole=' + (nm.textContent === name) + ' header ends ' + Math.round(br.bottom) + ' frame ' + Math.round(mr.top) +
            (br.bottom <= mr.top ? ' clear' : ' OVERLAP') + ' board ' + G.bw + 'x' + G.bh + ' of ' + G.board + ' gave way ' + (100 * G.shrink).toFixed(1) + '%' + (G.shrink > .1 ? ' (over 10%)' : '') + (parseFloat(getComputedStyle(nm).fontSize) < 17 ? ' UNDER 17' : '');
        } else s += '; play not opened';
        out.push(s); D[id].title = keep;
        if (stg.dataset.screen === 'play') { document.querySelector('#p-menu').click(); setTimeout(function () { document.querySelector('#mp-menu [data-act="home"]').click(); }, 360); }   /* Back to Home, 360 ms later: the box ignores taps for 300 ms after it opens */
        setTimeout(one, 960);
      }, 1800);
    }, 3000);
  }
  setTimeout(one, 500);
})();
