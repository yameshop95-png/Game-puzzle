/* Round 15, part 4: with the head inside the scrolling story, a story that fits the panel whole (head included) gets
   no run-out to scroll through and shows its end by itself, in place; a story that runs past keeps its run-out of at
   least 60. For each of the draft's paintings from pick window.T19A to window.T19B - 1, it opens the finished screen
   and logs how far the story runs past the panel (0 = fits whole), the run-out, and whether the end showed by itself.
   Run on ?still=1&pick=landscapes_1_13&pack=1. */
(function () {
  var $ = function (i) { return document.getElementById(i); }, pk = $('pick'), a = window.T19A || 1, b = window.T19B || 6, out = [];
  var one = function (k) {
    if (k >= b) { console.log('T19S stage ' + $('stage').clientWidth + 'x' + $('stage').clientHeight + ' | ' + out.join(' | ')); return; }
    pk.value = pk.options[k - 1].value; pk.dispatchEvent(new Event('change'));
    setTimeout(function () { var g = $('go'); g.value = 'done'; g.dispatchEvent(new Event('change')); }, 300);
    setTimeout(function () {
      var sb = $('s-body'), st = $('story'), pad = parseFloat($('s-text').style.paddingBottom) || 0, self = st.classList.contains('rev');
      var extra = self ? 0 : Math.max(0, pad - 46), run = self ? 0 : sb.scrollHeight - sb.clientHeight - extra;
      out.push(pk.value + ' runs past ' + run + (self ? ' (fits whole: no run-out, end shown by itself)' : ', run-out ' + extra));
      one(k + 1);
    }, 2400);
  };
  setTimeout(function () { one(a); }, 300);
})();
