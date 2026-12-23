/// The geometry of the vintage play screen (design mock
/// "Ban chot v 22/12 e").
///
/// One [VintageLayout] is computed per build from the
/// screen size, the system insets, the grid size and
/// the text scale. The painters, the pointer machine,
/// the semantics overlay, Preview and the widgets on
/// top all read the same object, so two copies of the
/// arithmetic can never drift apart (the rule the
/// current play screen already follows with its own
/// layout object).
///
/// Every number here is the mock's number. Where the
/// mock is silent (tablets, very short windows) the
/// same formulas run with a floor or a cap, noted on
/// the line.
library;

import 'dart:math' as math;
import 'dart:ui';

class VintageLayout {
  VintageLayout._({
    required this.size,
    required this.landscape,
    required this.gridSize,
    required this.bodyRect,
    required this.safeRect,
    required this.backRect,
    required this.restartRect,
    required this.titleRect,
    required this.matRect,
    required this.boardRect,
    required this.cellWidth,
    required this.cellHeight,
    required this.previewCenter,
    required this.badgeCenter,
    required this.hintCenter,
    required this.labelTop,
    required this.labelHeight,
    required this.controlWidth,
    required this.trayRect,
    required this.trayFrameRect,
    required this.wellRect,
    required this.slotWidth,
    required this.slotHeight,
    required this.pieceCore,
    required this.arrowBackRect,
    required this.arrowForwardRect,
    required this.scrollBarRect,
    required this.doneMatRect,
    required this.storyRect,
    required this.doneBadgeCenter,
  });

  /// Diameter of the count badge.
  static const double badgeDiameter = 64;

  /// Diameter of the Preview and Hint buttons.
  static const double controlDiameter = 48;

  /// The smallest touch target anywhere on the screen.
  static const double touchFloor = 48;

  /// Padding of the paper mat around the board.
  static const double matPadding = 6;

  /// Gap between tray slots.
  static const double _landscapeSlotGap = 8;
  static const double _portraitSlotGap = 6;

  /// Height of the arrow bands at the top and the
  /// bottom of the landscape tray.
  static const double arrowBand = 44;

  /// Height of the portrait top bar.
  static const double portraitTopBar = 52;

  /// In portrait, how far the name is brought down from
  /// the top of the screen when there is room above the
  /// board (asked for in the chat on 23 Dec 2026: "cho
  /// thấp xuống xíu"). The board never shrinks for it.
  static const double portraitNameDrop = 8;

  /// In portrait, the least gap kept between the name
  /// and the mat when the name takes more than one line.
  static const double portraitNameGap = 12;

  /// The whole screen the layout was computed for.
  final Size size;

  /// True for the landscape arrangement (Back,
  /// Restart and title on the left, board in the
  /// middle, controls and a two-column tray on the
  /// right); false for the portrait arrangement (top
  /// bar with Back, title and Restart, board, controls
  /// row, one-row tray).
  final bool landscape;

  final int gridSize;

  /// The screen minus the device's own insets (status
  /// bar, navigation bar, cut-outs): the "body" the
  /// PLAY-1 contract measures the lift of a dragged
  /// piece in.
  final Rect bodyRect;

  /// The screen minus the insets the mock keeps clear.
  final Rect safeRect;

  /// The visible Back button: 48 in landscape (top
  /// left), 40 in portrait (top left; it is touched in
  /// a box of at least 48).
  final Rect backRect;

  /// The visible Restart button, which opens the small
  /// sheet ("Play again", "Settings"): 48 in landscape,
  /// under Back; 40 in portrait, top right (touched in
  /// a box of at least 48).
  final Rect restartRect;

  /// Where the painting's name block sits: the left
  /// column in landscape, the middle of the top bar in
  /// portrait.
  final Rect titleRect;

  /// The paper mat (board plus [matPadding]).
  final Rect matRect;

  /// The board: a square for a `focal_crop` painting,
  /// as in the mock; for a `full` painting, the
  /// painting's own shape, up to 1.5 either way.
  final Rect boardRect;

  /// Width and height of one board cell. They differ
  /// only on a board of a painting's own shape.
  final double cellWidth;
  final double cellHeight;

  /// The size of one board cell.
  Size get cellSize => Size(cellWidth, cellHeight);

  /// The longer side of one board cell: the side of a
  /// square cell. A piece is scaled into a tray slot,
  /// and a lifted piece is sized, by this side, so an
  /// oblong piece fits wherever a square one does.
  double get cell => math.max(cellWidth, cellHeight);

  /// Centres of the three controls above the tray.
  final Offset previewCenter;
  final Offset badgeCenter;
  final Offset hintCenter;

  /// Top and height of the "Preview" / "Hint" labels
  /// under the two buttons.
  final double labelTop;
  final double labelHeight;

  /// Width each of the two labelled controls may use.
  final double controlWidth;

  /// The wooden tray, its inner frame and the bed the
  /// pieces lie in (the clip for tray pieces).
  final Rect trayRect;
  final Rect trayFrameRect;
  final Rect wellRect;

  /// Size of one tray slot, and the size a piece body
  /// is drawn at inside it (at least 56 in landscape,
  /// at least 48 in portrait, as in the mock).
  final double slotWidth;
  final double slotHeight;
  final double pieceCore;

  /// The "earlier pieces" and "more pieces" arrows:
  /// up and down in landscape, left and right in
  /// portrait. These are the drawn rects; the touch
  /// targets are grown to [touchFloor].
  final Rect arrowBackRect;
  final Rect arrowForwardRect;

  /// The portrait tray's scroll bar track; null in
  /// landscape (the mock uses arrows only there).
  final Rect? scrollBarRect;

  /// At 100%: where the mat ends up, where the story
  /// panel sits and where the badge comes to rest (the
  /// panel's top right corner).
  final Rect doneMatRect;
  final Rect storyRect;
  final Offset doneBadgeCenter;

  /// Number of tray slots across the scroll axis: two
  /// columns in landscape, one row in portrait.
  int get trayCross => landscape ? 2 : 1;

  /// The rect of tray slot [index] (an index into the
  /// list of pieces still in the tray) at scroll
  /// offset [scroll].
  Rect slotRect(int index, double scroll) {
    if (landscape) {
      final column = index % 2;
      final row = index ~/ 2;
      return Rect.fromLTWH(
        wellRect.left + 8 + column * (slotWidth + _landscapeSlotGap),
        wellRect.top +
            arrowBand +
            row * (slotHeight + _landscapeSlotGap) -
            scroll,
        slotWidth,
        slotHeight,
      );
    }
    return Rect.fromLTWH(
      wellRect.left + 8 + index * (slotWidth + _portraitSlotGap) - scroll,
      wellRect.top + 6,
      slotWidth,
      slotHeight,
    );
  }

  /// The furthest the tray may scroll with [count]
  /// pieces in it.
  double maxTrayScroll(int count) {
    if (count <= 0) return 0;
    if (landscape) {
      final rows = (count + 1) ~/ 2;
      final content =
          arrowBand +
          rows * slotHeight +
          (rows - 1) * _landscapeSlotGap +
          arrowBand;
      return math.max(0.0, content - wellRect.height);
    }
    final content = 8 + count * slotWidth + (count - 1) * _portraitSlotGap + 8;
    return math.max(0.0, content - wellRect.width);
  }

  /// How far one press of an arrow moves the tray:
  /// seven tenths of what is visible, as in the mock.
  double get arrowStep => (landscape ? wellRect.height : wellRect.width) * 0.7;

  /// The touch target of an arrow: the drawn rect
  /// grown to the 48 floor, kept inside the tray.
  Rect arrowTouchRect(Rect drawn) {
    final grownHeight = math.max(drawn.height, touchFloor);
    final grownWidth = math.max(drawn.width, touchFloor);
    final rect = Rect.fromCenter(
      center: drawn.center,
      width: grownWidth,
      height: grownHeight,
    );
    final dx = rect.left < trayRect.left
        ? trayRect.left - rect.left
        : (rect.right > trayRect.right ? trayRect.right - rect.right : 0.0);
    final dy = rect.top < trayRect.top
        ? trayRect.top - rect.top
        : (rect.bottom > trayRect.bottom ? trayRect.bottom - rect.bottom : 0.0);
    return rect.shift(Offset(dx, dy));
  }

  @override
  bool operator ==(Object other) =>
      other is VintageLayout &&
      other.size == size &&
      other.landscape == landscape &&
      other.gridSize == gridSize &&
      other.bodyRect == bodyRect &&
      other.safeRect == safeRect &&
      other.matRect == matRect &&
      other.boardRect == boardRect &&
      other.trayRect == trayRect &&
      other.wellRect == wellRect &&
      other.slotWidth == slotWidth &&
      other.slotHeight == slotHeight &&
      other.pieceCore == pieceCore &&
      other.labelHeight == labelHeight &&
      other.storyRect == storyRect &&
      other.doneMatRect == doneMatRect;

  @override
  int get hashCode => Object.hash(
    size,
    landscape,
    gridSize,
    bodyRect,
    safeRect,
    matRect,
    trayRect,
    wellRect,
    slotWidth,
    slotHeight,
    pieceCore,
    labelHeight,
    storyRect,
    doneMatRect,
  );
}

/// Computes the layout for a screen of [size] with
/// system insets [left]/[top]/[right]/[bottom], a
/// [gridSize] x [gridSize] board and the chrome text
/// scale [labelScale] (the factor applied to the two
/// button labels, already capped by the screen).
///
/// [aspect] is the board's shape, width over height
/// (see `vintageBoardAspect`): 1 for the square of the
/// mock. A board of another shape takes the room the
/// square would have taken, and in portrait also the
/// room the name leaves above it; it never covers the
/// name, the controls or the tray.
///
/// [portraitNameHeight], in portrait, tells how tall
/// the painting's name block is for a given width of
/// the name area (the screen measures its own text). A
/// long name then takes the lines it needs from the
/// room above the board; without it the name area is
/// the plain top bar.
///
/// The name is always shown whole (chat, 24 Dec 2026,
/// answer 2 to the review of 435577e): its text first
/// gets smaller, down to 17, and only then does the
/// board give way, as far as the name needs ("Ok cho
/// nhỏ hơn 10% đi", the same day), down to
/// [nameBoardGive] of its size at most. [portraitNameLeast] tells how tall the name
/// area must be at 17 for a given width (portrait);
/// [landscapeNameWidth] tells how wide the name must be
/// at 17 to fit a name column of a given height
/// (landscape). Without them the board never gives
/// way, and a narrow landscape screen leaves the name
/// out, as before round 11.
VintageLayout vintageLayoutFor({
  required Size size,
  required int gridSize,
  double insetLeft = 0,
  double insetTop = 0,
  double insetRight = 0,
  double insetBottom = 0,
  double labelScale = 1,
  double aspect = 1,
  double Function(double width)? portraitNameHeight,
  double Function(double width)? portraitNameLeast,
  double Function(double height)? landscapeNameWidth,
}) {
  final landscape = size.width > size.height;
  final shape = aspect > 0 && aspect.isFinite ? aspect : 1.0;
  return landscape
      ? _landscape(
          size,
          gridSize,
          insetLeft,
          insetTop,
          insetRight,
          insetBottom,
          labelScale,
          shape,
          landscapeNameWidth,
        )
      : _portrait(
          size,
          gridSize,
          insetLeft,
          insetTop,
          insetRight,
          insetBottom,
          labelScale,
          shape,
          portraitNameHeight,
          portraitNameLeast,
        );
}

/// The most the board may give way for the painting's
/// name: six tenths of its width (landscape) or of its
/// side (portrait), so that it keeps at least four
/// tenths of its size and stays playable. The chat
/// first set a tenth (answer 2 to the review of
/// 435577e), then let the board give more ("Ok cho nhỏ
/// hơn 10% đi", 24 Dec 2026); six tenths is the build's
/// own floor, enough for every name on the A23 at every
/// text size. A name that would need more (a small
/// phone at a large text size) keeps the board at this
/// and is set smaller than 17 on its side, or cut at
/// its end upright.
const double nameBoardGive = 0.60;

/// The largest board of [aspect] (width over height)
/// that fits in [maxWidth] x [maxHeight], in whole
/// pixels.
Size _fit(double aspect, double maxWidth, double maxHeight) {
  final w = _atLeast(maxWidth, 0);
  final h = _atLeast(maxHeight, 0);
  if (w <= 0 || h <= 0) return Size.zero;
  if (w / h > aspect) {
    return Size((h * aspect).floorToDouble(), h.floorToDouble());
  }
  return Size(w.floorToDouble(), (w / aspect).floorToDouble());
}

double _atLeast(double value, double floor) => value < floor ? floor : value;

/// The screen minus the device's own insets.
Rect _body(Size size, double left, double top, double right, double bottom) {
  final l = _atLeast(left, 0);
  final t = _atLeast(top, 0);
  return Rect.fromLTRB(
    l,
    t,
    _atLeast(size.width - _atLeast(right, 0), l),
    _atLeast(size.height - _atLeast(bottom, 0), t),
  );
}

/// Height of the label line under Preview and Hint:
/// the mock's 14 px text on one line, scaled.
double _labelHeight(double labelScale) => (16 * labelScale).ceilToDouble();

VintageLayout _landscape(
  Size size,
  int gridSize,
  double insetLeft,
  double insetTop,
  double insetRight,
  double insetBottom,
  double labelScale,
  double aspect,
  double Function(double height)? landscapeNameWidth,
) {
  // The mock keeps 14 clear on each side, 8 on top
  // and 10 at the bottom, or the device's own insets
  // when those are larger.
  final safe = Rect.fromLTRB(
    _atLeast(insetLeft, 14),
    _atLeast(insetTop, 8),
    size.width - _atLeast(insetRight, 14),
    size.height - _atLeast(insetBottom, 10),
  );
  final w = _atLeast(safe.width, 0);
  final h = _atLeast(safe.height, 0);

  // The tray is a quarter of the width: 211 on the
  // mock's phone. It may grow on wide screens so the
  // pieces keep pace with the board (cap 340: the
  // mock does not draw tablets).
  final trayWidth = (w * 0.25).clamp(211.0, 340.0);
  const gaps = 26.0;
  // The left column is 128 at least. Only on a short,
  // narrow screen (16:9 phones and smaller, which the
  // mock does not draw), where that would leave a
  // small board, does the column give way: first to
  // 96, and if the board is still under 240, to the
  // Back and Restart buttons alone (62) — and then
  // the name is
  // left out (see titleRect below).
  var column = 128.0;
  var tallest = h;
  var side = math.min(h, w - trayWidth - gaps - 128);
  if (side < math.min(h, 280.0)) {
    column = 96;
    tallest = math.min(h, 280.0);
    side = math.min(tallest, w - trayWidth - gaps - 96);
  }
  if (side < math.min(h, 240.0)) {
    column = 62;
    tallest = math.min(h, 240.0);
    side = math.min(tallest, w - trayWidth - gaps - 62);
  }
  side = _atLeast(side.floorToDouble(), 0);
  // A board of the painting's own shape fits in the
  // same width and height the square may take: a wide
  // one may be wider than the square, using the room
  // of the name column down to its floor; a tall one
  // leaves the column more room.
  const pad = VintageLayout.matPadding;
  var matWidth = side;
  var matHeight = side;
  if (aspect != 1 && side > 2 * pad) {
    final board = _fit(
      aspect,
      w - trayWidth - gaps - column - 2 * pad,
      tallest - 2 * pad,
    );
    matWidth = board.width + 2 * pad;
    matHeight = board.height + 2 * pad;
  }
  var columnLeft = w - trayWidth - gaps - matWidth;

  // The painting's name, whole, in the column under the
  // two buttons: when the column is too narrow for it
  // at 17, the board gives way, by at most
  // [nameBoardGive] of its width.
  final nameColumnHeight = _atLeast(h - 8 - (56 + 48 + 12), 0);
  if (landscapeNameWidth != null && matWidth > 2 * pad) {
    // A long name may take the whole column (the mat
    // is 13 further on).
    final needed = landscapeNameWidth(nameColumnHeight);
    final deficit = needed - columnLeft;
    if (deficit > 0) {
      final boardWidth = matWidth - 2 * pad;
      final cut = math.min(
        deficit.ceilToDouble(),
        (boardWidth * nameBoardGive).floorToDouble(),
      );
      if (aspect == 1) {
        matWidth -= cut;
        matHeight = matWidth;
      } else {
        final board = _fit(aspect, boardWidth - cut, matHeight - 2 * pad);
        matWidth = board.width + 2 * pad;
        matHeight = board.height + 2 * pad;
      }
      columnLeft = w - trayWidth - gaps - matWidth;
    }
  }

  final matRect = Rect.fromLTWH(
    safe.left + columnLeft + 13,
    safe.top + (h - matHeight) / 2,
    matWidth,
    matHeight,
  );
  final boardRect = matRect.deflate(VintageLayout.matPadding);

  // Back in the top left corner, Restart under it, 8
  // apart: the column is too narrow for both side by
  // side on a small phone, and at 100% the painting
  // leaves the left 60 only.
  final backRect = Rect.fromLTWH(safe.left, safe.top, 48, 48);
  final restartRect = Rect.fromLTWH(safe.left, safe.top + 56, 48, 48);
  // The name block is centred in the column under the
  // two buttons (12 under Restart, 8 from the bottom).
  // Without [landscapeNameWidth], under 96 there is no
  // room for a name.
  final titleRect =
      (landscapeNameWidth == null && columnLeft < 96) || columnLeft <= 0
      ? Rect.zero
      : Rect.fromLTRB(
          safe.left,
          restartRect.bottom + 12,
          safe.left + columnLeft,
          safe.bottom - 8,
        );

  final rightLeft = safe.left + columnLeft + 13 + matWidth + 13;
  final labelHeight = _labelHeight(labelScale);
  // Button 48 under an 8 margin, 3 gap, then the label.
  final controlsHeight = 8 + 48 + 3 + labelHeight;
  final discY = safe.top + 8 + 24;
  final previewCenter = Offset(rightLeft + 2 + 31, discY);
  final hintCenter = Offset(rightLeft + trayWidth - 2 - 31, discY);
  final badgeCenter = Offset(rightLeft + trayWidth / 2, safe.top + 32);

  final trayRect = Rect.fromLTRB(
    rightLeft,
    safe.top + controlsHeight + 8,
    rightLeft + trayWidth,
    safe.bottom,
  );
  final trayFrameRect = trayRect.deflate(7);
  final wellRect = trayFrameRect.deflate(1.5);
  final slotWidth = _atLeast((wellRect.width - 16 - 8) / 2, 1);
  final core = _atLeast((slotWidth / 1.5).floorToDouble(), 56);
  final slotHeight = (core * 1.5).ceilToDouble();

  final arrowBack = Rect.fromLTWH(
    wellRect.left,
    wellRect.top,
    wellRect.width,
    VintageLayout.arrowBand,
  );
  final arrowForward = Rect.fromLTWH(
    wellRect.left,
    wellRect.bottom - VintageLayout.arrowBand,
    wellRect.width,
    VintageLayout.arrowBand,
  );

  // 100%: the painting moves left, next to Back and
  // Restart, and the story takes the right; both the
  // same width, 13 apart, centred top to bottom. The tray
  // is gone, so the painting may be larger than the
  // board was. On a very short screen the story keeps
  // 320 of height so the text stays readable.
  const left = 60.0;
  final p = _atLeast(math.min(h, ((w - left - 13) / 2).floorToDouble()), 0);
  final storyInset = _atLeast((h - math.max(p, math.min(h, 320.0))) / 2, 0);
  final extra = _atLeast(((w - left - 13 - 2 * p) / 2).floorToDouble(), 0);
  // The finished painting keeps the board's shape, as
  // large as fits in its square of p, in the middle.
  final doneWidth = matWidth >= matHeight || matHeight <= 0
      ? p
      : p * matWidth / matHeight;
  final doneHeight = matWidth >= matHeight && matWidth > 0
      ? p * matHeight / matWidth
      : p;
  final doneMatRect = Rect.fromLTWH(
    safe.left + left + extra + (p - doneWidth) / 2,
    safe.top + (h - doneHeight) / 2,
    doneWidth,
    doneHeight,
  );
  final storyRect = Rect.fromLTRB(
    safe.left + left + extra + p + 13,
    safe.top + storyInset,
    safe.right - extra,
    safe.bottom - storyInset,
  );
  final doneBadgeCenter = Offset(
    storyRect.right - 12 - 32,
    storyRect.top + 6 + 32,
  );

  return VintageLayout._(
    size: size,
    landscape: true,
    gridSize: gridSize,
    bodyRect: _body(size, insetLeft, insetTop, insetRight, insetBottom),
    safeRect: safe,
    backRect: backRect,
    restartRect: restartRect,
    titleRect: titleRect,
    matRect: matRect,
    boardRect: boardRect,
    cellWidth: boardRect.width / gridSize,
    cellHeight: boardRect.height / gridSize,
    previewCenter: previewCenter,
    badgeCenter: badgeCenter,
    hintCenter: hintCenter,
    labelTop: safe.top + 8 + 48 + 3,
    labelHeight: labelHeight,
    controlWidth: 62,
    trayRect: trayRect,
    trayFrameRect: trayFrameRect,
    wellRect: wellRect,
    slotWidth: slotWidth,
    slotHeight: slotHeight,
    pieceCore: core,
    arrowBackRect: arrowBack,
    arrowForwardRect: arrowForward,
    scrollBarRect: null,
    doneMatRect: doneMatRect,
    storyRect: storyRect,
    doneBadgeCenter: doneBadgeCenter,
  );
}

VintageLayout _portrait(
  Size size,
  int gridSize,
  double insetLeft,
  double insetTop,
  double insetRight,
  double insetBottom,
  double labelScale,
  double aspect,
  double Function(double width)? portraitNameHeight,
  double Function(double width)? portraitNameLeast,
) {
  // 8 clear on each side, 10 on top and at the
  // bottom, or the device's own insets when larger.
  final safe = Rect.fromLTRB(
    _atLeast(insetLeft, 8),
    _atLeast(insetTop, 10),
    size.width - _atLeast(insetRight, 8),
    size.height - _atLeast(insetBottom, 10),
  );
  final w = _atLeast(safe.width, 0);
  final h = _atLeast(safe.height, 0);
  const topBar = VintageLayout.portraitTopBar;
  const g = 12.0;

  // The tray shows three pieces across. A piece body
  // is never under 48; on wide screens it stops
  // growing at 120 so the tray does not eat the board
  // (the mock does not draw tablets).
  final inner = w - 14 - 3 - 16;
  final slotWidth = _atLeast(((inner - 12) / 3).floorToDouble(), 1);
  final core = (slotWidth / 1.54).floorToDouble().clamp(48.0, 120.0);
  final wellHeight = (core * 1.54).ceilToDouble() + 12;
  const navHeight = 52.0;
  final trayHeight = 14 + 3 + wellHeight + navHeight;

  final labelHeight = _labelHeight(labelScale);
  final controlsHeight = 8 + 48 + 3 + labelHeight;

  var boardSide = _atLeast(
    math
        .min(w - 12, h - topBar - controlsHeight - 8 - trayHeight - 2 * g - 12)
        .floorToDouble(),
    0,
  );
  const minGap = VintageLayout.portraitNameGap;
  final nameWidth = _atLeast(w - 88, 0);
  // The name area a board of [side] leaves: the top
  // bar, and what is left over above and below the
  // mat beyond the two least gaps and the drop.
  double nameAreaFor(double side) {
    final left = _atLeast(
      h -
          topBar -
          side -
          2 * VintageLayout.matPadding -
          controlsHeight -
          8 -
          trayHeight,
      0,
    );
    final room = _atLeast(left - 2 * minGap, 0);
    return topBar + room - math.min(VintageLayout.portraitNameDrop, room);
  }

  // The painting's name is always whole: when even at
  // 17 it does not fit, the board gives way, by at most
  // [nameBoardGive] of its side.
  if (portraitNameLeast != null && boardSide > 0) {
    final least = portraitNameLeast(nameWidth);
    final floor = (boardSide * (1 - nameBoardGive)).ceilToDouble();
    while (boardSide > floor && least > nameAreaFor(boardSide) + 0.01) {
      boardSide -= 1;
    }
  }
  final matSide = boardSide + 2 * VintageLayout.matPadding;
  // What is left over is shared by the two gaps above
  // and below the mat.
  final spare = _atLeast(
    h - topBar - matSide - controlsHeight - 8 - trayHeight,
    0,
  );
  // The name area: the top bar, brought down a little
  // and made taller for a long name, out of the room
  // above and below the mat only. Each of those two
  // gaps keeps at least [VintageLayout.portraitNameGap].
  final room = _atLeast(spare - 2 * minGap, 0);
  final drop = math.min(VintageLayout.portraitNameDrop, room);
  final wanted = portraitNameHeight == null
      ? topBar
      : portraitNameHeight(nameWidth);
  var grow = (wanted - topBar).clamp(0.0, room - drop).toDouble();
  // A tall board of the painting's own shape grows into
  // that room too. The name takes from it first only
  // what its smallest size needs; it gets the rest only
  // if the board would not use it (review of 66dd10f,
  // PR205-03): the text gets smaller before the board
  // does, as on the square board.
  if (aspect != 1 && boardSide > 0 && portraitNameLeast != null) {
    final leastGrow = (portraitNameLeast(nameWidth) - topBar)
        .clamp(0.0, room - drop)
        .toDouble();
    final tallest = _fit(
      aspect,
      math.max(boardSide, (w - 12).floorToDouble()),
      boardSide + _atLeast(room - drop - leastGrow, 0),
    );
    final extra = _atLeast(tallest.height - boardSide, 0);
    final most = math.max(leastGrow, room - drop - extra);
    if (grow > most) grow = most;
  }
  final nameTop = safe.top + drop;
  final nameBottom = nameTop + topBar + grow;
  final taken = drop + grow;
  // A board of the painting's own shape: never wider
  // than the square may be, and never taller than the
  // square plus the room the name has left. A wide
  // board is as wide as the square and less tall; a
  // tall one may grow into that room.
  const pad = VintageLayout.matPadding;
  var matWidth = matSide;
  var matHeight = matSide;
  if (aspect != 1 && boardSide > 0) {
    final board = _fit(
      aspect,
      math.max(boardSide, (w - 12).floorToDouble()),
      boardSide + _atLeast(room - taken, 0),
    );
    matWidth = board.width + 2 * pad;
    matHeight = board.height + 2 * pad;
  }
  final spareNow = _atLeast(
    h - topBar - matHeight - controlsHeight - 8 - trayHeight,
    0,
  );
  final matRect = Rect.fromLTWH(
    safe.left + (w - matWidth) / 2,
    safe.top + topBar + taken + (spareNow - taken) / 2,
    matWidth,
    matHeight,
  );
  final boardRect = matRect.deflate(VintageLayout.matPadding);

  // Back top left, Restart top right, the name in
  // between (44 kept clear on each side).
  final backRect = Rect.fromLTWH(safe.left, safe.top + 6, 40, 40);
  final restartRect = Rect.fromLTWH(safe.right - 40, safe.top + 6, 40, 40);
  final titleRect = Rect.fromLTRB(
    safe.left + 44,
    nameTop,
    safe.right - 44,
    nameBottom,
  );

  final trayRect = Rect.fromLTWH(
    safe.left,
    safe.bottom - trayHeight,
    w,
    trayHeight,
  );
  final controlsTop = trayRect.top - 8 - controlsHeight;
  final discY = controlsTop + 8 + 24;
  final previewCenter = Offset(safe.left + 18 + 33, discY);
  final hintCenter = Offset(safe.right - 18 - 33, discY);
  final badgeCenter = Offset(safe.left + w / 2, controlsTop + 32);

  final trayFrameRect = trayRect.deflate(7);
  final framed = trayFrameRect.deflate(1.5);
  final wellRect = Rect.fromLTWH(
    framed.left,
    framed.top,
    framed.width,
    wellHeight,
  );
  final navTop = wellRect.bottom;
  final arrowBack = Rect.fromLTWH(framed.left + 8, navTop + 6, 52, 38);
  final arrowForward = Rect.fromLTWH(framed.right - 8 - 52, navTop + 6, 52, 38);
  final scrollBarRect = Rect.fromLTRB(
    arrowBack.right + 12,
    arrowBack.center.dy - 3,
    arrowForward.left - 12,
    arrowBack.center.dy + 3,
  );

  // 100%: the name and its line leave the top (chat,
  // 24 Dec 2026, 10:43 AM: "tên chủ đề ở trên bỏ đi",
  // the name shows only in the story), so the painting
  // rises to just under the top bar's buttons and the
  // story gets the room the name had. The painting
  // shrinks if needed, never past the board's size; the
  // story takes about 52% of the height, never under
  // 300.
  final storyMin = math.max(300.0, (h * 0.52).roundToDouble());
  final doneTop = safe.top + topBar;
  final scale = matHeight <= 0
      ? 1.0
      : ((h - topBar - g - storyMin) / matHeight).clamp(0.0, 1.0);
  final doneWidth = matWidth * scale;
  final doneHeight = matHeight * scale;
  final doneMatRect = Rect.fromLTWH(
    safe.left + (w - doneWidth) / 2,
    doneTop,
    doneWidth,
    doneHeight,
  );
  final storyTop = math.min(doneTop + doneHeight + g, safe.bottom);
  final storyRect = Rect.fromLTRB(safe.left, storyTop, safe.right, safe.bottom);
  final doneBadgeCenter = Offset(
    storyRect.right - 10 - 34,
    storyRect.top + 6 + 32,
  );

  return VintageLayout._(
    size: size,
    landscape: false,
    gridSize: gridSize,
    bodyRect: _body(size, insetLeft, insetTop, insetRight, insetBottom),
    safeRect: safe,
    backRect: backRect,
    restartRect: restartRect,
    titleRect: titleRect,
    matRect: matRect,
    boardRect: boardRect,
    cellWidth: boardRect.width / gridSize,
    cellHeight: boardRect.height / gridSize,
    previewCenter: previewCenter,
    badgeCenter: badgeCenter,
    hintCenter: hintCenter,
    labelTop: controlsTop + 8 + 48 + 3,
    labelHeight: labelHeight,
    controlWidth: 66,
    trayRect: trayRect,
    trayFrameRect: trayFrameRect,
    wellRect: wellRect,
    slotWidth: slotWidth,
    slotHeight: wellHeight - 12,
    pieceCore: core,
    arrowBackRect: arrowBack,
    arrowForwardRect: arrowForward,
    scrollBarRect: scrollBarRect,
    doneMatRect: doneMatRect,
    storyRect: storyRect,
    doneBadgeCenter: doneBadgeCenter,
  );
}
