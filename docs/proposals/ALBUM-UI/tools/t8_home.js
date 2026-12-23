/* Round 10 check of the home label (the wall label beside the painting): no ellipsis or line clamp, every line of
   the eyebrow, title and artist sits inside the label, the eyebrow carries "No. N", the title is the whole name
   (answer of 23/12, 23:32: no short names), the label stays between the frame and the archive strip, clear of the fox.
   Run on ?still=1&pick=N for each of the ten home paintings. */
(function () {
  var L = [], $ = function (id) { return document.getElementById(id); };
  function cut(el) { var cs = getComputedStyle(el); return cs.textOverflow === 'ellipsis' || (cs.webkitLineClamp && cs.webkitLineClamp !== 'none') ? 'CUT' : 'ok'; }
  function spill(el, box) {
    var r = document.createRange(); r.selectNodeContents(el);
    var rs = [].filter.call(r.getClientRects(), function (q) { return q.width > 0; }); if (!rs.length) return 'empty';
    var b = box.getBoundingClientRect(), lh = parseFloat(getComputedStyle(el).lineHeight) || 0; // a glyph's inline box may rise past a tight line height; that half-leading is not a spill
    return rs.some(function (q) { var v = Math.max(1, (q.height - lh) / 2 + 1); return q.left < b.left - 1 || q.right > b.right + 1 || q.top < b.top - v || q.bottom > b.bottom + v; }) ? 'SPILLS' : 'inside';
  }
  function clear(els, sel) { var o = document.querySelector(sel); if (!o) return true; var b = o.getBoundingClientRect();
    return els.every(function (el) { var r = document.createRange(); r.selectNodeContents(el); return [].every.call(r.getClientRects(), function (a) { return !a.width || a.right <= b.left || a.left >= b.right || a.bottom <= b.top || a.top >= b.bottom; }); }); }
  setTimeout(function () {
    var lab = document.querySelector('#home .lab') || $('h-title').parentElement, D = window.PF_DATA;
    var t = $('h-title').textContent, id = Object.keys(D).filter(function (k) { return D[k].title === t; })[0];
    var lc = getComputedStyle(lab), top = lab.offsetTop + parseFloat(lc.paddingTop), bot = lab.offsetTop + lab.offsetHeight - parseFloat(lc.paddingBottom), ar = document.querySelector('#home .archive');
    L.push('title=' + t + ' [' + cut($('h-title')) + ', ' + spill($('h-title'), lab) + ', ' + (id ? 'whole name (' + t.length + ')' : 'NOT THE WHOLE NAME') + ', ' + getComputedStyle($('h-title')).fontSize + ']');
    L.push('label between frame and archive=' + (top >= 4 && (!ar || bot <= ar.offsetTop - 4)) + ' clear of fox=' + clear([$('h-eyebrow'), $('h-title'), $('h-by')], '.foxbtn'));
    L.push('eyebrow=' + $('h-eyebrow').textContent + ' number=' + /No\. \d+/.test($('h-eyebrow').textContent) + ' [' + cut($('h-eyebrow')) + ', ' + spill($('h-eyebrow'), lab) + ']');
    L.push('by=' + $('h-by').textContent + ' [' + cut($('h-by')) + ', ' + spill($('h-by'), lab) + ']');
    console.log('T8HOME ' + L.join(' | '));
  }, 1200);
})();
