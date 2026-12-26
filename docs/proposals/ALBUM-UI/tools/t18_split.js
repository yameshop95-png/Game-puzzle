/* Round 18 (review of 4bea8e4, C-02 and C-04): the play screen upright in short and narrow frames, such as half of a
   phone split top and bottom. Run on ?s=play&still=1&pack=1&pick=N at a window size. For a short name, a name of 60
   characters and the three longest names of the collection in the play header, it reports the board's side with no
   name to give way to (base), its floor (four tenths of it, chat 25/12, in 8050884949, item 2), the board now, whether
   the theme line went and the gaps closed up (tight, 8052005632, item 2), whether the window is exempt (the board at its
   floor and the name still short of room, 8055136060, item 3), the name's size and lines, whether it is whole and
   clear of the board's frame, and any size under 0. Sideways (a tablet held sideways) the name stands in its column left of
   the board: clear there means inside the column, above its foot, and left of the board's frame; sizes the sideways
   layout does not have are not counted. Since 586b21e of PR #205 (round 18) the labels under Preview and Hint may go in
   the smallest windows (labels gone); a window cut (EXEMPT) with a base board of 72 or more is a fault (OVER-72: the exempt
   line stays at a board under 72 dp, confirmed in chat 25/12, issue #2 8058922266 item 1). */
(function () {
  var D = window.PF_DATA, nm = document.getElementById('p-name'), pt = document.getElementById('p-title'), mat = document.getElementById('mat'), st = document.getElementById('stage');
  var ids = Object.keys(D).sort(function (a, b) { return D[b].title.length - D[a].title.length; });
  var names = [['short', 'The Hay Wain'], ['60ch', 'View of the Grand Canal and Santa Maria della Salute, Venice'],
    ['long1', D[ids[0]].title], ['long2', D[ids[1]].title], ['long3', D[ids[2]].title]];
  var keep = nm.textContent, out = [];
  var lines = function (el) { var r = document.createRange(); r.selectNodeContents(el); var tops = {}; [].forEach.call(r.getClientRects(), function (q) { if (q.width > 0) tops[Math.round(q.top)] = 1; }); return Object.keys(tops).length; };
  names.forEach(function (n) {
    nm.textContent = n[1]; window.PF_LP();
    var G = window.PF_G(), pr = pt.getBoundingClientRect(), mr = mat.getBoundingClientRect(), nr = nm.getBoundingClientRect();
    var whole = nm.scrollHeight <= nm.clientHeight + 1 && nm.scrollWidth <= nm.clientWidth + 1;
    var neg = [G.board, G.bw, G.bh, G.matW, G.matH, G.storyH, G.dW, G.dH].some(function (v) { return v !== undefined && (v < 0 || isNaN(v)); });
    var clear = G.land ? (nr.right <= mr.left + .5 && nr.bottom <= pr.bottom + .5 && nr.top >= pr.top - .5) : nr.bottom <= mr.top + .5;
    out.push(n[0] + ' ' + n[1].length + 'ch: ' + (G.land ? 'sideways column ' + Math.round(pr.width) + 'x' + Math.round(pr.height) + ' ' : '') + 'base ' + G.board + ' floor ' + G.floor + ' board ' + Math.round(G.bw) + 'x' + Math.round(G.bh) +
      ' gave ' + Math.round(G.shrink * 1000) / 10 + '%' + (G.tight ? ' tight' : '') + (document.getElementById('play').dataset.exempt ? ' EXEMPT' + (G.board >= 72 ? ' OVER-72' : '') : '') + (G.labels === false ? ' labels gone' : '') +
      ' | name ' + parseFloat(getComputedStyle(nm).fontSize) + 'px ' + lines(nm) + ' lines whole=' + whole + ' sub=' + (document.getElementById('p-sub').hidden ? 'gone' : 'shown') +
      ' clear=' + (clear ? 'yes' : 'NO ' + Math.round(G.land ? Math.max(nr.right - mr.left, nr.bottom - pr.bottom) : nr.bottom - mr.top)) + (neg ? ' NEGATIVE' : ''));
  });
  nm.textContent = keep; window.PF_LP();
  console.log('SPLIT window ' + document.documentElement.clientWidth + 'x' + innerHeight + ' stage ' + st.clientWidth + 'x' + st.clientHeight + ' screen ' + st.dataset.screen + ' turn-note ' + (document.getElementById('turn').hidden ? 'hidden' : 'SHOWN') + ' | ' + out.join(' | '));
})();
