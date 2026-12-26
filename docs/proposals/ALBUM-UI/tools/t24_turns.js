/* Round 15, part 6 (chat 24/12, 16:31): without the Level 1 Pack only the two free paintings take turns on the home
   screen (no lock, no Store); with it, the ten. Run on the home screen with no pack (?still=1&pick=landscapes_1_02).
   Presses the Bought switch both ways on the home screen and on the wall, and the Swap painting button, and logs which
   painting shows, the list of turns, the button and the lock at each step. */
(function () {
  var $ = function (s) { return document.querySelector(s); }, out = [];
  function state(tag) {
    var p = $('#pick'), ids = [].map.call(document.querySelectorAll('#pick option'), function (o) { return o.value; });
    out.push(tag + ': screen=' + document.getElementById('stage').dataset.screen + ' now=' + (p && p.value) + ' turns=' + ids.length + '[' + ids.join(',') + ']' +
      ' button=' + $('#h-cta').textContent + ' lock=' + !$('#h-lock').hidden);
  }
  function press(v) { var b = document.querySelector('[data-pack="' + v + '"]'); if (b) b.click(); }
  var steps = [
    [0, function () { state('open'); }],
    [200, function () { $('#replay').click(); }],
    [2600, function () { state('swap'); }],
    [2700, function () { $('#replay').click(); }],
    [5100, function () { state('swap again'); }],
    [5200, function () { press('1'); }],
    [7600, function () { state('bought on home'); }],
    [7700, function () { $('#replay').click(); }],
    [10100, function () { state('bought swap'); }],
    [10200, function () { press('0'); }],
    [12600, function () { state('not bought on home'); }],
    [12700, function () { press('1'); }],
    [15100, function () { state('bought again, the free one stays'); $('#replay').click(); }],
    [17500, function () { state('bought swap'); document.querySelector('#home .archive').click(); }],
    [19000, function () { var p = document.querySelector('#pick'); out.push('wall before: now=' + (p && p.value)); press('0'); }],
    [20500, function () { state('not bought on wall'); document.querySelector('#wall .sealbtn').click(); }],
    [22500, function () { state('back home'); console.log('T24TURNS ' + out.join(' | ')); }]
  ];
  steps.forEach(function (s) { setTimeout(s[1], s[0]); });
})();
