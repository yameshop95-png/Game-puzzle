/* Round 22 (the user's test rig, 26/12, fault 2): on the painting view the grid size and the two keys, Jigsaw and Words,
   are in view with nothing scrolled, at every size, on any painting, light and dark; the story scrolls under them. Logs
   three looks (at the top, scrolled a little, at the end): where the strip stands (held at the foot of the screen, to its
   very edge so no words show under the keys, or in its own place in the card), the painting's size, and FAULT when
   either key or the grid size is out of view or another element lies over a key. Run on ?s=view&id=ID. */
(function () { var $ = function (s) { return document.querySelector(s); };
  function look(tag) { var st = $('#stage'), sc = $('#v-scroll'), r0 = sc.getBoundingClientRect(), k = $('.v-btns').getBoundingClientRect(), g = $('.grid-pick').getBoundingClientRect(), f = $('#v-frame').getBoundingClientRect(), t = $('#v-title').getBoundingClientRect();
    var Jb = document.querySelector('[data-act="jigsaw"]'), Wb = document.querySelector('[data-act="words"]'), J = Jb.getBoundingClientRect(), W = Wb.getBoundingClientRect();
    var hit = function (b, r) { var e = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2); return e && (e === b || b.contains(e)); };
    var inv = function (r) { return r.bottom <= r0.bottom + .5 && r.top >= r0.top - .5; };
    console.log('KEYS ' + tag + ' stage ' + st.clientWidth + 'x' + st.clientHeight + ' ' + st.dataset.skin + ' | frame ' + Math.round(f.width) + 'x' + Math.round(f.height) + ' | title top ' + Math.round(t.top - r0.top) + ' | grid ' + Math.round(g.top - r0.top) + '-' + Math.round(g.bottom - r0.top) + ' | keys ' + Math.round(k.top - r0.top) + '-' + Math.round(k.bottom - r0.top) + ' | view ' + Math.round(r0.height) + ' | scroll ' + sc.scrollHeight + '/' + sc.clientHeight + ' | strip ' + (function () { if (!$('.v-go')) return 'none'; var gr = $('.v-go').getBoundingClientRect(), cr = $('.v-card').getBoundingClientRect(); return cr.bottom > gr.bottom + .5 ? 'held, ' + (gr.bottom >= r0.bottom - .5 ? 'to the edge' : 'GAP UNDER IT FAULT ' + Math.round(r0.bottom - gr.bottom)) : 'in place'; })() +
      ' | grid and keys in view ' + (inv(J) && inv(W) && inv(g) && hit(Jb, J) && hit(Wb, W) ? 'yes' : 'NO FAULT'));
  }
  setTimeout(function () { look('top'); var sc = $('#v-scroll'); sc.scrollTop = 60; setTimeout(function () { look('mid'); sc.scrollTop = sc.scrollHeight; setTimeout(function () { look('end'); sc.scrollTop = 0; }, 400); }, 400); }, 2500); })();
