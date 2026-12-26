// Review item 9: a swipe up on the home goes to the wall and must stay there (a mouse also fires a click after the drag).
(function () {
  var L = [], st = document.getElementById('stage'), p = document.getElementById('puz-hit');
  var r = p.getBoundingClientRect(), x = r.left + r.width / 2, y0 = r.top + r.height * 0.7, y1 = y0 - 160;
  function pe(t, y) { p.dispatchEvent(new PointerEvent(t, { bubbles: true, clientX: x, clientY: y, pointerId: 1, pointerType: 'mouse' })); }
  pe('pointerdown', y0); pe('pointermove', (y0 + y1) / 2); pe('pointerup', y1);
  L.push('after swipe=' + st.dataset.screen);
  p.dispatchEvent(new MouseEvent('click', { bubbles: true, clientX: x, clientY: y1 }));
  setTimeout(function () { L.push('1s=' + st.dataset.screen); }, 1000);
  setTimeout(function () {
    L.push('3s=' + st.dataset.screen);
    // back home, then a plain tap on the painting still starts the last-piece move
    document.querySelector('[data-act="home"]').click();
  }, 3000);
  setTimeout(function () { L.push('home again=' + st.dataset.screen); p.dispatchEvent(new MouseEvent('click', { bubbles: true, clientX: x, clientY: y0 })); }, 4200);
  setTimeout(function () { L.push('tap then 2.2s=' + st.dataset.screen); console.log('T6SWIPE ' + L.join(' | ')); }, 6400);
})();
