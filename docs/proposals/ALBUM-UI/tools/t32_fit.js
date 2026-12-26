/* Round 16b: the finished screen sideways. For each painting with a story in the draft (and the longest name over the
   longest story), put its name, maker and story in the story panel, show the end (Time played and the three buttons) as
   when it shows in place, and log how much the panel would still have to scroll to show the end whole (0 = no scroll),
   with the sizes in use. Run on ?s=done&pick=8 after the screen has settled. Changes only the panel's words. */
(function () {
  var $ = function (s) { return document.querySelector(s); }, out = [];
  var sb = $('#s-body'), st = $('#story'), sr = st.getBoundingClientRect(), pr = ($('#full').hidden ? $('#mat') : $('#full')).getBoundingClientRect();
  var D = window.PF_DATA, PKS = {}; (window.PF_PICKS || []).forEach(function (p) { PKS[p.id] = p; });
  var maker = function (k) { return D[k].creator || ''; };
  var ids = Object.keys(PKS).filter(function (k) { return D[k] && PKS[k].story; }).map(function (k) { D[k].story = PKS[k].story; return k; });
  var longest = Object.keys(D).sort(function (a, b) { return D[b].title.length - D[a].title.length; })[0];
  var longStory = ids.slice().sort(function (a, b) { return D[b].story.length - D[a].story.length; })[0];
  var jobs = ids.map(function (k) { return [k, D[k].title, [maker(k), D[k].year].join(' · '), D[k].story]; });
  jobs.push(['longest name ' + longest + ' + longest story', D[longest].title, [maker(longest), D[longest].year].join(' · '), D[longStory].story]);
  function set(j) { $('#s-title').textContent = j[1]; $('#s-by').textContent = j[2]; $('#s-text').textContent = j[3]; window.PF_FST(); }
  function read(j) { $('#s-text').style.paddingBottom = '0px'; $('#s-end').style.display = 'flex'; sb.scrollTop = 0;
    var over = sb.scrollHeight - sb.clientHeight;
    out.push(j[0] + ' (' + j[3].length + ' ch, name ' + getComputedStyle($('#s-title')).fontSize + ') scroll ' + Math.max(0, over)); }
  var n = 0; function step() { if (n >= jobs.length) return done(); set(jobs[n]); setTimeout(function () { read(jobs[n]); n++; step(); }, 450); }
  step();
  function done() { console.log('T32FIT stage ' + Math.round(stage.clientWidth) + 'x' + Math.round(stage.clientHeight) + ' big=' + stage.classList.contains('big-land') +
    ' panel ' + Math.round(sr.left) + ',' + Math.round(sr.top - stage.getBoundingClientRect().top) + ' ' + Math.round(sr.width) + 'x' + Math.round(sr.height) +
    ' painting ' + Math.round(pr.width) + 'x' + Math.round(pr.height) + ' text ' + getComputedStyle($('#s-text')).fontSize + '/' + getComputedStyle($('#s-text')).lineHeight + ' | ' + out.join(' | ')); }
})();
