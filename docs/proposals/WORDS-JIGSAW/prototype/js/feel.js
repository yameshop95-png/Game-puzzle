/* The feel of the Jigsaw, number for number (lib/features/vintage_play: vintage_motion.dart, vintage_geometry.dart), and
   the parts it is drawn with: piece outline, count badge, laurel, plank. Nothing here is made up for Words. */
window.FEEL = (() => {
  const bez = (x1, y1, x2, y2) => { const f = (t, a, b) => 3 * a * t * (1 - t) ** 2 + 3 * b * t * t * (1 - t) + t ** 3;
    return x => { if (x <= 0) return 0; if (x >= 1) return 1; let lo = 0, hi = 1; for (let i = 0; i < 30; i++) { const m = (lo + hi) / 2; f(m, x1, x2) < x ? lo = m : hi = m; } return f((lo + hi) / 2, y1, y2); }; };
  const outCubic = t => 1 - (1 - t) ** 3, inOutCubic = t => t < .5 ? 4 * t ** 3 : 1 - (-2 * t + 2) ** 3 / 2;
  return {
    rise: 120, riseCurve: outCubic,                                             // picked up: up to its place above the finger
    pullMs: d => Math.min(120, 33 + .3 * d), headStart: 16, pullCurve: bez(.16, 1, .3, 1),   // let go over a place: drawn in, no bounce
    backMs: d => Math.min(340, 200 + .3 * d), backCurve: inOutCubic,            // let go anywhere else: glides back
    close: 260, closeCurve: outCubic,                                           // the tray closes up
    heldLift: 6, trayLift: 3, longestStep: 32,
    lift: 48, liftBand: 96, inflate: 12, latch: 12, grab: 18,                   // held 48 above the finger, 12 beyond the edge still counts
    arrowRun: 260, arrowStep: .7, flingRest: 10, flingDrag: .135, count: 320, hintLit: 1600, hints: 3,
    endMs: 2450, badgeFrom: 650, settle: bez(.3, .7, .3, 1), ease: bez(.25, .1, .25, 1), inOut: bez(.42, 0, .58, 1), inOutCubic, outCubic
  };
})();

window.DRAW = (() => {
  /* One side of a piece: lib/features/jigsaw_play/piece_path.dart. sign 1 = knob, -1 = socket, in between = on its way flat. */
  const side = (c, x, y, dx, dy, nx, ny, len, u, sign) => {
    const ex = x + dx * len, ey = y + dy * len; if (Math.abs(sign) < .01) { c.lineTo(ex, ey); return; }
    const mx = x + dx * len / 2, my = y + dy * len / 2, p = (a, n) => [mx + dx * a * u + nx * n * u * sign, my + dy * a * u + ny * n * u * sign];
    c.lineTo(...p(-.09, 0)); c.bezierCurveTo(...p(-.22, .05), ...p(-.16, .2), ...p(0, .2)); c.bezierCurveTo(...p(.16, .2), ...p(.22, .05), ...p(.09, 0)); c.lineTo(ex, ey);
  };
  /* r rounds the corners: only a loose piece has them, on the board a piece is square and fits its neighbours. */
  const piece = (c, x, y, w, h, s, u, r = 0) => { const q = Math.max(0, r); c.beginPath(); c.moveTo(x + q, y);
    side(c, x + q, y, 1, 0, 0, -1, w - 2 * q, u, s[0]); if (q) c.quadraticCurveTo(x + w, y, x + w, y + q); side(c, x + w, y + q, 0, 1, 1, 0, h - 2 * q, u, s[1]); if (q) c.quadraticCurveTo(x + w, y + h, x + w - q, y + h);
    side(c, x + w - q, y + h, -1, 0, 0, 1, w - 2 * q, u, s[2]); if (q) c.quadraticCurveTo(x, y + h, x, y + h - q); side(c, x, y + h - q, 0, -1, -1, 0, h - 2 * q, u, s[3]); if (q) c.quadraticCurveTo(x, y, x + q, y); c.closePath(); };
  const rr = (c, x, y, w, h, r) => { r = Math.min(r, w / 2, h / 2); c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); };

  /* The outline of the place under the piece: dashed, faint black with a thin pale edge. */
  const ring = (c, x, y, w, h) => {
    const n = 2.5, along = L => { const k = 7 / 5, m = Math.max(2, Math.round((L + 5) / 12)), g = L / (m * k + m - 1); return [m, g * k, g]; };
    const R = w - n, B = h - n, [ax, dx, gx] = along(R - n), [ay, dy, gy] = along(B - n); c.save(); c.translate(x, y); c.beginPath();
    c.moveTo(n, n + dy); c.lineTo(n, n); c.lineTo(n + dx, n); c.moveTo(R - dx, n); c.lineTo(R, n); c.lineTo(R, n + dy); c.moveTo(R, B - dy); c.lineTo(R, B); c.lineTo(R - dx, B); c.moveTo(n + dx, B); c.lineTo(n, B); c.lineTo(n, B - dy);
    for (let i = 1; i < ax - 1; i++) { const a = n + i * (dx + gx); c.moveTo(a, n); c.lineTo(a + dx, n); c.moveTo(a, B); c.lineTo(a + dx, B); }
    for (let i = 1; i < ay - 1; i++) { const a = n + i * (dy + gy); c.moveTo(n, a); c.lineTo(n, a + dy); c.moveTo(R, a); c.lineTo(R, a + dy); }
    c.lineJoin = 'miter'; c.lineWidth = 4; c.strokeStyle = 'rgba(243,234,219,.45)'; c.stroke(); c.lineWidth = 2; c.strokeStyle = 'rgba(0,0,0,.55)'; c.stroke(); c.restore();
  };

  const seg = (f, a, b) => Math.min(1, Math.max(0, (f - a) / (b - a)));
  const laurel = (c, r, alpha) => {
    if (alpha <= 0) return; const u = r / 24, rr = r * .52, cy = r * .04; c.save(); c.globalAlpha *= alpha; c.fillStyle = c.strokeStyle = '#A97A0F'; c.lineWidth = .8 * u; c.lineCap = 'round';
    const at = (s, a) => [s * rr * Math.sin(a), cy + rr * Math.cos(a)];
    const leaf = (b, ax, len, wd) => { const t = [b[0] + ax[0] * len, b[1] + ax[1] * len], m = [(b[0] + t[0]) / 2, (b[1] + t[1]) / 2], q = [-ax[1] * wd, ax[0] * wd];
      c.beginPath(); c.moveTo(...b); c.quadraticCurveTo(m[0] + q[0], m[1] + q[1], ...t); c.quadraticCurveTo(m[0] - q[0], m[1] - q[1], ...b); c.fill(); };
    for (const s of [-1, 1]) { c.beginPath(); for (let i = 0; i <= 12; i++) c.lineTo(...at(s, .22 + .98 * i / 12)); c.stroke(); const up = a => [s * Math.cos(a), -Math.sin(a)];
      for (let k = 0; k < 3; k++) { const a = .34 + k * .3, p = at(s, a), t = up(a); for (const w of [-.75, .75]) leaf(p, [t[0] * Math.cos(w) - t[1] * Math.sin(w), t[0] * Math.sin(w) + t[1] * Math.cos(w)], 3.4 * u, .85 * u); }
      leaf(at(s, 1.2), up(1.2), 3.2 * u, .85 * u); }
    c.restore();
  };
  /* The count badge: lib/features/vintage_play/vintage_badge.dart. f = 0 while playing, 0 to 1 through the finish. */
  const badge = (cv, shown, total, f, unit, D = 64) => {
    const B = 14, S = D + 2 * B, d = Math.min(3, devicePixelRatio || 1); if (cv.width !== Math.round(S * d)) { cv.width = cv.height = Math.round(S * d); cv.style.width = cv.style.height = S + 'px'; }
    const c = cv.getContext('2d'), r = D / 2; c.setTransform(d, 0, 0, d, 0, 0); c.clearRect(0, 0, S, S); c.translate(S / 2, S / 2);
    const s = seg(f, .16, .62), on = s > 0 && s < 1, b = seg(f, .16, .5), oq = t => 1 - (1 - t) ** 2, iq = t => t < .5 ? 2 * t * t : 1 - (-2 * t + 2) ** 2 / 2;
    const halo = f <= 0 ? 0 : f < .4 ? oq(seg(f, .16, .4)) : 1 - iq(seg(f, .4, .85)), lau = f <= 0 ? 0 : oq(seg(f, .45, .8)); const k = 1 + (f > 0 ? .06 * Math.sin(Math.PI * b) : 0); c.scale(k, k);
    if (halo > 0) { const R = r + 12, g = c.createRadialGradient(0, 0, r - 2, 0, 0, R); g.addColorStop(0, `rgba(169,122,15,${.38 * halo})`); g.addColorStop(1, 'rgba(169,122,15,0)'); c.fillStyle = g; c.beginPath(); c.arc(0, 0, R, 0, 7); c.fill(); }
    c.beginPath(); c.arc(0, 0, r - .75, 0, 7); c.fillStyle = '#FCF8EF'; c.fill(); c.lineWidth = 1.5; c.strokeStyle = '#4B4137'; c.stroke();
    const R = r - 4.5; c.beginPath(); c.arc(0, 0, R, 0, 7); c.lineWidth = 1; c.strokeStyle = 'rgba(75,65,55,.22)'; c.stroke();
    const p = Math.min(1, shown / total); if (p > 0) { c.beginPath(); c.arc(0, 0, R, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * p); c.lineWidth = 2.5; c.lineCap = p >= 1 ? 'butt' : 'round'; c.strokeStyle = '#A97A0F'; c.stroke(); }
    if (on) { const sh = -(Math.cos(Math.PI * s) - 1) / 2, al = Math.sin(Math.PI * s); c.lineCap = 'butt'; c.lineWidth = 4;
      for (let i = 0; i < 24; i++) { const t = i / 24, a = al * (t < .85 ? t / .85 : (1 - t) / .15), q = -Math.PI / 2 + 2 * Math.PI * (sh - .16 + .16 * t); c.beginPath(); c.arc(0, 0, R, q, q + 2 * Math.PI * .16 / 24 + .01); c.strokeStyle = `rgba(255,240,200,${a})`; c.stroke(); } }
    c.textAlign = 'center'; c.textBaseline = 'alphabetic'; const text = Math.round(shown) + '/' + total; let fs = D * .3; c.font = `600 ${fs}px Fraunces`; const w = c.measureText(text).width; if (w > D * .7) c.font = `600 ${fs *= D * .7 / w}px Fraunces`;
    c.fillStyle = '#2A2520'; c.fillText(text, 0, -1); if (lau < 1) { c.save(); c.globalAlpha = 1 - lau; c.font = `italic 400 ${D * .17}px Fraunces`; c.fillStyle = '#4B4137'; c.fillText(unit, 0, -1 + D * .19); c.restore(); }
    laurel(c, r, lau);
  };
  /* The wood plank of "Next painting": lib/features/vintage_play/vintage_buttons.dart. */
  const plank = (cv, w) => {
    const h = 40, m = 6, d = Math.min(3, devicePixelRatio || 1), W = w + 2 * m, H = h + 2 * m; cv.width = Math.round(W * d); cv.height = Math.round(H * d); cv.style.width = W + 'px'; cv.style.height = H + 'px';
    const c = cv.getContext('2d'); c.setTransform(d, 0, 0, d, 0, 0); c.translate(m, m); c.save(); c.shadowColor = 'rgba(30,18,8,.45)'; c.shadowBlur = 5 * d; c.shadowOffsetY = 2 * d; rr(c, 0, 0, w, h, 4); c.fillStyle = '#4A2D1D'; c.fill(); c.restore();
    c.save(); rr(c, 0, 0, w, h, 4); c.clip(); let g = c.createLinearGradient(0, 0, 0, h); [[0, '#8F5E3D'], [.2, '#6A4229'], [.52, '#4A2D1D'], [.86, '#6A4229'], [1, '#33200F']].forEach(a => g.addColorStop(...a)); c.fillStyle = g; c.fillRect(0, 0, w, h);
    let q = 1857; const rnd = () => (q = (q * 16807) % 2147483647) / 2147483647;
    for (let i = 0; i < 9; i++) { const y = h * (.12 + .78 * i / 8) + rnd() * 2 - 1, v = .8 + rnd() * 1.4, dk = i % 2 === 0; c.beginPath(); c.moveTo(0, y); for (let s = 1; s <= 6; s++) c.quadraticCurveTo(w * (s - .5) / 6, y + (s % 2 ? -v : v), w * s / 6, y + rnd() - .5); c.lineWidth = dk ? 1 : .7; c.strokeStyle = dk ? 'rgba(51,32,15,.42)' : 'rgba(143,94,61,.28)'; c.stroke(); }
    for (let i = 0; i < 3; i++) { c.beginPath(); c.ellipse(w * .17, h * .3, 4.5 + i * 2.5, 2 + i * 1.2, 0, 0, 7); c.lineWidth = .8; c.strokeStyle = `rgba(51,32,15,${.5 - i * .12})`; c.stroke(); }
    g = c.createRadialGradient(w / 2, h / 2, 0, w / 2, h / 2, w * .36); g.addColorStop(0, 'rgba(51,32,15,.34)'); g.addColorStop(1, 'rgba(51,32,15,0)'); c.fillStyle = g; c.fillRect(0, 0, w, h);
    c.fillStyle = 'rgba(143,94,61,.9)'; c.fillRect(2, 0, w - 4, 1.5); c.fillStyle = '#33200F'; c.fillRect(0, h - 2, w, 2); c.restore();
    for (const x of [9, w - 9]) { const dot = (a, b, r, f) => { c.beginPath(); c.arc(a, b, r, 0, 7); c.fillStyle = f; c.fill(); }; dot(x, h / 2, 3.2, '#3B2213'); dot(x, h / 2, 2.4, '#8A5544'); dot(x - .7, h / 2 - .7, .8, '#8F5E3D'); }
  };
  return { piece, rr, ring, badge, plank };
})();
