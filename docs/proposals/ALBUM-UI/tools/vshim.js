// Test only. This machine's browser plays no video, so the intro's <video> is played here by its own frames
// (taken from the settled file at 15 a second) shown as the element's poster, with the media events a phone's
// browser sends: playing, ended, error. Flags: __GESTURE (sound needs a tap), __BLOCKALL (no autoplay at all),
// __FAIL (the file does not load), __FAILONCE (it fails until played from memory), __SLOW (it never starts), __STALL (it stops at 3 s),
// __HOLD (for pictures: it holds at 7.6 s, the name and the line under it in, and never ends), __REJECTFIRST (with __FAIL
// or __FAILONCE: play() is refused before the error event), __HIDDEN (the page always says it is hidden).
(function () {
  var P = HTMLMediaElement.prototype;
  /* __HIDDEN: a viewer that keeps saying the page is hidden (review 24/12, 1.8) */
  if (window.__HIDDEN) Object.defineProperty(Document.prototype, 'visibilityState', { configurable: true, get: function () { return 'hidden'; } });
  P.canPlayType = function () { return window.__NOVIDEO ? '' : 'probably'; };
  function st(el) { return el.__s || (el.__s = { t: 0, on: false, ended: false, timer: 0, t0: 0 }); }
  ['currentTime', 'paused', 'ended'].forEach(function (k) {
    Object.defineProperty(P, k, { configurable: true, get: function () { var s = st(this);
      return k === 'currentTime' ? s.t : k === 'paused' ? !s.on : s.ended; }, set: function () {} });
  });
  function frame(el, t) { var n = Math.min(119, Math.max(1, Math.floor(t * 15) + 1)); el.poster = '/zz-frames/f-' + ('00' + n).slice(-3) + '.jpg'; }
  P.play = function () {
    var el = this, s = st(el);
    if (window.__BLOCKALL || (window.__GESTURE && !el.muted && !window.__tapped)) return Promise.reject(new DOMException('no autoplay', 'NotAllowedError'));
    /* a source that fails: as a browser does, the error event, then play() rejected with NotSupportedError (review 24/12, 1.7);
       __REJECTFIRST gives the other order */
    if (window.__FAIL || (window.__FAILONCE && !/^blob:/.test(el.getAttribute('src') || ''))) return new Promise(function (ok, no) { setTimeout(function () {
      var e = function () { el.dispatchEvent(new Event('error')); }, r = function () { no(new DOMException('no supported source', 'NotSupportedError')); };
      if (window.__REJECTFIRST) { r(); setTimeout(e, 0); } else { e(); r(); } }, 300); });
    if (window.__SLOW) return new Promise(function () {});
    if (s.on) return Promise.resolve();
    console.log('VSHIM play muted=' + el.muted + ' src=' + el.getAttribute('src'));
    return new Promise(function (ok) {
      setTimeout(function () {
        s.on = true; s.t0 = performance.now() - s.t * 1000; frame(el, s.t); el.dispatchEvent(new Event('playing')); ok();
        s.timer = setInterval(function () {
          if (window.__STALL && s.t > 3) return;
          if (window.__HOLD && s.t >= 7.6) { s.t = 7.6; frame(el, 7.6); return; }   /* pictures only: hold the last lettered frame so a late picture still shows the intro */
          s.t = Math.min(7.9, (performance.now() - s.t0) / 1000); frame(el, s.t);
          if (s.t >= 7.9) { clearInterval(s.timer); s.on = false; s.ended = true; el.dispatchEvent(new Event('ended')); }
        }, 33);
      }, 250);
    });
  };
  P.pause = function () { var s = st(this); clearInterval(s.timer); s.on = false; };
  P.load = function () { var s = st(this); clearInterval(s.timer); this.__s = null; this.removeAttribute('poster'); };
  document.addEventListener('pointerdown', function () { window.__tapped = true; }, true);
})();
