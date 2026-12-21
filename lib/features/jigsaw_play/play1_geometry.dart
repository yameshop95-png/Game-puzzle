/// PLAY-1 pure geometry / colour / gesture API.
///
/// Contract PLAY-1 §2.3, §2.5, §2.6, §2.11, §2.12,
/// §2.13(A)(B), §2.15, §2.16, §2.17, as merged on
/// main feee772a. This is the one geometry source (I4) for
/// painter, hit test, semantics, hint and target
/// outline: every rect here is a real drawn/touched
/// rect, never a nominal model.
///
/// The strip is the §2.12 base ([_stripBaseLayout])
/// plus the §2.17 120 dp widening attached after it
/// in [stripLayoutFor] (verdict 7896070719 §5.3 step
/// 3; draft in parallel -- the §5.3 step 1 Opus delta
/// review of test PR #192 had not run when this was
/// built). No screen, painter or save code lives in
/// this file.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../data/progress_dao.dart' show kHintsPerGame;

enum PlaySurface { stripM, panoramaB, gridLandscape }

enum StripGesture { undecided, scroll, grab, tap }

/// Comparison tolerance pinned by §2.13(B): every
/// real-rect comparison uses 1e-9 dp.
const double _eps = 1e-9;

// ---------------------------------------------------------------------------
// Strip M (§2.12 base)
// ---------------------------------------------------------------------------

class StripLayout {
  final Rect boardRect;
  final Rect stripRect;
  final Size pieceSize;
  final double areaH;
  final double pitchW;

  /// PLAY-1 section 2.20(B): the button-row height the
  /// screen measured and passed in (60 dp at text scale
  /// 1.0 on portrait M, 0 on every other surface), and
  /// `rowRect = (8, stripRect.top - rowH, W-16, rowH)`,
  /// a zero-height rect at the strip top when rowH is 0.
  final double rowH;
  final Rect rowRect;
  const StripLayout({
    required this.boardRect,
    required this.stripRect,
    required this.pieceSize,
    required this.areaH,
    required this.pitchW,
    this.rowH = 0,
    this.rowRect = Rect.zero,
  });

  /// §2.12: `max(0, n*pitchW - (W-16))`; the strip
  /// rect is exactly `W-16` wide. No end gap, no
  /// extra padding.
  double maxScrollFor(int piecesInStrip) =>
      math.max(0, piecesInStrip * pitchW - stripRect.width);

  /// Touch rect of strip slot [index] at scroll
  /// [offset]: one `pitchW x areaH` slot, slots
  /// contiguous from the strip's left edge.
  Rect slotTouchRect(int index, double offset) => Rect.fromLTWH(
    stripRect.left + index * pitchW - offset,
    stripRect.top,
    pitchW,
    areaH,
  );

  /// Piece body centred in its slot (§2.12).
  Rect slotBodyRect(int index, double offset) {
    final slot = slotTouchRect(index, offset);
    return Rect.fromCenter(
      center: slot.center,
      width: pieceSize.width,
      height: pieceSize.height,
    );
  }
}

/// §2.17(B): base first, widen after, only out of
/// vertical slack. Step 1 is the §2.12 base verbatim
/// ([_stripBaseLayout], phase 3 included). Step 2:
/// if phase 3 fired (`availH` before degradation
/// < 180) or `slack = availH0 - bh0 <= 1e-9` dp --
/// (B)(i), a height-bound board has slack exactly 0
/// but doubles can read 2.8e-14 -- the geometry IS
/// the base, not one number moved (short bodies,
/// split, height-bound paintings, and the phase-3
/// case with nominal slack under the strip floor).
/// Step 3, only otherwise: `A = areaH0 + slack`;
/// `pwSlack = ar*min(A-24, (A-2)/(1+0.4*sqrt(ar)))`
/// (the exact inverse of the `ph+24` and
/// `ph+2*tab+2` terms of `areaH`, since
/// `tab = 0.20*ph*sqrt(ar)`; the 76 floor holds by
/// itself because `A > areaH0 >= 76`);
/// `pw = max(pw0, min(120, 120*ar, W-16-12, pwSlack))`,
/// `ph = pw/ar` -- 120 caps the width, `120*ar` caps
/// the height at `ph <= 120`, `W-16-12` keeps
/// `pitchW <= W-16` so one piece always scrolls
/// fully into view, `pwSlack` is the slack cap, and
/// `max(pw0, ...)` means the body never shrinks
/// below the base. The `cap-8` term lives only in
/// step 1 and does NOT block the widening (it would
/// stop A23 at 114.67, not the 120 Paul chose).
/// Then `tab/areaH/stripH/availH`/board/
/// `pitchW = max(48, pw+12)` are recomputed with the
/// same §2.12 formulas, the 48 dp control row kept,
/// the board centred in the new `availH`.
///
/// (B)(ii): phase 3 is judged ONCE, on the base, and
/// is never re-run after widening, so `availH` may
/// end below 180 while the board stays exactly the
/// base board. Guaranteed, not hoped:
/// `areaH - areaH0 <= slack`, so the new board is
/// exactly the base board in every case -- the board
/// never shrinks to feed the strip; touch stays
/// >= 48 each way. §2.17(A): panorama B keeps its
/// own [kPanoramaTrayBodyMaxW] and the landscape
/// grid keeps its §2.5 cell caps; nothing here is
/// shared with them. The drag piece stays exactly
/// cell size 1.0 (§2.12), so lifting a 120 dp strip
/// piece shrinks it to the cell on the first drag
/// frame -- no animation, no tray size (Paul, R08).
StripLayout stripLayoutFor(
  Size body,
  double ar,
  int gridSize, {
  double rowH = 0,
}) {
  // Section 2.20(B)(3), one reading, by delegation so
  // there is no second copy of the formulas: the piece
  // body, areaH, stripH, availH and board are exactly
  // sections 2.12+2.17 on the lowered body (W, H-rowH)
  // -- phase 3 judged once on that lowered body, slack
  // feeds the row before the board shrinks, and a body
  // with no slack keeps its section 2.12 base while the
  // board takes the shortfall (option (a)). The board
  // keeps the lowered body's coordinates; the strip
  // moves back down to the real body bottom
  // (8, H-8-stripH, W-16, stripH), exactly rowH below
  // the lowered strip; rowRect stands directly above
  // it. rowH = 0 (every surface but portrait M) is
  // section 2.17 on the same body, with a zero-height
  // rowRect at the strip top, never Rect.zero.
  final lowered = _stripLayout217(
    Size(body.width, body.height - rowH),
    ar,
    gridSize,
  );
  final stripRect = lowered.stripRect.shift(Offset(0, rowH));
  return StripLayout(
    boardRect: lowered.boardRect,
    stripRect: stripRect,
    pieceSize: lowered.pieceSize,
    areaH: lowered.areaH,
    pitchW: lowered.pitchW,
    rowH: rowH,
    rowRect: Rect.fromLTWH(8, stripRect.top - rowH, body.width - 16, rowH),
  );
}

/// Sections 2.12+2.17 on one body, unchanged; the row
/// of section 2.20(B) exists only in [stripLayoutFor].
StripLayout _stripLayout217(Size body, double ar, int gridSize) {
  final base = _stripBaseLayout(body, ar, gridSize);
  final layout0 = base.layout;
  final slack = base.availH - layout0.boardRect.height;
  if (base.phase3 || slack <= _eps) return layout0;
  final w = body.width;
  final h = body.height;
  final a = layout0.areaH + slack;
  final pwSlack = ar * math.min(a - 24, (a - 2) / (1 + 0.4 * math.sqrt(ar)));
  final pw = math.max(
    layout0.pieceSize.width,
    math.min(120.0, math.min(120 * ar, math.min(w - 16 - 12, pwSlack))),
  );
  if (pw == layout0.pieceSize.width) return layout0;
  final ph = pw / ar;
  final tab = 0.20 * math.sqrt(pw * ph);
  final areaH = math.max(76.0, math.max(ph + 24, ph + 2 * tab + 2));
  final stripH = areaH + 48;
  final availH = h - 24 - stripH;
  final bw = math.min(w - 16, math.min(640.0, availH * ar));
  final bh = bw / ar;
  return StripLayout(
    boardRect: Rect.fromLTWH((w - bw) / 2, 8 + (availH - bh) / 2, bw, bh),
    stripRect: Rect.fromLTWH(8, h - 8 - stripH, w - 16, stripH),
    pieceSize: Size(pw, ph),
    areaH: areaH,
    pitchW: math.max(48.0, pw + 12),
  );
}

/// The §2.12 base geometry, verbatim constants.
///
/// Margin 8; `cap = (W-16)/3`; body
/// `pw = min(cap-8, 92, 96*ar)`, `ph = pw/ar`;
/// `tab = 0.20*sqrt(pw*ph)`; piece area
/// `areaH = max(76, ph+24, ph+2*tab+2)` (the tab term
/// keeps vertical tabs whole); a 48 dp control row is
/// always reserved under the piece area, so
/// `stripH = areaH+48` at `(8, H-8-stripH, W-16,
/// stripH)`; `availH = H-24-stripH`; board
/// `bw = min(W-16, 640, availH*ar)`, `bh = bw/ar`,
/// centred horizontally and vertically in `availH`
/// (top `8+(availH-bh)/2`); `pitchW = max(48, pw+12)`.
///
/// Phase-3 degradation, the only floored rule: if
/// `availH < 180` the strip shrinks before the board
/// shrinks further — `areaH = min(areaH, max(64,
/// H-24-180-48))`, `ph = min(ph, (areaH-2) /
/// (1+0.4*sqrt(ar)))`, `pw = ph*ar`, then
/// `availH`/board/pitch are recomputed with the same
/// formulas. `pitchW` keeps its 48 floor and `areaH`
/// its 64 floor, so M touch is never below 48.
///
/// The piece size does not depend on [gridSize] in
/// §2.12 (the strip body is sized by the strip, not
/// by the board cell); the parameter stays in the
/// locked signature.
///
/// Returns the base layout with the two facts §2.17(B)
/// step 2 needs and the layout alone cannot state:
/// whether phase 3 fired (judged on `availH` BEFORE
/// degradation) and the base `availH0`.
({StripLayout layout, bool phase3, double availH}) _stripBaseLayout(
  Size body,
  double ar,
  int gridSize,
) {
  final w = body.width;
  final h = body.height;
  final cap = (w - 16) / 3;
  var pw = math.min(cap - 8, math.min(92.0, 96 * ar));
  var ph = pw / ar;
  final tab = 0.20 * math.sqrt(pw * ph);
  var areaH = math.max(76.0, math.max(ph + 24, ph + 2 * tab + 2));
  var availH = h - 24 - (areaH + 48);
  final phase3 = availH < 180;
  if (phase3) {
    areaH = math.min(areaH, math.max(64.0, h - 24 - 180 - 48));
    ph = math.min(ph, (areaH - 2) / (1 + 0.4 * math.sqrt(ar)));
    pw = ph * ar;
    availH = h - 24 - (areaH + 48);
  }
  final stripH = areaH + 48;
  final bw = math.min(w - 16, math.min(640.0, availH * ar));
  final bh = bw / ar;
  return (
    layout: StripLayout(
      boardRect: Rect.fromLTWH((w - bw) / 2, 8 + (availH - bh) / 2, bw, bh),
      stripRect: Rect.fromLTWH(8, h - 8 - stripH, w - 16, stripH),
      pieceSize: Size(pw, ph),
      areaH: areaH,
      pitchW: math.max(48.0, pw + 12),
    ),
    phase3: phase3,
    availH: availH,
  );
}

// ---------------------------------------------------------------------------
// Panorama B/N (§2.11)
// ---------------------------------------------------------------------------

/// §2.11 named constant: minimum panorama row height.
/// Distinct from the fixed 52 dp page bar.
const double kPanoramaRowMinH = 52;

/// §2.11 named constant: maximum panorama tray body
/// width.
const double kPanoramaTrayBodyMaxW = 92;

/// Section 2.19(B) tray shape, names pinned by the test
/// PR as the contract asks: well corner radius R, the
/// outer rim f lying wholly OUTSIDE trayBedRect, and the
/// 1 dp edge line outside the rim (f + 1 <= 6).
const double kTrayCornerRadiusDp = 12;
const double kTrayRimDp = 4;
const double kTrayEdgeDp = 1;

/// Section 2.20(D)(2): badge arc target, a pure function
/// of the two integers, 2*pi*correct/total, straight from
/// the piece counts with no rounding or cutting step.
double badgeSweepRadians(int correct, int total) =>
    throw UnimplementedError('PLAY-1 test stub');

class PanoramaLayout {
  final Rect boardRect;
  final Rect trayRect;

  /// Fixed 52 dp page bar under the tray view,
  /// always reserved (§2.11), even for one page.
  final Rect pageBarRect;
  final Size pieceSize;
  final int columns;
  final int rowsPerPage;
  final int pages;
  final double pitchW;
  final double pitchH;

  /// Total tray rows, `ceil(n/columns)` (§2.11(4));
  /// needed for the clamped last-page offset
  /// `contentH = rows*pitchH + 12`.
  final int totalRows;
  const PanoramaLayout({
    required this.boardRect,
    required this.trayRect,
    required this.pageBarRect,
    required this.pieceSize,
    required this.columns,
    required this.rowsPerPage,
    required this.pages,
    required this.pitchW,
    required this.pitchH,
    required this.totalRows,
  });

  /// Touch rect of fixed slot [slot] (row-major by
  /// tray order) on 0-based [page]. 6 dp inner
  /// padding; `offset(p) = min(p*R*pitchH, max(0,
  /// contentH-viewH))`, so the clamped last page has
  /// no partial row (§2.11(4)).
  Rect slotTouchRect(int slot, int page) {
    final viewH = pageBarRect.top - trayRect.top;
    final contentH = totalRows * pitchH + 12;
    final offset = math.min(
      page * rowsPerPage * pitchH,
      math.max(0.0, contentH - viewH),
    );
    final r = slot ~/ columns;
    final c = slot % columns;
    return Rect.fromLTWH(
      trayRect.left + 6 + c * pitchW,
      trayRect.top + 6 + r * pitchH - offset,
      pitchW,
      pitchH,
    );
  }
}

/// §2.11 landscape panorama geometry, verbatim.
///
/// Tray at least 200 dp: `bw = min(W-28-200,
/// (H-16)*ar)`, `bh = bw/ar`, board vertically
/// centred with left edge 8; the tray takes
/// `trayW = W-28-bw`, height `H-16`. The fixed 52 dp
/// page bar sits under the tray view, so
/// `viewH = (H-16) - 52`. N tray: (1)
/// `R = max(1, floor((viewH-12)/52 + 1e-9))` whole
/// rows per page, `pitchH = (viewH-12)/R`; (2) target
/// body width `dich = min(92, 1.5*cellW,
/// ar*(pitchH-4)/(1 + 0.20*sqrt(ar)))`; (3) exactly
/// 2 columns for every grid, device and painting;
/// (4) `pitchW = (trayW-12)/columns`,
/// `bodyW = min(pitchW-8, dich)`, `bodyH = bodyW/ar`,
/// `rows = ceil(n/columns)`, `pages = ceil(rows/R)`.
PanoramaLayout panoramaLayoutFor(Size body, double ar, int gridSize) {
  final w = body.width;
  final h = body.height;
  final bw = math.min(w - 28 - 200, (h - 16) * ar);
  final bh = bw / ar;
  final trayW = w - 28 - bw;
  final trayRect = Rect.fromLTWH(8 + bw + 12, 8, trayW, h - 16);
  final viewH = (h - 16) - 52;
  final rowsPerPage = math.max(
    1,
    ((viewH - 12) / kPanoramaRowMinH + 1e-9).floor(),
  );
  final pitchH = (viewH - 12) / rowsPerPage;
  final cellW = bw / gridSize;
  final dich = math.min(
    kPanoramaTrayBodyMaxW,
    math.min(1.5 * cellW, ar * (pitchH - 4) / (1 + 0.20 * math.sqrt(ar))),
  );
  const columns = 2;
  final pitchW = (trayW - 12) / columns;
  final bodyW = math.min(pitchW - 8, dich);
  final n = gridSize * gridSize;
  final totalRows = (n + columns - 1) ~/ columns;
  final pages = (totalRows + rowsPerPage - 1) ~/ rowsPerPage;
  return PanoramaLayout(
    boardRect: Rect.fromLTWH(8, (h - bh) / 2, bw, bh),
    trayRect: trayRect,
    pageBarRect: Rect.fromLTWH(trayRect.left, 8 + viewH, trayW, 52),
    pieceSize: Size(bodyW, bodyW / ar),
    columns: columns,
    rowsPerPage: rowsPerPage,
    pages: pages,
    pitchW: pitchW,
    pitchH: pitchH,
    totalRows: totalRows,
  );
}

/// §2.11 lock threshold, one reading: original-ratio
/// framing only, `ar >= 1.70` compared without
/// rounding, shortest physical display side
/// `Sd < 600` (strict) and longest window side
/// `Lc >= 600`. Independent of grid size.
bool isPanoramaLock({
  required double ar,
  required bool originalRatio,
  required double shortestDisplayDp,
  required double longestWindowDp,
}) =>
    originalRatio &&
    ar >= 1.70 &&
    shortestDisplayDp < 600 &&
    longestWindowDp >= 600;

// ---------------------------------------------------------------------------
// Landscape fixed grid, real rects (§2.3 + §2.13(B))
// ---------------------------------------------------------------------------

class GridSlot {
  final Rect touch;
  final Rect body;
  const GridSlot({required this.touch, required this.body});
}

class GridLayout {
  final Rect boardRect;
  final Rect panelRect;
  final List<GridSlot> slots;
  const GridLayout({
    required this.boardRect,
    required this.panelRect,
    required this.slots,
  });
}

enum _TrayMode { grid, row, col }

class _TrayCandidate {
  final _TrayMode mode;
  final int cols;
  final int rows;

  /// Geometric mean of the tray body before the §2.5
  /// cap; the selection pool is cut on this (§2.13(B)).
  final double gmBeforeCap;

  /// Geometric mean after the cap; the §2.3
  /// readability floor reads this.
  final double gm;
  final List<GridSlot> slots;
  final double minTouch;
  const _TrayCandidate(
    this.mode,
    this.cols,
    this.rows,
    this.gmBeforeCap,
    this.gm,
    this.slots,
    this.minTouch,
  );
}

bool _overlaps(Rect a, Rect b) =>
    a.left < b.right - _eps &&
    b.left < a.right - _eps &&
    a.top < b.bottom - _eps &&
    b.top < a.bottom - _eps;

bool _inside(Rect outer, Rect inner) =>
    inner.left >= outer.left - _eps &&
    inner.right <= outer.right + _eps &&
    inner.top >= outer.top - _eps &&
    inner.bottom <= outer.bottom + _eps;

/// One §2.13(B) tray candidate, or null when it fails
/// any hard filter measured on the real rects.
///
/// Panel inner `iw = PW-12`, `ih = PH-12`; body
/// `w = ar*h`, `u = sqrt(w*h)`, tab `t = 0.20u`.
/// Minimum pitch: grid `(w+t+2, h+t+2)`; row
/// `(w+0.32u+2, h+4)`; col `(w+4, h+0.32u+2)`. Body
/// positions: row-major slot `i`, `r = i ~/ cols`,
/// `c = i % cols`, `x = c*px + (row mode and r odd ?
/// px/2 : 0)`, `y = r*py + (col mode and c odd ?
/// py/2 : 0)`. The pre-cap body is the largest `h`
/// with tab envelope `Ex = max(x)+w+2t <= iw` and
/// `Ey = max(y)+h+2t <= ih`, in closed form (every
/// term is linear in `h`; no rounded scan), with all
/// `cols*rows` positions counted, surplus included.
/// The §2.5 cap is then applied once by uniform
/// shrink and `t`/minimum pitch recomputed. Pitch
/// stretches independently per axis to fill the inner
/// panel, never below the minimum; one column/row
/// does not stretch that axis. The tab envelope after
/// stretching is centred in the panel on both axes.
///
/// Touch rects partition the panel by the midlines
/// between body centres: grid/row take horizontal
/// bands by row centre-y (outer edges are the panel
/// edges), then x boundaries inside each row; col is
/// the transpose. The partition covers all
/// `cols*rows` positions and the first `n` slots are
/// taken; surplus positions are dead area.
_TrayCandidate? _trayCandidate(
  _TrayMode mode,
  int cols,
  Rect panel,
  double ar,
  int gridSize,
  double capGm,
) {
  final n = gridSize * gridSize;
  final rows = (n + cols - 1) ~/ cols;
  if (mode == _TrayMode.row && rows < 2) return null;
  if (mode == _TrayMode.col && cols < 2) return null;
  final iw = panel.width - 12;
  final ih = panel.height - 12;
  final s = math.sqrt(ar);
  // Minimum pitch as a*h + b on each axis.
  final (ax, bx, ay, by) = switch (mode) {
    _TrayMode.grid => (ar + 0.2 * s, 2.0, 1 + 0.2 * s, 2.0),
    _TrayMode.row => (ar + 0.32 * s, 2.0, 1.0, 4.0),
    _TrayMode.col => (ar, 4.0, 1 + 0.32 * s, 2.0),
  };
  // max(x) = kx*px and max(y) = ky*py over the full
  // cols x rows positions, stagger included.
  final kx = mode == _TrayMode.row ? cols - 0.5 : (cols - 1).toDouble();
  final ky = mode == _TrayMode.col ? rows - 0.5 : (rows - 1).toDouble();
  final hx = (iw - kx * bx) / (kx * ax + ar + 0.4 * s);
  final hy = (ih - ky * by) / (ky * ay + 1 + 0.4 * s);
  var h = math.min(hx, hy);
  if (h <= 0) return null;
  final gmBeforeCap = s * h;
  if (gmBeforeCap > capGm) h *= capGm / gmBeforeCap;
  final w = ar * h;
  final t = 0.20 * s * h;
  var px = ax * h + bx;
  var py = ay * h + by;
  if (kx * px > 0) px *= math.max(1.0, (iw - (w + 2 * t)) / (kx * px));
  if (ky * py > 0) py *= math.max(1.0, (ih - (h + 2 * t)) / (ky * py));
  final ex = kx * px + w + 2 * t;
  final ey = ky * py + h + 2 * t;
  // Tab envelope inside the panel (hard filter).
  if (ex > panel.width + _eps || ey > panel.height + _eps) return null;
  final ox = panel.left + (panel.width - ex) / 2 + t;
  final oy = panel.top + (panel.height - ey) / 2 + t;
  final positions = <Offset>[
    for (var r = 0; r < rows; r++)
      for (var c = 0; c < cols; c++)
        Offset(
          ox + c * px + (mode == _TrayMode.row && r.isOdd ? px / 2 : 0),
          oy + r * py + (mode == _TrayMode.col && c.isOdd ? py / 2 : 0),
        ),
  ];
  final centres = [
    for (final p in positions) Offset(p.dx + w / 2, p.dy + h / 2),
  ];
  List<double> bounds(List<double> values, double lo, double hi) => [
    lo,
    for (var i = 0; i + 1 < values.length; i++) (values[i] + values[i + 1]) / 2,
    hi,
  ];
  final touches = List<Rect?>.filled(rows * cols, null);
  if (mode == _TrayMode.col) {
    final xb = bounds(
      [for (var c = 0; c < cols; c++) centres[c].dx],
      panel.left,
      panel.right,
    );
    for (var c = 0; c < cols; c++) {
      final yb = bounds(
        [for (var r = 0; r < rows; r++) centres[r * cols + c].dy],
        panel.top,
        panel.bottom,
      );
      for (var r = 0; r < rows; r++) {
        touches[r * cols + c] = Rect.fromLTRB(
          xb[c],
          yb[r],
          xb[c + 1],
          yb[r + 1],
        );
      }
    }
  } else {
    final yb = bounds(
      [for (var r = 0; r < rows; r++) centres[r * cols].dy],
      panel.top,
      panel.bottom,
    );
    for (var r = 0; r < rows; r++) {
      final xb = bounds(
        [for (var c = 0; c < cols; c++) centres[r * cols + c].dx],
        panel.left,
        panel.right,
      );
      for (var c = 0; c < cols; c++) {
        touches[r * cols + c] = Rect.fromLTRB(
          xb[c],
          yb[r],
          xb[c + 1],
          yb[r + 1],
        );
      }
    }
  }
  // Hard filters before optimisation, on the real
  // rects of the n slots (§2.13(B)). No other
  // pre-filter, in particular no nominal-touch filter.
  final slots = <GridSlot>[];
  var minTouchW = double.infinity;
  var minTouchH = double.infinity;
  for (var i = 0; i < n; i++) {
    final touch = touches[i]!;
    final bodyRect = Rect.fromLTWH(positions[i].dx, positions[i].dy, w, h);
    if (touch.width < 48 - _eps || touch.height < 48 - _eps) return null;
    if (!_inside(panel, touch)) return null;
    if (!_inside(touch, bodyRect)) return null;
    minTouchW = math.min(minTouchW, touch.width);
    minTouchH = math.min(minTouchH, touch.height);
    slots.add(GridSlot(touch: touch, body: bodyRect));
  }
  for (var i = 0; i < slots.length; i++) {
    for (var j = i + 1; j < slots.length; j++) {
      if (_overlaps(slots[i].touch, slots[j].touch)) return null;
      if (_overlaps(slots[i].body, slots[j].body)) return null;
    }
  }
  return _TrayCandidate(
    mode,
    cols,
    rows,
    gmBeforeCap,
    s * h,
    slots,
    math.min(minTouchW, minTouchH),
  );
}

/// The chosen §2.13(B) tray for one panel, or null
/// when no candidate passes the hard filters.
///
/// Selection: `top = max(gm before cap)`; pool =
/// candidates with pre-cap gm `>= top-1.0` dp; winner
/// by lexicographic order — larger
/// `min(smallest touch width, smallest touch height)`,
/// then fewer `cols*rows`, then grid before row before
/// col, then fewer columns.
_TrayCandidate? _trayFor(Rect panel, double ar, int gridSize, double capGm) {
  final candidates = <_TrayCandidate>[];
  for (final mode in _TrayMode.values) {
    for (var cols = 1; cols <= gridSize * gridSize; cols++) {
      final candidate = _trayCandidate(mode, cols, panel, ar, gridSize, capGm);
      if (candidate != null) candidates.add(candidate);
    }
  }
  if (candidates.isEmpty) return null;
  final top = candidates.map((c) => c.gmBeforeCap).reduce(math.max);
  final pool = candidates.where((c) => c.gmBeforeCap >= top - 1.0).toList()
    ..sort((a, b) {
      var d = b.minTouch.compareTo(a.minTouch);
      if (d != 0) return d;
      d = (a.cols * a.rows).compareTo(b.cols * b.rows);
      if (d != 0) return d;
      d = a.mode.index.compareTo(b.mode.index);
      if (d != 0) return d;
      return a.cols.compareTo(b.cols);
    });
  return pool.first;
}

final Map<(double, double, double, int, bool), GridLayout?> _gridCache = {};

/// Null when no real-rect solution with every touch
/// rect >= 48 dp exists; the caller then routes to M.
///
/// §2.3 board solver with the §2.13(B) real-rect tray
/// as its one tray model. Margin 8, gap 12: the panel
/// runs from `board.right + 12` to the right margin,
/// `H-16` tall; the board is vertically centred.
/// Square/crop: `S = min(H-16, 0.575W)`, tray body
/// capped at `1.0*gm(board cell)`. Original: board
/// height scanned from `H-16` down in 1 dp steps (no
/// bisection — the function is not monotone), first
/// candidate with real touch >= 48 and the readability
/// floor `gm(tray body after the 1.5x cap) >=
/// 0.85*sqrt(bw*bh)/max(g, 6)`; if none meets the
/// floor, the drop-floor phase takes the largest
/// `gm/floor` among real-touch solutions, ties within
/// 1e-9 to the largest board height. No real-touch
/// solution at all returns null — there is no
/// below-48 degradation step. Cached by
/// `(body, g, ar)` per §2.3 (framing included, since
/// it changes the board rule).
GridLayout? gridLayoutFor(
  Size body,
  double ar,
  int gridSize, {
  required bool squareFraming,
}) {
  final key = (body.width, body.height, ar, gridSize, squareFraming);
  if (_gridCache.containsKey(key)) return _gridCache[key];
  final result = _gridLayoutUncached(body, ar, gridSize, squareFraming);
  if (_gridCache.length >= 32) _gridCache.clear();
  _gridCache[key] = result;
  return result;
}

GridLayout? _gridLayoutUncached(
  Size body,
  double ar,
  int gridSize,
  bool squareFraming,
) {
  final w = body.width;
  final h = body.height;
  Rect panelFor(double bw) =>
      Rect.fromLTRB(8 + bw + 12, 8, w - 8, 8 + (h - 16));
  GridLayout layout(double bw, double bh, Rect panel, _TrayCandidate tray) =>
      GridLayout(
        boardRect: Rect.fromLTWH(8, (h - bh) / 2, bw, bh),
        panelRect: panel,
        slots: tray.slots,
      );

  if (squareFraming) {
    final side = math.min(h - 16, 0.575 * w);
    final panel = panelFor(side);
    if (panel.width <= 0) return null;
    final tray = _trayFor(panel, 1, gridSize, side / gridSize);
    return tray == null ? null : layout(side, side, panel, tray);
  }

  // Original ratio. Solutions that pass real touch but
  // not the floor are kept for the drop-floor phase,
  // so the scan runs once.
  final touchSolutions =
      <
        ({double bw, double bh, Rect panel, _TrayCandidate tray, double floor})
      >[];
  for (var bh = h - 16; bh > 0; bh -= 1) {
    final bw = bh * ar;
    final panel = panelFor(bw);
    if (panel.width <= 0) continue;
    final gmCell = math.sqrt(bw * bh) / gridSize;
    final tray = _trayFor(panel, ar, gridSize, 1.5 * gmCell);
    if (tray == null) continue;
    final floor = 0.85 * math.sqrt(bw * bh) / math.max(gridSize, 6);
    if (tray.gm >= floor - _eps) return layout(bw, bh, panel, tray);
    touchSolutions.add((
      bw: bw,
      bh: bh,
      panel: panel,
      tray: tray,
      floor: floor,
    ));
  }
  if (touchSolutions.isEmpty) return null;
  final best = touchSolutions.map((r) => r.tray.gm / r.floor).reduce(math.max);
  final pool = touchSolutions.where((r) => r.tray.gm / r.floor >= best - _eps);
  final winner = pool.reduce((a, b) => a.bh >= b.bh ? a : b);
  return layout(winner.bw, winner.bh, winner.panel, winner.tray);
}

/// One routing rule (§2.11/§2.12/§2.15): a locked
/// panorama in a landscape body (`W > H`) is B;
/// `W <= H` is M, including a locked panorama stuck
/// in portrait (§2.15 — it plays M as a normal
/// portrait board); otherwise the fixed grid when a
/// real-rect solution exists, else M.
PlaySurface playSurfaceFor({
  required Size body,
  required double ar,
  required int gridSize,
  required bool panoramaLock,
  required bool squareFraming,
}) {
  if (panoramaLock && body.width > body.height) {
    return PlaySurface.panoramaB;
  }
  if (body.width <= body.height) return PlaySurface.stripM;
  return gridLayoutFor(body, ar, gridSize, squareFraming: squareFraming) == null
      ? PlaySurface.stripM
      : PlaySurface.gridLandscape;
}

// ---------------------------------------------------------------------------
// Snap by centre (§2.6, §2.16) and dynamic lift (§2.6)
// ---------------------------------------------------------------------------

/// Cell index containing the visual centre, board
/// expanded by 12 dp; null outside.
///
/// Finiteness is checked first: a NaN or infinite
/// centre has no target and never throws (§2.16). The
/// expanded board is inclusive at exactly 12 dp;
/// cells are half-open, so a centre exactly on a cell
/// border belongs to the higher cell (`floor`), and
/// the index is then clamped into `[0, g-1]` on each
/// axis (the expansion strip maps to the edge cell).
int? snapCellForCenter(Rect board, int gridSize, Offset center) {
  if (!center.dx.isFinite || !center.dy.isFinite) return null;
  if (center.dx < board.left - 12 ||
      center.dx > board.right + 12 ||
      center.dy < board.top - 12 ||
      center.dy > board.bottom + 12) {
    return null;
  }
  final c = ((center.dx - board.left) / (board.width / gridSize)).floor().clamp(
    0,
    gridSize - 1,
  );
  final r = ((center.dy - board.top) / (board.height / gridSize)).floor().clamp(
    0,
    gridSize - 1,
  );
  return r * gridSize + c;
}

/// PLAY-1 section 2.6 dynamic lift L48: full lift in dp.
const double kDragLiftDp = 48;

/// PLAY-1 section 2.6: lift tapers linearly to zero over
/// the last 96 dp above the body bottom.
const double kDragLiftTaperDp = 96;

/// The ONE displayed drag centre for a [finger] in body
/// coordinates (after AppBar/SafeArea, height
/// [bodyHeight]): `48 * clamp((H - f.y) / 96, 0, 1)`
/// above the finger, x unchanged, no grab offset, no
/// clamping of the centre into the body. Painter, target
/// outline and drop all read this function; a drop uses
/// the real release position, never the last move.
Offset dragCenterFor(Offset finger, double bodyHeight) {
  final lift =
      kDragLiftDp *
      ((bodyHeight - finger.dy) / kDragLiftTaperDp).clamp(0.0, 1.0);
  return Offset(finger.dx, finger.dy - lift);
}

// ---------------------------------------------------------------------------
// Strip gesture and inertia (§2.12)
// ---------------------------------------------------------------------------

/// One locked decision for a pointer, from its move
/// deltas relative to the down point (§2.12).
///
/// Decided once, at the first event whose displacement
/// reaches 12 dp: `|dx| > |dy|` (strict) is scroll for
/// the whole pointer; otherwise it is a grab candidate
/// and grabs when `|d|` reaches 18 dp, whatever the
/// direction after that. Release before a scroll lock
/// and before a grab is a tap.
StripGesture stripGestureFor(
  List<Offset> movesFromDown, {
  required bool released,
}) {
  for (var i = 0; i < movesFromDown.length; i++) {
    final d = movesFromDown[i];
    if (d.distance < 12) continue;
    if (d.dx.abs() > d.dy.abs()) return StripGesture.scroll;
    for (var j = i; j < movesFromDown.length; j++) {
      if (movesFromDown[j].distance >= 18) return StripGesture.grab;
    }
    break;
  }
  return released ? StripGesture.tap : StripGesture.undecided;
}

/// Inertia offsets per 16 ms tick (§2.12).
///
/// `v = -lastDx*3` dp per tick, decayed by 0.92 per
/// tick, stopping when `|v| < 0.5` dp/tick or at
/// either end; a finger still for more than 120 ms
/// (strict) before release gets no inertia. One tick
/// applies `v`, then `v` decays; no tick with
/// `|v| < 0.5` is applied. Offsets are clamped to
/// `[0, maxScroll]`.
List<double> stripInertiaOffsets({
  required double offset,
  required double lastDx,
  required double maxScroll,
  required int stillMsBeforeRelease,
}) {
  if (stillMsBeforeRelease > 120) return const [];
  var v = -lastDx * 3;
  var current = offset;
  final offsets = <double>[];
  while (v.abs() >= 0.5) {
    current = (current + v).clamp(0.0, maxScroll);
    offsets.add(current);
    if (current <= 0 || current >= maxScroll) break;
    v *= 0.92;
  }
  return offsets;
}

// ---------------------------------------------------------------------------
// Colour tray order (§2.13(A))
// ---------------------------------------------------------------------------

/// Colour tray order, §2.13(A). [rgba] is straight
/// (non-premultiplied) RGBA; [source] is the painter
/// source rect. Null on decode/no-pixel failure.
///
/// One warm/cold rule for every painting, grid, framing
/// and surface. Each piece body is the half-open source
/// rect `[S.left + c*S.width/g, S.left + (c+1)*S.width/g)
/// x [S.top + r*S.height/g, S.top + (r+1)*S.height/g)`,
/// no tabs; the sample is every decoded pixel whose
/// centre lies in that rect. R/G/B are arithmetic means
/// of the straight 8-bit channels (integer sums divided
/// by the pixel count, double; alpha takes no part), no
/// intermediate rounding. `Y = 0.2126R + 0.7152G +
/// 0.0722B`, `warm = R - B`. Pieces sort by Y descending
/// (exact ties by ascending id), cut into consecutive
/// bands of exactly `g`, each band sorts by warm
/// descending (ties by ascending id), bands join
/// bright to dark. A body containing no pixel centre is
/// a decode failure and returns null — the caller keeps
/// the shuffled fallback; this function never guesses.
///
/// Pure byte work: decoding and `Isolate.run` belong to
/// the screen slice.
List<int>? colorTrayOrder({
  required Uint8List rgba,
  required int width,
  required int height,
  required Rect source,
  required int gridSize,
}) {
  if (width <= 0 || height <= 0 || rgba.length < width * height * 4) {
    return null;
  }
  final g = gridSize;
  final stats = <({int id, double y, double warm})>[];
  for (var id = 0; id < g * g; id++) {
    final r = id ~/ g;
    final c = id % g;
    final left = source.left + c * source.width / g;
    final right = source.left + (c + 1) * source.width / g;
    final top = source.top + r * source.height / g;
    final bottom = source.top + (r + 1) * source.height / g;
    // Pixel x counts when left <= x+0.5 < right.
    final x0 = math.max(0, (left - 0.5).ceil());
    final x1 = math.min(width, (right - 0.5).ceil());
    final y0 = math.max(0, (top - 0.5).ceil());
    final y1 = math.min(height, (bottom - 0.5).ceil());
    if (x1 <= x0 || y1 <= y0) return null;
    var sumR = 0;
    var sumG = 0;
    var sumB = 0;
    for (var y = y0; y < y1; y++) {
      var o = (y * width + x0) * 4;
      for (var x = x0; x < x1; x++) {
        sumR += rgba[o];
        sumG += rgba[o + 1];
        sumB += rgba[o + 2];
        o += 4;
      }
    }
    final count = (x1 - x0) * (y1 - y0);
    final meanR = sumR / count;
    final meanG = sumG / count;
    final meanB = sumB / count;
    stats.add((
      id: id,
      y: 0.2126 * meanR + 0.7152 * meanG + 0.0722 * meanB,
      warm: meanR - meanB,
    ));
  }
  stats.sort((a, b) {
    final d = b.y.compareTo(a.y);
    return d != 0 ? d : a.id.compareTo(b.id);
  });
  final order = <int>[];
  for (var start = 0; start < stats.length; start += g) {
    final band = stats.sublist(start, start + g)
      ..sort((a, b) {
        final d = b.warm.compareTo(a.warm);
        return d != 0 ? d : a.id.compareTo(b.id);
      });
    order.addAll(band.map((e) => e.id));
  }
  return order;
}

// ---------------------------------------------------------------------------
// Hints (§2.12, every jigsaw surface) and strip contents
// ---------------------------------------------------------------------------

class HintOutcome {
  final int? pieceId;
  final int hintsUsed;
  const HintOutcome({required this.pieceId, required this.hintsUsed});
}

/// One hint press (§2.12): exactly 3 hints per game.
/// The piece is the first unplaced piece by tray order,
/// counted exactly once. Every no-op — no hints left,
/// nothing unplaced, dragging, preview open, or the
/// previous hint still showing — returns no piece and
/// never counts.
HintOutcome useHint({
  required List<int> trayOrder,
  required Set<int> placed,
  required int hintsUsed,
  required bool dragging,
  required bool previewOpen,
  required bool hintShowing,
}) {
  final noop = HintOutcome(pieceId: null, hintsUsed: hintsUsed);
  if (hintsUsed >= kHintsPerGame || dragging || previewOpen || hintShowing) {
    return noop;
  }
  for (final id in trayOrder) {
    if (!placed.contains(id)) {
      return HintOutcome(pieceId: id, hintsUsed: hintsUsed + 1);
    }
  }
  return noop;
}

/// Strip contents: tray order minus placed, relative
/// order preserved, no holes (§2.12). Unplacing a
/// piece therefore reinserts it at its old relative
/// place, never at the end.
List<int> stripPieces(List<int> trayOrder, Set<int> placed) => [
  for (final id in trayOrder)
    if (!placed.contains(id)) id,
];
