/* PaperFox draft: "the last piece".
   Home: the painting cut as a jigsaw; pieces turn over on opening; the game's own fox keeps the last piece.
   Ten paintings (two from each theme) take turns there, one per fresh open: js/picks.js.
   Room: 25 paintings hung in their true proportions; lit means unlocked.
   Play: the portrait layout maths of PR 205 (vintage_layout.dart), so the geometry is the game's; only the look is new.
   Tapping a tray piece places it (the real game drags). */
(function () {
'use strict';
const $ = (s, r) => (r || document).querySelector(s);
const $$ = (s, r) => [...(r || document).querySelectorAll(s)];
const stage = $('#stage'), D = window.PF_DATA;
/* a tablet held upright (chat 24/12, 19:51, "Rộng hết màn"): a window at least 600 wide that is taller than wide (the
   window decides, not the draft's frame, since round 18: sizeFrame()). The frame then fills the width (#stage.wide) and
   the screens drawn for a phone scale by --tk: how much taller the frame is than a phone's 384x783, from 1 to 1.7 (TK). A phone, and a tablet held sideways, keep the 384 column and
   tk 1, so their layouts do not change.
   A tablet held sideways (chat 24/12, 21:06, "Vẽ bản ngang"): a window whose short side is at least 600 and that is
   wider than tall. The frame fills the window (#stage.wide) and every screen takes a layout of its own
   (#stage.tab-land, LAND): home, the gallery wall and the painting view are drawn for the width; play and the finished
   screen follow PR #205's landscape maths (vintage_layout.dart). Its sizes scale by tk from the frame's height: 1 up to
   620 high, at most 1.6. A phone held sideways (short side under 600) is not part of it. */
let TK = 1, LAND = false, UP = false, BIGL = false, BIGU = false, SFS = 17;
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
function sizeFrame() {
  const bar = parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--bar-h')) || 38;
  const vw = document.documentElement.clientWidth || innerWidth;
  /* upright or sideways is the window's, not the draft's frame (38 lower for the draft's bar): a foldable opened at
     852x883 is upright, as in the game (chat 25/12, in 8052178511, item 2; review of 4bea8e4, C-10) */
  const upright = innerHeight >= vw, side = !upright && Math.min(vw, innerHeight) >= 600, wide = (upright && vw >= 600) || side;
  stage.classList.toggle('wide', wide);
  const W = stage.clientWidth, H = stage.clientHeight, up = upright && W >= 600;
  LAND = side && W >= 600; UP = up;   /* LAND or UP: PR #205's shortest side of 600 or more, sideways or upright */
  TK = up ? Math.round(Math.min(1.7, Math.max(1, Math.min(W / 384, H / 783))) * 1000) / 1000
    : LAND ? Math.round(Math.min(1.6, Math.max(1, H / 620)) * 1000) / 1000 : 1;
  /* a large tablet, one rule for both PRs, set by the coordinating session after the second look at the local round 13 build (comment on largeTablet in vintage_layout.dart) and kept in chat 25/12 (8052005632, item 3; 8052178511, item 2; not §0): the window's short side is 700
     or more and its long side 1000 or more, the same held upright or sideways, measured on the window, not on the draft's
     frame (38 lower for the draft's bar). 768x1024, 1024x768, 800x1280, 1280x800, 1366x1024 are large; 600x960, 960x600
     and opened foldables are not */
  const big = Math.min(vw, innerHeight) >= 700 && Math.max(vw, innerHeight) >= 1000;
  BIGL = LAND && big; BIGU = up && big;
  /* the story's size upright (chat 25/12, in 8052304288, item 1): 17 under 600 wide; from 600 it grows with the window's
     width, (width - 47) / 36 rounded half up, from 17 to 21, so 18 from 677, 19 from 713, 20 from 749 and 21 from 785.
     Sideways 16, or 21 on a large tablet (8052178511, item 2). Until round 18 the draft used (width - 31) / 36, copied
     from PR #205's panel formula (review of 4bea8e4, C-01) */
  SFS = up ? clamp(Math.floor((vw - 47) / 36 + .5), 17, 21) : LAND ? (BIGL ? 21 : 16) : 17;
  stage.classList.toggle('tab-up', up); stage.classList.toggle('tab-land', LAND); stage.classList.toggle('big-land', BIGL);
  stage.style.setProperty('--tk', TK); stage.style.setProperty('--sfs', SFS + 'px'); stage.style.setProperty('--sfd', Math.round(55 * SFS / 17) + 'px');
}
sizeFrame();
/* "Swap painting" is an explicit ask to watch the motion, so it plays even when the phone asks for less motion */
const reduce = () => !stage.classList.contains('force') && matchMedia('(prefers-reduced-motion: reduce)').matches;
const css = n => getComputedStyle(stage).getPropertyValue(n).trim();
const el = (tag, cls, html) => { const e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; };
const put = (n, x, y, w, h) => { n.style.left = x + 'px'; n.style.top = y + 'px'; if (w != null) n.style.width = w + 'px'; if (h != null) n.style.height = h + 'px'; };
const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;');
const dprOf = () => Math.min(window.devicePixelRatio || 1, 3);
const q = new URLSearchParams(location.search);
const loaded = im => new Promise(r => { if (im.complete && im.naturalWidth) r(); else { im.addEventListener('load', r, { once: true }); im.addEventListener('error', r, { once: true }); } });
const rectIn = e => { const a = e.getBoundingClientRect(), b = stage.getBoundingClientRect(); return { x: a.left - b.left, y: a.top - b.top, w: a.width, h: a.height }; };

/* ---------- engraved scale ---------- */
function scaleSVG(n, done) {
  const step = 10, W = n * step;
  let a = '', b = '';
  for (let i = 0; i < n; i++) { const x = i * step + step / 2, h = (i % 5 === 4 || i === 0) ? 10 : 5.5, seg = `M${x},11v-${h}`; if (i < done) a += seg; else b += seg; }
  return `<svg viewBox="0 0 ${W} 11" preserveAspectRatio="none" aria-hidden="true">
  <path d="M0,10.5H${W}" stroke="var(--slot)" stroke-width="1" vector-effect="non-scaling-stroke" fill="none" opacity=".75"/>
  <path d="${b}" stroke="var(--slot)" stroke-width="1" vector-effect="non-scaling-stroke" fill="none" opacity=".62"/>
  <path d="${a}" stroke="var(--ink)" stroke-width="2.2" vector-effect="non-scaling-stroke" fill="none"/></svg>`;
}
const KEYHOLE = '<svg viewBox="0 0 20 20" aria-hidden="true"><path d="M10 3.2a3.9 3.9 0 0 1 2.2 7.1l1.5 6.5H6.3l1.5-6.5A3.9 3.9 0 0 1 10 3.2z"/></svg>';
const ROMAN = ['I', 'II', 'III', 'IV', 'V'];
const INST = { the_met: 'The Met', rijksmuseum: 'Rijksmuseum', cleveland_museum_of_art: 'Cleveland Museum of Art', national_gallery_of_art: 'National Gallery of Art', smithsonian: 'Smithsonian' };

/* ---------- sample state (what a new player has after a few days) ---------- */
const ROOMS = [{ id: 'animals', name: 'Animals' }, { id: 'landscapes', name: 'Landscapes' }, { id: 'space', name: 'Space' }, { id: 'maps', name: 'Maps' }, { id: 'landmarks', name: 'Landmarks' }];
const FREE = 2, SOLVED = new Set(['a1p1', 'landscapes_1_01', 'landmarks_1_01']);
/* the paintings that take turns on the home screen; the one showing is the puzzle "on the table" (5 of 16 placed) */
const PK = {}; (window.PF_PICKS || []).forEach(p => { if (D[p.id]) { PK[p.id] = p; D[p.id].story = p.story; } });
/* the order of the turns: each neighbour comes from another theme and has other colours; since 29/12 only short or middling names ("chỉ chọn tên ngắn hoặc vừa thôi"), five replaced ("1 B còn lại A"; the old five in ALBUM-UI.md section 6) */
const TURN = ['landscapes_1_19', 'a1p5', 'landmarks_1_19', 'maps_1_21', 'space_1_12', 'landscapes_1_21', 'a1p13', 'landmarks_1_02', 'maps_1_16', 'space_1_23'].filter(id => PK[id]);
/* 24/12, 16:31: without the Level 1 Pack only free paintings take turns (a new player has not tried the game yet and
   must not be met by a painting to buy); the first two of every theme are free (freePuzzlesPerTheme 2 in
   config/game_config.json), and landmarks_1_02 is the only free one of the ten, so landscapes_1_02 joins it */
const TURN_FREE = ['landmarks_1_02', 'landscapes_1_02'].filter(id => PK[id] && D[id].pos <= FREE && !D[id].mp);
const turns = () => (S.pack ? TURN : TURN_FREE);
const nextTurn = () => { const T = turns(); return T[(T.indexOf(NOW) + 1) % T.length]; };
const TURN_KEY = 'pf-home-turn';
let NOW = TURN[0];
const itemsOf = id => Object.values(D).filter(p => p.theme === id).sort((a, b) => a.pos - b.pos);
const isOpen = p => !p.mp && (S.pack || p.pos <= FREE);
const roomOf = id => ROOMS.findIndex(r => r.id === D[id].theme);
const S = { room: roomOf(NOW), pack: !!q.get('pack'), view: NOW };   /* known before the first pick */
const shortTitle = id => (PK[id] && PK[id].short) || D[id].title;
/* labels carry the whole name everywhere (answer of 23/12, 23:32): a long name wraps to more, smaller lines and is
   never shortened or cut; fitTitle and fitName keep it clear of the frame, board, buttons and fox */
const labelTitle = id => D[id].title;
/* catalogue number: room order x 25 + place in the room (the draft's numbering, not the manifest's). The number
   belongs to the slot, not the painting: a replacement painting put in the same place takes the same number */
const catNo = id => roomOf(id) * 25 + D[id].pos;
const maker = id => String(D[id].creator || '').replace(/\s*\(.*\)\s*$/, '');
/* a fresh open shows the painting after the one shown last time; with nothing remembered it starts anywhere */
function firstPick() {
  const want = q.get('pick'); if (want && PK[want]) return want; if (want && TURN[+want - 1]) return TURN[+want - 1];
  let last = null; try { last = localStorage.getItem(TURN_KEY); } catch (e) { last = null; }
  /* the remembered painting may belong to the other list (the pack was bought, or the switch moved): then any of this one */
  const T = turns(), i = T.indexOf(last); return i < 0 ? T[Math.floor(Math.random() * T.length)] : T[(i + 1) % T.length];
}

/* ---------- jigsaw geometry (tab as in piece_path.dart: depth .20, head .32, neck .18 of the cell) ---------- */
function rng(seed) { return () => (seed = (seed * 16807) % 2147483647) / 2147483647; }
/* one edge of true length len; the knob is sized by u (PLAY-1 §2.5: u = sqrt(cellW * cellH)) and sits at the edge's
   true centre. For a square cell u = len, which gives exactly the old shape (neck .41/.59, control points .28/.34). */
function edge(c, len, s, u = len) {
  if (!s) { c.lineTo(len, 0); return; }
  const d = -s * u, m = len / 2;
  c.lineTo(m - u * .09, 0);
  c.bezierCurveTo(m - u * .22, d * .05, m - u * .16, d * .20, m, d * .20);
  c.bezierCurveTo(m + u * .16, d * .20, m + u * .22, d * .05, m + u * .09, 0);
  c.lineTo(len, 0);
}
function piecePath(ctx, s, t, sy = s) {   /* s x sy cell; knobs keep one size on all four sides (u), not stretched per axis */
  const pts = [], u = Math.sqrt(s * sy);
  const rec = { lineTo: (x, y) => pts.push(['L', x, y]), bezierCurveTo: (a, b, c, d, e, f) => pts.push(['C', a, b, c, d, e, f]) };
  const run = (x0, y0, ang, sd, len) => { const st = pts.length; edge(rec, len, sd, u); const c = Math.cos(ang), sn = Math.sin(ang);
    for (let i = st; i < pts.length; i++) { const p = pts[i]; for (let j = 1; j < p.length; j += 2) { const x = p[j], y = p[j + 1]; p[j] = x0 + x * c - y * sn; p[j + 1] = y0 + x * sn + y * c; } } };
  run(0, 0, 0, t.t, s); run(s, 0, Math.PI / 2, t.r, sy); run(s, sy, Math.PI, t.b, s); run(0, sy, -Math.PI / 2, t.l, sy);
  ctx.beginPath(); ctx.moveTo(0, 0);
  for (const p of pts) p[0] === 'L' ? ctx.lineTo(p[1], p[2]) : ctx.bezierCurveTo(p[1], p[2], p[3], p[4], p[5], p[6]);
  ctx.closePath();
}
window.PF_PIECE = piecePath; window.PF_G = () => P.G; window.PF_HG = () => HG; window.PF_FST = fitStoryTitle; window.PF_LP = () => { layoutPlay(); drawBoard(); };   /* hooks for tools/t10_knob.js (knobs), tools/t14_floor.js (board and home painting size) and tools/t18_split.js (the play layout again after a test name) */

/* ---------- HOME: the painting as a framed puzzle under two stage lights ---------- */
const img = new Image(), heroImg = new Image();   /* the square board for play, and the same painting cut for the tall home frame */
const backImg = new Image(); backImg.src = 'img/back.webp';
/* put a painting on the table: pictures, the home label, the play header and the story all follow it */
function fillPick() {   /* a painting that a test opened with ?pick= and that is in neither list of turns keeps its row, so a check that turns away and back finds it again (since 29/12 landscapes_1_13, which the long-name checks use, takes no turn) */
  const pk = $('#pick'); if (!pk) return; const T = turns(), w = q.get('pick'), keep = PK[w] && !TURN.includes(w) && !TURN_FREE.includes(w) ? w : null;
  pk.innerHTML = T.map((id, k) => `<option value="${id}">${k + 1}. ${esc(shortTitle(id))} (${esc(ROOMS[roomOf(id)].name)})</option>`).join('') +
    [...new Set([NOW, keep])].filter(id => id && PK[id] && !T.includes(id)).map(id => `<option value="${id}">${id === NOW ? 'Now' : 'Pick'}: ${esc(shortTitle(id))} (${esc(ROOMS[roomOf(id)].name)})</option>`).join('');
  pk.value = NOW;
}
/* a painting that is not bought shows dimmed with the lock on the home screen too, and Continue becomes the way to the Store */
const nowLocked = () => !isOpen(D[NOW]);
const storeNote = () => toast('Draft note: not bought yet; the game opens the Store for the Level 1 Pack');
function syncLock() {
  const lk = nowLocked(); $('#home').classList.toggle('locked', lk); $('#h-lock').hidden = !lk; $('#h-cta').textContent = lk ? 'Store' : 'Continue';
  $('#home-lock').innerHTML = KEYHOLE; $('#h-lock .lockdisc').innerHTML = KEYHOLE;
}
function setNow(id) {
  if (!PK[id]) id = turns()[0];
  NOW = id; S.view = id; syncLock(); const p = D[id], k = roomOf(id);
  const hero = loadHero(id); img.src = `img/b-${id}.webp`; $('#peek').src = `img/b-${id}.webp`;
  $('#h-eyebrow').textContent = `${ROOMS[k].name} · No. ${catNo(id)}`;   /* the catalogue number takes the room numeral's place on this narrow label */ $('#h-title').textContent = labelTitle(id); $('#h-by').textContent = [maker(id), p.year].filter(Boolean).join(', ');
  $('#p-name').textContent = labelTitle(id); $('#s-title').textContent = p.title; $('#s-by').textContent = [maker(id), p.year].filter(Boolean).join(' · ');
  $('#s-text').textContent = p.story || '';
  fillPick();
  try { localStorage.setItem(TURN_KEY, id); } catch (e) { /* no storage: the next open starts anywhere */ }
  return hero;
}
function loadHero(id) { return new Promise(r => { let alt = false; heroImg.onload = () => { r(); if (heroImg.dataset.need) { delete heroImg.dataset.need; if (booted && cur === 'home' && !giving) relayout(true); else heroStale = true; } };   /* away from home, or the fox mid-give: home is rebuilt when it next shows (review 25/12) */ heroImg.onerror = () => { if (alt) r(); else { alt = true; heroImg.src = `img/b-${id}.webp`; } }; heroImg.src = `img/h-${id}.webp`; }); }
/* the label is narrow: a long title steps down in size until it takes no more room than two lines at full size;
   a very long whole name then takes more lines at 17 px, the floor (17 as seen, in the game too, about 12.6 sp at a system
   text size of 1.35: chat 25/12, in 8050884949, item 4), then a 700 weight and tighter
   spacing; if it still does not fit, the home painting gives up a row of pieces (buildHero), so the label never rises
   over the frame */
function fitTitle() {
  const t = $('#h-title'), lab = t.closest('.lab');
  t.style.fontSize = ''; t.style.fontWeight = ''; t.style.letterSpacing = ''; t.style.webkitLineClamp = ''; t.style.display = 'block'; lab.classList.remove('tight');
  const cs = getComputedStyle(t), max = parseFloat(cs.fontSize) || 27, room = (LAND ? 4 : 2) * parseFloat(cs.lineHeight) + 1.5;   /* sideways the column is tall: four lines at full size */
  const wide = () => t.scrollWidth > t.clientWidth + 1;
  const ar = document.querySelector('#home .archive'), lc = getComputedStyle(lab);   /* the label sits in the band between the frame and the archive strip; it must stay inside it */
  /* layout positions inside the table (whose top is the frame's bottom), so a running ink-in transform cannot fool it */
  const onFrame = () => { const top = lab.offsetTop + parseFloat(lc.paddingTop), bot = lab.offsetTop + lab.offsetHeight - parseFloat(lc.paddingBottom);
    return top < 4 || (!!ar && bot > ar.offsetTop - 4); };
  let fs = max;
  while (fs > 17 && t.clientWidth && (wide() || t.offsetHeight > room)) { fs = Math.max(17, fs - 1); t.style.fontSize = fs + 'px'; }   /* never below 17 as seen, also from a tablet's size, which is not a whole number */
  if (t.clientWidth && (wide() || onFrame())) { t.style.fontWeight = '700'; t.style.letterSpacing = '0'; }   /* a long name: a lighter cut fits more letters per line */
  if (t.clientWidth && onFrame()) lab.classList.add('tight');   /* then the label's own gaps close up a little */
  t.style.display = '';   /* no line limit and no ellipsis */
  return onFrame() ? Math.ceil(lab.offsetTop + lab.offsetHeight - parseFloat(lc.paddingBottom) - (ar ? ar.offsetTop - 4 : 1e9)) : 0;   /* px still missing, if any */
}
/* the play header carries the whole name, never below 17 px (17 as seen, in the game too): one line, stepping down from 21 to
   17; still too long, it wraps at 17 (unlike PR #205, which wraps at 21 first: section 5, point 38). Returns the block's
   heights for geom(): wanted, the block as set with the 7 above and 6 below that PR #205 keeps (its areaHeight), and least,
   the block at 17 wrapped (its leastHeight). The block is the name, 3, and the theme line. */
function fitName() {
  const b = $('#p-name'), box = $('#p-title'), sub = $('#p-sub');
  box.classList.remove('bare'); sub.hidden = false; box.style.height = ''; box.style.paddingTop = '';
  const block = () => b.offsetHeight + 3 + sub.offsetHeight;
  b.classList.add('wrap'); b.style.fontSize = '17px'; const least = block();
  box.classList.add('bare'); sub.hidden = true; const bare = b.offsetHeight; box.classList.remove('bare'); sub.hidden = false;   /* PR #205's bare least (586b21e) */
  b.classList.remove('wrap'); b.style.fontSize = ''; let fs = 21; const wide = () => b.scrollWidth > b.clientWidth + 1;
  while (fs > 17 && b.clientWidth && wide()) { fs -= 1; b.style.fontSize = fs + 'px'; }
  if (b.clientWidth && wide()) b.classList.add('wrap');
  return { wanted: 7 + block() + 6, least, bare };
}
/* the name inside the area geom() gave it, as PR #205's _PortraitName: the block at the top, at most 7 below the area's top,
   centred when it is shorter; set at 17 wrapped when it does not fit as it is; with the gaps closed and still short, the theme
   line goes and the lines close to 1.0 (bare); still short, it is cut after the lines that fit (an exempt window, section 21) */
function placeName(G) {
  const b = $('#p-name'), box = $('#p-title'), sub = $('#p-sub'), room = G.nameH;
  put(box, 52, G.nameTop, G.W - 60 - G.nameR); box.style.height = room + 'px';
  let block = b.offsetHeight + 3 + sub.offsetHeight;
  if (block > room - 6 + .01) { b.classList.add('wrap'); b.style.fontSize = '17px'; block = b.offsetHeight + 3 + sub.offsetHeight; }
  if (block > room + .01 && G.tight) { box.classList.add('bare'); sub.hidden = true; block = b.offsetHeight; }
  /* still short of room: an exempt window (8055136060, item 3; section 21). The name stays at 17 and is cut after the last
     whole line that fits, with no "…" (8052005632): the lines open to 1.25, so that no letter of the next line peeks in */
  if (block > room + .01) {
    box.classList.add('cut'); const lh = parseFloat(getComputedStyle(b).lineHeight) || 21.25, n = Math.max(1, Math.floor(room / lh));
    b.style.maxHeight = (n * lh) + 'px'; $('#play').dataset.exempt = '1'; block = n * lh;
  }
  box.style.paddingTop = clamp((room - block) / 2, 0, 7) + 'px';
}
let HG = null, GAP = null, HT = null;
function heroGeom(less) {   /* less: rows the painting gives up so that a long name keeps 17 px (see buildHero) */
  if (LAND) return heroGeomL();
  const W = stage.clientWidth, H = stage.clientHeight, cols = 5, F = W < 372 ? 8 : Math.round(10 * TK), iw = W - 2 * F, cell = iw / cols;
  const full = clamp(Math.floor((H - 2 * F - Math.round(246 * TK)) / cell), 3, 8), rows = Math.max(3, full - (less || 0));   /* 246: the label's room, scaled on a tablet */
  return { W, H, F, cols, rows, full, cell, iw, ph: rows * cell, fh: rows * cell + 2 * F, m: Math.ceil(cell * .27) };
}
/* sideways: the framed painting fills the height at the left and is as wide as the column at the right allows (at
   least 320 x tk for the wall label and the fox). Its pieces stay square: of the row counts that keep a piece at
   least 96 x tk, the one that gives the widest painting, five or six rows on a tie. */
function heroGeomL() {
  const W = stage.clientWidth, H = stage.clientHeight, F = Math.round(10 * TK), side = Math.round(320 * TK), least = 96 * TK;
  let best = null;
  for (let rows = 4; rows <= 8; rows++) {
    const cell = (H - 2 * F) / rows; if (cell < least && best) break;
    const cols = Math.floor((W - side - 2 * F) / cell); if (cols < 4) continue;
    const pw = cols * cell + 2 * F;
    if (!best || pw > best.pw + .5 || (Math.abs(pw - best.pw) <= .5 && Math.abs(rows - 5.5) < Math.abs(best.rows - 5.5))) best = { rows, cols, cell, pw };
  }
  if (!best) { const cell = (H - 2 * F) / 4; best = { rows: 4, cols: 4, cell, pw: 4 * cell + 2 * F }; }
  const { rows, cols, cell } = best;
  return { W, H, F, cols, rows, full: rows, cell, iw: cols * cell, ph: rows * cell, fh: rows * cell + 2 * F, fw: cols * cell + 2 * F, m: Math.ceil(cell * .27), land: true };
}
/* the name plate (two cells) and the menu plate (one cell) are plain rectangles: no knob or hole cuts into the lettering.
   Every edge that meets a plate or the frame is straight. */
const PLATE = (x, y) => y === 0 && (x === 0 || x === 1 || x === HG.cols - 1);
function heroTabs(cols, rows) {
  const r = rng(41), Hh = [], V = [];
  for (let y = 0; y < rows; y++) { Hh[y] = []; V[y] = []; for (let x = 0; x < cols; x++) {
    Hh[y][x] = y === rows - 1 ? 0 : (r() < .5 ? 1 : -1); V[y][x] = x === cols - 1 ? 0 : (r() < .5 ? 1 : -1); } }
  Hh[0][0] = Hh[0][1] = Hh[0][cols - 1] = 0; V[0][0] = V[0][1] = V[0][cols - 2] = 0;
  return (x, y) => ({ t: y ? -Hh[y - 1][x] : 0, r: V[y][x], b: Hh[y][x], l: x ? -V[y][x - 1] : 0 });
}
function heroCanvas() {
  const G = HG, S2 = G.cell + 2 * G.m, c = document.createElement('canvas'), dpr = dprOf();
  c.width = Math.round(S2 * dpr); c.height = Math.round(S2 * dpr); c.style.width = S2 + 'px'; c.style.height = S2 + 'px';
  const g = c.getContext('2d'); g.scale(dpr, dpr); g.translate(G.m, G.m); return [c, g];
}
function seams(g, s, t, dark, light) {
  g.save(); piecePath(g, s, t); g.clip(); g.translate(.9, .9); piecePath(g, s, t); g.lineWidth = 1.3; g.strokeStyle = light; g.stroke(); g.restore();
  piecePath(g, s, t); g.lineWidth = 1; g.strokeStyle = dark; g.lineJoin = 'round'; g.stroke();
}
function heroFront(x, y) {
  const G = HG, [c, g] = heroCanvas(), t = HT(x, y), s = G.cell;
  const SH = heroImg.naturalHeight || 1200, SW = heroImg.naturalWidth || 1200, wr = G.iw / G.ph, pk = PK[NOW] || {};
  let sw = SW, sh = SH; if (SW / SH > wr) sw = SH * wr; else sh = SW / wr;   /* fill the frame, keep the part named in picks.js */
  const sx = (SW - sw) * (pk.hx == null ? .5 : pk.hx), sy = (SH - sh) * (pk.hy == null ? .5 : pk.hy);
  /* a broken picture made drawImage throw ("in the 'broken' state") and stopped the whole home screen halfway, with
     the wordmark and the menu left on top of each other at the corner: a piece with no picture yet is plain card,
     and the home is drawn again when the picture comes (loadHero) */
  const ok = heroImg.complete && heroImg.naturalWidth > 0; if (!ok) heroImg.dataset.need = 1;
  g.save(); piecePath(g, s, t); g.clip(); if (ok) g.drawImage(heroImg, sx, sy, sw, sh, -x * s, -y * s, G.iw, G.ph); else { g.fillStyle = '#4A3A2C'; g.fillRect(-x * s, -y * s, G.iw, G.ph); } g.restore();
  seams(g, s, t, 'rgba(26,17,10,.5)', 'rgba(255,255,255,.18)'); c.className = 'ft'; return c;
}
function heroBack(x, y) {
  const G = HG, [c, g] = heroCanvas(), t = HT(x, y), s = G.cell;
  g.save(); piecePath(g, s, t); g.clip();
  let pat = null; try { pat = g.createPattern(backImg, 'repeat'); } catch (e) { /* plain brown below */ }
  g.fillStyle = pat || '#965C31'; g.translate(-x * s, -y * s); g.fillRect(x * s - G.m, y * s - G.m, s + 2 * G.m, s + 2 * G.m); g.translate(x * s, y * s);
  const gr = g.createLinearGradient(0, 0, s, s); gr.addColorStop(0, 'rgba(255,236,200,.13)'); gr.addColorStop(1, 'rgba(30,12,0,.16)'); g.fillStyle = gr; g.fillRect(-G.m, -G.m, s + 2 * G.m, s + 2 * G.m);
  g.restore();
  seams(g, s, t, 'rgba(44,22,6,.8)', 'rgba(255,226,180,.26)'); c.className = 'bk'; return c;
}
/* a frame smaller than a phone (an app can lay the page out at no size, or narrow, before it shows it) builds
   nothing: the wait screen stays until relayout() sees a real size. Built at no size, the pieces' canvases took
   negative widths, which a browser reads as some four billion pixels. */
const roomy = () => stage.clientWidth >= 240 && stage.clientHeight >= 420;
function buildHero(less) {
  if (!roomy()) { HG = null; stage.classList.add('booting'); return false; }
  const G = HG = heroGeom(less), puz = $('#puz'), F = G.F, S2 = G.cell + 2 * G.m; HT = heroTabs(G.cols, G.rows); GAP = { x: G.cols - 2, y: G.rows - 1 };   /* the gap: bottom row, next to the last column (x 3 of 5 upright) */
  puz.innerHTML = ''; put(puz, F, F);
  put($('#frame'), 0, 0, G.land ? G.fw : G.W, G.fh); $('#home').style.setProperty('--F', F + 'px');
  /* the shadows the neighbours drop on the backing board show in the gap */
  const sh = $('#puz-sh'), dpr = dprOf(); sh.width = Math.round(G.iw * dpr); sh.height = Math.round(G.ph * dpr); put(sh, F, F, G.iw, G.ph);
  const sg = sh.getContext('2d'); sg.setTransform(dpr, 0, 0, dpr, 0, 0); sg.clearRect(0, 0, G.iw, G.ph);
  /* the pieces turn over in a ripple that starts where the two lights cross */
  const cx = (G.cols - 1) / 2, cy = G.rows * .42 - .5;
  for (let y = 0; y < G.rows; y++) for (let x = 0; x < G.cols; x++) {
    if ((x === GAP.x && y === GAP.y) || PLATE(x, y)) continue;
    if (Math.abs(x - GAP.x) <= 1 && Math.abs(y - GAP.y) <= 1) { const far = 4000;   /* the shape is drawn far off-canvas; only its shadow lands here */
      sg.save(); sg.translate(x * G.cell - far, y * G.cell); piecePath(sg, G.cell, HT(x, y));
      sg.shadowColor = 'rgba(0,0,0,.85)'; sg.shadowBlur = 7 * dpr; sg.shadowOffsetX = far * dpr; sg.shadowOffsetY = 3 * dpr; sg.fillStyle = '#000'; sg.fill(); sg.restore(); }
    const d = el('div', 'hp' + ((x + y) % 2 ? ' alt' : '')); put(d, x * G.cell - G.m, y * G.cell - G.m, S2, S2); d.dataset.x = x; d.dataset.y = y;
    d.style.setProperty('--d', Math.round(430 + Math.hypot(x - cx, y - cy) * 210 + ((x * 7 + y * 13) % 5) * 13) + 'ms');
    const fl = el('div', 'fl'); fl.append(heroBack(x, y), heroFront(x, y)); d.append(el('i', 'shd'), fl);
    puz.appendChild(d);
  }
  const wm = $('#wm'), ws = $('.wm-a', wm), pw = 2 * G.cell;
  put(wm, F, F, pw, G.cell); put($('#hm-menu'), F + (G.cols - 1) * G.cell, F, G.cell, G.cell);
  fitMark(wm, ws, pw, G.cell);
  ['#light', '#puz-glint', '#frame-sh', '#home-veil'].forEach(q => put($(q), F, F, G.iw, G.ph)); put($('#home-lock'), F + G.iw / 2, F + G.ph / 2);
  put($('#puz-hit'), F, F + G.cell, G.iw, G.ph - G.cell);
  const tb = $('#table');
  if (G.land) { tb.style.top = '0px'; tb.style.left = G.fw + 'px'; tb.style.setProperty('--foxw', Math.round(clamp(Math.min((G.W - G.fw) * .8, G.H * .48), 132, 300 * TK)) + 'px'); }   /* the column: the label at the top, the fox under it (as large as the room leaves, css), the archive at the foot */
  else { tb.style.left = ''; tb.style.top = G.fh + 'px'; tb.style.setProperty('--foxw', Math.round(clamp(Math.min(G.H - G.fh - 66 * TK, G.W * .46), 132, 232 * TK)) + 'px'); }
  const mi = $('#hm-menu svg'); if (mi) mi.style.width = mi.style.height = TK > 1 ? Math.round(36 * G.cell / 72.8) + 'px' : '';   /* the menu plate's lines keep their share of the plate */
  $('#h-scale').innerHTML = scaleSVG(16, 5);
  /* the name never goes below 17 px: if it still does not fit between the frame and the archive strip, the painting
     gives up a row of pieces (only the longest names, mostly on small phones) and is built again */
  const miss = fitTitle(); if (!G.land && miss > 0 && G.rows > 3) return buildHero((less || 0) + Math.ceil(miss / G.cell));   /* sideways the fox gives way instead (css) */
  const mm = $('#menu-main'); if (stage.dataset.screen === 'home') { mm.style.top = (F + G.cell + 6) + 'px'; mm.style.right = G.land ? (G.W - G.fw + F) + 'px' : ''; }
  stage.classList.remove('booting'); return true;
}
/* the wordmark, Berkshire Swash (chat 24/12, 14:34, "Kiểu 3"): 32 px where it fits. The swash of the P reaches left
   of the letter's own box, so the ink, not the box, is centred on the plate, with at least 12% of the plate clear
   at each side; on a narrow phone the size steps down until it does. */
/* 24/12, 16:32: under it, a small line "Jigsaw Puzzles" in the game's body face (Atkinson Hyperlegible Bold, spaced
   capitals as the labels' eyebrows), about a third of the wordmark's size, never under 8.5 px and never wider than the
   wordmark. Both lines are placed by their ink: each centred left to right, the pair centred top to bottom, the small
   line clear of the descender of the p. */
function fitMark(wm, ws, pw, ch) {
  const c = fitMark.c || (fitMark.c = document.createElement('canvas').getContext('2d')), room = pw * .76, LS = .14, SUB = 'JIGSAW PUZZLES', sub = $('.wm-b', wm);
  const F1 = s => `400 ${s}px "Berkshire Swash", Georgia, serif`, F2 = s => `700 ${s}px Atkinson, sans-serif`;
  /* up and down from the canvas's measure (checked against the pictures); left to right from each line as laid out on
     the page: WebKit's measureText gives no glyph bounds left and right, and its canvas draws this word about 4 px
     narrower than the page does, while the page's own box sits within half a pixel of the drawn letters */
  const vert = (s, f, t) => { c.font = f(s); const m = c.measureText(t); return { a: m.actualBoundingBoxAscent || s * .7, d: m.actualBoundingBoxDescent || 0,
    A: m.fontBoundingBoxAscent != null ? m.fontBoundingBoxAscent : s * .8, D: m.fontBoundingBoxDescent != null ? m.fontBoundingBoxDescent : s * .2, w: m.width }; };
  const wide = (el, s, ls, f, t) => { el.style.fontSize = s.toFixed(2) + 'px'; const b = el.getBoundingClientRect().width, sp = parseFloat(getComputedStyle(el).letterSpacing) || 0;
    if (b > 0) return b - sp; c.font = f(s); return c.measureText(t).width + (ls ? ls * s * (t.length - 1) : 0); };   /* less the spacing after the last letter */
  const kc = TK > 1 || LAND ? Math.max(1, ch / 72.8) : 1;   /* a tablet's plate is larger than a phone's (72.8): the lettering keeps its share */
  let fs = 32 * kc, w1 = wide(ws, fs, 0, F1, 'PaperFox'); for (let i = 0; i < 6 && w1 > room && fs > 15; i++) { fs = Math.max(15, fs * room / w1 - .1); w1 = wide(ws, fs, 0, F1, 'PaperFox'); }   /* the width does not scale quite in step with the size: measure again */
  if (sub) sub.style.letterSpacing = LS + 'em';
  let f2 = clamp(fs * .36, 8.5, 11 * kc), w2 = sub ? wide(sub, f2, LS, F2, SUB) : 0; for (let i = 0; sub && i < 12 && w2 > w1 * .9 && f2 > 8.5; i++) { f2 = Math.max(8.5, f2 - .25); w2 = wide(sub, f2, LS, F2, SUB); }
  const k = vert(fs, F1, 'PaperFox'), k2 = vert(f2, F2, SUB), gap = Math.max(2.5, fs * .1);   /* gap: from the foot of the p to the top of the capitals */
  const top = (ch - (k.a + k.d + gap + k2.a + k2.d)) / 2, base1 = top + k.a, base2 = base1 + k.d + gap + k2.a;
  const box = (kk, s, base) => base - ((s - (kk.A + kk.D)) / 2 + kk.A);   /* line-height 1: the baseline sits half the leading plus the ascent below the box's top */
  const x1 = (pw - w1) / 2, x2 = (pw - w2) / 2;
  ws.style.transform = `translate(${x1.toFixed(2)}px,${box(k, fs, base1).toFixed(2)}px)`;
  if (sub) sub.style.transform = `translate(${x2.toFixed(2)}px,${box(k2, f2, base2).toFixed(2)}px)`;
  /* read by tools/t21_mark.js: for each line its size and the clear room left and right of it; then above and below the pair */
  const r2 = v => +(+v).toFixed(2);
  wm.dataset.ink = [fs, x1, pw - x1 - w1, f2, x2, pw - x2 - w2, top, ch - base2 - k2.d].map(r2).join(',');
}
/* once the pieces are face up, their backs are not needed */
function freeBacks() { $$('#puz .hp .bk').forEach(c => { c.width = c.height = 0; c.remove(); }); }

/* opening: the room is dark and every piece lies face down; two lights swing in and the pieces turn over */
const INTRO_DARK = 650, INTRO_RUN = 3700;
let introT = [];
const introOn = () => stage.classList.contains('intro-0') || stage.classList.contains('intro-1');
function intro(play, hold) {
  const was = introOn();
  introT.forEach(clearTimeout); introT = []; idleStop();
  stage.classList.remove('intro-0', 'intro-1');
  if (!play || reduce()) { stage.classList.remove('force'); if (was) freeBacks(); if (cur === 'home' && !giving) idleStart(); return; }
  buildHero();
  stage.classList.add('intro-0');
  void stage.offsetWidth;
  if (!hold) introRun();
}
function introRun() {
  if (!stage.classList.contains('intro-0') || introT.length) return;
  if (!HG) { introRun.wait = 1; return; }   /* no home built yet (no real size): relayout() starts the opening once it is */
  introT.push(setTimeout(() => { stage.classList.remove('intro-0'); stage.classList.add('intro-1'); }, INTRO_DARK));
  introT.push(setTimeout(() => { stage.classList.remove('intro-1', 'force'); freeBacks(); idleStart(); }, INTRO_DARK + INTRO_RUN));
}

/* at rest, now and then one piece turns over to show its back and turns again */
let idleT = 0, idleA = null;
function idleStop() { clearTimeout(idleT); idleT = 0; if (idleA) { const a = idleA; idleA = null; a.forEach(x => x.cancel()); } }
function idleStart(ms) { clearTimeout(idleT); idleT = 0; if (reduce()) return; idleT = setTimeout(idleFlip, ms || 5600); }
function idleFlip() {
  idleT = 0;
  if (cur !== 'home' || giving || !HG || introOn()) return;
  const ps = $$('#puz .hp'), d = ps[Math.floor(Math.random() * ps.length)], fl = d && $('.fl', d), ft = d && $('.ft', d), sd = d && $('.shd', d);
  if (document.hidden || !fl || !ft || !fl.animate) { idleStart(4000); return; }
  const bk = heroBack(+d.dataset.x, +d.dataset.y); bk.style.opacity = 0; fl.insertBefore(bk, ft); d.style.zIndex = 6;
  const T = 1700, P = 'perspective(700px) ', k = (o, ry, sc, e) => ({ offset: o, transform: `${P}rotateY(${ry}deg) scale(${sc})`, easing: e || 'linear' });
  const a = fl.animate([k(0, 0, 1, 'ease-out'), k(.14, 0, 1.18, 'ease-in'), k(.32, 90, 1.22), k(.321, -90, 1.22, 'ease-out'), k(.5, 0, 1.22, 'ease-in'),
    k(.68, 90, 1.22), k(.681, -90, 1.22, 'ease-out'), k(.86, 0, 1.14, 'ease-in-out'), k(.95, 0, .98, 'ease-out'), k(1, 0, 1)], { duration: T });
  const o = (v0, v1) => [{ offset: 0, opacity: v0 }, { offset: .32, opacity: v0 }, { offset: .321, opacity: v1 }, { offset: .68, opacity: v1 }, { offset: .681, opacity: v0 }, { offset: 1, opacity: v0 }];
  const b = bk.animate(o(0, 1), { duration: T }), c = ft.animate(o(1, 0), { duration: T });
  const s = sd.animate([{ offset: 0, opacity: 0, transform: 'translate(0,0) scale(.8)' }, { offset: .14, opacity: .5, transform: 'translate(3px,11px) scale(1.15)' }, { offset: .86, opacity: .45, transform: 'translate(3px,11px) scale(1.15)' }, { offset: 1, opacity: 0, transform: 'translate(0,0) scale(.8)' }], { duration: T });
  idleA = [a, b, c, s];
  const end = () => { bk.width = bk.height = 0; bk.remove(); d.style.zIndex = ''; if (idleA && idleA[0] === a) { idleA = null; if (cur === 'home' && !giving) idleStart(7600 + Math.random() * 3200); } };
  a.onfinish = end; a.oncancel = end;
}

/* Continue: the fox's piece lifts, turns over in the air and drops into the gap */
let giving = false;
function resetHome() { giving = false; const h = $('#home'); h.classList.remove('giving', 'given'); $$('.lastfly', h).forEach(f => f.remove()); }
function giveLast() {
  if (giving) return; stage.classList.remove('force'); const home = $('#home'), leaf = $('#leaf');
  if (reduce() || !home.animate || !HG || turnWait) { go('play'); return; }   /* turnWait: the pieces on show are still the last painting's, so no travel */
  intro(false); giving = true; idleStop();
  const G = HG, S2 = G.cell + 2 * G.m, fx = G.F + GAP.x * G.cell - G.m, fy = G.F + GAP.y * G.cell - G.m, lr = rectIn(leaf), k0 = .8;
  const fly = el('div', 'lastfly'); put(fly, fx, fy, S2, S2);
  const front = heroFront(GAP.x, GAP.y); front.style.opacity = 0;
  const back = new Image(); back.src = leaf.src; back.alt = ''; const bw = lr.w / k0, bh = lr.h / k0; put(back, (S2 - bw) / 2, (S2 - bh) / 2, bw, bh); back.style.maxWidth = 'none';
  fly.append(back, front); home.appendChild(fly); home.classList.add('giving');
  const dx = lr.x + lr.w / 2 - (fx + S2 / 2), dy = lr.y + lr.h / 2 - (fy + S2 / 2), T = 940, cut = .56;
  const a = fly.animate([
    { offset: 0, transform: `translate(${dx}px,${dy}px) rotate(0deg) scale(${k0}) rotateY(0deg)`, easing: 'cubic-bezier(.3,.7,.3,1)' },
    { offset: .2, transform: `translate(${dx - 4}px,${dy - 20}px) rotate(-9deg) scale(${k0 * 1.22}) rotateY(0deg)`, easing: 'ease-in-out' },
    { offset: cut, transform: `translate(${dx * .4}px,${dy * .4 - 26}px) rotate(-14deg) scale(1.1) rotateY(90deg)` },
    { offset: cut + .001, transform: `translate(${dx * .4}px,${dy * .4 - 26}px) rotate(-14deg) scale(1.1) rotateY(-90deg)`, easing: 'cubic-bezier(.3,.7,.3,1)' },
    { offset: .9, transform: 'translate(0px,0px) rotate(0deg) scale(1.06) rotateY(0deg)', easing: 'ease-out' },
    { offset: 1, transform: 'translate(0px,0px) rotate(0deg) scale(1) rotateY(0deg)' }], { duration: T, fill: 'forwards' });
  const b1 = back.animate([{ opacity: 1, offset: 0 }, { opacity: 1, offset: cut }, { opacity: 0, offset: cut + .001 }, { opacity: 0, offset: 1 }], { duration: T, fill: 'forwards' });
  const b2 = front.animate([{ opacity: 0, offset: 0 }, { opacity: 0, offset: cut }, { opacity: 1, offset: cut + .001 }, { opacity: 1, offset: 1 }], { duration: T, fill: 'forwards' });
  giveLast.anims = [a, b1, b2];
  a.onfinish = () => { home.classList.remove('giving'); home.classList.add('given'); setTimeout(() => { if (giving) go('play'); }, 300); };
}

/* ---------- THE ROOM ---------- */
function hangFit(items, Wd, Hd, gap, top) {   /* top: the tallest row to try (150 on a phone) */
  const build = h0 => {
    const rows = []; let row = [], s = 0;
    for (const it of items) { row.push(it); s += it.ar; if (s * h0 + gap * (row.length - 1) >= Wd) { rows.push({ row, s }); row = []; s = 0; } }
    if (row.length) rows.push({ row, s, last: true });
    let total = gap * (rows.length - 1);
    for (const r of rows) { const hj = (Wd - gap * (r.row.length - 1)) / r.s; r.h = r.last ? Math.min(hj, h0 * 1.1) : hj; total += r.h; }
    return { rows, total };
  };
  let fallback = null;
  for (let h0 = top || 150; h0 >= 34; h0 -= 1) { const b = build(h0); if (b.total > Hd) continue; if (!fallback) fallback = b; const last = b.rows[b.rows.length - 1]; if (!last.last || last.row.length > 1) return b; if (h0 < 44) break; }
  return fallback || build(34);
}
let wallT = 0;
/* sideways the sign's name column is narrow: the theme name steps down a pixel at a time, not below 22k, until no word runs
   past it (Landscapes and Landmarks at 960 wide); upright and on phones it keeps its size */
function fitSign() {
  const h = $('#w-name'); h.style.fontSize = ''; if (!LAND || !h.clientWidth) return;
  let fs = parseFloat(getComputedStyle(h).fontSize); const least = 22 * TK;
  while (fs > least && h.scrollWidth > h.clientWidth + .5) { fs = Math.max(least, fs - 1); h.style.fontSize = fs + 'px'; }
}
function buildWall(enter, dir) {
  const R = ROOMS[S.room], items = itemsOf(R.id), hang = $('#hang'), wall = $('#wall');
  $('#w-num').textContent = ROMAN[S.room]; $('#w-name').textContent = R.name;
  fitSign();
  const done = items.filter(p => SOLVED.has(p.id)).length;
  $('#w-count').textContent = `${done} of ${items.length} solved · Includes 1 Masterpiece`;
  $('#w-pack').hidden = S.pack; $('#w-pack .lockdisc').innerHTML = KEYHOLE;
  $('#rooms').innerHTML = ROOMS.map((r, k) => `<button type="button" data-room="${k}" ${k === S.room ? 'aria-current="true"' : ''} aria-label="Room ${ROMAN[k]}, ${r.name}"><b aria-hidden="true">${ROMAN[k]}</b><span aria-hidden="true">${r.name}</span></button>`).join('');
  const g = Math.round(8 * TK), Wd = hang.clientWidth, Hd = hang.clientHeight - 14, L = hangFit(items, Wd, Hd, g, Math.round(150 * TK));
  let y = Math.max(0, (Hd - L.total) * .45), i = 0, html = '', pools = '';
  for (const r of L.rows) {
    const wsum = r.row.reduce((a, p) => a + p.ar * r.h, 0) + g * (r.row.length - 1); let x = r.last ? (Wd - wsum) / 2 : 0;
    for (const p of r.row) {
      const w = p.ar * r.h, open = isOpen(p), solved = SOLVED.has(p.id), now = p.id === NOW && open;
      const say = p.mp ? `${p.pos}. Masterpiece` : `${p.pos}. ${p.title}${solved ? ', restored' : now ? ', in progress' : open ? '' : ', locked'}`;
      const st = `left:${x.toFixed(1)}px;top:${y.toFixed(1)}px;width:${w.toFixed(1)}px;height:${r.h.toFixed(1)}px;--i:${i}`;
      if (open) pools += `<i class="pool" style="left:${(x - w * .2).toFixed(1)}px;top:${(y - r.h * .42).toFixed(1)}px;width:${(w * 1.4).toFixed(1)}px;height:${(r.h * 1.62).toFixed(1)}px;--i:${i}"></i>`;
      if (p.mp) html += `<button type="button" class="wt mp" data-id="${p.id}" style="${st}" aria-label="${esc(say)}"><b aria-hidden="true" style="font-size:${Math.round(r.h * .52)}px">?</b><i class="veil"></i></button>`;
      else html += `<button type="button" class="wt ${open ? 'lit' : 'dim'}${solved || now ? '' : ' fresh'}" data-id="${p.id}" style="${st}" aria-label="${esc(say)}"><img class="art" src="img/w-${p.id}.webp" alt="" decoding="async"><i class="veil"></i><i class="shade"></i>${open ? '' : `<i class="lockdisc wlock" aria-hidden="true" style="--lk:${Math.round(clamp(Math.min(w, r.h) * .36, 18, 34))}px">${KEYHOLE}</i>`}${solved ? '<span class="seal"><img src="img/fox.webp" alt=""></span>' : ''}${now ? '<img class="nowleaf" src="img/leaf.webp" alt="">' : ''}</button>`;
      x += w + g; i++;
    }
    y += r.h + g;
  }
  hang.classList.remove('still');

  hang.innerHTML = pools + html;
  wall.classList.remove('enter', 'slide-l', 'slide-r'); void wall.offsetWidth;
  if (!reduce()) { if (enter) wall.classList.add('enter'); if (dir) wall.classList.add(dir > 0 ? 'slide-l' : 'slide-r'); }
  clearTimeout(wallT); wallT = setTimeout(() => wall.classList.remove('enter', 'slide-l', 'slide-r'), 2400);
  glowStart((enter || dir) && !reduce() ? 2500 : 0);   /* Reduce Motion: no entrance, so one painting is lit at once (review 8066124983, PR208F-07) */
}
/* one painting at a time lights up on the wall of the room (chat 25/12: 19:03, "e cho stage light hình tròn hiệu ứng soi
   random các tấm chưa chơi"; 19:05, "Soi cả bức còn khoá"; 19:30, "vậy cư để nguyên v" for the piece on the painting in
   progress; 20:06, "Nếu bỏ stage light đi mà để cho hình tự sáng 2,6s rồi mờ đi và sáng random từng tấm xem"; 20:09,
   "Mình k làm trắng đen chỉ la hình tối màu đi thôi"; 20:30, "sáng như mấy bức free là dc"; 20:49, "Tranh tự sáng",
   picked over a round stage light that was tried on the draft page and is not in this PR; recorded on issue #2 in
   8066432367, item 2: chat words, not §0).
   Paintings not played yet (not restored, not the game in progress; open and locked alike) rest
   darker, in full colour: a shade over frame and picture, .42 on an open one; a locked one keeps its .4 veil and takes
   .22 more, so it stays darker than an open one. Restored paintings stay as they are, and so does the one in progress,
   with its piece. In turn one painting, picked at random and never the same one twice running, lights up to its own
   true colours, as bright as a restored painting and no brighter: its shade goes over 1.8 s (a locked one's veil goes
   too, and a small lock, the draft's keyhole, shows on it, chat 23/12: not bought, dim and with a lock); it holds 2.6 s,
   dims again over 1.1 s, and then the next one starts. The turn draws nothing outside a frame (the still warm pool behind
   an open painting is older, kept per issue #2 8075652330 answer 6, and does not change), no picture is filtered or laid
   over another, and a tap does what it did. With Reduce Motion one painting stays lit, with no fades; with one painting
   left it stays lit; with none nothing is darker. Lighting starts 2.5 s after the wall comes in, at once with Reduce Motion
   (no entrance then). The Masterpiece, which shows only its ? until it is restored, has no
   picture to light up: it keeps its look and is never picked. It waits while the page is hidden and stops off the wall. */
let glowT = 0, glowTok = 0, glowLast = null;
function glowStart(delay) {
  clearTimeout(glowT); const tok = ++glowTok, hang = $('#hang');
  const step = first => {
    if (tok !== glowTok) return;
    if (cur !== 'wall') { glowMark(null); return; }
    if (document.hidden) { glowT = setTimeout(() => step(first), 1000); return; }
    const c = glowTargets(); if (!c.length) { glowMark(null); delete hang.dataset.glow; return; }
    let k = Math.floor(Math.random() * c.length);
    if (c.length > 1 && c[k].dataset.id === glowLast) k = (k + 1 + Math.floor(Math.random() * (c.length - 1))) % c.length;
    const t = c[k]; glowLast = t.dataset.id;
    hang.classList.toggle('still', reduce()); glowMark(t, reduce() ? 0 : 60);
    hang.dataset.glow = glowLast; hang.dataset.glowN = (+hang.dataset.glowN || 0) + 1;   /* read by tools/t37_glow.js: the painting and the count of picks */
    if (reduce() || c.length === 1) return;
    glowT = setTimeout(() => { if (tok !== glowTok) return; glowMark(null); glowT = setTimeout(() => step(false), 1300); }, 60 + 1800 + 2600);
  };
  glowT = setTimeout(() => step(true), delay);
}
window.PF_GLOW = { solved: SOLVED, now: () => NOW, wall: () => buildWall(true), screen: () => cur, pack: () => S.pack };   /* hook for tools/t37_glow.js only */
function glowTargets() {
  const hr = $('#hang').getBoundingClientRect(), sr = stage.getBoundingClientRect(), top = Math.max(hr.top, sr.top), bot = Math.min(hr.bottom, sr.bottom);
  return [...document.querySelectorAll('#hang .wt[data-id]')].filter(t => {
    const id = t.dataset.id; if (SOLVED.has(id) || id === NOW || t.classList.contains('mp')) return false;   /* the Masterpiece shows only its ? */
    const r = t.getBoundingClientRect(), cx = (r.left + r.right) / 2, cy = (r.top + r.bottom) / 2;
    return cx > hr.left && cx < hr.right && cy > top && cy < bot;   /* its middle in view */
  });
}
/* the painting in its turn: .glowing takes its shade off, and a locked one's veil, and shows its lock; the last one's
   mark goes first */
function glowMark(t, delay) {
  clearTimeout(glowMarkT);
  for (const e of document.querySelectorAll('#hang .wt.glowing')) if (e !== t) e.classList.remove('glowing');
  if (t) glowMarkT = setTimeout(() => t.classList.add('glowing'), delay);
}
let glowMarkT = 0;
function setRoom(k) { k = clamp(k, 0, ROOMS.length - 1); if (k === S.room) return; const dir = k > S.room ? 1 : -1; S.room = k; buildWall(true, dir); }
let swipe = null, swiped = 0;
function swipeOn(node, fn) {
  node.addEventListener('pointerdown', e => { swipe = { x: e.clientX, y: e.clientY, t: performance.now() }; });
  node.addEventListener('pointerup', e => { if (!swipe) return; const dx = e.clientX - swipe.x, dy = e.clientY - swipe.y; swipe = null; if (fn(dx, dy)) { swiped = performance.now(); } });
  node.addEventListener('pointercancel', () => { swipe = null; });
}
swipeOn($('#hang'), (dx, dy) => { if (Math.abs(dx) > 54 && Math.abs(dx) > Math.abs(dy) * 1.4) { setRoom(S.room + (dx < 0 ? 1 : -1)); return true; } });
swipeOn($('#home'), (dx, dy) => { if (dy < -70 && Math.abs(dy) > Math.abs(dx) * 1.4 && !giving) { go('wall', { from: 'home' }); return true; } });
$('#hang').addEventListener('click', e => {
  if (performance.now() - swiped < 350) return;
  const t = e.target.closest('.wt'); if (!t) return; const p = D[t.dataset.id];
  if (p.mp) toast('Draft note: Masterpiece; it opens when its condition is met, as in the game');
  else if (!isOpen(p)) toast('Draft note: locked; the game opens the Store, as it does now');
  else go('view', { id: p.id, from: t });
});
$('#rooms').addEventListener('click', e => { const b = e.target.closest('[data-room]'); if (b) setRoom(+b.dataset.room); });

/* ---------- ONE PAINTING ---------- */
function fillView(id) {
  const p = D[id], k = roomOf(id); S.view = id;
  $('#v-eyebrow').innerHTML = `Room ${ROMAN[k]} · ${esc(ROOMS[k].name)}<b>No. ${catNo(id)} · ${p.pos} of 25</b>`;
  const vt = $('#v-title'); vt.textContent = p.title; vt.style.fontSize = p.title.length > 48 ? 19 * TK + 'px' : p.title.length > 28 ? 22 * TK + 'px' : ''; $('#v-by').textContent = [p.creator, p.year, INST[p.inst]].filter(Boolean).join(' · ');
  const st = $('#v-story'); st.hidden = !p.story; if (p.story) $('#hook').textContent = (p.story.match(/^.*?\.(?=\s|$)/) || [p.story])[0];
  const im = $('#v-img'); im.onerror = () => { im.onerror = null; im.src = `img/w-${id}.webp`; };   /* the draft page has a large copy of every painting (tools/prep_large.py); the PR copy keeps 19 and falls back to the wall tile */
  if (!im.src.endsWith(`img/l-${id}.webp`)) im.src = `img/l-${id}.webp`; im.alt = p.title;
  const W = stage.clientWidth, H = stage.clientHeight, pad = 16 * TK, fr = $('#v-frame');
  /* sideways: the painting at the left, as large as the height allows; the wall label at the right (css) */
  const vc = Math.round(clamp(W * .4, 340 * TK, 470 * TK)); $('#view').style.setProperty('--vc', vc + 'px');
  const maxW = LAND ? W - vc - 2 * 44 * TK - pad : W - 44 * TK - 16, maxH = LAND ? H - 56 * TK - 46 * TK - pad : clamp(H * .36, 150, 300 * TK), w = Math.min(maxW, maxH * p.ar), h = w / p.ar;
  fr.style.width = (w + pad) + 'px'; fr.style.height = (h + pad) + 'px'; $('#v-scroll').scrollTop = 0; goPaper();
}
/* the strip with the grid size and the two keys is held at the foot of the screen while the card runs past it (css .v-go,
   the user's test rig 26/12). Its paper is laid where the card's own paper is under its place in the card, so where it
   stands in place it cannot be told from the card */
function goPaper() {
  const go = $('.v-go'), card = go.parentNode, own = /auto|scroll/.test(getComputedStyle(card).overflowY);
  go.style.setProperty('--go-y', ((own ? card.scrollHeight : card.clientHeight) - go.offsetHeight) + 'px');
}
if (window.ResizeObserver) { const ro = new ResizeObserver(goPaper); ro.observe($('.v-card')); }   /* shown after it was hidden, fonts come in, the window changes */

/* a picture travels between two places, so the screens feel like one room */
/* the frame opens on the large copy only: if it is still loading when the travel lands, the travelling picture waits
   in place (at most 1.5 s) and the frame opens the moment the large copy is decoded */
function openSharp(fr, id) {
  const v = $('#v-img'), t = $('#trav'), reveal = () => { if (S.view === id) { t.hidden = true; fr.style.visibility = ''; } };
  if (v.complete && v.naturalWidth) { reveal(); return; }
  const r = rectIn(v); t.hidden = false; put(t, r.x, r.y, r.w, r.h);
  const late = setTimeout(reveal, 1500); (v.decode ? v.decode() : Promise.resolve()).catch(() => {}).then(() => { clearTimeout(late); reveal(); });
}
/* a press on a wall tile starts loading that painting's large copy before the travel begins */
document.addEventListener('pointerdown', e => { const w = e.target.closest && e.target.closest('.wt.lit[data-id]'); if (w) { const i = new Image(); i.src = `img/l-${w.dataset.id}.webp`; } }, { passive: true });
function travel(src, from, to, ms, done) {
  const t = $('#trav'); if (reduce() || !t.animate) { if (done) done(); return; }
  t.getAnimations().forEach(a => a.cancel());
  t.src = src; t.hidden = false; put(t, from.x, from.y, from.w, from.h);
  const a = t.animate([{ left: from.x + 'px', top: from.y + 'px', width: from.w + 'px', height: from.h + 'px' }, { left: to.x + 'px', top: to.y + 'px', width: to.w + 'px', height: to.h + 'px' }], { duration: ms, easing: 'cubic-bezier(.3,.7,.3,1)', fill: 'forwards' });
  a.onfinish = () => { t.hidden = true; a.cancel(); if (done) done(); };
}

/* ---------- PLAY ---------- */
const P = { N: 4, placed: new Set(), order: [], hints: 3, done: false, t0: 0, hid: 0, shown: 0, fin: 0, G: null, busy: 0, seam: 1 };
const START = { 4: [5, 6, 9, 10, 13] };
function tabsFor(n) {
  const r = rng(7 + n * 31), H = [], V = [];
  for (let y = 0; y < n; y++) { H[y] = []; V[y] = []; for (let x = 0; x < n; x++) { H[y][x] = y === n - 1 ? 0 : (r() < .5 ? 1 : -1); V[y][x] = x === n - 1 ? 0 : (r() < .5 ? 1 : -1); } }
  return (x, y) => ({ t: y ? -H[y - 1][x] : 0, r: V[y][x], b: H[y][x], l: x ? -V[y][x - 1] : 0 });
}
function paintPiece(g, i, s, T, mode, sy = s) {
  const n = P.N, x = i % n, y = Math.floor(i / n);
  if (mode) { g.save(); piecePath(g, s, T(x, y), sy); g.shadowColor = mode === 'fly' ? 'rgba(0,0,0,.42)' : 'rgba(0,0,0,.5)'; g.shadowBlur = mode === 'fly' ? 9 : 5; g.shadowOffsetY = mode === 'fly' ? 5 : 2.5; g.fillStyle = '#3a2a1c'; g.fill(); g.restore(); }
  if (mode === 'tray') { piecePath(g, s, T(x, y), sy); g.lineWidth = 2.4; g.strokeStyle = 'rgba(255,248,232,.85)'; g.lineJoin = 'round'; g.stroke(); }
  piecePath(g, s, T(x, y), sy); g.save(); g.clip(); g.drawImage(img, -x * s, -y * sy, s * n, sy * n); g.restore();
  g.lineWidth = 1; g.strokeStyle = 'rgba(40,28,18,.45)'; g.stroke();
}
function pieceCanvas(i, s, mode, sy = s) {
  const m = Math.ceil(s * .27), my = Math.ceil(sy * .27), c = document.createElement('canvas'), dpr = dprOf(), S2 = s + 2 * m, S3 = sy + 2 * my;
  c.width = Math.round(S2 * dpr); c.height = Math.round(S3 * dpr); c.style.width = S2 + 'px'; c.style.height = S3 + 'px';
  const g = c.getContext('2d'); g.scale(dpr, dpr); g.translate(m, my); paintPiece(g, i, s, P.T, mode, sy); c._m = m; c._my = my; return c;
}

/* PR 205 portrait layout (_portrait in vintage_layout.dart, no device insets), checked against PR #205 at 4032c41 in
   round 18: 8 clear at the sides and 10 at the top and foot; a top bar of 52 with the menu key at the left and the name in
   the middle, 44 kept clear on each side; the board; Preview, the counter and Hint; the tray. nm: the play name's block
   heights, wanted (at its size, with the 7 and 6 kept above and below it) and least (at 17 wrapped, nothing kept), from
   fitName(); none for the first pass. */
function geom(nm) {
  const W = stage.clientWidth, H = stage.clientHeight, sl = 8, st = 10, w = Math.max(0, W - 16), h = Math.max(0, H - 20);
  const ar = (PK[NOW] && PK[NOW].bar) || 1;   /* the full group: the board of the print's shape; the focal_crop group: the square */
  /* the tray's pieces: where the height holds the board back, they give way so the board grows, only as far as lets the
     board reach the width (a tall print counted as the square), never under min(80, max(48, 0.75 of their usual size
     rounded up)): 80 on opened folds and tablets (from up to 120), a quarter less at most and never under 48 on short
     phones; where the board already takes the width they keep their size (PR #205 at 64563a8, _portrait;
     VINTAGE-PLAY.md 17.16, changes 2 and 5; issue #2 8080221222, 8081170422 C and E, 8081429069). Until round 23 the
     pieces always took their usual size */
  const slotW0 = Math.max(1, Math.floor((w - 33 - 12) / 3)), slotCore = clamp(Math.floor(slotW0 / 1.54), 48, 120);
  const trayRoom = h - 52 - 75 - 8 - 2 * 12 - 12 - (14 + 3 + 12 + 52) - (w - 12) / clamp(ar, 1, 1.5);
  const leastCore = clamp(Math.ceil(slotCore * .75), 48, 80), fitCore = Math.floor(Math.floor(trayRoom) / 1.54);
  const core = Math.min(slotCore, Math.max(leastCore, fitCore)), slotH = Math.ceil(core * 1.54);
  /* where the pieces have given way, their slots close up with them: a slot no wider than the piece's own slot,
     ceil(piece x 1.54), so the tray shows more than three at a time (an opened fold nearly five); the board and the
     pieces keep their sizes (the user's choice in chat, 26/12, for PR #205, which the draft follows; issue #2 8084403456). Since the
     user's second choice (chat, 26/12; issue #2 8085413655, item 5) the slots close up wherever the piece is smaller than
     its third of the tray, so also on a tablet held upright where the piece stops at its cap of 120; where it fills its
     third, three slots stay (A23 107). PR #205's rule: thirdCore = floor(thirds / 1.54), uncapped */
  const thirdCore = Math.floor(slotW0 / 1.54), slotW = core < thirdCore ? Math.min(slotW0, slotH) : slotW0;
  const wellH = slotH + 12, trayH = 14 + 3 + wellH + 52, g = 12; let ctlH = 75, labels = true;   /* Preview and Hint: 8 + 48 + 3 + their label of 16 */
  const fit = (a, mw, mh) => { mw = Math.max(0, mw); mh = Math.max(0, mh); if (mw <= 0 || mh <= 0) return [0, 0]; return mw / mh > a ? [Math.floor(mh * a), Math.floor(mh)] : [Math.floor(mw), Math.floor(mw / a)]; };
  /* the square the board may take, never under 0: a short window (half of a split screen) leaves no room (C-04) */
  const board = Math.max(0, Math.floor(Math.min(w - 12, h - 52 - ctlH - 8 - trayH - 2 * g - 12)));
  let side = board;
  /* a wide board of the print's own shape is less tall than the square: what it leaves is the name's room too */
  const wideSlack = s => { if (ar <= 1 || s <= 0) return 0; return Math.max(0, s - fit(ar, Math.max(s, Math.floor(w - 12)), s)[1]); };
  /* the name's area a board of side s leaves: the top bar, the room above and below the mat beyond the two least gaps of
     12, less the drop of 8 the name comes down over the square board. In a window too short even for the top bar, the
     controls and the tray, the top bar itself is what is left above the controls (PR #205 at 2558366: review of 996fe3b,
     PR205F-06) */
  const nameAreaFor = s => { const base = h - 52 - s - 12 - ctlH - 8 - trayH, squeeze = Math.min(base + wideSlack(s), 0);
    return Math.max(0, 52 + squeeze + Math.max(0, Math.max(0, base + wideSlack(s)) - 2 * g) - Math.min(8, Math.max(0, Math.max(0, base) - 2 * g))); };
  /* the whole name at 17 wrapped not in that area: the board gives way, never under four tenths of its side (chat 25/12, in
     8050884949, item 2; PR #205's nameBoardGive 0.60). At that floor and still short: tight, the gaps close up to 2 and the
     name is not brought down (8052005632, item 2; PR #205's portraitNameGapTight); the board stays at its floor */
  /* run with the board already at nothing as well (the lower half of a split window), as PR #205 at 996fe3b (review of
     586b21e, PR205E-01): the name may still fit there, and if not the gaps close up */
  const floor = Math.ceil(board * .4); let tight = false;
  if (nm) { while (side > floor && nm.least > nameAreaFor(side) + .01) side -= 1; tight = nm.least > nameAreaFor(side) + .01; }
  /* closed up, with no theme line, and still short of room: the labels under Preview and Hint go too and their room is the
     name's; the board keeps its size (PR #205 at 586b21e, review of 4032c41 D-01; confirmed in chat 25/12, issue #2
     8058922266 item 3, round 18). The counter (64) stands lower than the two keys, so it keeps 6 clear of the tray; still
     short, the name takes the place kept clear on the right for it to stay centred, 4 left there; with no board left, the
     empty mat and the gaps around it give their room too (PR #205 at 996fe3b: review of 586b21e, PR205E-11, -01, -02).
     The area is never more than what is left above the controls, even in a window too short for the top bar (PR #205
     at 2558366). The two keys keep their names for a screen reader (aria-label) */
  let nameR = 44;
  if (tight && nm && nm.bare != null) {
    const matAndGaps = side > 0 ? 12 + 2 * 2 : 0;
    const tightArea = c => Math.min(Math.max(0, h - c - 8 - trayH), 52 + Math.max(0, h - 52 - side - c - 8 - trayH + wideSlack(side) - matAndGaps));
    if (nm.bare > tightArea(ctlH) + .01) {
      ctlH = 64 - 8 + 6; labels = false;
      if (nm.bare > tightArea(ctlH) + .01) { nameR = 4; if (nm.wide) nm = nm.wide(); }
    }
  }
  /* with no board left at all, the empty mat and the gaps around it are not drawn, whether the name is short of room or not:
     there is nothing to play (PR #205 at 2558366: an empty mat of 12 stood over the counter's row at 360 x 380; until
     round 20 the draft, as PR #205 at 996fe3b, dropped it only when the name was short of room, review 8066124983,
     PR208F-05) */
  const matGone = side <= 0, gap = matGone ? 0 : tight ? 2 : g, matSide = matGone ? 0 : side + 12;
  const spareBase = h - 52 - matSide - ctlH - 8 - trayH, spare = Math.max(0, spareBase + wideSlack(side)), room = Math.max(0, spare - 2 * gap);
  const drop = tight ? 0 : Math.min(8, Math.max(0, Math.max(0, spareBase) - 2 * g));   /* the name a little lower when there is room (PR #205's portraitNameDrop) */
  let grow = clamp((nm ? nm.wanted : 52) - 52, 0, Math.max(0, room - drop));
  if (ar !== 1 && side > 0 && nm) {   /* a board of its own shape: the name takes first only what its least size needs */
    const leastGrow = clamp(nm.least - 52, 0, Math.max(0, room - drop)), tallest = fit(ar, Math.max(side, Math.floor(w - 12)), side + Math.max(0, room - drop - leastGrow));
    const most = Math.max(leastGrow, room - drop - Math.max(0, tallest[1] - side)); if (grow > most) grow = most;
  }
  const nameTop = st + drop, taken = drop + grow;
  let matW = matSide, matH = matSide;
  if (ar !== 1 && side > 0) { const b = fit(ar, Math.max(side, Math.floor(w - 12)), side + Math.max(0, room - taken)); matW = b[0] + 12; matH = b[1] + 12; }
  const trayY = st + h - trayH, ctlTop = trayY - 8 - ctlH, spareNow = Math.max(0, h - 52 - matH - ctlH - 8 - trayH);
  /* the name never reaches into the row of the controls: its area ends where they begin (PR #205 at 2558366, review of
     996fe3b, PR205F-06) */
  const nameH = Math.max(0, Math.min(nameTop + 52 + grow, ctlTop) - nameTop);
  const matX = sl + (w - matW) / 2, matY = st + 52 + taken + (spareNow - taken) / 2;
  /* the finished screen has no name block and no buttons at the top (chat 24/12, 10:43 and 11:27). The whole print, in
     its own shape, rises to the top of the safe area and takes the full width where the height allows. As PR #205: the
     print 12 above the story; until round 18 the draft put the print 8 lower and floored the 52% (review of 4bea8e4,
     cross-check with PR #205). The story's least height (story0) is max(300, ...):
     - a phone: 52% of the height, rounded (share);
     - an opened fold or a tablet held upright (UP, short side 600 or more): the rest under a print as tall as the mat
       was in play (round 23, as PR #205's round 20 at 64563a8; VINTAGE-PLAY.md 17.16, change 4; issue #2 8080221222,
       8081170422 B and D), but never more than 52%, or 40% on a large tablet (BIGU), of the height, rounded (most;
       round 24, as PR #205's round 21 at 66b9e85: storyMost in _portrait, F-2 of the review of 64563a8). So the
       print is as large as the mat or as that share leaves, whichever is larger.
     That share is the level the story is held to while the print can still grow, not a cap on the story: once the
     print fills the width, the story is taller (8087733528, item 1). Where 300 is not left, the story keeps 300 and
     the print takes the rest; a long story scrolls */
  const par = (PK[NOW] && (PK[NOW].ar || PK[NOW].bar)) || 1, share = Math.round(.52 * h), most = Math.round(h * (BIGU ? .40 : .52));
  const story0 = Math.max(300, UP ? Math.min(h - g - matH, most) : share);
  const dY = st, dW = Math.max(0, Math.min(w, (h - g - story0) * par)), dH = dW / par, dX = (W - dW) / 2;
  const storyY = Math.min(dY + dH + g, st + h), storyH = st + h - storyY;
  const bw = Math.max(0, matW - 12), bh = Math.max(0, matH - 12), cw = bw / P.N, ch = bh / P.N, shrink = board > 0 ? 1 - side / board : 0;
  const tx = core * (cw >= ch ? 1 : cw / ch), ty = core * (ch >= cw ? 1 : ch / cw);   /* a tray piece keeps its cell's shape */
  return { W, H, sl, st, w, h, slotW, slotH, core, wellH, trayH, board, side, floor, tight, labels, nameR, matGone, mat: matSide, trayY, ctlTop, matX, matY, shrink,
    nameTop, nameH, storyH, storyY, dW, dH, dX, dY, bw, bh, matW, matH, cw, ch, tx, ty, cell: cw };
}
/* PR 205 landscape layout (_landscape in vintage_layout.dart, no device insets): 14 clear at the sides, 8 at the top and
   10 at the foot; the menu button at the top left and the name centred in the column under it; the board in the
   middle; Preview, the counter and Hint over a tray of two columns that scrolls up and down. Finished: the story at
   the right in a column of p (half the width less the 60 at the left and the 13 between), and the painting in its own
   shape in all the room at its left, from the safe edge to 13 short of the story (round 17, as PR #205's round 13).
   need: the width the name needs at 17; bare: the width it needs at 17 with nothing under it and its lines at 1.0. */
function geomL(need, bare) {
  const W = stage.clientWidth, H = stage.clientHeight, sl = 14, st = 8, w = W - 28, h = H - 18;
  const trayW = clamp(w * .25, 211, 340), gaps = 26, pad = 6, ar = (PK[NOW] && PK[NOW].bar) || 1;
  const fit = (a, mw, mh) => { mw = Math.max(0, mw); mh = Math.max(0, mh); if (mw <= 0 || mh <= 0) return [0, 0]; return mw / mh > a ? [Math.floor(mh * a), Math.floor(mh)] : [Math.floor(mw), Math.floor(mw / a)]; };
  /* the name column 100 at least (128 until round 23; PR #205 at 64563a8, VINTAGE-PLAY.md 17.16, change 1; issue #2
     8080221222, 8080860426 point 7); on a short, narrow window it gives way to 96, then 62. A board of another shape takes
     all the height and a width that never gets smaller as the window gets wider: the column's steps and the height caps
     are the square's (H-01 of the size measurements on 4c83326, in VINTAGE-PLAY.md 17.16). The draft lays out sideways only
     from a short side of 600, where the column's steps and a board of 0 do not come up */
  let side = Math.min(h, w - trayW - gaps - 100);
  if (side < Math.min(h, 280)) side = Math.min(Math.min(h, 280), w - trayW - gaps - 96);
  if (side < Math.min(h, 240)) side = Math.min(Math.min(h, 240), w - trayW - gaps - 62);
  side = Math.max(0, Math.floor(side));
  let matW = side, matH = side;
  if (ar !== 1 && side > 2 * pad) { const room = w - trayW - gaps, b = fit(ar, Math.max(room - 100, Math.max(Math.min(room - 96, 311), Math.min(room - 62, 273))) - 2 * pad, h - 2 * pad); matW = b[0] + 2 * pad; matH = b[1] + 2 * pad; }
  let colL = w - trayW - gaps - matW; const board0 = matW;
  if (need && matW > 2 * pad && need > colL) {   /* the name, whole at 17: the board gives way, at most six tenths of its width */
    const bw0 = matW - 2 * pad, cut = Math.min(Math.ceil(need - colL), Math.floor(bw0 * .6));
    if (ar === 1) { matW -= cut; matH = matW; } else { const b = fit(ar, bw0 - cut, matH - 2 * pad); matW = b[0] + 2 * pad; matH = b[1] + 2 * pad; }
    colL = w - trayW - gaps - matW;
  }
  /* with the board at that floor, a long name still short of room at 17 even with nothing under it gets the last of the room
     around it: the gaps on each side of the mat close from 13 to 6, and its column runs from 4 under the menu key to the
     foot of the safe area; the board does not get smaller for it (PR #205 at 2558366: review of 996fe3b, PR205F-04). PR #205
     would then let the name go on down to 14 as seen, in any window (allowed for landscape windows over 35% too,
     issue #2 8075652330 answers 1 and 2, PR205G-01); the draft keeps 17 and cuts it by whole lines (8065081303) */
  let gapB = 13, gapA = 13, nTop = 12, nBot = 8;
  if (bare && matW > 2 * pad && bare > colL + .01) { gapB = gapA = 6; nTop = 4; nBot = 0; colL = w - trayW - gapB - gapA - matW; }
  const matX = sl + colL + gapB, matY = st + (h - matH) / 2, bw = matW - 2 * pad, bh = matH - 2 * pad;
  /* the name column under the menu key, 12 under it, 8 from the foot: PR #205's round 13 gave the 56 kept for the Restart
     button back to the name (checked at 4032c41 in round 18; until then the column started 56 lower) */
  const titleR = colL <= 0 ? null : { x: sl, y: st + 48 + nTop, w: colL, h: (st + h - nBot) - (st + 48 + nTop) };
  const rightL = sl + colL + gapB + matW + gapA, trayY = st + 8 + 48 + 3 + 16 + 8, trayH = st + h - trayY;
  const wellW = trayW - 17, wellH = trayH - 17, slotW = Math.max(1, (wellW - 16 - 8) / 2), core = Math.max(56, Math.floor(slotW / 1.5)), slotH = Math.ceil(core * 1.5);
  /* the print's room p: half the width less the 60 at the left and the 13 between, and since round 23 never smaller than
     the mat was in play as long as the story keeps 360 (PR #205 at 64563a8, VINTAGE-PLAY.md 17.16, change 3; issue #2
     8080221222, 8080860426 points 4 and 8, 8081170422 D). The draft lays out sideways only from a short side of 600, so
     the rule holds for every window here. On a large tablet a long story at 21 then scrolls: the user chose the large
     painting for PR #205 (8080860426 point 8); taking that choice into the draft is a reading of it (section 27) */
  /* the story keeps at least 360 whatever the split: below about 821 wide the even split alone left it 300 to 359 (review of
     PR #205 at 64563a8, 8084920012, item 2). As PR #205's round 21 (66b9e85): p = min(max(half, mat), room - 360),
     and the pair is never centred sideways (extra 0), so in a very wide window the story takes what is left */
  const left = 60, room = w - left - 13, half = Math.max(0, Math.min(h, Math.floor(room / 2))), most = Math.max(0, room - 360);
  const p = Math.min(Math.max(half, matW), most);
  const sIn = Math.max(0, (h - Math.max(p, Math.min(h, 320))) / 2), extra = 0;
  const storyX = sl + left + extra + p + 13, storyY = BIGL ? st : st + sIn;   /* large tablet: the panel takes the full height; the painting fills the room at its left either way (dW, dH) */
  const cw = bw / P.N, ch = bh / P.N, tx = core * (cw >= ch ? 1 : cw / ch), ty = core * (ch >= cw ? 1 : ch / cw);
  return { land: true, W, H, sl, st, w, h, colL, titleR, gapB, gapA, trayX: rightL, trayY, trayW, trayH, wellW, wellH, slotW, slotH, core,
    matX, matY, matW, matH, bw, bh, cw, ch, tx, ty, cell: cw, shrink: 1 - matW / board0,
    prevX: rightL + 2 + 31, hintX: rightL + trayW - 2 - 31, discY: st + 8 + 24, bcx: rightL + trayW / 2, bcy: st + 32,
    dX: sl, dY: st, dW: Math.max(0, storyX - 13 - sl), dH: h, storyX, storyY, storyW: (sl + w - extra) - storyX, storyH: (st + h - (BIGL ? 0 : sIn)) - storyY };
}
/* the width the name needs at 17 to fit the name column of G whole (every word on a line of its own at most), with what
   goes under it (the rule, the theme and the pieces), or with bare, with nothing under it and its lines at 1.0 (PR #205's
   bare width at 2558366); 0 when the column already holds it */
function nameNeed(G, bare) {
  if (!G.titleR) return 0;
  const m = nameNeed.m || (nameNeed.m = (() => { const d = el('div', 'p-title land-measure'); d.setAttribute('aria-hidden', 'true'); d.innerHTML = '<b class="wrap"></b>'; return d; })());
  const b = m.firstChild; b.textContent = $('#p-name').textContent; b.style.fontSize = '17px'; m.style.padding = '0'; m.classList.toggle('bare', !!bare); $('#play').appendChild(m);
  const sub = $('#p-sub'), room = bare ? G.titleR.h : G.titleR.h - (sub ? sub.offsetHeight + 21 : 60);
  const fits = x => { m.style.width = x + 'px'; return b.scrollWidth <= b.clientWidth + 1 && b.offsetHeight <= room; };
  /* PR #205's neededWidth: from the widest piece a line never breaks inside, plus 1, up to 400 */
  let need = 0; if (!fits(G.colL)) { let lo = Math.max(G.colL, Math.ceil(wordWidest(b) + 1)), hi = 400; if (lo >= hi) need = hi; else if (fits(lo)) need = lo; else if (!fits(hi)) need = hi; else { while (hi - lo > 1) { const mid = (lo + hi) >> 1; if (fits(mid)) hi = mid; else lo = mid; } need = hi; } }
  m.remove(); return need;
}
/* sideways the name starts at 25 and wraps; it gets smaller, not under 17, only while a word is too wide for the
   column, it takes more than three lines, or the block does not fit the column (PR 205's _LandscapeName, checked at
   4032c41 in round 18). It is set max(140, column - 40) wide, at most the column, when the name fits there at 17 with
   whole words, and the whole column otherwise. Still short at 17: the rule, the theme and the pieces go and the lines close
   to 1.0 (bare). PR #205 would then go on down to 14 as seen (12 until 996fe3b); the draft stays at 17, the size as seen that the chat set as the least
   (25/12, in 8052005632, item 2), and cuts the name after the lines that fit instead (an exempt window, section 21) */
function fitNameL() {
  const b = $('#p-name'), box = $('#p-title'), col = box.clientWidth; b.classList.add('wrap'); b.style.width = ''; b.style.maxWidth = '';
  const lh = () => parseFloat(getComputedStyle(b).lineHeight) || 17 * 1.12;
  const wordsBad = () => b.scrollWidth > b.clientWidth + 1, over = () => box.scrollHeight > box.clientHeight + 1;
  const pref = clamp(Math.max(140, col - 40), 0, col); b.style.fontSize = '17px'; b.style.width = pref + 'px';
  if (wordsBad() || over()) b.style.width = '';
  /* with the gaps around the mat closed up, the board is at its floor for this name: the name keeps its least size, 17,
     and does not draw larger into the room the closed gaps leave (PR #205 at 64563a8, _LandscapeName atFloor; H-02 of
     the size measurements on 4c83326, in VINTAGE-PLAY.md 17.16) */
  let fs = P.G && P.G.gapB < 13 ? 17 : 25; b.style.fontSize = fs + 'px';
  while (fs > 17 && (wordsBad() || Math.round(b.offsetHeight / lh()) > 3)) { fs -= 1; b.style.fontSize = fs + 'px'; }
  while (fs > 17 && (over() || wordsBad())) { fs -= 1; b.style.fontSize = fs + 'px'; }
  if (over() || wordsBad()) { box.classList.add('bare'); $('#p-sub').hidden = true; }
  if (over()) { box.classList.add('cut'); const n = Math.max(1, Math.floor(box.clientHeight / lh())); b.style.maxHeight = (n * lh()) + 'px'; $('#play').dataset.exempt = '1'; }   /* as placeName(): whole lines, no "…" */
}
function layoutPlayL() {
  let G = P.G = geomL(0); const pt = $('#p-title');
  pt.hidden = false;
  if (G.titleR) { put(pt, G.titleR.x, G.titleR.y, G.titleR.w, G.titleR.h); const need = nameNeed(G);
    if (need) { G = P.G = geomL(need, nameNeed(G, true)); put(pt, G.titleR.x, G.titleR.y, G.titleR.w, G.titleR.h); } fitNameL(); } else pt.hidden = true;
  put($('#p-menu'), G.sl, G.st);
  put($('#mat'), G.matX, G.matY, G.matW, G.matH); $('#mat').style.visibility = G.matGone ? 'hidden' : '';   /* no board left: no empty mat */
  const b = $('#board'), hc = $('#hintc'), dpr = dprOf();
  for (const c of [b, hc]) { c.width = Math.round(G.bw * dpr); c.height = Math.round(G.bh * dpr); c.style.width = G.bw + 'px'; c.style.height = G.bh + 'px'; }
  const pk = $('#peek'); pk.style.width = G.bw + 'px'; pk.style.height = G.bh + 'px';
  put($('#c-prev'), G.prevX - 31, G.st + 8); put($('#c-hint'), G.hintX - 31, G.st + 8);   /* the controls 62 wide sideways, as PR #205 (66 upright) */
  const bd = $('#badge'), BS = 64 + 28; bd.width = BS * dpr; bd.height = BS * dpr; put(bd, G.bcx - BS / 2, G.bcy - BS / 2, BS, BS);
  put($('#tray'), G.trayX, G.trayY, G.trayW, G.trayH);
  const well = $('#well'); put(well, 8.5, 8.5, G.wellW, G.wellH); well.style.padding = '44px 8px'; well.style.setProperty('--slw', G.slotW + 'px');
  put($('#k-l'), 8.5, 8.5, G.wellW, 44); put($('#k-r'), 8.5, 8.5 + G.wellH - 44, G.wellW, 44);
  put($('#story'), G.storyX, G.storyY, G.storyW, G.storyH); fitStoryTitle();
  const ms = $('#menu-play'); ms.style.left = (G.sl + 48 + 8) + 'px'; ms.style.right = 'auto'; ms.style.top = G.st + 'px';
  if (P.done && !$('#full').hidden) showFull(false);
  badgeScroll();
}
function layoutPlay() {
  const pn = $('#p-name'); $('#p-sub').hidden = false; $('#p-title').classList.remove('bare', 'cut'); $('#p-title').style.paddingTop = ''; pn.style.maxHeight = ''; pn.style.width = ''; delete $('#play').dataset.exempt; $('#play').classList.remove('nolabels');
  if (LAND) return layoutPlayL();
  $('#p-title').hidden = false; $('#p-name').classList.remove('wrap'); $('#well').style.removeProperty('--slw'); for (const k of ['#k-l', '#k-r']) { $(k).style.width = ''; $(k).style.height = ''; }
  put($('#p-title'), 52, 10, stage.clientWidth - 104); $('#p-title').style.height = ''; $('#p-name').style.fontSize = '';
  const nm = fitName(); nm.wide = () => { put($('#p-title'), 52, 10, stage.clientWidth - 64); return fitName(); };   /* the name 4 from the right (geom()) */
  const G = P.G = geom(nm); $('#play').classList.toggle('nolabels', !G.labels); placeName(G);   /* the whole name keeps its room; the board gives way, to its floor */
  put($('#p-menu'), 4, G.st + 2);
  put($('#mat'), G.matX, G.matY, G.matW, G.matH); $('#mat').style.visibility = G.matGone ? 'hidden' : '';   /* no board left: no empty mat */
  const b = $('#board'), hc = $('#hintc'), dpr = dprOf();
  for (const c of [b, hc]) { c.width = Math.round(G.bw * dpr); c.height = Math.round(G.bh * dpr); c.style.width = G.bw + 'px'; c.style.height = G.bh + 'px'; }
  const pk = $('#peek'); pk.style.width = G.bw + 'px'; pk.style.height = G.bh + 'px';
  put($('#c-prev'), 59 - 33, G.ctlTop + 8);
  put($('#c-hint'), G.W - 59 - 33, G.ctlTop + 8);
  const bd = $('#badge'), BS = 64 + 28; bd.width = BS * dpr; bd.height = BS * dpr; put(bd, G.W / 2 - BS / 2, G.ctlTop + 8 + 24 - BS / 2, BS, BS);
  const tray = $('#tray'); put(tray, G.sl, G.trayY, G.w, G.trayH);
  const well = $('#well'); put(well, 8.5, 8.5, G.w - 17, G.wellH); well.style.padding = '6px 8px';
  put($('#rail'), 8.5, 8.5 - 4, G.w - 17);
  const ky = 8.5 + G.wellH + 6; put($('#k-l'), 16.5, ky); put($('#k-r'), G.w - 16.5 - 52, ky);
  put($('.sbar'), 16.5 + 52 + 12, ky + 16, G.w - 2 * (16.5 + 52 + 12));
  put($('#story'), G.sl, G.storyY, G.w, G.storyH); fitStoryTitle();
  const ms = $('#menu-play'); ms.style.left = '8px'; ms.style.right = 'auto'; ms.style.top = (G.st + 50) + 'px';   /* 4 under the menu key, as PR #205 */
  if (P.done && !$('#full').hidden) showFull(false);
  badgeScroll();
}
function trayOrder() {
  const n = P.N, c = document.createElement('canvas'); c.width = c.height = n * 8;
  const g = c.getContext('2d', { willReadFrequently: true }); let stat = [];
  try { g.drawImage(img, 0, 0, n * 8, n * 8); const d = g.getImageData(0, 0, n * 8, n * 8).data;
    for (let i = 0; i < n * n; i++) { let l = 0, rb = 0; const x0 = (i % n) * 8, y0 = Math.floor(i / n) * 8;
      for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) { const k = ((y0 + y) * n * 8 + x0 + x) * 4; l += .2126 * d[k] + .7152 * d[k + 1] + .0722 * d[k + 2]; rb += d[k] - d[k + 2]; }
      stat.push({ i, l, rb }); }
  } catch (e) { stat = [...Array(n * n).keys()].map(i => ({ i, l: -((i * 7) % (n * n)), rb: 0 })); }
  stat.sort((a, b) => b.l - a.l);
  const out = []; for (let k = 0; k < stat.length; k += n) out.push(...stat.slice(k, k + n).sort((a, b) => b.rb - a.rb).map(s => s.i));
  return out;
}
function drawBoard() {
  const G = P.G, c = $('#board'), g = c.getContext('2d'), dpr = dprOf(), n = P.N, s = G.cw, sy = G.ch, BW = G.bw, BH = G.bh;
  g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, BW, BH);
  g.fillStyle = css('--bed'); g.fillRect(0, 0, BW, BH);
  /* finished: the painting is one whole picture; the cut lines melt away (P.seam 1 -> 0) and none is left */
  if (P.done && P.placed.size === n * n) {
    g.drawImage(img, 0, 0, s * n, sy * n);
    if (P.seam > 0) { g.save(); g.globalAlpha = P.seam; g.lineWidth = 1; g.strokeStyle = 'rgba(40,28,18,.45)';
      for (let i = 0; i < n * n; i++) { g.save(); g.translate((i % n) * s, Math.floor(i / n) * sy); piecePath(g, s, P.T(i % n, Math.floor(i / n)), sy); g.stroke(); g.restore(); } g.restore(); }
    return;
  }
  g.save(); g.setLineDash([2, 3]); g.lineWidth = 1; g.strokeStyle = stage.dataset.skin === 'dark' ? 'rgba(205,191,168,.35)' : 'rgba(90,63,43,.38)';
  g.beginPath(); for (let k = 1; k < n; k++) { const p = Math.round(k * s) + .5, q = Math.round(k * sy) + .5; g.moveTo(p, 0); g.lineTo(p, BH); g.moveTo(0, q); g.lineTo(BW, q); } g.stroke(); g.restore();
  for (const i of P.placed) { g.save(); g.translate((i % n) * s, Math.floor(i / n) * sy); paintPiece(g, i, s, P.T, null, sy); g.restore(); }
}
/* each piece hangs from the rail: a wire down to a small clip on its top edge */
function swing(deg) { const w = $('#well'); if (stage.dataset.tray !== 'rail' || reduce()) return; w.style.setProperty('--sw', deg + 'deg'); clearTimeout(swing.t); swing.t = setTimeout(() => w.style.setProperty('--sw', '0deg'), 70); }
function buildTray() {
  const G = P.G, well = $('#well'), n = P.N; well.innerHTML = '';
  for (const i of P.order) { if (P.placed.has(i)) continue;
    const sl = el('button', 'slot'); sl.type = 'button'; sl.dataset.i = i; sl.style.width = G.slotW + 'px'; sl.style.height = G.slotH + 'px';
    sl.setAttribute('aria-label', 'Piece ' + (i + 1) + ', tap to place');
    const c = pieceCanvas(i, G.tx, 'tray', G.ty), t = P.T(i % n, Math.floor(i / n)), top = c._my - (t.t === 1 ? .2 * G.ty : 0);
    const hg = el('span', 'hang', '<i class="wire"></i><i class="clipb"></i>'); hg.style.setProperty('--wl', Math.max(8, Math.round(top + 3)) + 'px'); hg.style.setProperty('--t0', (((i * 37) % 7) - 3) * .45 + 'deg');
    hg.style.width = c.style.width; hg.style.margin = '0 auto'; hg.appendChild(c); sl.appendChild(hg); well.appendChild(sl); }
  well.scrollLeft = 0; well.scrollTop = 0; lastSL = 0; bar();
}
function bar() {
  const well = $('#well');
  if (LAND) { const max = well.scrollHeight - well.clientHeight; $('#k-l').classList.toggle('end', well.scrollTop < 4); $('#k-r').classList.toggle('end', well.scrollTop > max - 4); return; }   /* sideways: arrows only, as PR 205 */
  const w = well.scrollWidth || 1, c = well.clientWidth, t = $('#sthumb'), max = w - c;
  t.style.width = Math.min(100, 100 * c / w) + '%'; t.style.left = (100 * well.scrollLeft / w) + '%';
  $('#k-l').classList.toggle('end', well.scrollLeft < 4); $('#k-r').classList.toggle('end', well.scrollLeft > max - 4);
}

/* brass counter (64 across), drawn like vintage_badge.dart */
const seg = (f, a, b) => clamp((f - a) / (b - a), 0, 1), eOut = t => 1 - (1 - t) * (1 - t), eIO = t => t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2, eSine = t => -(Math.cos(Math.PI * t) - 1) / 2, eCub = t => 1 - Math.pow(1 - t, 3);
function phase(f) { if (f <= 0) return { sheen: null, sa: 0, scale: 1, halo: 0, laurel: 0 };
  const s = seg(f, .16, .62), on = s > 0 && s < 1, b = seg(f, .16, .50);
  return { sheen: on ? eSine(s) : null, sa: on ? Math.sin(Math.PI * s) : 0, scale: 1 + .06 * Math.sin(Math.PI * b), halo: f < .40 ? eOut(seg(f, .16, .40)) : 1 - eIO(seg(f, .40, .85)), laurel: eOut(seg(f, .45, .80)) }; }
function laurel(g, r, alpha, col) { const u = r / 24, rr = r * .52, cy = r * .04, a0 = .22, a1 = 1.20; g.save(); g.globalAlpha = alpha; g.fillStyle = col; g.strokeStyle = col; g.lineWidth = .8 * u; g.lineCap = 'round';
  const at = (sd, a) => [sd * rr * Math.sin(a), cy + rr * Math.cos(a)];
  const leaf = (bx, by, ax, ay, len, wd) => { const tx = bx + ax * len, ty = by + ay * len, mx = (bx + tx) / 2, my = (by + ty) / 2, cx = -ay * wd, cyy = ax * wd; g.beginPath(); g.moveTo(bx, by); g.quadraticCurveTo(mx + cx, my + cyy, tx, ty); g.quadraticCurveTo(mx - cx, my - cyy, bx, by); g.fill(); };
  for (const sd of [-1, 1]) { g.beginPath(); for (let i = 0; i <= 12; i++) { const p = at(sd, a0 + (a1 - a0) * i / 12); i ? g.lineTo(p[0], p[1]) : g.moveTo(p[0], p[1]); } g.stroke();
    const up = a => [sd * Math.cos(a), -Math.sin(a)];
    for (let k = 0; k < 3; k++) { const a = a0 + .12 + k * .30, p = at(sd, a), t = up(a); for (const turn of [-.75, .75]) { const ax = t[0] * Math.cos(turn) - t[1] * Math.sin(turn), ay = t[0] * Math.sin(turn) + t[1] * Math.cos(turn); leaf(p[0], p[1], ax, ay, 3.4 * u, .85 * u); } }
    const p = at(sd, a1), t = up(a1); leaf(p[0], p[1], t[0], t[1], 3.2 * u, .85 * u); }
  g.restore(); }
function drawBadge() {
  const c = $('#badge'), Dm = 64, dpr = dprOf(), S2 = 92, g = c.getContext('2d');
  g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, S2, S2);
  const ph = phase(P.fin), r = Dm / 2, total = P.N * P.N, frac = Math.min(1, P.shown / total);
  g.translate(S2 / 2, S2 / 2); g.scale(ph.scale, ph.scale);
  /* the halo as PR #205's badge (checked at 4032c41 in round 18): even at .38 out to r - 2, gone at r + 12 */
  if (ph.halo > 0) { const gr = g.createRadialGradient(0, 0, 0, 0, 0, r + 12); gr.addColorStop(0, `rgba(169,122,15,${.38 * ph.halo})`); gr.addColorStop((r - 2) / (r + 12), `rgba(169,122,15,${.38 * ph.halo})`); gr.addColorStop(1, 'rgba(169,122,15,0)'); g.fillStyle = gr; g.beginPath(); g.arc(0, 0, r + 12, 0, 7); g.fill(); }
  g.fillStyle = '#FCF8EF'; g.beginPath(); g.arc(0, 0, r - .75, 0, 7); g.fill(); g.lineWidth = 1.5; g.strokeStyle = '#4B4137'; g.stroke();
  const rr = r - 4.5; g.lineWidth = 1; g.strokeStyle = 'rgba(75,65,55,.22)'; g.beginPath(); g.arc(0, 0, rr, 0, 7); g.stroke();
  if (frac > 0) { g.lineWidth = 2.5; g.lineCap = frac >= 1 ? 'butt' : 'round'; g.strokeStyle = '#A97A0F'; g.beginPath(); g.arc(0, 0, rr, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * frac); g.stroke(); }
  if (ph.sheen !== null && ph.sa > 0) { const tail = .16, st = -Math.PI / 2 + 2 * Math.PI * (ph.sheen - tail), steps = 24; g.lineWidth = 4; g.lineCap = 'butt';
    for (let i = 0; i < steps; i++) { const t = i / steps, a = st + 2 * Math.PI * tail * t, al = ph.sa * (t < .85 ? t / .85 : (1 - t) / .15); g.strokeStyle = `rgba(255,240,200,${al})`; g.beginPath(); g.arc(0, 0, rr, a, a + 2 * Math.PI * tail / steps + .01); g.stroke(); } }
  g.textAlign = 'center'; g.textBaseline = 'alphabetic';
  const txt = `${Math.round(P.shown)}/${total}`; let fs = Dm * .30; g.font = `600 ${fs}px Fraunces, Georgia, serif`; const w = g.measureText(txt).width; if (w > Dm * .70) { fs *= Dm * .70 / w; g.font = `600 ${fs}px Fraunces, Georgia, serif`; }
  g.fillStyle = '#2A2520'; g.fillText(txt, 0, -1);
  g.globalAlpha = 1 - ph.laurel; g.font = `italic 400 ${Dm * .17}px Fraunces, Georgia, serif`; g.fillStyle = '#4B4137'; g.fillText('pieces', 0, -1 + Dm * .19);   /* PR #205's badge: Fraunces italic, .17 of the disc, baseline -1 + .19 (round 18) */ g.globalAlpha = 1;
  if (ph.laurel > 0) laurel(g, r, ph.laurel, '#A97A0F');
}
let anim = null;
function animTo(target, finale) {
  cancelAnimationFrame(anim); const from = P.shown, t0 = performance.now();
  $('#badge-say').textContent = target >= P.N * P.N ? `Puzzle complete, ${target} of ${target} pieces` : `${target} of ${P.N * P.N} pieces placed`;
  if (reduce()) { P.shown = target; P.fin = finale ? 1 : 0; drawBadge(); if (finale) dockBadge(); return; }
  const step = now => { const t = now - t0; P.shown = from + (target - from) * eCub(Math.min(1, t / 320)); P.fin = finale ? Math.min(1, t / 1800) : 0; drawBadge();
    if (t < (finale ? 1800 : 320)) anim = requestAnimationFrame(step); else { P.shown = target; drawBadge(); if (finale) dockBadge(); } };
  anim = requestAnimationFrame(step);
}
function place(i, slot) {
  if (P.done || P.placed.has(i)) return;
  const G = P.G, n = P.N, s = G.cw, s2 = G.ch, sr = stage.getBoundingClientRect(), r = slot.getBoundingClientRect();
  const fly = pieceCanvas(i, s, 'fly', s2); fly.className = 'fly';
  const hx = G.matX + 6 + (i % n) * s - fly._m, hy = G.matY + 6 + Math.floor(i / n) * s2 - fly._my, k = G.tx / s;
  const sx = r.left - sr.left + r.width / 2 - (s / 2 + fly._m) * k, sy = r.top - sr.top + r.height / 2 - (s2 / 2 + fly._my) * k;
  put(fly, hx, hy); $('#play').appendChild(fly);
  P.placed.add(i); slot.remove(); bar(); P.busy++; swing(5);
  let landed = false;   /* a flight lands once: when its motion ends, or at once when the screen is rebuilt (relayout) */
  const land = () => { if (landed) return; landed = true; fly.remove(); P.busy = Math.max(0, P.busy - 1); drawBoard(); if (P.placed.size === n * n && !P.busy) finish(); };
  fly._land = land;
  animTo(P.placed.size, false);
  /* a board of 0 (cells of 0) has no way to fly: the scale and the time would not be numbers and the motion would throw,
     so the piece lands at once and the game still reaches the finished screen (review 8078602530, J-07) */
  if (reduce() || !fly.animate || !(s > 0 && s2 > 0)) { land(); return; }
  /* PR #205's tap placement (VintageFeel.pullTime, pullCurve, checked at 4032c41 in round 18): 33 ms and 0.3 ms a pixel of the
     way, at most 120 ms, fast at first and landing softly; until round 18 the draft flew 340 ms */
  const way = Math.hypot(sx - hx, sy - hy);
  fly.animate([{ transform: `translate(${sx - hx}px,${sy - hy}px) scale(${k})` }, { transform: 'none' }], { duration: Math.min(120, 33 + .3 * way), easing: 'cubic-bezier(.16,1,.3,1)' }).onfinish = land;
}
function resetPlay(n, fresh) {
  cancelAnimationFrame(anim); $('#peek').hidden = true;   /* the last game's count and Preview end here (review 24/12) */
  P.N = n; P.T = tabsFor(n); P.done = false; P.hints = 3; P.fin = 0; P.busy = 0; P.t0 = performance.now(); P.hid = 0; clockRun(); P.seam = 1; cancelAnimationFrame(fullRaf);
  P.placed = new Set(fresh ? [] : (START[n] || [])); P.shown = P.placed.size; $('#badge-say').textContent = `${P.shown} of ${n * n} pieces placed`;
  P.order = trayOrder();
  $('#p-sub').innerHTML = `<span class="ps-a">NO. ${catNo(NOW)} · ${esc(ROOMS[roomOf(NOW)].name.toUpperCase())}</span><span class="ps-sep"> · </span><span class="ps-b">${n * n} PIECES</span>`; $('#s-eyebrow').textContent = `No. ${catNo(NOW)} · ${n * n} pieces · finished`;
  $('#hint-n').textContent = 3; $('#b-hint').classList.remove('spent'); $('#b-hint').setAttribute('aria-label', 'Hint, 3 left');
  const pl = $('#play'); pl.classList.remove('is-done'); hideFull();
  const fi = $('#full-img'); if (!fi.src.endsWith(`img/l-${NOW}.webp`)) fi.src = `img/l-${NOW}.webp`;
  for (const q of ['#mat', '#badge', '#tray', '#c-prev', '#c-hint', '#story']) { const e = $(q); e.style.transition = 'none'; e.style.transform = ''; e.style.opacity = ''; }
  undockBadge();
  const st = $('#story'); st.style.visibility = 'hidden'; st.style.opacity = 0; st.classList.remove('ready', 'rev', 'quick', 'more'); $('#s-end').style.display = 'none'; $('#s-text').style.paddingBottom = ''; $('#s-body').scrollTop = 0;
  layoutPlay(); clearHint(); drawBoard(); buildTray(); drawBadge();
  finT.forEach(clearTimeout); finT = [];
  /* the pieces swing once as the rail comes to rest */
  if (stage.dataset.tray === 'rail' && !reduce()) { const w = $('#well'); w.style.setProperty('--sw', '8deg'); requestAnimationFrame(() => requestAnimationFrame(() => w.style.setProperty('--sw', '0deg'))); }
}

function clearHint() { if (hintOn) { clearTimeout(hintOn); hintOn = 0; } const c = $('#hintc'), g = c.getContext('2d'); g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, c.width, c.height); }
/* 100%: the order and timings of PR 205's finish */
let finT = [];
/* 100%: the whole painting, not the square board (answer in chat, 23 Dec). picks.js gives where the square board was
   cut from the print (crop, as fractions of the print) and the print's shape (ar). The square opens out: the window
   grows or narrows from the board's square to the whole print while the print zooms out inside it. */
let fullRaf = 0;
/* a cubic curve as Flutter's Cubic (x1, y1, x2, y2), solved for x by Newton's method */
const cubic = (x1, y1, x2, y2) => t => {
  if (t <= 0) return 0; if (t >= 1) return 1;
  const bx = u => 3 * (1 - u) * (1 - u) * u * x1 + 3 * (1 - u) * u * u * x2 + u * u * u, by = u => 3 * (1 - u) * (1 - u) * u * y1 + 3 * (1 - u) * u * u * y2 + u * u * u;
  let u = t; for (let k = 0; k < 10; k++) { const x = bx(u) - t, d = 3 * (1 - u) * (1 - u) * x1 + 6 * (1 - u) * u * (x2 - x1) + 3 * u * u * (1 - x2); if (Math.abs(x) < 1e-6 || !d) break; u = clamp(u - x / d, 0, 1); }
  return by(u);
};
const easeInOut = cubic(.42, 0, .58, 1);   /* Flutter's Curves.easeInOut */
/* the mat of play grown to the finished painting's place; a board of 0 has no mat to grow (its paper is not drawn, section
   21), so the scale is 0, with no division by 0 (review 8070171911, PR208H-02), and finish() draws no painting at all, as
   PR #205 at 4c83326, whose VintageBoardPainter.paint returns when the mat is 0 wide (review 8078602530, J-05; the
   answer in chat, issue #2 8079232870, Q4) */
function doneMat(G) {
  const s = G.matW > 0 && G.matH > 0 ? Math.max(0, Math.min(G.dW / G.matW, G.dH / G.matH)) : 0;
  return { s, x: G.dX + (G.dW - G.matW * s) / 2, y: G.dY + (G.dH - G.matH * s) / 2 };
}
function fullRects() {
  const G = P.G, pk = PK[NOW], dm = doneMat(G), s = dm.s, bo = 6 * s, bw = G.bw * s, bh = G.bh * s;
  const bx = dm.x + bo, by = dm.y + bo, c = pk.crop, ar = pk.ar, w0 = bw / (c[2] - c[0]), h0 = bh / (c[3] - c[1]);
  const iw = Math.min(G.dW - 2 * bo, (G.dH - 2 * bo) * ar), ih = iw / ar;
  const ix = G.dX + (G.dW - iw) / 2, iy = G.dY + (G.dH - ih) / 2;
  return { bo, a: { win: [bx, by, bw, bh], img: [-c[0] * w0, -c[1] * h0, w0, h0] }, b: { win: [ix, iy, iw, ih], img: [0, 0, iw, ih] } };
}
/* the open, read off one clock as PR #205 (wholeFromMs 550 to wholeToMs 1150, Curves.easeInOut; seamsGoneAt 0.3; checked
   at 4032c41 in round 18): over the first 30% of the eased open the cut lines fade on the square board, which stays square;
   over the rest the square widens to the whole print. Until round 18 the seams melted 0 to 500 ms after the last piece and
   the square opened over 700 ms from 560 ms on another curve. A board that is already the whole print only loses its seams. */
function showFull(animate) {
  const pk = PK[NOW], f = $('#full'), im = $('#full-img'); if (!pk || !pk.crop || !P.G) return false;
  cancelAnimationFrame(fullRaf); fullRaf = 0;
  const set = (el, r) => { el.style.left = r[0] + 'px'; el.style.top = r[1] + 'px'; el.style.width = r[2] + 'px'; el.style.height = r[3] + 'px'; };
  const place = w => { const R = fullRects(), L = (a, b) => a.map((v, k) => v + (b[k] - v) * w);
    f.style.setProperty('--bo', R.bo + 'px'); set(f, L(R.a.win, R.b.win)); set(im, L(R.a.img, R.b.img)); f.hidden = false; $('#mat').style.opacity = 0; };
  f.dataset.crop = pk.crop.join(','); f.dataset.ar = pk.ar;
  if (!animate) { if (P.seam) { P.seam = 0; drawBoard(); } place(1); return true; }
  const t0 = performance.now();
  const step = now => {
    if (!P.done) return;
    const e = easeInOut(clamp((now - t0) / 600, 0, 1)), sm = 1 - clamp(e / .3, 0, 1);
    if (sm !== P.seam) { P.seam = sm; drawBoard(); }
    /* tools/t7_full.js holds the open at a widening (window.PF_HOLD_OPEN, 0 to 1) to measure a frame; the draft never sets it */
    const hold = typeof window.PF_HOLD_OPEN === 'number' ? window.PF_HOLD_OPEN : null;
    if (e >= .3) place(hold === null ? (e - .3) / .7 : Math.min(hold, (e - .3) / .7));
    fullRaf = e < 1 || hold !== null ? requestAnimationFrame(step) : 0;
  };
  fullRaf = requestAnimationFrame(step);
  return true;
}
function hideFull() { cancelAnimationFrame(fullRaf); fullRaf = 0; $('#full').hidden = true; $('#mat').style.opacity = ''; }
function finish(instant) {
  if (P.done) return; P.done = true;
  const G = P.G, ms = instant || reduce() ? 1 : 0, E = 'cubic-bezier(.3,.7,.3,1)';
  /* PR #205's formatPlayTime (round 18): whole seconds, never under 0, m:ss, h:mm:ss from an hour */
  const sec = Math.max(0, Math.floor(((P.hid || performance.now()) - P.t0) / 1000)), hh = Math.floor(sec / 3600), mm = Math.floor(sec % 3600 / 60), ss = String(sec % 60).padStart(2, '0');
  $('#s-time').textContent = instant ? '12:34' : hh ? hh + ':' + String(mm).padStart(2, '0') + ':' + ss : mm + ':' + ss;
  $('#play').classList.add('is-done'); clearHint(); closeMenus();
  const T = (q, tr, css2) => { const e = $(q); e.style.transition = ms ? 'none' : tr; Object.assign(e.style, css2); };
  const dm = doneMat(G); T('#mat', `transform 500ms ${E}`, { transform: `translate(${dm.x - G.matX}px,${dm.y - G.matY}px) scale(${dm.s})` });
  /* the 16/16 badge (64 across) sits in the story panel's top right corner, the same 10 px from the panel's inner line
     (inset 5, 1 px wide, so its inside edge is 6 px in) at the top and at the right (chat 24/12, 12:26) */
  const BGAP = 10, bx = (G.land ? G.storyX + G.storyW : G.sl + G.w) - 6 - BGAP - 32, by = G.storyY + 6 + BGAP + 32, b0x = G.land ? G.bcx : G.W / 2, b0y = G.land ? G.bcy : G.ctlTop + 32;
  T('#badge', `transform 500ms ${E}`, { transform: `translate(${bx - b0x}px,${by - b0y}px)` }); followBadge();
  T('#tray', `transform 500ms ${E}, opacity 400ms ease`, { transform: G.land ? `translateX(${G.trayW * 1.25}px)` : `translateY(${G.trayH * 1.3}px)`, opacity: 0 });
  T('#c-prev', 'opacity 400ms ease', { opacity: 0 }); T('#c-hint', 'opacity 400ms ease', { opacity: 0 });
  const st = $('#story'); st.style.transition = 'none'; st.style.transform = G.land ? 'translateX(30px)' : 'translateY(40px)';   /* sideways 30 from the right, as PR #205 */ st.style.opacity = 0; st.style.visibility = 'visible'; $('#badge').style.zIndex = 5;
  const at = (t, fn) => finT.push(setTimeout(fn, ms ? 0 : t));
  at(300, () => { st.style.transition = ms ? 'none' : `opacity 450ms ease, transform 550ms ${E}`; st.style.opacity = 1; st.style.transform = 'none'; storyOpen(); });
  at(650, () => animTo(P.N * P.N, true));
  at(900, () => { st.classList.add('ready'); const sb = $('#s-body'); if (st._fits) reveal(false, true); else if (sb.scrollTop > 0 && sb.scrollTop + sb.clientHeight >= sb.scrollHeight - 6) reveal(); });
  /* the seams have melted and the mat has settled: open the square out to the whole painting. If the whole print cannot
     load, the square board stays, but its cut lines still go (review of 8ea470e, PR208D-06) */
  const fi = $('#full-img'), open = () => { if (P.done) showFull(!ms); }, bare = () => { if (P.done && P.seam) { P.seam = 0; drawBoard(); } };
  const noMat = !(G.matW > 0 && G.matH > 0);   /* a board of 0: no painting on the finished screen, only the story (J-05, see doneMat) */
  at(550, () => {
    if (noMat) return;
    if (fi.complete && fi.naturalWidth) open();
    else if (fi.complete) bare();   /* complete with no size: the load has already failed */
    else { fi.addEventListener('load', open, { once: true }); fi.addEventListener('error', bare, { once: true }); }
  });
}
/* the name on the finished screen lives only in the story panel (chat 24/12, 10:43), the same rule as PR #205; the sizes
   and steps are in the comment inside (round 18: below the least only for a word wider than the line, never under the
   story's own size) */
function fitStoryTitle() {
  const t = $('#s-title'), lines = () => { const lh = parseFloat(getComputedStyle(t).lineHeight) || 24; return t.offsetHeight ? Math.round(t.offsetHeight / lh) : 0; };
  t.style.fontSize = ''; t.dataset.lines21 = lines();   /* read by tools/t15_names.js */
  /* PR #205's titleSizeFor, checked at 4032c41 in round 18: the largest size 21 and the least 18, times the story's size over
     17, rounded (chat 25/12, in 8052304288, item 2): 22 and 19 over 18, 23 and 20 over 19, 25 and 21 over 20, 26 and 22 over
     21. Base sizes (sp in the game), not sizes as seen (8051139448). From the largest down to the least, the first size at
     which the name keeps to two lines with every word whole; failing that, the least on as many lines as it needs if every
     word is whole there; failing that (a word wider than the line), smaller until every word is whole, never under the
     story's own size: 16 sideways on a smaller tablet (chat 25/12, in 8055136060, item 1, and 8052005632, item 4; review of
     4bea8e4, C-05). Words split at white space and again at an em dash (PR #205's unbreakable) */
  const g = SFS > 17 ? SFS / 17 : 1, top = Math.round(21 * g), low = Math.max(Math.round(18 * g), SFS), last = Math.min(Math.round(18 * g), SFS);
  const set = fs => { t.style.fontSize = fs + 'px'; }, whole = () => wordWidest(t) <= t.clientWidth - 1;
  let fs = top, done = false;
  for (fs = top; fs >= low; fs -= 1) { set(fs); if (lines() <= 2 && whole()) { done = true; break; } }
  if (!done) { fs = low; set(fs); if (!whole()) { for (fs = low - 1; fs > last; fs -= 1) { set(fs); if (whole()) break; } if (fs <= last) { fs = last; set(fs); } } }
  if (fs === 21 && g === 1) t.style.fontSize = '';
  t.dataset.fs = fs;   /* read by tools/t15_names.js */
}
/* the widest piece of a block a line never breaks inside (words, split again at an em dash, the dash with the piece after
   it, as PR #205's VintageTextMeasure.unbreakable), laid out in the block's own font */
function wordWidest(t) {
  const m = wordWidest.m || (wordWidest.m = (() => { const s = document.createElement('span'); s.setAttribute('aria-hidden', 'true'); s.style.cssText = 'position:absolute;visibility:hidden;white-space:nowrap;left:-9999px;top:0'; return s; })());
  const cs = getComputedStyle(t); m.style.font = cs.font; m.style.letterSpacing = cs.letterSpacing; t.parentNode.appendChild(m);
  let most = 0;
  for (const w of (t.textContent || '').split(/\s+/)) { if (!w) continue;
    w.split('\u2014').forEach((part, i) => { const piece = i ? '\u2014' + part : part; if (!piece) return; m.textContent = piece; most = Math.max(most, m.getBoundingClientRect().width); }); }
  m.remove(); return most;
}
/* the head of the story panel (No. line, name, artist and the 16/16 badge) is the start of the scrolling story, in
   portrait and landscape, for short and long names alike (chat 24/12, 13:32, "Nếu cuộn tên chủ đề thì là cuộn lên hết
   luôn cả ngang dọc", "Cả tên ngắn tên dài luôn cho gọn"). The badge flies on its own layer; while it flies and counts
   it follows the story's scroll (the translate property, so the flight's transform is untouched) and is cut at the
   scroller's top edge, the panel's inner line. When the count ends, a copy of it is drawn into the head itself, so
   from then on it scrolls with the words natively, with no lag. */
let badgeRaf = 0;
function badgeScroll() {
  const bd = $('#badge'), sb = $('#s-body'), y = P.done && !bd.style.visibility ? sb.scrollTop : 0;
  bd.style.translate = y ? `0 ${-y}px` : '';
  if (!y) { bd.style.clipPath = ''; return; }
  const r = bd.getBoundingClientRect(), k = r.height / bd.offsetHeight || 1, cut = (sb.getBoundingClientRect().top - r.top) / k;
  bd.style.clipPath = cut > 0 ? `inset(${Math.min(cut, bd.offsetHeight)}px 0 0 0)` : '';
}
function followBadge() { cancelAnimationFrame(badgeRaf); const f = () => { if (!P.done || $('#badge').style.visibility) return; badgeScroll(); badgeRaf = requestAnimationFrame(f); }; badgeRaf = requestAnimationFrame(f); }
function dockBadge() {
  if (!P.done) return; const bd = $('#badge'), cp = $('#s-badge'), dpr = dprOf();
  cp.width = bd.width; cp.height = bd.height; const g = cp.getContext('2d'); g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, cp.width, cp.height); g.drawImage(bd, 0, 0);
  cp.hidden = false; bd.style.visibility = 'hidden'; bd.style.translate = ''; bd.style.clipPath = ''; cancelAnimationFrame(badgeRaf);
}
function undockBadge() { cancelAnimationFrame(badgeRaf); const bd = $('#badge'); bd.style.visibility = ''; bd.style.translate = ''; bd.style.clipPath = ''; $('#s-badge').hidden = true; }
$('#s-body').addEventListener('scroll', () => { badgeScroll(); moreHint(); }, { passive: true });
/* again when the end's rise has ended: while it runs, the pair below Next painting stands 16 px low, which the scroller counts,
   so a look at 800 ms on a slow frame could still see the story run on (round 18) */
$('#s-end').addEventListener('animationend', moreHint);
function moreHint() {
  const st = $('#story'), sb = $('#s-body'), e = $('#s-end'), want = !!st._fits && st.classList.contains('rev') && sb.scrollTop + sb.clientHeight < sb.scrollHeight - 6;
  /* while the end still rises the scroller counts its 16 px offset (round 18): the hint is not put up then, only taken down;
     the look after the last rise ends decides (the animationend listener above) */
  const rising = e.getAnimations ? e.getAnimations({ subtree: true }).some(a => a.playState === 'running') : false;
  if (!want) st.classList.remove('more'); else if (!rising) st.classList.add('more');
}
/* a story that runs past the panel keeps a run-out of at least 60 at its foot, so the reader scrolls to the end and the
   end (Time played and the three buttons) shows there; a story whose words fit whole, head included, gets no run-out, since a
   scroll would only push the name and the badge up for nothing: its end shows by itself, in place, once the panel has
   settled (finish(), 900 ms) */
function storyOpen() { storyRoom(); }
function storyRoom() {
  const st = $('#story'), sb = $('#s-body'), tx = $('#s-text'), end = $('#s-end');
  /* it fits only when the words and the end (Time played and the three buttons) fit the panel together: then the end
     shows by itself, in place, and Skip goes; otherwise Skip stays until the reader reaches the end or presses it
     (review 24/12, 1.1) */
  tx.style.paddingBottom = '0px'; const ed = end.style.display; end.style.visibility = 'hidden'; end.style.display = 'flex';
  st._fits = sb.scrollHeight - sb.clientHeight <= 1; end.style.display = ed; end.style.visibility = '';
  /* the room left to scroll with 46 kept under the words for Skip. scrollHeight never reads less than the panel, so a story
     shorter than the panel read 0 here and got too little room, nothing to scroll and no end without Skip (the user's test
     rig, 26/12): the words' own foot is measured instead, so a short story is given its full 60 */
  tx.style.paddingBottom = '46px';
  const main = tx.parentNode, foot = main.getBoundingClientRect().bottom - sb.getBoundingClientRect().top + sb.scrollTop + parseFloat(getComputedStyle(sb).paddingBottom || 0);
  const over = Math.ceil(foot) - sb.clientHeight;   /* below 0 when the words are shorter than the panel */
  if (st._fits || st.classList.contains('rev')) tx.style.paddingBottom = '0px'; else if (over < 60) tx.style.paddingBottom = (46 + 60 - over) + 'px';   /* the end shown: no room kept for Skip (review 25/12, B2) */
}
function reveal(now, inPlace, restore) {   /* now: Skip shows Time played and the three buttons at once; inPlace: a story that fits, no scroll */
  const st = $('#story'), sb = $('#s-body'); if (st.classList.contains('rev') || !P.done) return;
  /* chat 23/12: after Skip the buttons work at once, but where Skip was (its box and 8 around it, as PR #205) they wait 300 ms,
     and each touch there starts the 300 ms again. Revealed any other way (read to the end, a story that fits, a finished game
     coming back), they answer once they have come in, 800 ms, as PR #205's footDelay (round 18) */
  st._lock = 0; st._skipR = null; st._arm = performance.now() + (now && !restore ? 0 : 800);
  if (now && !restore) { const r = $('#skip').getBoundingClientRect(); st._skipR = { left: r.left - 8, right: r.right + 8, top: r.top - 8, bottom: r.bottom + 8 }; st._lock = performance.now() + 300; }
  st.classList.toggle('quick', !!now); st.classList.add('rev'); $('#s-text').style.paddingBottom = '0px'; $('#s-end').style.display = 'flex';
  setTimeout(moreHint, 800);   /* again once the end has risen into place (review 24/12, 1.2) */
  if (!inPlace) requestAnimationFrame(() => { sb.scrollTo({ top: sb.scrollHeight, behavior: now || reduce() ? 'auto' : 'smooth' }); badgeScroll(); }); else requestAnimationFrame(moreHint);
}
/* the panel's words can change height after it opens: the web fonts come in, the name is fitted to its lines, the window
   turns. Measured once, at the opening, the room kept to scroll down to the end could be gone, and with nothing to scroll
   Time played and the three buttons never came without Skip (the user's test rig, 26/12: 11 of 41 sizes). So the room is
   measured again each time the head, the words or the panel change size, and a story that now fits with its end shows the
   end in place; PR #205 always keeps room to scroll */
function storyAgain() {
  const st = $('#story'); if (!P.done || st.classList.contains('rev') || st.style.visibility !== 'visible') return;
  storyRoom(); if (st._fits && st.classList.contains('ready')) reveal(false, true);
}
if (window.ResizeObserver) { const ro = new ResizeObserver(storyAgain); ro.observe($('#s-body')); ro.observe($('#s-text')); ro.observe(document.querySelector('#story .s-head')); }
if (document.fonts && document.fonts.ready) document.fonts.ready.then(storyAgain);
$('#s-body').addEventListener('scroll', e => { const sb = e.currentTarget; if ($('#story').classList.contains('ready') && sb.scrollTop + sb.clientHeight >= sb.scrollHeight - 6) reveal(); });
$('#skip').addEventListener('click', () => reveal(true));
/* where Skip was, while its 300 ms run: true, and the 300 ms start again (PR #205's _SpotShield) */
function inSkipSpot(e) { const s = $('#story'), r = s._skipR, t = performance.now(); if (!(s._lock > t) || !r || e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom) return false; s._lock = t + 300; return true; }
$('#story').addEventListener('pointerdown', inSkipSpot, true);

$('#well').addEventListener('click', e => { const s = e.target.closest('.slot'); if (s) place(+s.dataset.i, s); });
let lastSL = 0;
$('#well').addEventListener('scroll', () => { const w = $('#well'), at = LAND ? w.scrollTop : w.scrollLeft, dx = at - lastSL; lastSL = at; bar(); if (dx) swing(clamp(dx * (LAND ? .5 : .9), -11, 11)); });
const nudge = dir => { const w = $('#well'), o = LAND ? { top: dir * w.clientHeight * .7 } : { left: dir * w.clientWidth * .7 }; o.behavior = reduce() ? 'auto' : 'smooth'; w.scrollBy(o); };
$('#k-l').addEventListener('click', () => nudge(-1)); $('#k-r').addEventListener('click', () => nudge(1));
/* Preview: hold to see the picture at 70% over the board */
const pv = $('#b-prev'), peek = v => { if (!v || !P.done) $('#peek').hidden = !v; };   /* a release always hides it */
pv.addEventListener('pointerdown', e => { pv.setPointerCapture && pv.setPointerCapture(e.pointerId); peek(true); });
for (const t of ['pointerup', 'pointercancel', 'lostpointercapture']) pv.addEventListener(t, () => peek(false));
pv.addEventListener('keydown', e => { if (e.key === ' ' || e.key === 'Enter') peek(true); }); pv.addEventListener('keyup', () => peek(false));
pv.addEventListener('contextmenu', e => e.preventDefault());
/* Hint: lights the home cell of the first tray piece for 1.6 s (PR #205's 1600 ms, round 18); outline colours are the game's fixed ones */
let hintOn = 0;
$('#b-hint').addEventListener('click', () => {
  if (P.done || hintOn || P.hints < 1) return; const first = $('#well .slot'); if (!first) return;
  const i = +first.dataset.i, G = P.G, n = P.N, s = G.cw, sy = G.ch, c = $('#hintc'), g = c.getContext('2d'), dpr = dprOf();
  $('#well').scrollTo({ left: 0, top: 0, behavior: reduce() ? 'auto' : 'smooth' });
  g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, G.bw, G.bh); g.save(); g.translate((i % n) * s, Math.floor(i / n) * sy); g.lineJoin = 'round';
  piecePath(g, s, P.T(i % n, Math.floor(i / n)), sy); g.lineWidth = 6; g.strokeStyle = '#000'; g.stroke(); g.lineWidth = 3; g.strokeStyle = '#FFD600'; g.stroke(); g.restore();
  P.hints--; $('#hint-n').textContent = P.hints; $('#b-hint').setAttribute('aria-label', `Hint, ${P.hints} left`); $('#b-hint').classList.toggle('spent', P.hints < 1);
  hintOn = setTimeout(() => { g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, G.bw, G.bh); hintOn = 0; }, 1600);   /* 1.6 s, PR #205's hintLit (PLAY-1); 1.2 s until round 18 */
});

/* ---------- prototype navigation ---------- */
let toastT = 0;
function toast(msg) { let t = $('#toast'); if (!t) { t = el('p'); t.id = 'toast'; t.setAttribute('role', 'status'); t.style.cssText = 'position:absolute;left:12px;right:12px;bottom:14px;z-index:30;margin:0;padding:10px 12px;background:#0E0A07;color:#F1E6CF;font:400 13.5px/1.4 Atkinson,Arial,sans-serif;border-radius:3px;text-align:center;box-shadow:0 0 0 1px rgba(241,230,207,.25)'; stage.appendChild(t); }
  t.textContent = msg; t.hidden = false; clearTimeout(toastT); toastT = setTimeout(() => { t.hidden = true; }, 2600); }
/* the play screen's box: taps there are ignored for 300 ms after it opens, changes or closes, so a second tap of a
   double tap never lands on the row that took the first one's place, nor on the board or tray under a box just closed
   (PR #205 review, A.1, A.2, A.4); the Restart question also puts Keep Playing where it was in the menu */
let boxT = 0;
const boxHold = () => { boxT = performance.now() + 300; };
function closeMenus() { const mp = $('#menu-play'); if (mp && !mp.hidden) boxHold(); $$('.menu-sheet').forEach(m => m.hidden = true); const b = $('#p-menu'); if (b) b.setAttribute('aria-expanded', 'false'); clockRun(); }
/* the play box shows one of its three lists: the menu, the Restart question or the play settings */
function playBox(list) { boxHold(); const m = $('#menu-play'); ['mp-menu', 'mp-ask', 'mp-set'].forEach(i => { $('#' + i).hidden = i !== list; }); m.classList.toggle('set', list === 'mp-set'); m.hidden = false; $('#p-menu').setAttribute('aria-expanded', 'true'); clockRun(); }
/* "Next painting": the next print of the same theme in manifest order, through the same door as a tap on the wall.
   Not bought: the Store. After the last print of a theme, or when the next one is a Masterpiece, there is no rule yet: back to the room. */
function nextPainting() {
  const list = itemsOf(D[NOW].theme), nx = list[list.findIndex(p => p.id === NOW) + 1];
  if (!nx || nx.mp) { go('wall', { room: roomOf(NOW) }); toast(nx ? 'Draft note: the next painting is a Masterpiece; no rule yet, so the draft goes back to the room' : 'Draft note: no painting left in this theme; no rule yet, so the draft goes back to the room'); }
  else if (!isOpen(nx)) storeNote();
  else go('view', { id: nx.id });
}
let cur = 'home', navTok = 0;
function show(id) { if (id !== 'home') stage.classList.remove('booting'); navTok++; $$('.screen').forEach(s => { s.hidden = s.id !== id; s.style.opacity = ''; s.style.transition = ''; s.style.zIndex = ''; }); closeMenus(); cur = id; clockRun(); }
function swap(id, ms) {
  ms = ms || 280; const a = $('#' + cur), b = $('#' + id); if (id !== 'home') stage.classList.remove('booting');
  if (cur === id || reduce()) { show(id); return; }
  const tok = ++navTok; closeMenus();
  $$('.screen').forEach(s => { if (s !== a && s !== b) { s.hidden = true; s.style.opacity = ''; s.style.transition = ''; s.style.zIndex = ''; } });
  b.hidden = false; b.style.zIndex = 3; b.style.transition = 'none'; b.style.opacity = 0; void b.offsetWidth; b.style.transition = `opacity ${ms}ms ease`; b.style.opacity = 1; cur = id; clockRun();
  setTimeout(() => { if (tok !== navTok) return; a.hidden = true; b.style.transition = ''; b.style.opacity = ''; b.style.zIndex = ''; }, ms + 40);
}
const SEL = { home: 'home', wall: 'wall', view: 'view', play: 'play', done: 'done' };
function go(where, opt) {
  opt = opt || {}; const from = cur, hard = opt.hard;
  /* the board picture loads behind the opening; play waits for it */
  if ((where === 'play' || where === 'done') && !(img.complete && img.naturalWidth)) { const id = NOW; loaded(img).then(() => { if (id === NOW && img.naturalWidth) go(where, opt); }); return; }
  intro(false); idleStop();
  if (where === 'home') { (hard ? show : swap)('home'); resetHome(); if (!HG || heroStale) { heroStale = false; buildHero(); freeBacks(); } idleStart(); }
  else if (where === 'wall') {
    if (opt.room != null) S.room = opt.room;
    if (opt.from === 'home' || from === 'view') S.room = roomOf(from === 'view' ? S.view : NOW);
    const fromRect = from === 'view' && !hard ? rectIn($('#v-img')) : null;
    (hard ? show : swap)('wall', 320); buildWall(true);
    const id = from === 'view' ? S.view : NOW, tile = $(`.wt[data-id="${id}"]`);
    if (!hard && tile && ((opt.from === 'home' && HG) || fromRect)) { tile.style.visibility = 'hidden'; travel(`img/w-${id}.webp`, fromRect || { x: HG.F, y: HG.F, w: HG.iw, h: HG.ph }, rectIn(tile), 520, () => { tile.style.visibility = ''; }); }
  }
  else if (where === 'view') {
    const id = opt.id || NOW, tile = opt.from, fromRect = tile ? rectIn(tile) : null;
    fillView(id); (hard || !tile ? show : swap)('view', 320);
    if (tile && !hard) { const fr = $('#v-frame'); fr.style.visibility = 'hidden'; travel(`img/w-${id}.webp`, fromRect, rectIn($('#v-img')), 460, () => openSharp(fr, id)); }
  }
  else if (where === 'play') { (hard ? show : swap)('play', 300); resetPlay(opt.n || 4, opt.fresh); }
  else if (where === 'done') { show('play'); resetPlay(4, false); P.t0 = performance.now() - 754000; for (let i = 0; i < 16; i++) P.placed.add(i); P.shown = 15; drawBoard(); buildTray(); drawBadge(); finish(false); }
  stage.dataset.screen = where; $('#go').value = SEL[where] || 'home';
}
stage.addEventListener('click', e => { if (performance.now() < boxT) { e.stopPropagation(); e.preventDefault(); } }, true);
stage.addEventListener('pointerdown', () => { if (performance.now() < boxT) boxHold(); }, true);   /* each touch while the box is shut starts the 300 ms again, as PR #205 (round 18) */   /* the whole stage: a double tap on Back to Home must not press Continue (review 24/12, 1.5) */
document.addEventListener('click', e => {
  const a = e.target.closest('[data-act]'); if (!a) { if (!e.target.closest('.menu-sheet')) closeMenus(); return; }
  const act = a.dataset.act;
  if (a.closest('#s-end')) { const s = $('#story'), t = performance.now(); if (t < (s._arm || 0) || inSkipSpot(e)) return; }
  if (act === 'continue') { if (performance.now() - swiped < 350 || cur !== 'home') return; if (introOn() && !a.classList.contains('cta')) return; if (nowLocked()) { storeNote(); return; } giveLast(); }
  else if (act === 'rooms') go('wall', { from: 'home' });
  else if (act === 'home') go('home');
  else if (act === 'back-wall') go('wall');
  else if (act === 'jigsaw') { if (S.view !== NOW) { toast('Draft note: this draft plays only the painting on the home screen'); return; } const n = +$('.grid-pick [aria-checked="true"]').dataset.n; go('play', { n, fresh: n !== 4 }); }
  else if (act === 'words') toast('Draft note: Words mode is not built in this draft');
  else if (act === 'themes') go('wall', { room: roomOf(NOW) });
  else if (act === 'next') nextPainting();
  else if (act === 'again') go('play', { n: P.N, fresh: true });
  else if (act === 'play-menu') { if (P.done) return; const was = $('#menu-play').hidden; closeMenus(); if (was) playBox('mp-menu'); e.stopPropagation(); }
  else if (act === 'ask-restart') { playBox('mp-ask'); e.stopPropagation(); }   /* Restart asks first: Restart or Keep Playing */
  else if (act === 'settings') { playBox('mp-set'); $('#mp-theme').textContent = stage.dataset.skin === 'dark' ? 'Dark' : 'Light'; e.stopPropagation(); }   /* same box; Done closes it and the game is untouched */
  else if (act === 'keep') closeMenus();
  else if (act === 'menu') { const m = $('#menu-main'), was = m.hidden; closeMenus(); $('#mm-theme').textContent = stage.dataset.skin === 'dark' ? 'Dark' : 'Light'; $('#mm-store').textContent = S.pack ? 'Level 1 purchased' : 'Level 1 not purchased'; m.style.top = (cur === 'home' && HG ? HG.F + HG.cell + 6 : 62) + 'px'; m.style.right = '';
    if (LAND) { const r = rectIn(a); m.style.top = Math.round(r.y + r.h + 6) + 'px'; m.style.right = Math.round(stage.clientWidth - r.x - r.w) + 'px'; }   /* sideways: under the button pressed, its right edge on the button's */
    m.hidden = !was; e.stopPropagation(); }
});
$$('.grid-pick button').forEach(b => b.addEventListener('click', () => $$('.grid-pick button').forEach(o => o.setAttribute('aria-checked', o === b ? 'true' : 'false'))));
$('#go').addEventListener('change', e => { if (window.PFSplash) PFSplash.cut(); const v = e.target.value; if (v === 'home') { go('home', { hard: true }); intro(true); } else go(v, { hard: true }); });
/* "Swap painting": the next painting in the turn, with its opening, so all ten can be seen without reopening the page */
let turnTok = 0, turnWait = 0, heroStale = false;   /* navTok (show, swap) tells a turn that the player moved on; turnWait: its picture is still on the way */
/* "Swap painting" and the picker play the opening even with Reduce Motion on, for that one opening only */
function turnTo(id) { const tok = ++turnTok, nav = navTok; turnWait = tok; setNow(id).then(() => { if (turnWait === tok) turnWait = 0; if (tok !== turnTok) return;
  /* the new home picture can arrive after the player has moved on (Continue, or a screen in the draft's picker):
     then it does not pull them back to home; the home painting is rebuilt the next time home shows (review 25/12) */
  if (giving || (nav !== navTok && cur !== 'home')) { heroStale = true; if (!giving) HG = null; return; }
  HG = null; go('home', { hard: true }); stage.classList.add('force'); intro(true); }); }
$('#replay').addEventListener('click', () => { if (window.PFSplash) PFSplash.cut(); turnTo(nextTurn()); });
const pickSel = $('#pick');
fillPick();
pickSel.addEventListener('change', () => { openSheet(false); if (window.PFSplash) PFSplash.cut(); turnTo(pickSel.value); });
const sheet = $('#sheet'), more = $('#more'), openSheet = v => { sheet.hidden = !v; more.setAttribute('aria-expanded', v ? 'true' : 'false'); };
more.addEventListener('click', () => openSheet(sheet.hidden)); $('#sheet-x').addEventListener('click', () => openSheet(false));
$$('[data-spl]', sheet).forEach(b => b.addEventListener('click', () => {
  if (!window.PFSplash) return;
  const p = PFSplash.play(b.dataset.spl);
  openSheet(false); turnTok++;
  if (cur !== 'home') go('home', { hard: true });
  stage.classList.add('force'); intro(true, true);
  p.then(() => { if (PFSplash.done === p) introRun(); });
}));
const seg1 = (attr, b) => $$(`[data-${attr}]`, sheet).forEach(o => o.classList.toggle('on', o === b));
$$('[data-skin]', sheet).forEach(b => b.addEventListener('click', () => { stage.dataset.skin = b.dataset.skin; seg1('skin', b); if (cur === 'play') { drawBoard(); drawBadge(); } if (cur === 'home') { buildHero(); freeBacks(); } else HG = null; }));
/* the Bought switch: the list of turns follows it; a home painting that is not in the new list gives way to the next
   one (with its opening on the home screen, quietly on the wall); the puzzle on the table of play or done stays */
$$('[data-pack]', sheet).forEach(b => b.addEventListener('click', () => {
  S.pack = b.dataset.pack === '1'; seg1('pack', b); fillPick(); syncLock();
  const off = booted && !starting && !turns().includes(NOW);
  if (off && cur === 'home') turnTo(nextTurn());
  else if (off && cur === 'wall') setNow(nextTurn()).then(() => { HG = null; buildWall(true); });
  else if (cur === 'wall') buildWall(true);
}));
$$('[data-tray]', sheet).forEach(b => b.addEventListener('click', () => { stage.dataset.tray = b.dataset.tray; seg1('tray', b); if (cur === 'play' && !P.done) { buildTray(); swing(7); } }));

/* the note shows when the game is wider than tall and is not a sideways tablet (a phone held sideways, or one half of a
   phone split side by side): those layouts are not built. Under 600 wide the game is the draft's 384 column, so a
   440x428 window holds a game 384 wide and is upright. A short window held upright, such as half of a phone split
   top and bottom, shows its screens (review of 4bea8e4, C-04); until round 18 the note covered any frame under 540 high */
const tooShort = () => { const vw = document.documentElement.clientWidth || innerWidth, gw = vw >= 600 ? vw : Math.min(vw, 384);   /* under 600 the game is the 384 column */
  $('#turn').hidden = !(gw > innerHeight && !LAND); }; tooShort();
/* the frame's size can change with no resize event: an app's sheet that lays the page out narrow or at no size
   first, a frame shown after it was hidden, a page brought back from the cache. relayout() runs on a resize, on a
   change the stage itself sees (ResizeObserver), when the page comes back or is shown, and every quarter second for
   the first six seconds, and rebuilds only when the size really changed. Before the opening has begun, the home is
   rebuilt in place and the opening still plays; once it has begun, the screen goes to its resting state, as before. */
let rz = 0, booted = false, seen = { w: 0, h: 0 }; let starting = true;   /* true while start() presses the remembered options */
function relayout(force) {
  sizeFrame();
  const w = stage.clientWidth, h = stage.clientHeight;
  if (!force && w === seen.w && h === seen.h) return; seen = { w, h }; tooShort();
  if (!booted) return;   /* start() builds at the size it finds */
  if (cur === 'home' && stage.classList.contains('intro-0') && !introT.length) { if (buildHero() && introRun.wait) { introRun.wait = 0; introRun(); } return; }
  intro(false);
  if (cur === 'home') { if (buildHero()) freeBacks(); resetHome(); } else HG = null;
  if (cur === 'wall') buildWall(false);
  if (cur === 'view') fillView(S.view);
  if (cur === 'play') {   /* turning the tablet keeps the game: the pieces placed, the hints left, the clock and, when done, the end of the story */
    $$('#play .fly').forEach(f => { (f.getAnimations ? f.getAnimations() : []).forEach(an => { an.onfinish = null; an.cancel(); }); if (f._land) f._land(); else f.remove(); });   /* a piece in flight lands now, at its place, before the rebuild */
    const done = P.done, keep = new Set(P.placed), n = P.N, hints = P.hints, t0 = P.t0, hid = P.hid, time = $('#s-time').textContent, rev = $('#story').classList.contains('rev');
    resetPlay(n, true); P.placed = keep; P.shown = keep.size; P.hints = hints; P.t0 = t0; P.hid = hid; clockRun(); $('#badge-say').textContent = `${keep.size} of ${n * n} pieces placed`;
    $('#hint-n').textContent = hints; $('#b-hint').setAttribute('aria-label', `Hint, ${hints} left`); $('#b-hint').classList.toggle('spent', hints < 1);
    drawBoard(); buildTray(); drawBadge(); if (done) { finish(true); $('#s-time').textContent = time; if (rev) reveal(true, false, true); }
  }
}
const soon = force => { clearTimeout(rz); rz = setTimeout(() => relayout(force), 120); };
addEventListener('resize', () => { if (booted && seen.w && ((document.documentElement.clientWidth || innerWidth) > innerHeight) !== (seen.w > seen.h)) relayout(); soon(); });   /* a turn of the device lays out at once (review 25/12, B1) */
if (window.visualViewport) visualViewport.addEventListener('resize', () => soon());
if ('ResizeObserver' in window) new ResizeObserver(() => soon()).observe(stage);
addEventListener('pageshow', e => soon(e.persisted));
/* Time played is held while the page is in the background (the phone's Home, another app, the screen locked), while
   another screen of the draft is in front and, since round 23, while the play screen's menu box is open (its menu, the
   Restart question or its Settings), and runs again afterwards; the time held is taken off. PR #205's AssemblyClock holds
   it the same ways (lib/features/vintage_play/vintage_play_clock.dart, ClockHold.menu and lifecycle). On the user's test
   rig's web build (26/12, fault 3) the draft showed 0:26 for about 4 s of play and 20 s at Home */
function clockRun() {
  if (P.done) return;
  const mp = $('#menu-play'), run = cur === 'play' && document.visibilityState !== 'hidden' && !(mp && !mp.hidden), now = performance.now();
  if (!run && !P.hid) P.hid = now; else if (run && P.hid) { P.t0 += now - P.hid; P.hid = 0; }
}
document.addEventListener('visibilitychange', () => { clockRun(); if (document.visibilityState === 'visible') soon(); });
{ let n = 0; const look = setInterval(() => { relayout(); if (++n >= 24) clearInterval(look); }, 250); }

/* ---------- boot ---------- */
/* the opening waits until the page is visible and the stage is on screen (an app may load the page before it shows it) */
/* An embedded viewer can keep reporting the page hidden, or paint no animation frames, while it shows it: so the
   opening also starts at the first touch, or three seconds in, and a frame that paints nothing still gets it 400 ms
   after the go. */
/* the home screen's own opening comes after the game's opening logo (js/splash.js) */
function afterSplash(fn) { const S = window.PFSplash; if (!S) { fn(); return; } const p = S.done; p.then(() => { if (S.done !== p) afterSplash(fn); else fn(); }); }
function whenSeen(fn) {
  let done = false, io = null, late = 0;
  const go1 = () => { if (done) return; done = true; if (io) io.disconnect(); document.removeEventListener('visibilitychange', look); clearTimeout(late); removeEventListener('pointerdown', go1, true);
    let ran = false; const run = () => { if (!ran) { ran = true; fn(); } }; requestAnimationFrame(() => requestAnimationFrame(run)); setTimeout(run, 400); };
  const fire = () => { if (!done && document.visibilityState === 'visible') go1(); };
  late = setTimeout(go1, 3000); addEventListener('pointerdown', go1, true);
  const look = () => { if (document.visibilityState !== 'visible') return;
    if (!('IntersectionObserver' in window)) { fire(); return; }
    if (!io) { io = new IntersectionObserver(es => { if (es.some(e => e.isIntersecting)) fire(); }, { threshold: .4 }); io.observe(stage); setTimeout(fire, 1500); } };
  document.addEventListener('visibilitychange', look); look();
}
const first = q.get('s') || (location.hash || '').slice(1);
/* the start waits for the fonts and the first pictures, but never more than five seconds, then two more for the
   faces themselves: a picture or a font that never comes must not leave the wait screen up */
const within = (p, ms) => Promise.race([p, new Promise(r => setTimeout(r, ms))]);
const ready = within(Promise.all([document.fonts ? document.fonts.ready : 0, setNow(firstPick()), loaded(backImg)]), 5000);
ready.then(() => {
  if (document.fonts && document.fonts.load) return within(Promise.all([document.fonts.load('900 31px Fraunces'), document.fonts.load('600 19px Fraunces'), document.fonts.load('400 11px Atkinson'), document.fonts.load('400 32px "Berkshire Swash"')]).catch(() => 0), 2000);
}).then(() => {
  /* keep the open screen and the options across a republish */
  const hot = window.claude && window.claude.hot;
  const start = d => {
    d = d || {}; booted = true; seen = { w: stage.clientWidth, h: stage.clientHeight };
    if (d.screen && window.PFSplash) PFSplash.cut();
    /* after a republish the painting that was showing stays */
    if (d.pick && PK[d.pick] && d.pick !== NOW && !start.kept) { start.kept = 1; setNow(d.pick).then(() => start(d)); return; }
    const press = (attr, v) => { const b = $(`[data-${attr}="${v}"]`, sheet); if (b) b.click(); };
    if (d.skin === 'dark' || q.get('skin') === 'dark') press('skin', 'dark');
    if (d.pack || q.get('pack')) press('pack', '1');
    if (d.tray === 'paper' || q.get('tray') === 'paper') press('tray', 'paper');
    S.room = roomOf(NOW); if (d.room != null) S.room = clamp(+d.room || 0, 0, 4); if (q.get('room')) S.room = clamp(+q.get('room'), 0, 4);
    const to = ['wall', 'view', 'play', 'done'].includes(d.screen) ? d.screen : first;
    if (['wall', 'view', 'play', 'done'].includes(to)) { stage.classList.remove('intro-0'); go(to, { hard: true, id: q.get('id') || undefined, room: S.room }); }
    else if (q.get('still')) { buildHero(); stage.classList.remove('intro-0'); freeBacks(); }
    else if (q.get('now')) intro(true);
    else { intro(true, true); afterSplash(() => whenSeen(introRun)); }
    if (reduce()) { stage.classList.remove('intro-0'); if (!HG && cur === 'home') { buildHero(); freeBacks(); } }
    if (cur !== 'home' || HG) stage.classList.remove('booting');
    starting = false;
  };
  if (hot && hot.snapshot) hot.snapshot(() => ({ screen: stage.dataset.screen, skin: stage.dataset.skin, room: S.room, pack: S.pack, tray: stage.dataset.tray, pick: NOW }));
  if (hot && hot.ready) hot.ready(start); else start(hot && hot.data);
  if (q.get('reveal')) setTimeout(() => { $('#story').classList.add('ready'); reveal(); }, 1400);
  if (q.get('place')) setTimeout(() => { const s = $$('#well .slot'); for (let k = 0; k < +q.get('place') && s[k]; k++) place(+s[k].dataset.i, s[k]); }, 300);
  if (q.get('give')) setTimeout(() => { giveLast(); const f = +q.get('gf'); if (f && giveLast.anims) giveLast.anims.forEach(x => { x.pause(); x.currentTime = f * 940; }); }, +q.get('give'));
  if (q.get('idle')) setTimeout(() => { idleFlip(); const f = +q.get('if'); if (f && idleA) idleA.forEach(x => { x.pause(); x.currentTime = f * 1700; }); }, +q.get('idle'));
  if (q.get('tap')) setTimeout(() => { const t = $(`.wt[data-id="${q.get('tap')}"]`); if (t) t.click(); }, 900);
});
})();
