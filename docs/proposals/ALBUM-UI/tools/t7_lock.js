// A painting that is not bought shows dimmed with a lock on the home screen; its button leads to the Store.
// Open with ?still=1&pick=landscapes_1_19 (one of the ten, not one of the two free prints of its theme).
(function () {
  var L = [], st = document.getElementById('stage'), home = document.getElementById('home');
  function shown(id) { var e = document.getElementById(id); return !!e && getComputedStyle(e).display !== 'none' && !e.hidden; }
  function state(tag) {
    var v = document.getElementById('home-veil'), vb = v.getBoundingClientRect(), f = document.getElementById('puz').getBoundingClientRect(), k = document.getElementById('home-lock').getBoundingClientRect();
    L.push(tag + ': locked=' + home.classList.contains('locked') + ' veil=' + shown('home-veil') + (shown('home-veil') ? ' ' + Math.round(vb.width) + 'x' + Math.round(vb.height) + ' opacity=' + getComputedStyle(v).opacity + ' colour=' + getComputedStyle(v).backgroundColor : '') +
      ' lock disc=' + shown('home-lock') + (shown('home-lock') ? ' ' + Math.round(k.width) + 'x' + Math.round(k.height) : '') + ' lock line=' + shown('h-lock') + ' progress line=' + (getComputedStyle(document.querySelector('.prog')).display !== 'none') +
      ' button=' + document.getElementById('h-cta').textContent + ' screen=' + st.dataset.screen);
  }
  function toast() { return ((document.getElementById('toast') || {}).textContent || '').slice(0, 60); }
  state('not bought');
  document.querySelector('.cta').click();
  setTimeout(function () { L.push('button -> toast=' + toast() + ' screen=' + st.dataset.screen + ' fly=' + document.querySelectorAll('.lastfly').length); document.getElementById('puz-hit').click(); }, 400);
  setTimeout(function () { L.push('painting tap -> screen=' + st.dataset.screen + ' fly=' + document.querySelectorAll('.lastfly').length); document.querySelector('.archive').click(); }, 900);
  setTimeout(function () { var id = document.getElementById('pick').value, t = document.querySelector('.wt[data-id="' + id + '"]'); L.push('on the wall: this painting ' + (t.classList.contains('dim') ? 'dim' : 'lit') + ' leaf=' + document.querySelectorAll('.nowleaf').length); document.querySelector('[data-act="home"]').click(); }, 1900);
  setTimeout(function () { document.querySelector('[data-pack="1"]').click(); state('bought'); document.querySelector('.cta').click(); }, 2900);
  setTimeout(function () { L.push('Continue -> screen=' + st.dataset.screen); console.log('T7LOCK ' + L.join(' | ')); }, 5300);
})();
