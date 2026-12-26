/* The game's opening logo, as settled for the app in harness/contracts/SPLASH.md §0.1 (the PaperFoxtail intro v11
   with sound A, chosen on 15/12): the first open plays the whole 7.9 s with its sound and a tap does not skip it;
   every open after that shows the still logo for 1.2 s, with no sound, and a tap skips it. The intro counts as seen
   only once the whole one has played to its end; when its file does not load, the page goes straight on and nothing
   is marked. Then the home screen plays its own opening (app.js waits for PFSplash.done).
   The draft plays the settled video file itself, byte for byte (1024x1216, sound A inside it), in the game frame, on
   the paper of the game's light surface token, fitted whole and centred as the game's painter fits its 1024x1216
   design. The still logo is the video's last frame. What the game leaves open (§0.1, §0.3: the replay button in
   Settings, Reduce Motion, dark mode) the draft decides for itself, as ALBUM-UI.md says.
   This file runs while the page is still being read, so the paper is up before the first paint. */
(() => {
  const KEY = 'pf.splash_seen', FADE = 400, STILL = 1200, FIRST_WAIT = 4000, STALL = 3000, HARD = 15000;
  const SRC = 'intro/paperfoxtail-intro-v11@2x.mp4', STILL_SRC = 'intro/paperfoxtail-intro-v11-still@2x.webp';
  const TYPE = { mp4: 'video/mp4', webm: 'video/webm' }[SRC.split('.').pop()];
  const el = document.getElementById('spl'), v = document.getElementById('spl-v'), im = document.getElementById('spl-s');
  const q = new URLSearchParams(location.search), ask = q.get('intro');
  const seen = () => { try { return localStorage.getItem(KEY) === '1'; } catch (e) { return false; } };
  const mark = () => { try { localStorage.setItem(KEY, '1'); } catch (e) { /* no storage: the next open plays it whole again */ } };
  const reduce = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
  /* an address that names a screen, the still home or a test step opens without it, as it did before */
  const test = ['s', 'still', 'now'].some(k => q.has(k)) || location.hash.length > 1;
  let run = null;
  const note = m => { el.dataset.log = ((el.dataset.log || '') + ' ' + m).trim(); };

  function begin(mode) {
    if (run) run.end('cut', false, true);
    const R = { mode, t0: performance.now(), timers: [], tick: 0, over: false, shown: 0 };
    let res; R.done = new Promise(r => { res = r; });
    run = R;
    el.hidden = false; el.classList.remove('out'); im.classList.remove('on');
    el.dataset.mode = mode; el.dataset.result = ''; el.dataset.sound = mode === 'first' ? 'on' : 'none';
    el.onpointerdown = null;
    R.end = (result, keep, now) => {
      if (R.over) return; R.over = true;
      R.timers.forEach(clearTimeout); clearInterval(R.tick);
      v.onplaying = v.onended = v.onerror = null; im.onload = im.onerror = null; el.onpointerdown = null;
      if (keep) mark();
      el.dataset.result = result; note(mode + ':' + result + '@' + Math.round(performance.now() - R.t0));
      const off = () => {
        if (run !== R) return;
        run = null; el.hidden = true; el.classList.remove('out'); im.classList.remove('on');
        v.pause(); v.removeAttribute('src'); v.load(); im.removeAttribute('src');
        if (R.blob) URL.revokeObjectURL(R.blob);
      };
      if (now) off(); else { el.classList.add('out'); setTimeout(off, FADE + 40); }
      res(result);
    };
    if (mode === 'first') whole(R); else still(R, 'still');
    return R.done;
  }

  /* the whole intro, with its sound; a browser that will not start sound before a tap gets it without sound */
  function whole(R) {
    let started = false, moved = performance.now(), last = -1;
    /* a browser that cannot play the file at all goes straight on */
    if (!v.canPlayType(TYPE)) { R.end('failed', false, true); return; }
    v.hidden = false; v.muted = false; v.preload = 'auto'; v.src = SRC;
    v.onplaying = () => { started = true; moved = performance.now(); };
    el.onpointerdown = () => { if (document.visibilityState !== 'visible') R.end('skipped', false); };   /* a tap on a page said to be hidden: it is shown */
    v.onended = () => { R.end('played', true); const p = new Image(); p.src = STILL_SRC; /* ready for the next open */ };
    /* Safari plays a video only from a server that sends byte ranges and the right type; if the page's host does not,
       the file is fetched whole once and played from memory. A second failure goes straight on. */
    v.onerror = () => {
      if (R.over) return;
      if (R.blob !== undefined) { R.end('failed', false, true); return; }
      R.blob = ''; note('whole-file');
      fetch(SRC).then(r => { if (!r.ok) throw new Error(r.status); return r.arrayBuffer(); }).then(b => {
        if (R.over) return;
        R.blob = URL.createObjectURL(new Blob([b], { type: TYPE })); moved = performance.now(); v.src = R.blob; go();
      }).catch(() => R.end('failed', false, true));
    };
    /* a file that never starts, or stops part way, must not leave the paper up: straight on, nothing marked */
    R.tick = setInterval(() => {
      const n = performance.now();
      if (n - R.t0 > HARD) { R.end('slow', false, true); return; }   /* 7.9 s of video and its loading: past 15 s, straight on, nothing marked */
      if (document.visibilityState !== 'visible') { moved = n; return; }
      if (started && v.currentTime !== last) { last = v.currentTime; moved = n; }
      if (started && v.paused && !v.ended) v.play().catch(() => {});
      if (n - moved > (started ? STALL : FIRST_WAIT)) R.end(started ? 'stalled' : 'slow', false, true);
    }, 250);
    const go = () => v.play().catch(e => {
      if (R.over) return;
      const name = e && e.name;
      if (name === 'NotAllowedError' && !v.muted) { v.muted = true; el.dataset.sound = 'muted'; go(); return; }
      if (name === 'NotAllowedError') { clearInterval(R.tick); el.dataset.sound = 'none'; still(R, 'blocked'); return; }
      if (name === 'AbortError' || name === 'NotSupportedError') return;   /* onerror decides: the whole file once, then straight on */
      R.end('failed', false, true);
    });
    go();
  }

  /* the still logo: 1.2 s, a tap skips it */
  function still(R, result) {
    v.pause(); v.removeAttribute('src'); v.load(); v.hidden = true;
    el.onpointerdown = () => R.end('skipped', false);
    im.onload = () => {
      if (R.over || R.shown) return;
      R.shown = performance.now(); im.classList.add('on');
      R.timers.push(setTimeout(() => R.end(result, false), STILL));
    };
    im.onerror = () => R.end('failed', false, true);
    R.timers.push(setTimeout(() => { if (!R.shown) R.end('slow', false, true); }, FIRST_WAIT));
    im.src = STILL_SRC;
    if (im.complete && im.naturalWidth) im.onload();
  }

  let mode = ask === 'off' || (!ask && test) ? 'off' : ask === 'first' || ask === 'later' ? ask : seen() ? 'later' : 'first';
  /* Reduce Motion: only the still logo; the whole one waits for an open without it, so nothing is marked */
  if (mode === 'first' && !ask && reduce()) mode = 'later';
  window.PFSplash = {
    done: Promise.resolve('off'),
    play(m) { this.done = begin(m === 'later' ? 'later' : 'first'); return this.done; },
    cut() { if (run) run.end('cut', false, true); },
    get on() { return !!run && !run.over; }
  };
  if (mode === 'off') { el.hidden = true; el.dataset.mode = 'off'; } else window.PFSplash.done = begin(mode);
})();
