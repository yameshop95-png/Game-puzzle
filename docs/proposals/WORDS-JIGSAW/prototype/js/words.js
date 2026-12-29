/* PaperFox Words, a playable draft. The painting is cut into as many pieces as the sentence has words, and each word is on
   the back of a piece: a word in its place turns that bit of the painting face up. Picking up, dragging, drawing in, gliding
   back and the tray closing up are the Jigsaw's (js/feel.js). */
(() => {
const $ = s => document.querySelector(s), root = document.documentElement, app = $('#app'), LIST = window.PF_PAINTINGS;
const lerp = (a, b, t) => a + (b - a) * t, clamp = (v, a, b) => Math.min(b, Math.max(a, v)), seg = (t, a, b) => clamp((t - a) / (b - a), 0, 1);
const still = matchMedia('(prefers-reduced-motion: reduce)'), night = matchMedia('(prefers-color-scheme: dark)');
const store = { mem: {}, get(k, d) { try { const v = localStorage.getItem('pfw.' + k); return v ? JSON.parse(v) : d; } catch (e) { return this.mem[k] ?? d; } },
  set(k, v) { this.mem[k] = v; try { localStorage.setItem('pfw.' + k, JSON.stringify(v)); } catch (e) { /* no storage: kept until the page closes */ } } };
const opt = Object.assign({ sound: true, theme: 'default', awake: false }, store.get('settings', {}));
const say = t => { const l = $('#live'); l.textContent = ''; setTimeout(() => { l.textContent = t; }, 30); };

/* ---------- colours the canvases need ---------- */
const PAL = {
  light: { mat: '#FFFDF8', matLine: '#8B7B66', bed: '#F1E6D2', grid: 'rgba(90,63,43,.38)', wood: '#5A3F2B', woodIn: '#6B4C35', soft: 'rgba(42,37,32,.25)', blank: 'rgba(90,63,43,.5)', card: ['#E9DABB', '#DDCBA6'], strip: '#FFFDF8', ink: '#2A2520' },
  dark: { mat: '#3A2F27', matLine: '#8B7B66', bed: '#322820', grid: 'rgba(205,191,168,.35)', wood: '#3E2A1E', woodIn: '#4A3324', soft: 'rgba(0,0,0,.4)', blank: 'rgba(205,191,168,.55)', card: ['#D8C7A4', '#CAB78F'], strip: '#F8F1E2', ink: '#F3EADB' }
};
let pal = PAL.light, asked = root.dataset.theme || '', worn = asked;      // asked: the theme of the viewer that shows this page, if it names one
new MutationObserver(() => { const t = root.dataset.theme || ''; if (t !== worn) { asked = worn = t; dress(); } }).observe(root, { attributeFilter: ['data-theme'] });
const isDark = () => opt.theme === 'dark' || (opt.theme === 'default' && (asked ? asked === 'dark' : night.matches));
function dress() { const d = isDark(); pal = d ? PAL.dark : PAL.light; root.dataset.theme = worn = d ? 'dark' : 'light'; sprites.clear(); if (G) { bakeKey = ''; dirtyAll(); wake(); } }

/* ---------- the sentence: the engine's own rules (lib/engine/word/sentence.dart, validator.dart) ---------- */
function tokens(s) { const out = []; let lead = ''; for (const t of s.trim().split(/\s+/)) { if (!/[\p{L}\p{N}]/u.test(t)) { if (out.length) out[out.length - 1] += ' ' + t; else lead += t + ' '; } else { out.push(lead + t); lead = ''; } } return out; }
const keyOf = t => t.toLowerCase().replace(/^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$/gu, '');
const shuffle = n => { const a = [...Array(n).keys()]; for (let k = 0; k < 60; k++) { for (let i = n - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } if (a.filter((v, i) => i && v === a[i - 1] + 1).length <= n / 6 && a[0] !== 0) break; } return a; };
const pen = document.createElement('canvas').getContext('2d'), FONT = s => `600 ${s}px Fraunces`, widths = new Map();
const em = t => { if (!widths.has(t)) { pen.font = FONT(100); widths.set(t, pen.measureText(t).width / 100); } return widths.get(t); };

/* The grid: like the Jigsaw's, all places the same size, so a place says nothing about its word. Two to five across; what
   is left over after the last word is a piece that already lies face up. The same on every screen. */
function gridFor(p, toks) {
  const n = toks.length, wide = Math.max(...toks.map(em)), W = 356, H = W / p.shape; let best = null;
  for (let c = 2; c <= 5; c++) { const r = Math.ceil(n / c), cw = W / c, ch = H / r, fs = Math.min(19, (cw - 16) / (wide + 1)), s = Math.min(1, (fs - 13) / 5) * 2 + Math.min(1, (ch - 30) / 18) * 2 - (r * c - n) * .12 - Math.abs(cw / ch - 1.8) * .1; if (!best || s > best.s) best = { s, r, c }; }
  return best;
}
for (const p of LIST) { p.shape = p.crop ? 1 : clamp(p.w / p.h, 1 / 1.5, 1.5); let w = p.w, h = p.w / p.shape; if (h > p.h) { h = p.h; w = p.h * p.shape; } p.src = [(1 + clamp(p.focal[0], -1, 1)) / 2 * (p.w - w), (1 + clamp(p.focal[1], -1, 1)) / 2 * (p.h - h), w, h]; p.toks = tokens(p.sentence); }
const pics = new Map();
function picture(id, then) { let im = pics.get(id); if (!im) { im = new Image(); im.decoding = 'async'; im.src = `img/${id}.webp`; pics.set(id, im); } if (im.complete && im.naturalWidth) then && then(im); else if (then) im.addEventListener('load', () => then(im), { once: true }); return im; }

/* ---------- a game ---------- */
let G = null, L = null;
const UNIV = [-1, 1, 1, -1];                                        // in the hand and in the tray: every word has the same outline, so it tells nothing
function deal(p, saved) {
  const n = p.toks.length, { r, c } = gridFor(p, p.toks);
  G = { p, n, R: r, C: c, t: p.toks, k: p.toks.map(keyOf), order: shuffle(n), loc: Array(n).fill(null), at: Array(n).fill(null), ok: Array(n).fill(false), hints: FEEL.hints, ms: 0, pick: null, over: false, moved: false };
  if (saved && saved.order && saved.order.length === n && !saved.over) { G.order = saved.order; G.hints = saved.hints; G.ms = saved.ms; G.moved = true; saved.loc.forEach((c, i) => { if (c != null) { G.loc[i] = c; G.at[c] = i; G.ok[c] = i === c; } }); }
  held = null; glides.length = 0; soak.clear(); slide = { from: new Map(), t: 1 }; hint = null; scroll = 0; fling = null; end = null; shown = { v: count(), a: count(), b: count(), t: 1 }; peek = false; bakeKey = '';
}
const count = () => G.ok.reduce((a, b) => a + b, 0), inTray = i => G.loc[i] == null;
const nextPlace = () => { if (G.pick != null && G.at[G.pick] == null) return G.pick; const i = G.at.indexOf(null); return i < 0 ? null : i; };
function save() { if (!G) return; store.set('g.' + G.p.id, { order: G.order, loc: G.loc, hints: G.hints, ms: Math.round(G.ms), over: G.over }); }

/* ---------- layout ---------- */
const textScale = () => { const p = $('#probe'); let t = 1; try { if (CSS.supports('font', '-apple-system-body') && navigator.maxTouchPoints > 0) { p.style.font = '-apple-system-body'; t = parseFloat(getComputedStyle(p).fontSize) / 17; p.style.font = ''; } else t = parseFloat(getComputedStyle(root).fontSize) / 16; } catch (e) { t = 1; } return clamp(t || 1, .85, 2.4); };
const GAPX = 14, GAPY = 15, KNOB = .2;                                // between the bodies of two loose pieces: room for the knob
const PADX = .95, SOFT = .42, strip = (i, fs) => ({ w: (em(G.t[i]) + PADX) * fs, h: Math.round(fs * 1.5) });      // the paper under a word, well rounded
/* A loose piece: in the row of the upright tray as wide as its word, in the two columns of the tray on its side all alike. */
const bodyH = (fs, pad, least) => Math.max(least, Math.round(fs * 1.5) + pad), bodyW = (i, fs, h) => Math.max(h, Math.round(strip(i, fs).w + 26));
const fitT = (i, col, fs) => Math.min(fs, (col - 14) / (em(G.t[i]) + PADX));                 // a word too long for its column is set a little smaller
const nameEl = $('#name'), nameT = $('#name-t'), nameC = $('#name-c');
function nameIn(width, hi, lo, lines) { nameEl.style.width = width + 'px'; let s = hi; for (;; s--) { nameT.style.fontSize = s + 'px'; const rows = Math.round(nameT.offsetHeight / (s * 1.12)); if (s <= lo || (rows <= lines && nameT.scrollWidth <= width + .5)) break; } return nameEl.offsetHeight; }

function measure() {
  const W = app.clientWidth, H = app.clientHeight, cs = getComputedStyle($('#probe')), T = textScale(), chrome = clamp(T, .85, 1.35), side = W > H, short = Math.min(W, H), long = Math.max(W, H);
  const tab = short >= 600, big = short >= 700 && long >= 1000, pad = k => parseFloat(cs['padding' + k]) || 0;
  root.style.setProperty('--t', T); root.style.setProperty('--c', chrome); app.classList.toggle('side', side);
  const S = side ? { x: Math.max(pad('Left'), 14), y: Math.max(pad('Top'), 8), r: W - Math.max(pad('Right'), 14), b: H - Math.max(pad('Bottom'), 10) } : { x: Math.max(pad('Left'), 8), y: Math.max(pad('Top'), 10), r: W - Math.max(pad('Right'), 8), b: H - Math.max(pad('Bottom'), 10) };
  const w = S.r - S.x, h = S.b - S.y, wide = Math.max(...G.t.map(em)), most = (big ? 27 : tab ? 23 : 19) * T, M = 6, lab = Math.ceil(16 * chrome), ctlH = 8 + 48 + 3 + lab;
  const o = { W, H, T, chrome, side, tab, big, S, M };
  nameC.replaceChildren(...(side ? [G.p.theme, document.createElement('br'), `${G.n} words`] : [`${G.p.theme} · ${G.n} words`])); nameT.textContent = G.p.title;
  /* The tray is the Jigsaw's (lib/features/vintage_play/vintage_layout.dart): upright one row that scrolls sideways, with the
     two arrow keys and the bar under it; on its side two columns that scroll up and down between two arrow bands. */
  const onBoard = (cw, ch) => Math.min(most, (ch - 5) / 1.5, (cw - 10) / (wide + PADX) / .86); let W0 = 1;
  if (!side) {
    o.key = { x: S.r - 40, y: S.y, d: 40 };
    const nh = nameIn(w - 16, Math.round((tab ? 26 : 21) * chrome), 17, 1), nt = S.y + 40 + 4; o.name = { x: S.x + 8, y: nt, h: nh };
    const top = nt + nh + 8, room = S.b - top - ctlH - 8 - 10, low = h < 600; o.navH = low ? 42 : 52;
    const tall = ft => { const th = bodyH(ft, low ? 20 : 26, 48), up = low ? 6 : 9; return { ft, th, up, trayH: 17 + up + th + Math.ceil(Math.min(th * .9, 62) * KNOB) + (low ? 5 : 8) + o.navH }; }, boardIn = t => Math.max(60, Math.min(w - 2 * M, (room - 2 * M - t.trayH) * G.p.shape));
    const least = Math.max(16 * Math.min(T, 1.2), most / T * .92 * Math.min(T, 1.35)), full = boardIn(tall(least)); let t = tall(least);      // the pieces give way to the board, never the other way round
    for (let ft = most * (tab ? 1 : 1.16); ft > least; ft -= .5) { const q = tall(Math.round(ft * 2) / 2); if (boardIn(q) >= full - .5) { t = q; break; } }
    o.bw = boardIn(t); o.bh = o.bw / G.p.shape; o.fs = onBoard(o.bw / G.C, o.bh / G.R); Object.assign(o, { ft: t.ft, tileH: t.th, up: t.up, trayH: t.trayH });
    o.tray = { x: S.x, y: S.b - o.trayH, w, h: o.trayH }; const cy = o.tray.y - 8 - ctlH; o.ctl = { y: cy + 8, prev: S.x + (w >= 480 ? w / 2 - 170 : 46), hint: S.x + (w >= 480 ? w / 2 + 170 : w - 46), badge: { x: S.x + w / 2, y: cy + 8 + 32 } };
    const matH = o.bh + 2 * M, my = top + (cy - top - matH) / 2; o.board = { x: S.x + (w - o.bw) / 2, y: my + M, w: o.bw, h: o.bh };
  } else {
    o.key = { x: S.x, y: S.y, d: 48 }; const least = Math.max(tab ? 120 : 96, Math.max(...G.p.title.split(/[\s—–-]+/).map(em)) * 17 + 4), trayTop = ctlH + 8, space = h - trayTop, avail = w - 26, twMin = clamp(w * .25, 211, 340), twMax = tab ? 400 : 340; W0 = Math.max(60, Math.min((h - 2 * M) * G.p.shape, avail - least - twMin - 2 * M));
    let best = null; const colOf = tw => (tw - 17 - 22 - GAPX) / 2, lo = 15.5 * Math.min(T, 1.2), top = Math.max(lo, most / T * Math.min(T, 1.35));
    for (let tw = twMin; tw <= twMax; tw += 7) { const bw = Math.min(W0, avail - least - tw - 2 * M); if (bw < Math.min(W0, 60)) break; const fs = onBoard(bw / G.C, bw / G.p.shape / G.R);
      for (let ft = lo; ft <= top + .01; ft += .5) { const min = Math.min(...G.t.map((_, i) => fitT(i, colOf(tw), ft))), low = Math.min(...G.t.map(t => Math.min(fs, (bw / G.C - 10) / (em(t) + PADX)))), m = 2.7 * clamp((fs - 8) / 10.5, 0, 1) + (tab ? 1.6 : .75) * bw / W0 + 1.3 * clamp((min - 10) / ((tab ? 14.5 : lo + 1) - 10), 0, 1) - .05 * (Math.max(0, 14 - min) ** 2 + Math.max(0, 14 - low) ** 2) + .35 * clamp((ft - lo) / (top - lo || 1), 0, 1); if (!best || m > best.m + 1e-6) best = { m, bw, bh: bw / G.p.shape, tw, fs, ft }; } }
    if (!best) best = { bw: W0, bh: W0 / G.p.shape, tw: twMin, fs: 10, ft: 14 }; Object.assign(o, best); o.trayH = space; o.colW = colOf(o.tw); o.tileH = bodyH(o.ft, 20, 48); const col = avail - o.tw - o.bw - 2 * M, x0 = S.x + col + 13; o.board = { x: x0 + M, y: S.y + (h - o.bh) / 2, w: o.bw, h: o.bh };
    const nh = nameIn(col, Math.round((tab ? 28 : 25) * chrome), 17, 3); o.name = { x: S.x, y: Math.max(S.y + 58, S.y + 58 + (h - 58 - nh) / 2 - 14), h: nh };
    const tx = x0 + o.bw + 2 * M + 13; o.tray = { x: tx, y: S.y + trayTop, w: o.tw, h: space }; const e = Math.max(37, o.tw / 2 - 118); o.ctl = { y: S.y + 8, prev: tx + e, hint: tx + o.tw - e, badge: { x: tx + o.tw / 2, y: S.y + 32 } };
  }
  o.cw = o.board.w / G.C; o.ch = o.board.h / G.R; const t = o.tray; o.frame = { x: t.x + 7, y: t.y + 7, w: t.w - 14, h: t.h - 14 };
  o.well = { x: t.x + 8.5, y: t.y + 8.5, w: t.w - 17, h: t.h - 17 - (side ? 0 : o.navH) }; o.U = Math.min(Math.sqrt(o.cw * o.ch), Math.min(o.cw, o.ch) * .95); o.u = Math.min(o.tileH * .9, 62); const v = o.well;
  if (side) { o.back = o.backAt = { x: v.x, y: v.y, w: v.w, h: 44 }; o.fwd = o.fwdAt = { x: v.x, y: v.y + v.h - 44, w: v.w, h: 44 }; }
  else {                                                              // drawn 52 by 38, touched 48 high
    const kh = o.navH - 14, y = v.y + v.h + 6, grow = r => { const g = { x: r.x, y: r.y + r.h / 2 - 24, w: r.w, h: 48 }; g.y = Math.min(g.y, t.y + t.h - 48); return g; };
    o.back = { x: v.x + 8, y, w: 52, h: kh }; o.fwd = { x: v.x + v.w - 60, y, w: 52, h: kh }; o.backAt = grow(o.back); o.fwdAt = grow(o.fwd); o.bar = { x: o.back.x + 64, y: y + kh / 2 - 3, w: v.w - 16 - 128, h: 6 };
  }
  /* the finish: lib/features/vintage_play/vintage_layout.dart */
  const ratio = G.p.w / G.p.h, whole = (mw, mh) => { const k = Math.min((mw - 2 * M) / ratio, mh - 2 * M); return { w: k * ratio + 2 * M, h: k + 2 * M }; };
  if (!side) { const matH = o.bh + 2 * M, storyMin = Math.max(300, tab ? Math.min(h - 12 - matH, h * (big ? .4 : .52)) : h * .52), m = whole(w, h - 12 - storyMin); o.doneMat = { x: S.x + (w - m.w) / 2, y: S.y, w: m.w, h: m.h }; o.story = { x: S.x, y: S.y + m.h + 12, w, h: h - m.h - 12 }; }
  else { const left = 60, half = Math.min(h, Math.floor((w - left - 13) / 2)), q = tab ? Math.min(Math.max(half, o.bw + 2 * M), w - left - 13 - 360) : half, inset = big ? 0 : Math.max(0, (h - Math.max(q, Math.min(h, 320))) / 2), extra = tab ? 0 : Math.max(0, Math.floor((w - left - 13 - 2 * q) / 2)), sx = S.x + left + extra + q + 13; o.story = { x: sx, y: S.y + inset, w: S.r - extra - sx, h: h - 2 * inset }; const rw = sx - 13 - S.x, m = whole(rw, h); o.doneMat = { x: S.x + (rw - m.w) / 2, y: S.y + (h - m.h) / 2, w: m.w, h: m.h }; }
  const d = o.doneMat, k = Math.min((d.w - 2 * M) / o.board.w, (d.h - 2 * M) / o.board.h); o.doneBoard = { x: d.x + (d.w - o.board.w * k) / 2, y: d.y + (d.h - o.board.h * k) / 2, w: o.board.w * k, h: o.board.h * k };
  o.lead = big ? 26 : tab ? 23 : side ? 18 : 20; o.storyFs = side ? (big ? 21 : 16) : tab ? clamp(Math.round((o.story.w - 28) / 36), 17, 21) : 17;
  L = o; scroll = clamp(scroll, 0, maxScroll());
}
const loose_ = () => G.order.filter(inTray), wideOf = i => L.side ? L.colW : bodyW(i, L.ft, L.tileH);
function maxScroll() { if (!L || !G) return 0; const a = loose_(); if (!a.length) return 0; if (L.side) return Math.max(0, 88 + Math.ceil(a.length / 2) * (L.tileH + GAPY) - GAPY - L.well.h); return Math.max(0, 8 + a.reduce((s, i) => s + wideOf(i) + GAPX, 0) + 4 - L.well.w); }
/* Where every loose piece lies: packed together in the order of the tray, from its start. */
function slots() {
  const out = new Map(), v = L.well; let x = v.x + 8 - scroll;
  loose_().forEach((i, k) => { const w = wideOf(i); if (L.side) out.set(i, { x: v.x + 10 + (k % 2) * (w + GAPX) + w / 2, y: v.y + 44 + Math.floor(k / 2) * (L.tileH + GAPY) + L.tileH / 2 - scroll, w, h: L.tileH }); else { out.set(i, { x: x + w / 2, y: v.y + L.up + L.tileH / 2, w, h: L.tileH }); x += w + GAPX; } });
  return out;
}
const fitB = (i, c) => Math.min(L.fs, (L.cw - 10) / (em(G.t[i]) + PADX));   // a long word is set a little smaller, never cut
const sidesAt = c => { const r = Math.floor(c / G.C), k = c % G.C; return [r ? -1 : 0, k < G.C - 1 ? 1 : 0, r < G.R - 1 ? 1 : 0, k ? -1 : 0]; };

/* ---------- motion ---------- */
let held = null, glides = [], soak = new Map(), slide = { from: new Map(), t: 1 }, hint = null, scroll = 0, fling = null, end = null, shown = { v: 0, a: 0, b: 0, t: 1 }, peek = false;
let boardNow = null;                                                // where the board is drawn: it moves during the finish
const round = (w, h) => Math.min(13, Math.min(w, h) * .24);            // a loose piece has soft corners; they close as it lands, so the board still fits together
const atCell = (c, B = boardNow) => { const k = B.w / L.board.w; return { x: B.x + (c % G.C + .5) * L.cw * k, y: B.y + (Math.floor(c / G.C) + .5) * L.ch * k, w: L.cw * k, h: L.ch * k, s: sidesAt(c), u: L.U * k, lift: 0, edge: 0, k, f: L.fs * k, r: 0 }; };
const inHand = (p) => { const lift = FEEL.lift * clamp((L.H - p.y) / FEEL.liftBand, 0, 1); return { x: p.x, y: p.y - lift, w: L.cw, h: L.ch, s: UNIV, u: L.U, lift: FEEL.heldLift, edge: 0, k: 1, f: L.fs, r: round(L.cw, L.ch) }; };
const inRow = (i, q) => ({ ...q, s: UNIV, u: L.u, lift: FEEL.trayLift, edge: 1, k: 1, f: L.side ? fitT(i, L.colW, L.ft) : L.ft, r: round(q.w, q.h) });
const restOf = (i, S) => { if (!inTray(i)) return atCell(G.loc[i]); const q = { ...(S || slots()).get(i) }, v = L.well; if (q.x + q.w / 2 < v.x || q.x - q.w / 2 > v.x + v.w || q.y + q.h / 2 < v.y || q.y - q.h / 2 > v.y + v.h) { q.x = clamp(q.x, v.x, v.x + v.w); q.y = clamp(q.y, v.y, v.y + v.h); } return inRow(i, q); };   // out of view: the nearest edge of the tray
const mix = (a, b, t) => ({ x: lerp(a.x, b.x, t), y: lerp(a.y, b.y, t), w: lerp(a.w, b.w, t), h: lerp(a.h, b.h, t), s: a.s.map((v, i) => lerp(v, b.s[i], t)), u: lerp(a.u, b.u, t), lift: lerp(a.lift, b.lift, t), edge: lerp(a.edge, b.edge, t), k: lerp(a.k, b.k, t), f: lerp(a.f, b.f, t), r: lerp(a.r, b.r, t) });
const heldLook = () => mix(held.from, inHand(held.p), FEEL.riseCurve(clamp(held.t / FEEL.rise, 0, 1)));
const glideLook = g => mix(g.from, restOf(g.i), g.curve(clamp(g.t / g.ms, 0, 1)));
const drawnIn = () => { const S = slots(), k = slide.t >= 1 ? 0 : 1 - FEEL.closeCurve(slide.t); for (const [i, q] of S) { const f = slide.from.get(i); if (f && k) { q.x += f[0] * k; q.y += f[1] * k; } } return S; };
const lookNow = i => { const g = glides.find(g => g.i === i); if (g) return glideLook(g); if (inTray(i)) { return inRow(i, drawnIn().get(i)); } return atCell(G.loc[i]); };
function glide(i, from, kind, land) {
  glides = glides.filter(g => g.i !== i); if (still.matches) { land && land(); dirtyAll(); return; }
  const to = restOf(i), d = Math.hypot(to.x - from.x, to.y - from.y), pull = kind === 'pull';
  glides.push({ i, from, t: pull ? FEEL.headStart : 0, ms: pull ? FEEL.pullMs(d) : FEEL.backMs(d), curve: pull ? FEEL.pullCurve : FEEL.backCurve, land, pull }); dirtyAll(); wake();
}
function slideTray(was) { scroll = clamp(scroll, 0, maxScroll()); const now = slots(), from = new Map(); if (!still.matches) for (const [i, q] of now) { const p = was.get(i); if (p && Math.hypot(p.x - q.x, p.y - q.y) > .5) from.set(i, [p.x - q.x, p.y - q.y]); } slide = { from, t: from.size ? 0 : 1 }; }

/* ---------- placing ---------- */
/* Two words that read the same are the same word: the one put down becomes the one that belongs there. */
function trade(a, b, was) { const la = G.loc[a], lb = G.loc[b], turn = v => v === a ? b : v === b ? a : v, sw = r => r.forEach((v, k) => { r[k] = turn(v); }); G.loc[a] = lb; G.loc[b] = la; if (la != null) G.at[la] = b; if (lb != null) G.at[lb] = a; sw(G.order); glides.forEach(g => { g.i = turn(g.i); }); const wa = was.get(a), wb = was.get(b); was.delete(a); was.delete(b); if (wa) was.set(b, wa); if (wb) was.set(a, wb); }
function place(i, c, from) {
  if (c == null || G.ok[c]) { glide(i, from, 'back'); return; }
  if (G.loc[i] === c) { glide(i, from, 'pull'); return; }
  const was = drawnIn(), out = G.at[c], old = G.loc[i], lit = [];         // the word that lay there goes where this one came from
  G.at[c] = i; G.loc[i] = c; if (old != null) G.at[old] = out; if (out != null) G.loc[out] = old;
  G.moved = true; $('#first').classList.remove('on');
  for (const q of [c, old]) { const x = q == null ? null : G.at[q]; if (x == null || G.k[x] !== G.k[q]) continue; if (x !== q) trade(x, q, was); G.ok[q] = true; lit.push(q); }
  slideTray(was); const paint = q => () => { if (G.ok[q]) { soak.set(q, still.matches ? 1 : 0); wake(); } };
  for (const q of lit) soak.set(q, -1);                                   // stays a plain piece until it lies in its place
  if (out != null) glide(old == null ? out : G.at[old], atCell(c), 'back', G.ok[old] ? paint(old) : null);
  glide(G.at[c], from, 'pull', G.ok[c] ? paint(c) : null);
  if (G.pick === c) G.pick = null;
  if (lit.length) { snapped(); say(lit.map(q => `${G.t[q]} is in its place`).join('. ')); } else say(`${G.t[G.at[c]]}, put in place ${c + 1}`);
  if (count() === G.n) { finish(); return; }
  runCount(); almost(); save(); overlay();
}
function takeBack(i, from) { const was = drawnIn(), c = G.loc[i]; G.at[c] = null; G.loc[i] = null; slideTray(was); glide(i, from, 'back'); if (G.pick === c) G.pick = null; runCount(); almost(); save(); overlay(); }
function runCount() { const n = count(); if (n === shown.b) return; shown = { a: shown.v, b: n, v: still.matches ? n : shown.v, t: still.matches ? 1 : 0 }; badge(); wake(); }
function almost() { const on = !G.over && G.order.every(i => !inTray(i)) && count() < G.n, el = $('#almost'); if (on && !el.classList.contains('on')) say(el.textContent); el.classList.toggle('on', on); }
function send(i) { const c = nextPlace(); if (c == null) return; const from = lookNow(i); place(i, c, from); }

/* ---------- touch, mouse, pen: the Jigsaw's own decisions ---------- */
const surface = $('#surface'); let pt = null;
const inside = (r, p, g = 0) => r && p.x >= r.x - g && p.x <= r.x + r.w + g && p.y >= r.y - g && p.y <= r.y + r.h + g;
const cellAt = (p, g = 0) => { const b = L.board; if (!inside(b, p, g)) return null; const c = clamp(Math.floor((p.y - b.y) / L.ch), 0, G.R - 1) * G.C + clamp(Math.floor((p.x - b.x) / L.cw), 0, G.C - 1); return c < G.n ? c : null; };
const tileAt = p => { if (!inside(L.well, p)) return null; for (const [i, q] of slots()) if (Math.abs(p.x - q.x) <= q.w / 2 + GAPX / 2 && Math.abs(p.y - q.y) <= q.h / 2 + 8) return i; return null; };
const arrowAt = p => !loose_().length ? 0 : inside(L.backAt, p) ? -1 : inside(L.fwdAt, p) ? 1 : 0;
const busy = () => !G || G.over || menuOpen || peek || !ready;
let ready = false, menuOpen = false;
surface.addEventListener('pointerdown', e => {
  if (pt || busy() || (e.pointerType === 'mouse' && e.button)) return; const p = { x: e.clientX, y: e.clientY }, caught = !!fling; fling = null;
  const arrow = arrowAt(p); let mode = null, i = null;
  if (inside(L.well, p)) { mode = 'tray'; i = tileAt(p); } else if (arrow) mode = 'arrow'; else { const c = cellAt(p); if (c == null) return; mode = 'cell'; i = G.ok[c] ? null : G.at[c]; }
  pt = { id: e.pointerId, mode, i: caught ? null : i, arrow: caught ? 0 : arrow, caught: caught && mode !== 'cell', d: p, far: 0, scroll, trail: [[e.timeStamp, p]] }; try { surface.setPointerCapture(e.pointerId); } catch (x) { /* the finger is tracked anyway */ }
});
function lift(p) { const i = pt.i, from = lookNow(i); glides = glides.filter(g => g.i !== i); held = { i, from, p, t: still.matches ? FEEL.rise : 0 }; pt.mode = 'drag'; dirtyAll(); wake(); }
surface.addEventListener('pointermove', e => {
  if (!pt || e.pointerId !== pt.id) return; const p = { x: e.clientX, y: e.clientY }, dx = p.x - pt.d.x, dy = p.y - pt.d.y, far = Math.hypot(dx, dy); pt.far = Math.max(pt.far, far); pt.trail.push([e.timeStamp, p]); if (pt.trail.length > 12) pt.trail.shift();
  if (pt.mode === 'drag') { held.p = p; dirty.air = true; wake(); return; }
  if (pt.mode === 'cell' && pt.i != null && far >= FEEL.grab) lift(p);
  else if (pt.mode === 'tray' && far >= FEEL.latch) { const along = L.side ? Math.abs(dy) : Math.abs(dx), across = L.side ? Math.abs(dx) : Math.abs(dy); pt.mode = along > across ? 'scroll' : 'grab'; }
  if (pt.mode === 'grab' && pt.i != null && far >= FEEL.grab) lift(p);
  if (pt.mode === 'scroll') { scroll = clamp(pt.scroll - (L.side ? dy : dx), 0, maxScroll()); dirty.tray = true; wake(); }
});
surface.addEventListener('pointerup', e => {
  if (!pt || e.pointerId !== pt.id) return; const q = pt, p = { x: e.clientX, y: e.clientY }; pt = null; unlock();
  if (q.mode === 'drag') { held.p = p; const look = heldLook(), i = held.i, at = inHand(p); held = null; const c = cellAt({ x: at.x, y: at.y }, FEEL.inflate);
    if (c != null) place(i, c, look); else if (!inTray(i) && inside(L.tray, at)) takeBack(i, look); else glide(i, look, 'back'); overlay(); dirtyAll(); wake(); return; }
  if (q.mode === 'scroll') { if (e.timeStamp - q.trail.at(-1)[0] > 40) return; /* it stood still before it let go */ const a = q.trail.find(t => e.timeStamp - t[0] < 100) || q.trail[0], dt = (e.timeStamp - a[0]) / 1000, v = dt > .005 ? -(L.side ? p.y - a[1].y : p.x - a[1].x) / dt : 0; if (Math.abs(v) >= 120 && !still.matches) { fling = { x: scroll, v, t: 0 }; wake(); } return; }
  if (q.caught) return; if (q.arrow && q.far <= FEEL.grab) { arrows(q.arrow); return; }
  if (q.mode === 'tray' || q.mode === 'grab') { if (q.i != null && q.far <= FEEL.grab) send(q.i); return; }
  if (q.mode === 'cell' && q.far <= FEEL.grab) tapCell(cellAt(q.d));
});
function tapCell(c) { if (c == null || G.ok[c]) return; const i = G.at[c]; if (i != null) takeBack(i, lookNow(i)); else { G.pick = c; dirty.board = true; overlay(); wake(); } }
const drop = e => { if (!pt || (e && e.pointerId !== pt.id)) return; const was = pt; pt = null; if (was.mode === 'drag' && held) { const look = heldLook(), i = held.i; held = null; glide(i, look, 'back'); } };
surface.addEventListener('pointercancel', drop); addEventListener('blur', () => drop());
for (const k of ['touchstart', 'touchmove']) surface.addEventListener(k, e => e.preventDefault(), { passive: false });
$('#play').addEventListener('contextmenu', e => { if (!e.target.closest('#panel')) e.preventDefault(); });
addEventListener('gesturestart', e => e.preventDefault());
function arrows(dir) { const size = L.side ? L.well.h : L.well.w, to = clamp(scroll + dir * size * FEEL.arrowStep, 0, maxScroll()); if (still.matches) { scroll = to; dirty.tray = true; wake(); overlay(); } else { fling = { a: scroll, b: to, t: 0 }; wake(); } }
surface.addEventListener('wheel', e => { if (busy()) return; fling = null; scroll = clamp(scroll + (L.side ? e.deltaY : e.deltaX || e.deltaY), 0, maxScroll()); dirty.tray = true; wake(); }, { passive: true });

/* ---------- drawing ---------- */
const layer = k => { const cv = $('#c-' + k); return { cv, c: cv.getContext('2d') }; }, board = layer('board'), tray = layer('tray'), air = layer('air'), dirty = { board: true, tray: true, air: true };
const dirtyAll = () => { dirty.board = dirty.tray = dirty.air = true; }; let D = 1;
const sprites = new Map(); let bake = document.createElement('canvas'), bakeKey = '';
const grain = (() => { const cv = document.createElement('canvas'); cv.width = cv.height = 96; const c = cv.getContext('2d'); let q = 77; const r = () => (q = (q * 16807) % 2147483647) / 2147483647; for (let i = 0; i < 420; i++) { c.fillStyle = r() < .5 ? 'rgba(255,250,236,.5)' : 'rgba(110,80,44,.22)'; const l = r() * 5; c.save(); c.translate(r() * 96, r() * 96); c.rotate(r() * 3); c.fillRect(0, 0, 1 + l, .7); c.restore(); } return cv; })();
function cardFace(c, l) { const g = c.createLinearGradient(l.x, l.y - l.h / 2, l.x, l.y + l.h / 2); g.addColorStop(0, pal.card[0]); g.addColorStop(1, pal.card[1]); c.fillStyle = g; c.fill(); c.save(); c.clip(); c.fillStyle = c.createPattern(grain, 'repeat'); c.globalAlpha *= .55; c.fillRect(l.x - l.w, l.y - l.h, l.w * 2, l.h * 2); c.restore(); }
const outline = (c, l) => DRAW.piece(c, l.x - l.w / 2, l.y - l.h / 2, l.w, l.h, l.s, l.u, l.r);
function label(c, i, l) { const f = Math.min(l.f, l.edge > .99 ? 99 : lerp((l.w - 10) / (em(G.t[i]) + PADX), 99, l.edge)), s = strip(i, f), x = l.x - s.w / 2, y = l.y - s.h / 2; c.save(); c.shadowColor = 'rgba(40,28,18,.3)'; c.shadowBlur = 3 * D; c.shadowOffsetY = 1 * D; DRAW.rr(c, x, y, s.w, s.h, s.h * SOFT); c.fillStyle = pal.strip; c.fill(); c.restore(); DRAW.rr(c, x + .5, y + .5, s.w - 1, s.h - 1, s.h * SOFT - .5); c.lineWidth = 1; c.strokeStyle = 'rgba(139,123,102,.32)'; c.stroke(); word(c, G.t[i], l.x, l.y + f * .335, f, '#2A2520'); }
function word(c, t, x, y, f, ink) { c.font = FONT(f); c.textAlign = 'center'; c.textBaseline = 'alphabetic'; c.fillStyle = ink; c.fillText(t, x, y); }
function card(c, i, l, noLabel) {
  if (l.lift > .05) { c.save(); outline(c, l); c.shadowColor = `rgba(${l.edge > .5 ? '0,0,0' : '30,20,10'},${.2 + .03 * l.lift})`; c.shadowBlur = l.lift * 2 * D; c.shadowOffsetY = l.lift * .8 * D; c.fillStyle = pal.card[1]; c.fill(); c.restore(); }
  if (l.edge > .01) { outline(c, l); c.lineWidth = 2.4; c.strokeStyle = `rgba(255,248,232,${.85 * l.edge})`; c.stroke(); }
  outline(c, l); cardFace(c, l); outline(c, l); c.lineWidth = 1; c.strokeStyle = 'rgba(40,28,18,.45)'; c.stroke(); if (!noLabel) label(c, i, l);
}
/* A loose piece never changes, so it is drawn once and then only moved. */
function sprite(i) { const w = wideOf(i), h = L.tileH, m = 16, key = [i, G.t[i], L.ft, w, h, D].join('|'); let s = sprites.get(key); if (!s) { const cv = document.createElement('canvas'); cv.width = Math.ceil((w + 2 * m) * D); cv.height = Math.ceil((h + 2 * m) * D); const c = cv.getContext('2d'); c.scale(D, D); card(c, i, inRow(i, { x: w / 2 + m, y: h / 2 + m, w, h })); s = { cv, w: w + 2 * m, h: h + 2 * m }; sprites.set(key, s); } return s; }
function paintPiece(c, k, B) { const im = pics.get(G.p.id), l = atCell(k, B); c.save(); outline(c, l); c.clip(); if (im && im.naturalWidth) c.drawImage(im, ...G.p.src, B.x, B.y, B.w, B.h); else { c.fillStyle = `hsl(${k * 40 % 360} 30% 60%)`; c.fillRect(B.x, B.y, B.w, B.h); } c.restore(); outline(c, l); c.lineWidth = l.k; c.strokeStyle = 'rgba(40,28,18,.45)'; c.stroke(); }
/* The pieces that lie face up, baked into one picture of the board. */
function baked() { const up = []; for (let k = 0; k < G.R * G.C; k++) if (k >= G.n || (G.ok[k] && soak.get(k) === undefined && !glides.some(g => g.i === k))) up.push(k); const key = [G.p.id, up.join(), L.board.w, L.board.h, D].join('|'); if (key !== bakeKey) { bakeKey = key; const m = 2; bake.width = Math.ceil((L.board.w + 2 * m) * D); bake.height = Math.ceil((L.board.h + 2 * m) * D); const c = bake.getContext('2d'); c.scale(D, D); up.forEach(k => paintPiece(c, k, { x: m, y: m, w: L.board.w, h: L.board.h })); } return bake; }
const soft = document.createElement('canvas');
function soaking(c, k, t) {                                          // the painting comes up through the card, from the word outwards
  const l = atCell(k), m = l.u * .25 + 2, w = Math.ceil((l.w + 2 * m) * D), h = Math.ceil((l.h + 2 * m) * D); soft.width = w; soft.height = h; const s = soft.getContext('2d'); s.setTransform(D, 0, 0, D, -(l.x - l.w / 2 - m) * D, -(l.y - l.h / 2 - m) * D); paintPiece(s, k, boardNow);
  const e = FEEL.outCubic(t), R = Math.hypot(l.w / 2 + m, (l.h / 2 + m) * l.w / l.h) * 1.35 * e; s.setTransform(D, 0, 0, D * l.h / l.w, w / 2, h / 2); s.globalCompositeOperation = 'destination-in'; const g = s.createRadialGradient(0, 0, 0, 0, 0, Math.max(1, R)); g.addColorStop(0, '#000'); g.addColorStop(.72, '#000'); g.addColorStop(1, 'rgba(0,0,0,0)'); s.fillStyle = g; s.fillRect(-w, -w, 2 * w, 2 * w); s.globalCompositeOperation = 'source-over';
  c.drawImage(soft, l.x - l.w / 2 - m, l.y - l.h / 2 - m, w / D, h / D);
}
const twoLine = (c, l) => { c.lineJoin = 'round'; outline(c, l); c.lineWidth = 6; c.strokeStyle = '#000'; c.stroke(); outline(c, l); c.lineWidth = 3; c.strokeStyle = '#FFD600'; c.stroke(); };
function drawBoard() {
  const c = board.c, B = boardNow, M = L.M; c.setTransform(D, 0, 0, D, 0, 0); c.clearRect(0, 0, L.W, L.H); const open = end ? end.whole : 0, gone = seg(open, 0, .3), wide = seg(open, .3, 1), im = pics.get(G.p.id);
  const F = end ? { x: lerp(B.x, L.doneMat.x + M, wide), y: lerp(B.y, L.doneMat.y + M, wide), w: lerp(B.w, L.doneMat.w - 2 * M, wide), h: lerp(B.h, L.doneMat.h - 2 * M, wide) } : B, k = B.w / L.board.w, pad = lerp(M * k, M, wide);
  c.save(); c.shadowColor = pal.soft; c.shadowBlur = 14 * D; c.shadowOffsetY = 5 * D; c.fillStyle = pal.mat; c.fillRect(F.x - pad, F.y - pad, F.w + 2 * pad, F.h + 2 * pad); c.restore(); c.lineWidth = 1; c.strokeStyle = pal.matLine; c.strokeRect(F.x - pad - .5, F.y - pad - .5, F.w + 2 * pad + 1, F.h + 2 * pad + 1);
  if (open > 0 && im && im.naturalWidth) { const s = G.p.src; c.drawImage(im, lerp(s[0], 0, wide), lerp(s[1], 0, wide), lerp(s[2], G.p.w, wide), lerp(s[3], G.p.h, wide), F.x, F.y, F.w, F.h); c.globalAlpha = 1 - gone; }
  const lay = []; for (let q = 0; q < G.n; q++) if (G.at[q] != null && !glides.some(g => g.i === G.at[q]) && !(held && held.i === G.at[q])) lay.push(q);
  const words = () => { c.globalAlpha = 1; for (const q of lay) if (!end || !end.left[q]) label(c, G.at[q], atCell(q)); }; if (gone >= 1) { words(); return; }
  if (!open) { c.fillStyle = pal.bed; c.fillRect(B.x, B.y, B.w, B.h); }                 // under the last cross-fade there is only the painting, so its light never dips
  c.beginPath(); c.setLineDash([2, 3]); for (let i = 1; i < G.C; i++) { c.moveTo(B.x + B.w * i / G.C, B.y); c.lineTo(B.x + B.w * i / G.C, B.y + B.h); } for (let i = 1; i < G.R; i++) { c.moveTo(B.x, B.y + B.h * i / G.R); c.lineTo(B.x + B.w, B.y + B.h * i / G.R); } c.strokeStyle = pal.grid; if (!open) c.stroke(); c.setLineDash([]);
  const next = end ? null : nextPlace();                              // a line to write on in every empty place; the next one has a brass mark
  for (let q = 0; q < G.n; q++) if (G.at[q] == null || glides.some(g => g.i === G.at[q]) || (held && held.i === G.at[q])) { const l = atCell(q), w = Math.min(l.w * .5, 64), y = l.y + L.fs * .42, on = q === next && G.at[q] == null; c.beginPath(); c.moveTo(l.x - w / 2, y); c.lineTo(l.x + w / 2, y); c.lineWidth = on ? 2 : 1.2; c.strokeStyle = on ? '#A97A0F' : pal.blank; c.stroke(); if (on) { c.beginPath(); c.moveTo(l.x, y - 5); c.lineTo(l.x + 5, y); c.lineTo(l.x, y + 5); c.lineTo(l.x - 5, y); c.closePath(); c.fillStyle = '#A97A0F'; c.fill(); c.lineWidth = 2; c.strokeStyle = pal.bed; c.stroke(); } }
  const m = 2 * k; c.drawImage(baked(), B.x - m, B.y - m, B.w + 2 * m, B.h + 2 * m);
  for (const q of lay) { const i = G.at[q], t = G.ok[q] ? soak.get(q) : 0; if (t !== undefined) card(c, i, atCell(q), true); if (t > 0) soaking(c, q, t); }
  words();
  if (hint) twoLine(c, atCell(hint.c));
  if (peek && im && im.naturalWidth) { c.fillStyle = pal.mat; c.fillRect(B.x - 2, B.y - 2, B.w + 4, B.h + 4); const r = Math.min(B.w / G.p.w, B.h / G.p.h), w = G.p.w * r, h = G.p.h * r; c.drawImage(im, B.x + (B.w - w) / 2, B.y + (B.h - h) / 2, w, h); }
  c.globalAlpha = 1;
}
function drawTray() {
  const c = tray.c, t = L.tray, f = L.frame, w = L.well; c.setTransform(D, 0, 0, D, 0, 0); c.clearRect(0, 0, L.W, L.H); if (end) { if (end.fade >= 1) return; c.globalAlpha = 1 - end.fade; if (L.side) c.translate(t.w * 1.25 * end.move, 0); else c.translate(0, t.h * 1.3 * end.move); }
  c.save(); c.shadowColor = pal.soft; c.shadowBlur = 9 * D; c.shadowOffsetY = 3 * D; DRAW.rr(c, t.x, t.y, t.w, t.h, 18); c.fillStyle = pal.wood; c.fill(); c.restore();
  c.save(); DRAW.rr(c, f.x, f.y, f.w, f.h, 12); c.fillStyle = pal.woodIn; c.fill(); c.clip(); const g = c.createLinearGradient(0, f.y, 0, f.y + 10); g.addColorStop(0, 'rgba(0,0,0,.35)'); g.addColorStop(1, 'rgba(0,0,0,0)'); c.fillStyle = g; c.fillRect(f.x, f.y, f.w, 10); c.restore();
  DRAW.rr(c, f.x + .75, f.y + .75, f.w - 1.5, f.h - 1.5, 11.25); c.lineWidth = 1.5; c.strokeStyle = 'rgba(243,234,219,.75)'; c.stroke();
  c.save(); DRAW.rr(c, w.x, w.y, w.w, w.h, 10); c.clip(); const S = drawnIn();
  for (const [i, q] of S) { if ((held && held.i === i) || glides.some(g => g.i === i)) continue; if (q.x + q.w < w.x - 20 || q.x - q.w > w.x + w.w + 20 || q.y + q.h < w.y - 20 || q.y - q.h > w.y + w.h + 20) continue; const s = sprite(i); c.drawImage(s.cv, q.x - s.w / 2, q.y - s.h / 2, s.w, s.h); if (hint && hint.i === i) twoLine(c, inRow(i, q)); }
  const max = maxScroll(), some = loose_().length > 0, atStart = scroll < 4, atEnd = scroll >= max - 4;
  if (L.side && some) for (const [r, up] of [[L.back, 1], [L.fwd, 0]]) {
    const a = up ? r.y : r.y + r.h, e = up ? r.y + r.h : r.y, gg = c.createLinearGradient(0, a, 0, e), k = up ? -1 : 1; gg.addColorStop(0, pal.woodIn); gg.addColorStop(.55, pal.woodIn); gg.addColorStop(1, pal.woodIn + '00'); c.fillStyle = gg; c.fillRect(r.x, r.y, r.w, r.h);
    c.save(); c.translate(r.x + r.w / 2, r.y + r.h / 2); c.beginPath(); c.moveTo(0, 6 * k); c.lineTo(9.5, -6 * k); c.lineTo(-9.5, -6 * k); c.closePath(); c.fillStyle = (up ? atStart : atEnd) ? 'rgba(243,234,219,.3)' : '#F3EADB'; c.fill(); c.restore(); }
  c.restore();
  if (!L.side) {                                                      // two keys and the bar, as under the Jigsaw's row
    const all = c.globalAlpha; for (const [r, d, off] of [[L.back, -1, atStart], [L.fwd, 1, atEnd]]) {
      c.globalAlpha = all * (off ? .35 : 1); DRAW.rr(c, r.x, r.y, r.w, r.h, 10); c.fillStyle = 'rgba(0,0,0,.12)'; c.fill(); DRAW.rr(c, r.x + .75, r.y + .75, r.w - 1.5, r.h - 1.5, 9.25); c.lineWidth = 1.5; c.strokeStyle = 'rgba(243,234,219,.75)'; c.stroke();
      const x = r.x + r.w / 2, y = r.y + r.h / 2; c.beginPath(); c.moveTo(x - 3.5 * d, y - 7); c.lineTo(x + 3.5 * d, y); c.lineTo(x - 3.5 * d, y + 7); c.lineWidth = 2.4; c.lineCap = c.lineJoin = 'round'; c.strokeStyle = '#F3EADB'; c.stroke(); }
    c.globalAlpha = all; const b = L.bar, all_ = w.w + max; if (b.w > 0) { DRAW.rr(c, b.x, b.y, b.w, b.h, 3); c.fillStyle = 'rgba(243,234,219,.28)'; c.fill(); DRAW.rr(c, b.x + b.w * scroll / all_, b.y, b.w * w.w / all_, b.h, 3); c.fillStyle = '#D8BD7C'; c.fill(); }
  }
  c.globalAlpha = 1;
}
const hex = s => [1, 3, 5].map(i => parseInt(s.slice(i, i + 2), 16));
let airClean = true;
function drawAir() {
  const c = air.c; c.setTransform(D, 0, 0, D, 0, 0); if (!airClean) c.clearRect(0, 0, L.W, L.H); airClean = true;
  for (const g of glides.filter(g => !g.pull).concat(glides.filter(g => g.pull))) { card(c, g.i, glideLook(g)); airClean = false; }
  if (held) { const at = inHand(held.p), t = cellAt(at, FEEL.inflate); card(c, held.i, heldLook()); airClean = false; if (t != null && !G.ok[t]) { const l = atCell(t); DRAW.ring(c, l.x - l.w / 2, l.y - l.h / 2, l.w, l.h); } }
  if (end) for (const f of end.fly) if (end.left[f.q] && !f.home) { airClean = false; const l = atCell(f.q), u = (end.t - f.at) / f.ms, t = clamp(u, 0, 1), e = FEEL.inOutCubic(t), fs0 = fitB(G.at[f.q]) * l.k, fs = lerp(fs0, f.fs, e), x = lerp(l.x, f.x, e), y = lerp(l.y, f.y, e) - Math.sin(Math.PI * t) * 12, p = 1 - seg(u, .88, 1.25), s = { w: (em(G.t[G.at[f.q]]) + lerp(PADX, .3, e)) * fs, h: fs * lerp(1.5, 1.3, e) }, a = hex('#2A2520'), b = hex(pal.ink);
    if (p > 0) { c.save(); c.globalAlpha = p; c.shadowColor = 'rgba(30,20,10,.35)'; c.shadowBlur = 9 * Math.sin(Math.PI * t) * D; c.shadowOffsetY = 4 * Math.sin(Math.PI * t) * D; DRAW.rr(c, x - s.w / 2, y - s.h / 2, s.w, s.h, s.h * lerp(SOFT, .24, e)); c.fillStyle = pal.strip; c.fill(); c.restore(); }
    word(c, G.t[f.q], x, y + lerp(.335 * fs, f.base * fs, e), fs, `rgb(${a.map((v, i) => Math.round(lerp(v, b[i], seg(p, .62, .46)))).join()})`); }
}
function badge() { DRAW.badge($('#badge'), shown.v, G.n, end ? seg(end.t, FEEL.badgeFrom, FEEL.endMs) : 0, 'words'); $('#badge').setAttribute('aria-label', `${shown.b} of ${G.n} words in place`); }

/* ---------- one clock for everything that moves ---------- */
let raf = 0, last = 0;
const wake = () => { if (!raf) { last = 0; raf = requestAnimationFrame(frame); } };
function frame(now) {
  raf = 0; if (!G || !L || $('#play').hidden) return; const gap = last ? now - last : 0, dt = Math.min(gap, FEEL.longestStep); last = now; let on = false;
  if (held && held.t < FEEL.rise) { held.t += dt; dirty.air = true; on = held.t < FEEL.rise; }
  if (glides.length) { const landed = []; glides.forEach(g => { if (gap || !g.pull) g.t += dt; if (g.t >= g.ms) landed.push(g); }); if (landed.length) { glides = glides.filter(g => !landed.includes(g)); landed.forEach(g => g.land && g.land()); dirtyAll(); } dirty.air = true; on = on || !!glides.length || !!landed.length; }
  if (slide.t < 1) { slide.t = Math.min(1, slide.t + dt / FEEL.close); dirty.tray = true; on = true; }
  for (const [k, t] of soak) { if (t < 0) continue; if (t >= 1) { soak.delete(k); } else { soak.set(k, Math.min(1, t + dt / 420)); on = true; } dirty.board = true; on = true; }
  if (shown.t < 1) { shown.t = Math.min(1, shown.t + dt / FEEL.count); shown.v = lerp(shown.a, shown.b, FEEL.outCubic(shown.t)); badge(); on = true; }
  if (fling) { const f = fling, s = gap / 1000; f.t += s; let stop = false; if (f.b !== undefined) { const k = clamp(f.t / (FEEL.arrowRun / 1000), 0, 1); scroll = lerp(f.a, f.b, FEEL.outCubic(k)); stop = k >= 1; } else { const d = Math.pow(FEEL.flingDrag, f.t); scroll = f.x + f.v * (d - 1) / Math.log(FEEL.flingDrag); stop = Math.abs(f.v * d) < FEEL.flingRest || scroll <= 0 || scroll >= maxScroll(); scroll = clamp(scroll, 0, maxScroll()); } if (stop) { fling = null; overlay(); } else on = true; dirty.tray = true; }
  if (end && end.run) { end.t += Math.min(gap, 64); ritual(); on = true; }
  if (dirty.board) { dirty.board = false; drawBoard(); } if (dirty.tray) { dirty.tray = false; drawTray(); } if (dirty.air) { dirty.air = false; drawAir(); }
  if (on && !raf) raf = requestAnimationFrame(frame);
}

/* ---------- the finish: the Jigsaw's ceremony, and the sentence leaves the painting to open its story ---------- */
const panel = $('#panel'), roll = $('#scroll');
const clockText = ms => { const s = Math.round(ms / 1000), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, z = v => String(v).padStart(2, '0'); return (h ? h + ':' + z(m) : m) + ':' + z(s % 60); };
let readyT = 0, armed = false, quiet = null, quietT = 0, armT = 0;
function setPanel() {
  const s = L.story, p = G.p; Object.assign(panel.style, { left: s.x + 'px', top: s.y + 'px', width: s.w + 'px', height: s.h + 'px' }); panel.style.setProperty('--lead', L.lead + 'px'); panel.style.setProperty('--story', L.storyFs + 'px'); panel.style.setProperty('--foot', (L.side ? 8 : 14) + 'px');
  $('#kick').textContent = `${G.n} words · finished`; $('#done-t').textContent = p.title; $('#by').textContent = [p.by, p.year].filter(Boolean).join(', '); $('#time span').textContent = 'Time played ' + clockText(G.ms);
  $('#lead').replaceChildren(...p.toks.flatMap((t, i) => { const w = document.createElement('span'); w.className = 'w'; w.textContent = t; return i ? [' ', w] : [w]; }));
  const st = $('#story'), k = p.story.indexOf(p.sentence); if (k < 0) st.textContent = p.story; else if (!k) st.textContent = p.story.slice(p.sentence.length).trim(); else { const m = document.createElement('mark'); m.textContent = p.sentence; st.replaceChildren(p.story.slice(0, k), m, p.story.slice(k + p.sentence.length)); }
  const h = $('#done-t'), g = Math.max(1, L.storyFs / 17); for (let z = Math.round(21 * g * L.T); ; z--) { h.style.fontSize = z + 'px'; if (z <= Math.round(18 * g * L.T) || (h.offsetHeight <= z * 1.12 * 2 + 1 && h.scrollWidth <= h.clientWidth)) break; }
  roll.firstElementChild.style.minHeight = panel.classList.contains('revealed') ? '' : roll.clientHeight + 60 + 'px'; DRAW.plank($('#next canvas'), s.w - 27);
}
function finish() {
  G.over = true; G.ms = clock(); drop(); hint = null; $('#almost').classList.remove('on'); save(); store.set('done.' + G.p.id, 1); sound('done'); say(`Puzzle completed. ${G.p.sentence}`);
  end = { t: 0, run: true, move: 0, fade: 0, whole: 0, fly: [], left: Array(G.n).fill(false) }; armed = false; panel.className = ''; panel.hidden = false; panel.style.opacity = 0; panel.style.transform = 'none'; roll.scrollTop = 0; setPanel(); inert(true);
  if (keys) roll.focus({ preventScroll: true });
  if (still.matches) { settled(); return; }
  const words = [...$('#lead').querySelectorAll('.w')], m = pen; m.font = FONT(100); const q = m.measureText('x'), base = ((q.fontBoundingBoxAscent ?? 98) - (q.fontBoundingBoxDescent ?? 26)) / 200, box = $('#scroll').getBoundingClientRect(), step = Math.min(46, 760 / G.n);
  words.forEach((w, i) => { const b = w.getBoundingClientRect(); w.style.opacity = 0; end.fly.push({ q: i, at: 330 + i * step, ms: 480, x: b.left + b.width / 2, y: b.top + b.height / 2, fs: L.lead * L.T, base, el: w, low: b.top > box.bottom - 4 }); });
  dirtyAll(); wake();
}
function ritual() {
  const t = end.t, E = FEEL; end.move = E.settle(seg(t, 0, 500)); end.fade = E.ease(seg(t, 0, 400)); end.whole = E.inOut(seg(t, 550, 1150)); const a = L.board, b = L.doneBoard, m = end.move; boardNow = { x: lerp(a.x, b.x, m), y: lerp(a.y, b.y, m), w: lerp(a.w, b.w, m), h: lerp(a.h, b.h, m) };
  chrome(1 - end.fade); panel.style.opacity = E.ease(seg(t, 300, 750)); const sl = 1 - E.settle(seg(t, 300, 850)); panel.style.transform = sl ? (L.side ? `translateX(${30 * sl}px)` : `translateY(${40 * sl}px)`) : 'none';
  end.fly.forEach(f => { if (!end.left[f.q] && t >= f.at) end.left[f.q] = true; if (!f.home && t >= f.at + f.ms * 1.25) { f.home = true; f.el.style.opacity = 1; } });
  if (t >= E.badgeFrom && shown.b !== G.n) runCount(); placeBadge(m); badge(); dirtyAll();
  if (t >= 900 && !readyT) { readyT = 1; panel.classList.add('ready'); reading(); } if (t >= E.endMs) settled(true);
}
function settled(played) { end.run = false; end.t = FEEL.endMs; end.move = end.fade = end.whole = 1; end.left.fill(true); end.fly.forEach(f => { f.home = true; }); $('#lead').querySelectorAll('.w').forEach(w => { w.style.opacity = 1; }); boardNow = L.doneBoard; soak.clear(); glides = []; chrome(0); panel.style.opacity = 1; panel.style.transform = 'none'; shown = { v: G.n, a: G.n, b: G.n, t: 1 }; placeBadge(1); badge(); readyT = 1; panel.classList.add('ready'); dirtyAll(); if (!played) wake(); }
function placeBadge(m) { const s = L.story, el = $('#badge'), a = L.ctl.badge, b = { x: s.x + s.w - 1.5 - 12 - 32, y: s.y + 1.5 + 12 + 32 }; const done = end && end.t >= 850; if (done && el.parentNode !== roll.firstElementChild) { roll.firstElementChild.append(el); } if (!done && el.parentNode !== $('#play')) $('#play').insertBefore(el, $('#c-hint')); el.style.transform = done ? '' : `translate(${lerp(a.x, b.x, m) - 46}px,${lerp(a.y, b.y, m) - 46}px)`; el.style.left = done ? 'auto' : ''; el.style.right = done ? '-2px' : ''; el.style.top = done ? '-2px' : ''; }
function chrome(a) { for (const s of ['#name', '#menu-key', '#c-prev', '#c-hint']) { const e = $(s); e.style.opacity = a; e.style.visibility = a <= 0 ? 'hidden' : ''; } }
function inert(on) { for (const s of ['#a-board', '#a-tray', '#c-prev', '#c-hint', '#menu-key', '#name']) $(s).inert = on; }
const reading = () => { if (readyT && !armed && end && !panel.classList.contains('revealed') && roll.scrollTop >= roll.scrollHeight - roll.clientHeight - 6) reveal(false); };
roll.addEventListener('scroll', reading, { passive: true });
function reveal(now) {
  panel.classList.add('revealed'); panel.classList.toggle('now', now || still.matches); roll.firstElementChild.style.minHeight = ''; clearTimeout(armT); if (now) armed = true; else armT = setTimeout(() => { armed = true; }, 800);
  const t0 = performance.now(), stick = () => { roll.scrollTop = roll.scrollHeight; if (performance.now() - t0 < 560) requestAnimationFrame(stick); }; stick();
}
/* The story is moved, or skipped, while words are still in the air: they are in it at once. */
const landAll = () => { if (!end || !end.run) return; end.fly.forEach(f => { f.home = end.left[f.q] = true; f.el.style.opacity = 1; }); dirtyAll(); };
roll.addEventListener('scroll', () => { if (roll.scrollTop > 2) landAll(); }, { passive: true });
$('#skip').addEventListener('click', e => { if (panel.classList.contains('revealed')) return; const b = $('#skip').getBoundingClientRect(); quiet = { x: b.left - 8, y: b.top - 8, w: b.width + 16, h: b.height + 16 }; quietT = performance.now() + 300; if (end && end.run) { end.t = Math.max(end.t, 900); readyT = 1; landAll(); } reveal(true); if (!e.detail) $('#next').focus(); });
const go = f => e => { if (!armed) return; if (e.detail && performance.now() < quietT && inside(quiet, { x: e.clientX, y: e.clientY })) { quietT = performance.now() + 300; return; } f(); };
$('#next').addEventListener('click', go(() => { const k = LIST.indexOf(G.p), rest = [...LIST.slice(k + 1), ...LIST.slice(0, k)]; open(rest.find(p => !store.get('done.' + p.id, 0)) || rest[0]); }));
$('#back').addEventListener('click', go(() => home())); $('#again').addEventListener('click', go(() => open(G.p, true)));

/* ---------- Preview and Hint ---------- */
const pv = $('#preview'), peeking = on => { if (on && (busy() || held)) return; if (peek === on) return; peek = on; pv.setAttribute('aria-pressed', on); dirty.board = true; wake(); };
pv.addEventListener('pointerdown', e => { if (e.button) return; try { pv.setPointerCapture(e.pointerId); } catch (x) { /* still held */ } pv.dataset.p = 1; peeking(true); });
for (const k of ['pointerup', 'pointercancel', 'lostpointercapture', 'blur']) pv.addEventListener(k, () => peeking(false));
pv.addEventListener('keydown', e => { if (e.key === ' ' || e.key === 'Enter') { e.preventDefault(); pv.dataset.p = 1; if (!e.repeat) peeking(true); } }); pv.addEventListener('keyup', () => peeking(false));
pv.addEventListener('click', () => { if (pv.dataset.p) { delete pv.dataset.p; return; } peeking(!peek); });    // a screen reader's press: on, then off
$('#hint').addEventListener('click', () => {
  if (busy() || held || hint || G.hints <= 0) return; unlock(); const c = G.ok.indexOf(false), i = [...G.order].filter(x => G.k[x] === G.k[c] && !G.ok[G.loc[x]])[0] ?? c; G.hints--; hint = { i, c, t: 0 }; showHints(); save(); say(`“${G.t[i]}” goes in place ${c + 1}`);
  if (inTray(i)) { const q = slots().get(i), to = clamp(L.side ? scroll + q.y - L.well.y - L.well.h / 2 : scroll + q.x - L.well.x - L.well.w / 2, 0, maxScroll()); if (still.matches) scroll = to; else fling = { a: scroll, b: to, t: 0 }; }
  setTimeout(() => { hint = null; dirtyAll(); wake(); }, FEEL.hintLit); dirtyAll(); wake();
});
function showHints() { $('#hint-n').textContent = G.hints; const h = $('#hint'); h.setAttribute('aria-label', `Hint, ${G.hints} left`); h.setAttribute('aria-disabled', G.hints <= 0); }

/* ---------- keyboard and screen reader: a real button over every place and every loose word ---------- */
let keys = false; addEventListener('keydown', e => { keys = true; if (e.key === 'Escape' && !$('#play').hidden) menuOpen ? shut() : (G && !G.over && ask()); }, true); addEventListener('pointerdown', () => { keys = false; }, true);
const cells = [], loose = [];
const box = (b, x, y, w, h) => { b.style.cssText = `left:${x}px;top:${y}px;width:${w}px;height:${h}px`; };
function overlay() {
  if (!G || G.over) return; const A = $('#a-board'), B = $('#a-tray'), next = nextPlace(), had = document.activeElement;
  while (cells.length < G.n) { const k = cells.length, b = document.createElement('button'); b.type = 'button'; b.onclick = () => { if (!busy()) tapCell(k); }; cells.push(b); } while (loose.length < G.n) { const k = loose.length, b = document.createElement('button'); b.type = 'button'; b.onclick = () => { if (!busy()) { unlock(); const i = G.order[k]; if (inTray(i)) send(i); } }; b.onfocus = () => { const q = slots().get(G.order[k]); if (q && keys) { scroll = clamp(L.side ? scroll + q.y - L.well.y - L.well.h / 2 : scroll + q.x - L.well.x - L.well.w / 2, 0, maxScroll()); dirty.tray = true; wake(); overlay(); } }; loose.push(b); }
  if (A.childElementCount !== G.n) A.replaceChildren(...cells.slice(0, G.n)); if (B.childElementCount !== G.n) B.replaceChildren(...loose.slice(0, G.n));
  for (let k = 0; k < G.n; k++) { const l = atCell(k, L.board), i = G.at[k], b = cells[k]; box(b, l.x - l.w / 2, l.y - l.h / 2, l.w, l.h); b.setAttribute('aria-label', i == null ? `Place ${k + 1} of ${G.n}, empty${k === next ? ', the next word goes here' : ''}` : `${G.t[i]}, place ${k + 1} of ${G.n}, ${G.ok[k] ? 'in its place' : 'not its place yet, press to take it back'}`); }
  const S = slots(); let jump = false; G.order.forEach((i, k) => { const b = loose[k], q = S.get(i); if (!q) { if (had === b) jump = true; b.hidden = true; return; } b.hidden = false; box(b, q.x - q.w / 2, q.y - q.h / 2, q.w, q.h); b.setAttribute('aria-label', `“${G.t[i]}” in the tray`); });
  if (jump) { const k = loose.indexOf(had), n = [...loose.slice(k), ...loose.slice(0, k)].slice(0).find(b => !b.hidden && b.parentNode === B); (n || cells.find((b, k) => k < G.n && !G.ok[k]) || cells[0]).focus({ preventScroll: true }); }
}

/* ---------- menu ---------- */
const mbox = $('#box'); let shieldT = 0, from = null;
const row = (t, f, cls = '') => { const b = document.createElement('button'); b.type = 'button'; b.className = 'row ' + cls; b.innerHTML = '<span></span>'; b.firstChild.textContent = t; b.onclick = () => { if (performance.now() >= shieldT) f(); else shieldT = performance.now() + 300; }; return b; };
function fill(name, kids, wide) { mbox.setAttribute('aria-label', name); mbox.replaceChildren(...kids); const w = (wide ? 260 : 210) * Math.max(1, Math.min(L.T, 1.5)), k = L.key, x = L.side ? k.x + k.d + 8 : L.S.r - w, y = L.side ? L.S.y : k.y + k.d + 4; Object.assign(mbox.style, { width: Math.min(w, L.W - 16) + 'px', left: Math.max(8, x) + 'px', top: y + 'px', maxHeight: L.S.b - y + 'px' }); shieldT = menuOpen === 'new' ? 0 : performance.now() + 300; menuOpen = true; (mbox.querySelector('button') || mbox).focus({ preventScroll: true }); }
function ask() { if (busy()) return; drop(); G.ms = clock(); ticking = 0; from = document.activeElement; menuOpen = 'new'; for (const s of ['#barrier', '#menu-x', '#box']) $(s).hidden = false; $('#play').inert = true; menu(); }
function menu() { fill('Menu', [row('Back to Home', () => { shut(); home(); }), row('Keep Playing', shut), row('Restart', again), row('Settings', settings)]); }
function again() { const n = document.createElement('p'); n.className = 'note'; n.textContent = 'Start this puzzle again?'; fill('Start this puzzle again?', [n, row('Keep Playing', shut), row('Restart', () => { shut(); open(G.p, true); })]); }
const head = t => { const h = document.createElement('p'); h.className = 'ttl'; h.textContent = t; return h; };
const flip = (t, k, f) => { const b = row(t, () => { opt[k] = !opt[k]; b.setAttribute('aria-checked', opt[k]); store.set('settings', opt); f && f(); }); b.setAttribute('role', 'switch'); b.setAttribute('aria-checked', opt[k]); b.append(Object.assign(document.createElement('i'), { className: 'sw' })); return b; };
const pickOne = (name, list, now, f) => { const d = document.createElement('div'); d.className = 'themes'; d.setAttribute('role', 'radiogroup'); d.setAttribute('aria-label', name); d.append(Object.assign(document.createElement('b'), { textContent: name, ariaHidden: 'true' }), document.createElement('div')); for (const [v, t] of list) { const b = document.createElement('button'); b.type = 'button'; b.textContent = t; b.setAttribute('role', 'radio'); b.setAttribute('aria-checked', now === v); b.onclick = () => { if (b.getAttribute('aria-disabled') === 'true') return; d.querySelectorAll('button').forEach(x => x.setAttribute('aria-checked', x === b)); f(v); }; d.lastChild.append(b); } return d; };
function settings() {
  const s = row('Sound', soundBox); s.append(Object.assign(document.createElement('em'), { textContent: '\u203A', ariaHidden: 'true' }));
  fill('Settings', [head('Settings'), s, pickOne('Theme', [['light', 'Light'], ['dark', 'Dark'], ['default', 'Default']], opt.theme, v => { opt.theme = v; store.set('settings', opt); dress(); }), flip('Keep screen on', 'awake', awake), row('Done', shut, 'fin')], true);
}
/* The Jigsaw's Sound page (lib/features/menu/sound_screen.dart) in the box, the same words and the same locks. This draft has no music. */
function soundBox() {
  const p = pickOne('Piece Snap Feedback', [['chime', 'Chime'], ['haptic', 'Haptic'], ['off', 'Off']], snapMode(), v => { opt.snap = v; store.set('settings', opt); }), note = document.createElement('small'); p.append(note);
  const dim = () => { const [c, h] = p.querySelectorAll('button'); c.setAttribute('aria-disabled', !opt.sound); h.setAttribute('aria-disabled', !buzzes);
    note.replaceChildren(...[...(opt.sound ? ['Haptic is one gentle tap. Chime plays only while Sound effects is on.'] : ['Sound effects are currently muted', 'Haptic is one gentle tap when a piece snaps in.']), ...(buzzes ? [] : [phone ? 'This browser can\u2019t vibrate' : 'This device has no vibration motor'])].map(t => Object.assign(document.createElement('span'), { textContent: t }))); };
  dim(); fill('Sound', [head('Sound'), flip('Sound effects', 'sound', () => { if (!opt.sound) hush(); dim(); }), p, row('Done', shut, 'fin')], true);
}
function shut() { if (!menuOpen) return; menuOpen = false; for (const s of ['#barrier', '#menu-x', '#box']) $(s).hidden = true; $('#play').inert = false; ticking = performance.now(); if (keys) $('#menu-key').focus({ preventScroll: true }); dirtyAll(); wake(); }
$('#menu-key').addEventListener('click', ask); $('#menu-x').addEventListener('click', shut); $('#barrier').addEventListener('click', shut);
mbox.addEventListener('keydown', e => { if (e.key !== 'Tab') return; const b = [...mbox.querySelectorAll('button')], a = b.indexOf(document.activeElement); e.preventDefault(); b[(a + (e.shiftKey ? b.length - 1 : 1)) % b.length].focus(); });

/* ---------- clock, sound, screen ---------- */
let ticking = 0; const clock = () => G.ms + (ticking ? performance.now() - ticking : 0);
document.addEventListener('visibilitychange', () => { if (!G || G.over) return; if (document.hidden) { drop(); G.ms = clock(); ticking = 0; save(); } else if (!menuOpen && !$('#play').hidden) { ticking = performance.now(); awake(); dirtyAll(); wake(); } }); addEventListener('pagehide', () => { if (G && !G.over) { G.ms = clock(); ticking = ticking && performance.now(); save(); } });
let ac = null, bufs = {}, playing = {};
/* A word in its place: one 60 ms tap or the chime or nothing, as in the Jigsaw (playPlace in audioplayers_sound_service.dart). The tap is
   not a sound, so Sound effects does not silence it. Untouched, the choice is Haptic where the page can vibrate and Chime where it can't. */
const agent = navigator.userAgent || '', phone = /Android|iPhone|iPad/.test(agent) || (/Mac/.test(agent) && navigator.maxTouchPoints > 1); let buzzes = /Android/.test(agent) && typeof navigator.vibrate === 'function';
const snapMode = () => opt.snap && (opt.snap !== 'haptic' || buzzes) ? opt.snap : buzzes ? 'haptic' : 'chime', buzz = () => { try { return navigator.vibrate(60) !== false; } catch (e) { return false; } };
function snapped() { const m = snapMode(); if (m === 'off') return; if (m === 'haptic') { if (buzz()) { window.PF_LOG && PF_LOG.push('tap'); return; } if (navigator.userActivation?.hasBeenActive !== false) buzzes = false; } sound('place'); }   // refused by the page: the chime instead
function hush() { for (const k in playing) { try { playing[k].stop(); } catch (e) { /* over already */ } } playing = {}; }
function unlock() { try { if (!ac) { const A = window.AudioContext || window.webkitAudioContext; if (!A) return; try { if (navigator.audioSession) navigator.audioSession.type = 'ambient'; } catch (e) { /* older system */ } ac = new A(); for (const k in PF_SOUNDS) { const s = atob(PF_SOUNDS[k]), a = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) a[i] = s.charCodeAt(i); ac.decodeAudioData(a.buffer, b => { bufs[k] = b; }, () => {}); } } if (ac.state !== 'running') ac.resume().catch(() => {}); } catch (e) { /* no sound here */ } }
for (const k of ['pointerdown', 'pointerup', 'keydown']) addEventListener(k, unlock, true);
function sound(k) { if (!opt.sound) return; window.PF_LOG && PF_LOG.push(k); if (!ac) return; const b = bufs[k]; if (!b) return; try { if (playing[k]) playing[k].stop(); const s = ac.createBufferSource(); s.buffer = b; s.connect(ac.destination); s.start(); playing[k] = s; } catch (e) { /* no sound here */ } }   // a new chime cuts the old one, never the finish
let lock = null; async function awake() { try { if (opt.awake && navigator.wakeLock && !lock) { lock = await navigator.wakeLock.request('screen'); lock.addEventListener('release', () => { lock = null; }); } else if (!opt.awake && lock) await lock.release(); } catch (e) { lock = null; } }

/* ---------- screens ---------- */
function fit() {
  if (!G || $('#play').hidden) return; drop(); glides = []; slide = { from: new Map(), t: 1 }; measure(); sprites.clear(); bakeKey = ''; D = Math.min(3, window.devicePixelRatio || 1); for (const l of [board, tray, air]) { l.cv.width = Math.round(L.W * D); l.cv.height = Math.round(L.H * D); } airClean = false;       // cleared by a real stroke: WebKit can go on showing a canvas that was only resized
  boardNow = L.board; const put = (s, x, y) => { const e = $(s); e.style.left = x + 'px'; e.style.top = y + 'px'; return e; }; put('#name', L.name.x, L.name.y); const k = L.key; put('#menu-key', k.x + k.d / 2 - 24, k.y + k.d / 2 - 24).style.setProperty('--in', (48 - k.d) / 2 + 'px'); put('#menu-x', k.x + k.d / 2 - 24, k.y + k.d / 2 - 24).style.setProperty('--in', (48 - k.d) / 2 + 'px');
  put('#c-prev', L.ctl.prev - 35, L.ctl.y); put('#c-hint', L.ctl.hint - 35, L.ctl.y); const a = put('#almost', L.well.x + 12, L.well.y); Object.assign(a.style, { width: L.well.w - 24 + 'px', height: L.well.h + 'px', display: 'grid', placeItems: 'center' });
  const f = $('#first'), fw = Math.min(L.board.w - 24, 330 * L.chrome); f.style.width = fw + 'px'; put('#first', L.board.x + (L.board.w - fw) / 2, 0).style.top = L.board.y + (L.board.h - f.offsetHeight) / 2 + 'px';
  if (end) { panel.style.opacity = 1; setPanel(); settled(); if (panel.classList.contains('revealed')) roll.scrollTop = roll.scrollHeight; } else placeBadge(0); badge(); overlay(); dirtyAll(); if (menuOpen) shut(); wake();
}
let sizeT = 0; const resized = () => { clearTimeout(sizeT); sizeT = setTimeout(fit, 60); }; new ResizeObserver(resized).observe(app); matchMedia('(resolution: 1dppx)').addEventListener?.('change', resized);
function open(p, fresh) {
  if (G && !G.over && !fresh) { G.ms = clock(); save(); } deal(p, fresh ? null : store.get('g.' + p.id, null)); if (fresh) save(); $('#home').hidden = true; $('#play').hidden = false; $('#play').inert = false; panel.hidden = true; panel.className = ''; readyT = 0; armed = false; clearTimeout(armT); chrome(1); inert(false); ready = false; store.set('last', p.id);
  $('#almost').textContent = 'Almost. The plain pieces belong somewhere else.'; $('#first').textContent = 'Put the words in order. Each word in its place brings back its piece of the painting.'; $('#first').classList.toggle('on', !G.moved && !store.get('told', 0)); $('#almost').classList.remove('on');
  fit(); showHints(); almost(); picture(p.id, () => { if (G.p === p) { ready = true; bakeKey = ''; dirtyAll(); wake(); } }); setTimeout(() => { if (G.p === p) ready = true; }, 4000); const k = LIST.indexOf(p); setTimeout(() => picture(LIST[(k + 1) % LIST.length].id), 1500);
  ticking = performance.now(); awake(); if (keys) $('#menu-key').focus({ preventScroll: true });
}
$('#surface').addEventListener('pointerup', () => { if (G && G.moved) store.set('told', 1); });
function home() {
  if (G && !G.over) { G.ms = clock(); save(); } ticking = 0; G = null; end = null; if (lock) lock.release().catch(() => {}); $('#play').hidden = true; const H = $('#home'); H.hidden = false;
  $('#wall').replaceChildren(...LIST.map(p => { const li = document.createElement('li'), b = document.createElement('button'), s = store.get('g.' + p.id, null), n = p.toks.length, on = s && !s.over ? s.loc.filter((c, i) => c === i).length : 0, done = store.get('done.' + p.id, 0); b.type = 'button'; b.innerHTML = '<span class="fr"><img alt=""></span><b></b><small></small>'; const im = b.querySelector('img'); im.src = `img/t-${p.id}.webp`; im.width = 420; im.height = Math.round(420 * p.h / p.w); im.style.width = p.w >= p.h ? '100%' : 'auto'; im.style.height = p.w >= p.h ? 'auto' : '100%'; b.children[1].textContent = p.title; b.lastChild.textContent = on ? `${on} of ${n} words` : done ? `${n} words · finished` : `${n} words`; b.onclick = () => open(p, !!(s && s.over)); li.append(b); return li; })); H.scrollTop = 0; if (keys) $('#wall button').focus();
}
night.addEventListener?.('change', dress);
const start = () => { textScaleNow(); dress(); app.classList.remove('booting'); const want = (location.hash || '').slice(1), p = LIST.find(p => p.id === want) || LIST.find(p => p.id === store.get('last', '')) || LIST[0], s = store.get('g.' + p.id, null); if (want === 'home') home(); else open(p, s && s.over); };
const textScaleNow = () => { const T = textScale(); root.style.setProperty('--t', T); root.style.setProperty('--c', clamp(T, .85, 1.35)); };
const fonts = document.fonts && document.fonts.load ? Promise.all(['600 20px Fraunces', 'italic 400 11px Fraunces', '400 16px Atkinson', '700 14px Atkinson'].map(f => document.fonts.load(f, 'Words 0123'))) : Promise.resolve(); let begun = false; const begin = () => { if (!begun) { begun = true; start(); } else { widths.clear(); if (G) fit(); } }; fonts.then(begin, begin); setTimeout(() => { if (!begun) begin(); }, 2500);
window.PF = { get G() { return G; }, get L() { return L; }, get end() { return end; }, get glides() { return glides; }, get held() { return held; }, get soak() { return soak; }, slots: () => slots(), cell: c => atCell(c), sizeOf: i => [fitB(i, G.k.indexOf(G.k[i])), L.side ? fitT(i, L.colW, L.ft) : L.ft], open, home, fit, opt, dress, max: () => maxScroll(), get scroll() { return scroll; }, see: v => { scroll = clamp(v, 0, maxScroll()); dirtyAll(); wake(); overlay(); }, LIST };
})();
