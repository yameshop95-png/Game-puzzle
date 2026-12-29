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

/// Where the parts of a play screen lie, as far as the
/// hand (`vintage_hand.dart`) needs to know: what the
/// Jigsaw's layout and the Words screen's have in common.
abstract interface class VintageTable {
  /// On its side the tray scrolls up and down, upright it
  /// scrolls sideways.
  bool get landscape;

  /// The screen without the device's own insets.
  Rect get bodyRect;

  Rect get boardRect;
  Rect get trayRect;

  /// The bed the tray's pieces lie in.
  Rect get wellRect;

  /// How far a press of a tray arrow moves the tray.
  double get arrowStep;
}

class VintageLayout implements VintageTable {
  VintageLayout._({
    required this.size,
    required this.landscape,
    required this.gridSize,
    required this.bodyRect,
    required this.safeRect,
    required this.backRect,
    required this.restartRect,
    required this.titleRect,
    this.nameGapsClosed = false,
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
    required this.largeTablet,
  });

  /// Diameter of the count badge.
  static const double badgeDiameter = 64;

  /// Diameter of the Preview and Hint buttons.
  static const double controlDiameter = 48;

  /// The smallest touch target anywhere on the screen.
  static const double touchFloor = 48;

  /// Upright, where the labels under Preview and Hint
  /// make way for the name: the room between the count
  /// badge and the tray (19 with the labels).
  static const double portraitBadgeTrayGap = 6;

  /// Padding of the paper mat around the board.
  static const double matPadding = 6;

  /// At 100%, the gap between the badge's disc and the
  /// story panel's edge, the same at the top and at the
  /// right (round 13, chat 24 Dec 2026: "logo icon 100%
  /// chỉnh vị trí lại cho đẹp, bên cạnh hở nhiều trong
  /// khi cạnh top chạm nhau"). 12 from the panel's edge
  /// is 10.5 clear of its 1.5 border line.
  static const double doneBadgeGap = 12;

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

  /// In portrait, where the name's area starts once it
  /// stands under the menu key: the key is drawn 40 high,
  /// 6 from the top of the safe area, and the name's text
  /// stands about 6.5 into its area, so the text is at
  /// least [portraitNameKeyGap] below the key's drawing.
  /// The name came down only [portraitNameDrop] and
  /// stood beside the key, too close to it (chat, 29 Dec
  /// 2026); it comes down this far only out of the room
  /// left over around the mat, so the board never
  /// shrinks for it (see [_portrait]).
  static const double portraitNameUnderKey = 52;

  /// In portrait, the least gap between the name and the
  /// drawing of the menu key, beside it or under it:
  /// `spacing_min_dp` of `harness/thresholds.yaml`. Beside
  /// the key the name keeps it where its smallest size
  /// still fits without the board giving way; elsewhere it
  /// keeps 4, as before.
  static const double portraitNameKeyGap = 12;

  /// In portrait, how far in from each side of the safe
  /// area the name stands once it is under the menu key:
  /// beside the key it keeps 52 clear on each side
  /// (12 from the key's drawing) where its least size
  /// still fits, 44 otherwise; under it nothing stands
  /// beside it.
  static const double portraitNameUnderKeyInset = 12;

  /// In portrait, the least gap kept between the name
  /// and the mat when the name takes more than one line.
  static const double portraitNameGap = 12;

  /// The least gap kept instead of [portraitNameGap]
  /// when the board is as small as it may be and the
  /// name is still short of room (review of 5262fa3,
  /// PR205C-01): the gaps close up, the name is not
  /// brought down, and the name drops its theme line.
  static const double portraitNameGapTight = 2;

  /// On its side, the gap on each side of the mat (13
  /// as a rule) when the board is as small as it may be
  /// and a long name is still short of room at 17
  /// without the lines under it (review of 996fe3b,
  /// PR205F-04).
  static const double landscapeNameGapTight = 6;

  /// The whole screen the layout was computed for.
  final Size size;

  /// True for the landscape arrangement (the menu key
  /// and the title on the left, board in the middle,
  /// controls and a two-column tray on the right);
  /// false for the portrait arrangement (top bar with
  /// the menu key and the title, board, controls row,
  /// one-row tray). Until round 13 the menu key was a
  /// Back button, with a Restart button beside it.
  @override
  final bool landscape;

  /// A large tablet, where the finished story takes more
  /// room and its text is 21: upright (chat, 24 Dec 2026,
  /// 7:28 PM: "Làm cả hai") and on its side (10:40 PM:
  /// "21 cho tablet lớn"). The window's short side is
  /// [largeTabletShortSide] or more and its long side
  /// [largeTabletLongSide] or more, the same held upright
  /// and on its side, so a device never changes kind
  /// when it is turned. One rule for PR #205 and the
  /// album's draft page (PR #208), set by the
  /// coordinating session after the second look at the
  /// local round 13 build. Opened foldables (673 by 841,
  /// 852 by 883) and the 600 by 960 tablet are not
  /// large; 768 by 1024, 753 by 1205 and the tablets the
  /// chat saw (800 by 1280, 1280 by 800, 1366 by 1024)
  /// are.
  final bool largeTablet;

  /// The least short side of a large tablet's window.
  static const double largeTabletShortSide = 700;

  /// The least long side of a large tablet's window.
  static const double largeTabletLongSide = 1000;

  /// Whether a window of [size] is a large tablet's
  /// ([largeTablet]).
  static bool isLargeTablet(Size size) =>
      size.shortestSide >= largeTabletShortSide &&
      size.longestSide >= largeTabletLongSide;

  final int gridSize;

  /// The screen minus the device's own insets (status
  /// bar, navigation bar, cut-outs): the "body" the
  /// PLAY-1 contract measures the lift of a dragged
  /// piece in.
  @override
  final Rect bodyRect;

  /// The screen minus the insets the mock keeps clear.
  final Rect safeRect;

  /// The menu key, the top bar's one key since round
  /// 13 (it was the Back button): 48 in landscape (top
  /// left), 40 in portrait (top right; it is touched in
  /// a box of at least 48). The menu opens under it.
  /// Upright it was top left too until the chat of 29
  /// Dec 2026 moved it to the top right, as the final
  /// drawing of 22 Dec had it ("Chỉ màn dọc góc phải,
  /// màn ngang giữ nguyên"; chat words, not a §0).
  final Rect backRect;

  /// The place kept clear on the other side of the top
  /// bar from the menu key, in portrait (40): the top
  /// left since 29 Dec 2026 (until then the top right,
  /// where the Restart button was until round 13).
  /// Nothing is drawn there, and the name keeps its
  /// place, centred between it and the menu key. In
  /// landscape the place under the
  /// menu key is given back to the name (review of the
  /// local round 13 build, item 1.8; chat, 24 Dec 2026,
  /// 11:27 AM: "khi bỏ tên chủ đề và 2 icon đi thì khoảng
  /// trống rất nhiều"), so there it is [Rect.zero].
  final Rect restartRect;

  /// Where the painting's name block sits: the left
  /// column in landscape, the middle of the top bar in
  /// portrait.
  final Rect titleRect;

  /// On its side, whether the gaps around the mat have
  /// closed up for a long name ([landscapeNameGapTight]):
  /// the board is then at its floor for the name, which
  /// keeps its least size (review of the board's geometry
  /// at 4c83326, H-02).
  final bool nameGapsClosed;

  /// The paper mat (board plus [matPadding]).
  final Rect matRect;

  /// The board: a square for a `focal_crop` painting,
  /// as in the mock; for a `full` painting, the
  /// painting's own shape, up to 1.5 either way.
  @override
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
  /// under the two buttons. Upright, the height is 0
  /// where the labels make way for the name (see
  /// [vintageLayoutFor]); the keys keep their names for
  /// a screen reader.
  final double labelTop;
  final double labelHeight;

  /// Width each of the two labelled controls may use.
  final double controlWidth;

  /// The wooden tray, its inner frame and the bed the
  /// pieces lie in (the clip for tray pieces).
  @override
  final Rect trayRect;
  final Rect trayFrameRect;
  @override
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
  @override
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
      other.largeTablet == largeTablet &&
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
    largeTablet,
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
/// nhỏ hơn 10% đi", the same day), by [nameBoardGive]
/// of its size at most: it keeps four tenths.
/// [portraitNameLeast] tells how tall the name area
/// must be at 17 for a given width (portrait);
/// [landscapeNameWidth] tells how wide the name must be
/// at 17 to fit a name column of a given height
/// (landscape). Without them the board never gives
/// way, and a narrow landscape screen leaves the name
/// out, as before round 11.
///
/// [portraitNameBareLeast] tells how tall the name
/// alone is at 17, without its theme line and with its
/// lines closed up. Upright, with the board as small as
/// it may be and the theme line gone, a name still
/// short of room takes the labels' room under Preview
/// and Hint too (review of 4032c41, D-01; issue #2
/// 8055136060, answer 3: the name whole in a split
/// window, unless the board cannot be played; the
/// user's answer in the main chat, 25 Dec 2026, 2:42
/// PM).
///
/// [landscapeNameBareWidth], on its side, tells how wide
/// the name alone must be at 17, without the lines under
/// it, to fit a name column of a given height. When,
/// with the board as small as it may be, that width is
/// still more than the column has, the gaps on each side
/// of the mat close up from 13 to
/// [VintageLayout.landscapeNameGapTight] and the column
/// runs from 4 under the menu key to the bottom of the
/// safe area. The board does not get smaller for it.
/// Without it the gaps stay 13 (review of 996fe3b,
/// PR205F-04; issue #2 8064528592, answers 2 and 3).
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
  double Function(double width)? portraitNameBareLeast,
  double Function(double height)? landscapeNameWidth,
  double Function(double height)? landscapeNameBareWidth,
  double? wholeAspect,
}) {
  final landscape = size.width > size.height;
  final shape = aspect > 0 && aspect.isFinite ? aspect : 1.0;
  final whole = wholeAspect != null && wholeAspect > 0 && wholeAspect.isFinite
      ? wholeAspect
      : null;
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
          landscapeNameBareWidth,
          whole,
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
          portraitNameBareLeast,
          whole,
        );
}

/// The finished painting's mat, in the units of the mat
/// of play: the whole painting of [wholeAspect] (width
/// over height) as large as fits in the board of
/// [boardWidth] x [boardHeight], as the painter draws it
/// ([VintageBoardPainter.wholeIn]), with the mat's paper
/// around it. With no picture yet, the mat of play.
Size _wholeMat(double boardWidth, double boardHeight, double? wholeAspect) {
  const pad = VintageLayout.matPadding;
  if (wholeAspect == null || boardWidth <= 0 || boardHeight <= 0) {
    return Size(boardWidth + 2 * pad, boardHeight + 2 * pad);
  }
  if (wholeAspect >= boardWidth / boardHeight) {
    return Size(boardWidth + 2 * pad, boardWidth / wholeAspect + 2 * pad);
  }
  return Size(boardHeight * wholeAspect + 2 * pad, boardHeight + 2 * pad);
}

/// The most the board may give way for the painting's
/// name: six tenths of its width (landscape) or of its
/// side (portrait), so that it keeps at least four
/// tenths of its size. The chat first set a tenth
/// (answer 2 to the review of 435577e), then let the
/// board give more ("Ok cho nhỏ hơn 10% đi", 24 Dec
/// 2026); the floor of four tenths, by side, is
/// recorded on issue #2 in 8050884949, item 2. A
/// name still short of room with the board at this
/// floor first loses the lines under it and the room
/// around it, then, upright, the labels under Preview
/// and Hint, the place kept clear on its right and, with
/// no board left, the empty mat (see [vintageLayoutFor]);
/// on its side, the gaps around the mat close up. A name
/// is left cut or under 17 only in a window whose board
/// cannot be played, or that is 35% of the screen or
/// less by area (the phone's bars left out), and, on its
/// side,
/// under 17 but whole in a larger window whose board is
/// already at this floor with the gaps closed, and there
/// only the names of the two keys `landscapes_1_10` and
/// `landscapes_1_13` (issue #2 8075652330, answers 1 and
/// 2; 8079404084, answers 1 and 2). The code does not
/// tell names apart: tests VLN-17 and VLN-25 hold that
/// rule name by name (doc 17.14 to 17.16).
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
  double Function(double height)? landscapeNameBareWidth,
  double? wholeAspect,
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
  // The left column is 100 at least (issue #2
  // 8080860426, point 7; the mock drew 128). Only on a short, narrow
  // screen (16:9 phones and smaller, which the mock
  // does not draw), where that would leave a small
  // board, does the column give way: first to 96, and
  // if the board is still under 240, to 62 (the menu
  // key's width, as the Back and Restart buttons had
  // until round 13). The square's side runs on without
  // a jump across these steps. The name then still
  // shows, whole, when [landscapeNameWidth] is given
  // (see titleRect below).
  // Round 21 (verdict 8084920012, point 1): the board's
  // heights at the steps, 280 and 240, stay. Without them
  // the board, never smaller as the window gets wider,
  // could only take the width a column of 62 leaves:
  // the board then grew by up to about 30 at 640 x 360,
  // but 41 to 46 of the 125 names got smaller (some from
  // 25 to 17) on 16:9 phones and folds on their side, and
  // the theme line under a short name was cut. With them
  // the board never gets smaller as the window gets
  // wider; over a stretch of widths it stands still.
  var side = math.min(h, w - trayWidth - gaps - 100);
  if (side < math.min(h, 280.0)) {
    side = math.min(math.min(h, 280.0), w - trayWidth - gaps - 96);
  }
  if (side < math.min(h, 240.0)) {
    side = math.min(math.min(h, 240.0), w - trayWidth - gaps - 62);
  }
  side = _atLeast(side.floorToDouble(), 0);
  // A board of the painting's own shape fits in the
  // same width and height the square may take: a wide
  // one may be wider than the square, using the room
  // of the name column down to its floor; a tall one
  // leaves the column more room.
  const pad = VintageLayout.matPadding;
  // With no room for a board, no empty mat either, as
  // upright: the mat's few dp go to the name (round 20;
  // issue #2 8079232870, Q4). That happens only where
  // the width left inside the margins is 311 or less: a
  // window 339 wide or less, or 373 with a 48 bar at its
  // side (VLN-24).
  final matGone = side <= 2 * pad;
  var matWidth = matGone ? 0.0 : side;
  var matHeight = matGone ? 0.0 : side;
  if (aspect != 1 && side > 2 * pad) {
    // A board of another shape takes all the height
    // there is, and a width that never gets smaller as
    // the window gets wider: the column's steps and the
    // height caps above are the square's (review of the
    // board's geometry at 4c83326, H-01). Its width
    // leaves the column 100 at most, or 96 or 62 on the
    // short screens where the square's column gives way
    // too.
    final room = w - trayWidth - gaps;
    final board = _fit(
      aspect,
      math.max(
            room - 100,
            math.max(math.min(room - 96, 311.0), math.min(room - 62, 273.0)),
          ) -
          2 * pad,
      h - 2 * pad,
    );
    matWidth = board.width + 2 * pad;
    matHeight = board.height + 2 * pad;
  }
  var columnLeft = w - trayWidth - gaps - matWidth;

  // The painting's name, whole, in the column under the
  // menu key: when the column is too narrow for it at
  // 17, the board gives way, by at most [nameBoardGive]
  // of its width. Round 13: the 56 that were kept for
  // the Restart button under the key are the name's
  // again.
  final nameColumnHeight = _atLeast(h - 8 - (48 + 12), 0);
  if (landscapeNameWidth != null && matWidth > 2 * pad) {
    // A long name may take the whole column (the mat
    // is 13 further on).
    final needed = landscapeNameWidth(nameColumnHeight);
    final deficit = needed - columnLeft;
    if (deficit > 0) {
      final boardWidth = matWidth - 2 * pad;
      final most = (boardWidth * nameBoardGive).floorToDouble();
      // Where even the board at its floor leaves the name
      // short of room with the lines under it, those
      // lines go and the name keeps its least size, what
      // reads as 17 (see [_LandscapeName]; review of the
      // board's geometry at 4c83326, H-02). The board
      // stays at its floor there: had it taken back the
      // room of those lines, it would get smaller as the
      // window got wider, where the lines come back
      // (issue #2 8080860426, point 1).
      final cut = math.min(deficit.ceilToDouble(), most);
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

  // With the board at that floor, a long name still
  // short of room at 17 even without the lines under it
  // gets the last of the room around it: the gaps on
  // each side of the mat close up from 13 to 6, and its
  // column runs from 4 under the menu key to the bottom
  // of the safe area. Only then may a name read under 17
  // (down to 14): in a window whose board cannot be
  // played or that is 35% of the screen or less by area
  // (review of 996fe3b, PR205F-04; issue #2 8064528592,
  // answers 2 and 3, and 8065008296, Q2 and Q3), and in a
  // larger window on its side whose board is over the
  // line, once the board is at its floor and the gaps
  // are closed, and there only the names of the two
  // keys `landscapes_1_10` and `landscapes_1_13` (review
  // of 83ae8f4, PR205G-01; issue #2 8075652330, answers 1
  // and 2; 8079404084, answers 1 and 2). The code does
  // not tell names apart: VLN-17 checks name by name that
  // elsewhere every name reads as 17 or more. The board
  // does not get smaller for it.
  var gapBefore = 13.0;
  var gapAfter = 13.0;
  var nameTop = 12.0;
  var nameBottom = 8.0;
  if (landscapeNameBareWidth != null &&
      matWidth > 2 * pad &&
      landscapeNameBareWidth(nameColumnHeight) > columnLeft + 0.01) {
    gapBefore = VintageLayout.landscapeNameGapTight;
    gapAfter = VintageLayout.landscapeNameGapTight;
    nameTop = 4;
    nameBottom = 0;
    columnLeft = w - trayWidth - gapBefore - gapAfter - matWidth;
  }

  final matRect = Rect.fromLTWH(
    safe.left + columnLeft + gapBefore,
    safe.top + (h - matHeight) / 2,
    matWidth,
    matHeight,
  );
  final boardRect = matGone
      ? Rect.fromLTWH(matRect.center.dx, matRect.center.dy, 0, 0)
      : matRect.deflate(VintageLayout.matPadding);

  // The menu key in the top left corner (round 13; it
  // was Back, with Restart under it): at 100% the
  // painting leaves the left 60 only.
  final backRect = Rect.fromLTWH(safe.left, safe.top, 48, 48);
  const restartRect = Rect.zero;
  // The name block is centred in the column under the
  // menu key (12 under it, 8 from the bottom).
  // Without [landscapeNameWidth], under 96 there is no
  // room for a name.
  final titleRect =
      (landscapeNameWidth == null && columnLeft < 96) || columnLeft <= 0
      ? Rect.zero
      : Rect.fromLTRB(
          safe.left,
          backRect.bottom + nameTop,
          safe.left + columnLeft,
          safe.bottom - nameBottom,
        );

  final rightLeft = safe.left + columnLeft + gapBefore + matWidth + gapAfter;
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

  // 100%: see [vintageDoneOnItsSide].
  final done = vintageDoneOnItsSide(
    size: size,
    safe: safe,
    matSize: Size(matWidth, matHeight),
    wholeAspect: wholeAspect,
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
    nameGapsClosed: gapBefore < 13,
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
    doneMatRect: done.matRect,
    storyRect: done.storyRect,
    doneBadgeCenter: done.badgeCenter,
    largeTablet: VintageLayout.isLargeTablet(size),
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
  double Function(double width)? portraitNameBareLeast,
  double? wholeAspect,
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
  final thirds = _atLeast(((inner - 12) / 3).floorToDouble(), 1);
  // Where the height holds the board back, pieces give
  // way so the board grows, but only as far as lets the
  // board reach the width: on opened folds and tablets
  // down to 80 (from up to 120), on short phones by a
  // quarter at most and never under 48 (issue #2
  // 8081170422, A and C; 8081429069). Where the board
  // already takes the width, the pieces keep their size.
  final trayRoom =
      h -
      topBar -
      (8 + 48 + 3 + _labelHeight(labelScale)) -
      8 -
      2 * g -
      12 -
      (14 + 3 + 12 + 52) -
      (w - 12) / aspect.clamp(1.0, 1.5);
  final slotCore = (thirds / 1.54).floorToDouble().clamp(48.0, 120.0);
  final leastCore = (slotCore * 0.75).ceilToDouble().clamp(48.0, 80.0);
  final fitCore = (trayRoom.floorToDouble() / 1.54).floorToDouble();
  final core = math.min(slotCore, math.max(leastCore, fitCore));
  // Round 21 (review of 64563a8, F-1; the user's choice,
  // issue #2 8084403456, widened in the chat to every
  // tablet and opened fold, not yet recorded): where the
  // piece is smaller than its third of the tray (it gave
  // way to the board, or it stopped at 120 on a tablet or
  // an opened fold), its slot closes up around it, no
  // wider than the piece with its knobs, so the tray
  // shows more pieces at once (the last one in part) and
  // they no longer sit far apart. The board and the piece
  // keep their size. Where the piece fills its third (the
  // A23 and other phones), the tray keeps three slots
  // across, as in the mock: closing up there would trim
  // a slot by 1.5 at most and show a sliver of a fourth.
  final thirdCore = (thirds / 1.54).floorToDouble();
  final slotWidth = core < thirdCore
      ? math.min(thirds, (core * 1.54).ceilToDouble())
      : thirds;
  final wellHeight = (core * 1.54).ceilToDouble() + 12;
  const navHeight = 52.0;
  final trayHeight = 14 + 3 + wellHeight + navHeight;

  var labelHeight = _labelHeight(labelScale);
  var controlsHeight = 8 + 48 + 3 + labelHeight;

  var boardSide = _atLeast(
    math
        .min(w - 12, h - topBar - controlsHeight - 8 - trayHeight - 2 * g - 12)
        .floorToDouble(),
    0,
  );
  const minGap = VintageLayout.portraitNameGap;
  var nameWidth = _atLeast(w - 88, 0);
  // The side of the name away from the menu key (the
  // left since the key went top right, 29 Dec 2026),
  // kept clear so that the name stays centred between
  // the key and the place kept clear: given to the name
  // as the very last resort (see below). The key's own
  // side always keeps 44. This sizes the board; where
  // the name is drawn is settled further down (29 Dec
  // 2026).
  var nameFarInset = 44.0;
  // A wide board of the painting's own shape is as wide
  // as the square may be and less tall: what it leaves
  // above and below is the name's room too, so the name
  // is not made smaller for room the board never takes
  // (review of 5bc1fc4, PR205B-10: 47 of the 54 `full`
  // paintings are wide). Nothing for a square or a tall
  // board, nor for a wide one held back by the height.
  double wideSlack(double side) {
    if (aspect <= 1 || side <= 0) return 0;
    final natural = _fit(
      aspect,
      math.max(side, (w - 12).floorToDouble()),
      side,
    );
    return _atLeast(side - natural.height, 0);
  }

  // The name area a board of [side] leaves: the top
  // bar, and what is left over above and below the
  // mat beyond the two least gaps and the drop.
  // The name comes down as far as it does over the
  // square board, so it stands in the same place
  // whatever the painting's shape; a wide board's room
  // only lets it grow taller. This sizes the board;
  // where the name is drawn is settled further down (29
  // Dec 2026).
  double nameAreaFor(double side) {
    final base =
        h -
        topBar -
        side -
        2 * VintageLayout.matPadding -
        controlsHeight -
        8 -
        trayHeight;
    final room = _atLeast(_atLeast(base + wideSlack(side), 0) - 2 * minGap, 0);
    final squareRoom = _atLeast(_atLeast(base, 0) - 2 * minGap, 0);
    // In a window too short even for the top bar, the
    // controls and the tray, the top bar itself is what
    // is left above the controls (review of 996fe3b,
    // PR205F-06: the name over the count badge at 360 x
    // 375 over a 48 bar).
    final squeeze = math.min(base + wideSlack(side), 0.0);
    return _atLeast(
      topBar +
          squeeze +
          room -
          math.min(VintageLayout.portraitNameDrop, squareRoom),
      0,
    );
  }

  // The painting's name is always whole: when even at
  // 17 it does not fit, the board gives way, by at most
  // [nameBoardGive] of its side.
  // With the board at that floor and the name still
  // short of room, the gaps close up (see
  // [VintageLayout.portraitNameGapTight]).
  // Run with the board already at nothing as well (a
  // split window's lower half: review of 586b21e,
  // PR205E-01), so that the gaps close up and the labels
  // make way there too.
  var tight = false;
  if (portraitNameLeast != null) {
    final least = portraitNameLeast(nameWidth);
    final floor = (boardSide * (1 - nameBoardGive)).ceilToDouble();
    while (boardSide > floor && least > nameAreaFor(boardSide) + 0.01) {
      boardSide -= 1;
    }
    tight = least > nameAreaFor(boardSide) + 0.01;
  }
  // Closed up and with no theme line, and still short
  // of room: the labels under Preview and Hint go too,
  // and their room is the name's (review of 4032c41,
  // D-01; the two keys keep their names for a screen
  // reader). The board keeps its size.
  if (tight && portraitNameBareLeast != null) {
    // With no board left, its mat and the two gaps
    // around it go too (see [matSide] below).
    final matAndGaps = boardSide > 0
        ? 2 * VintageLayout.matPadding + 2 * VintageLayout.portraitNameGapTight
        : 0.0;
    // Never more than what is left above the controls,
    // even in a window too short for the top bar.
    double tightArea(double controls) => _atLeast(
      math.max(
        topBar,
        h -
            boardSide -
            controls -
            8 -
            trayHeight +
            wideSlack(boardSide) -
            matAndGaps,
      ),
      0,
    ).clamp(0.0, _atLeast(h - controls - 8 - trayHeight, 0)).toDouble();
    if (portraitNameBareLeast(nameWidth) > tightArea(controlsHeight) + 0.01) {
      labelHeight = 0;
      // The count badge stands lower than the two keys:
      // keep it clear of the tray (review of 586b21e,
      // PR205E-11).
      controlsHeight =
          VintageLayout.badgeDiameter - 8 + VintageLayout.portraitBadgeTrayGap;
      // Still short, the name takes the place, away from
      // the key, that is kept clear for it to stay
      // centred (review of 586b21e, PR205E-01 and 02: the
      // A23's lower half a little lower, or with bold
      // text).
      if (portraitNameBareLeast(nameWidth) > tightArea(controlsHeight) + 0.01) {
        nameFarInset = 4;
        nameWidth = _atLeast(w - 44 - nameFarInset, 0);
      }
    }
  }
  // With no board left at all (a split window's lower
  // half: review of 586b21e, PR205E-01), the empty mat
  // and the gaps around it give their room to the name
  // as well: there is nothing to play. So with a short
  // name too: an empty mat of 12 then stood over the
  // row of the count badge (review of 996fe3b, noted at
  // 360 x 380 over a 48 bar).
  final matGone = boardSide <= 0;
  final gap = matGone
      ? 0.0
      : (tight ? VintageLayout.portraitNameGapTight : minGap);
  final matSide = matGone ? 0.0 : boardSide + 2 * VintageLayout.matPadding;
  // What is left over is shared by the two gaps above
  // and below the mat (a wide board's own height: see
  // [wideSlack]).
  final spareBase = h - topBar - matSide - controlsHeight - 8 - trayHeight;
  final spare = _atLeast(spareBase + wideSlack(boardSide), 0);
  // The name area: the top bar, brought down a little
  // and made taller for a long name, out of the room
  // above and below the mat only. Each of those two
  // gaps keeps at least [VintageLayout.portraitNameGap].
  // It comes down as over the square board (see
  // [nameAreaFor]). This sizes the board; where the name
  // is drawn is settled further down (29 Dec 2026).
  final room = _atLeast(spare - 2 * gap, 0);
  final drop = tight
      ? 0.0
      : math.min(
          VintageLayout.portraitNameDrop,
          _atLeast(_atLeast(spareBase, 0) - 2 * minGap, 0),
        );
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
  // What the board below is sized with: the name as it
  // stood before it came down under the menu key. The
  // board keeps that size whatever the name does next.
  final boardTaken = drop + grow;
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
      boardSide + _atLeast(room - boardTaken, 0),
    );
    matWidth = board.width + 2 * pad;
    matHeight = board.height + 2 * pad;
  }
  final spareNow = _atLeast(
    h - topBar - matHeight - controlsHeight - 8 - trayHeight,
    0,
  );
  // The name and the menu key (chat, 29 Dec 2026: the
  // name stood beside the key, too close to it). With
  // the board sized as above, the name takes only what
  // is left over around the mat beyond the two least
  // gaps; the mat stays centred in what is left, and the
  // board never shrinks for the name. In the order tried:
  // - Wholly under the key, out of what this board
  //   leaves, whatever the painting's shape: its area
  //   starts [VintageLayout.portraitNameUnderKey] down,
  //   so its text stands at least
  //   [VintageLayout.portraitNameKeyGap] below the key's
  //   drawing. Nothing stands beside it then, so it
  //   keeps [VintageLayout.portraitNameUnderKeyInset]
  //   clear on each side instead of 44, and takes no
  //   more height than it did beside the key.
  // - Beside the key, at least
  //   [VintageLayout.portraitNameKeyGap] clear of the
  //   key's drawing on each side, where its smallest size
  //   fits in the height it may take there: it gets
  //   smaller, or takes another line out of what is left
  //   over, never out of the board. What is still left
  //   brings it down a little.
  // - Otherwise beside the key as before, 44 clear on
  //   each side (4 from the key's drawing).
  var under = 0.0;
  var nameGrow = grow;
  double? nameInset;
  final underWanted = _atLeast(VintageLayout.portraitNameUnderKey - drop, 0);
  if (!tight && !matGone) {
    double leftWith(double growOf, double underOf) =>
        spareNow - drop - underOf - growOf - 2 * gap;
    final underWidth = _atLeast(
      w - 2 * VintageLayout.portraitNameUnderKeyInset,
      0,
    );
    final wantedUnder = portraitNameHeight == null
        ? topBar
        : portraitNameHeight(underWidth);
    final growUnder = (wantedUnder - topBar).clamp(0.0, grow).toDouble();
    if (underWanted > 0 && leftWith(growUnder, underWanted) >= -0.01) {
      under = underWanted;
      nameGrow = growUnder;
      nameInset = VintageLayout.portraitNameUnderKeyInset;
    } else {
      const besideInset = 40 + VintageLayout.portraitNameKeyGap;
      final besideWidth = _atLeast(w - 2 * besideInset, 0);
      final most = grow + _atLeast(leftWith(grow, 0), 0);
      final leastBeside = portraitNameLeast?.call(besideWidth);
      if (leastBeside == null || leastBeside <= topBar + most + 0.01) {
        final wantedBeside = portraitNameHeight == null
            ? topBar
            : portraitNameHeight(besideWidth);
        nameGrow = (wantedBeside - topBar).clamp(0.0, most).toDouble();
        nameInset = besideInset;
      }
      under = leftWith(nameGrow, 0).clamp(0.0, underWanted).toDouble();
    }
  }
  final nameTop = safe.top + drop + under;
  final nameBottom = nameTop + topBar + nameGrow;
  final taken = drop + under + nameGrow;
  final matRect = Rect.fromLTWH(
    safe.left + (w - matWidth) / 2,
    safe.top + topBar + taken + (spareNow - taken) / 2,
    matWidth,
    matHeight,
  );
  final boardRect = matGone
      ? Rect.fromLTWH(matRect.center.dx, matRect.center.dy, 0, 0)
      : matRect.deflate(VintageLayout.matPadding);

  // The menu key top right (chat, 29 Dec 2026: "Chỉ màn
  // dọc góc phải, màn ngang giữ nguyên", as the final
  // drawing of 22 Dec had it; until then top left). Top
  // left nothing is drawn; that place is kept clear so
  // the name stays centred between the two (44 kept
  // clear on each side). This sizes the board; where
  // the name is drawn is settled further down (29 Dec
  // 2026).
  final backRect = Rect.fromLTWH(safe.right - 40, safe.top + 6, 40, 40);
  final restartRect = Rect.fromLTWH(safe.left, safe.top + 6, 40, 40);
  // The name never reaches into the row of the controls:
  // in a window too short for the top bar, the controls
  // and the tray, its area ends where they begin (review
  // of 996fe3b, PR205F-06).
  final controlsTopNow = safe.bottom - trayHeight - 8 - controlsHeight;
  final titleRect = Rect.fromLTRB(
    safe.left + (nameInset ?? nameFarInset),
    nameTop,
    safe.right - (nameInset ?? 44),
    math.max(nameTop, math.min(nameBottom, controlsTopNow)),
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

  // 100%: see [vintageDoneUpright].
  final done = vintageDoneUpright(
    size: size,
    safe: safe,
    matSize: Size(matWidth, matHeight),
    wholeAspect: wholeAspect,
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
    doneMatRect: done.matRect,
    storyRect: done.storyRect,
    doneBadgeCenter: done.badgeCenter,
    largeTablet: VintageLayout.isLargeTablet(size),
  );
}

/// The places of the finish: see [vintageDoneUpright] and
/// [vintageDoneOnItsSide].
typedef VintageDone = ({Rect matRect, Rect storyRect, Offset badgeCenter});

/// Where everything stands once the painting is done, on
/// a screen on its side: the finished painting's mat, the
/// story and the count badge. [matSize] is the mat of
/// play. The Jigsaw and the Words screens share it.
VintageDone vintageDoneOnItsSide({
  required Size size,
  required Rect safe,
  required Size matSize,
  required double? wholeAspect,
}) {
  final w = _atLeast(safe.width, 0);
  final h = _atLeast(safe.height, 0);
  final matWidth = matSize.width;
  final matHeight = matSize.height;
  // 100%: the story takes the right, where it stood
  // beside the painting before round 12 (as wide as the
  // painting's square of p, 13 apart, centred top to
  // bottom; on a very short screen it keeps 320 of
  // height so the text stays readable). The top bar
  // leaves when the painting is done (chat, 24 Dec 2026:
  // the two icons go), so the painting has all the room
  // left of the story, up to the safe area's edges.
  // On a large tablet the story's text is 21 (chat,
  // 24 Dec 2026, 10:40 PM: "21 cho tablet lớn"), so
  // there the story runs the whole safe height: a story
  // of usual length then shows whole with its three
  // buttons. Its width, and so the painting's room,
  // stay as they were.
  const left = 60.0;
  // On an opened fold or a tablet (shortest side 600 or
  // more), never smaller than the mat was in play, as
  // long as the story keeps 360 (issue #2 8080221222,
  // change 3: the finished painting on a tablet on its
  // side as large as the board was; the story takes the
  // rest). Phones keep the even split. On a large tablet
  // a long story then scrolls at 21, as on a phone (the
  // user kept the painting large; issue #2 8080860426,
  // point 8).
  // Round 21 (verdict 8084920012, point 2): the story
  // keeps 360 first there, even where the even split
  // would have left it less (a window 600 to about 820
  // wide on its side); the painting takes the rest, up
  // to the larger of the mat in play and the even split.
  final half = _atLeast(math.min(h, ((w - left - 13) / 2).floorToDouble()), 0);
  final largeTablet = VintageLayout.isLargeTablet(size);
  final wide = size.shortestSide >= 600;
  final p = wide
      ? _atLeast(math.min(math.max(half, matWidth), w - left - 13 - 360), 0)
      : half;
  final storyInset = largeTablet
      ? 0.0
      : _atLeast((h - math.max(p, math.min(h, 320.0))) / 2, 0);
  final extra = wide
      ? 0.0
      : _atLeast(((w - left - 13 - 2 * p) / 2).floorToDouble(), 0);
  final storyRect = Rect.fromLTRB(
    safe.left + left + extra + p + 13,
    safe.top + storyInset,
    safe.right - extra,
    safe.bottom - storyInset,
  );
  // The finished painting at its own shape once it has
  // opened out (round 12: the whole painting, not the
  // board, sets the shape), as large as fits in the
  // room left of the story, in its middle.
  final whole = _wholeMat(
    matWidth - 2 * VintageLayout.matPadding,
    matHeight - 2 * VintageLayout.matPadding,
    wholeAspect,
  );
  final room = Rect.fromLTRB(
    safe.left,
    safe.top,
    _atLeast(storyRect.left - 13, safe.left),
    safe.bottom,
  );
  final doneScale = whole.width <= 0 || whole.height <= 0
      ? 0.0
      : math.min(room.width / whole.width, room.height / whole.height);
  final doneWidth = whole.width * doneScale;
  final doneHeight = whole.height * doneScale;
  final doneMatRect = Rect.fromLTWH(
    room.left + (room.width - doneWidth) / 2,
    room.top + (room.height - doneHeight) / 2,
    doneWidth,
    doneHeight,
  );
  final doneBadgeCenter = Offset(
    storyRect.right -
        VintageLayout.doneBadgeGap -
        VintageLayout.badgeDiameter / 2,
    storyRect.top +
        VintageLayout.doneBadgeGap +
        VintageLayout.badgeDiameter / 2,
  );

  return (
    matRect: doneMatRect,
    storyRect: storyRect,
    badgeCenter: doneBadgeCenter,
  );
}

/// Where everything stands once the painting is done, on
/// a screen held upright: the finished painting's mat, the
/// story and the count badge. [matSize] is the mat of
/// play. The Jigsaw and the Words screens share it.
VintageDone vintageDoneUpright({
  required Size size,
  required Rect safe,
  required Size matSize,
  required double? wholeAspect,
}) {
  final w = _atLeast(safe.width, 0);
  final h = _atLeast(safe.height, 0);
  const g = 12.0;
  final matWidth = matSize.width;
  final matHeight = matSize.height;
  // 100%: the name and its line leave the top (chat,
  // 24 Dec 2026, 10:43 AM: "tên chủ đề ở trên bỏ đi",
  // the name shows only in the story), and so does the
  // top bar (the same chat: the two icons go). The
  // painting rises to the top of the safe area, under
  // the status bar, and takes its own shape once it has
  // opened out ("làm tranh to ra mà mở rộng phần đọc
  // truyện to ra"): as wide as the screen's safe width
  // when the height allows it, and only as tall as it
  // is, so the story gets the height it leaves. The
  // story takes about 52% of the height, never under
  // 300; the painting shrinks to leave it that. On a
  // large tablet held upright ([VintageLayout.largeTablet])
  // the story took 40%, so the painting was larger
  // (chat, 24 Dec 2026, 7:28 PM: "Làm cả hai"); phones
  // and the small tablet kept 52%.
  // Round 20: on an opened fold or a tablet (shortest
  // side 600 or more) the painting is as large as the
  // mat was in play, and the story takes the rest, never
  // under 300, scrolling (issue #2 8080221222, change 4;
  // 8081170422, B and D). Where 300 is not left, the
  // story keeps 300 and the painting takes the rest.
  // Round 21: while the painting can still grow, the
  // story holds back no more than the old share (52%, or
  // 40% on a large tablet) and the rest goes to the
  // painting, so where the mat of play is small for the
  // height (a near-square window held upright, or a tall
  // painting in a tall one) the painting grows past the
  // mat and is never smaller than it was at 4c83326
  // (review of 64563a8, F-2). The share is not a cap on
  // the story: once the painting fills the width the
  // story still takes the rest and may be taller. Phones
  // keep 52% the same way.
  final largeTablet = VintageLayout.isLargeTablet(size);
  final share = (h * 0.52).roundToDouble();
  final storyMost = (h * (largeTablet ? 0.40 : 0.52)).roundToDouble();
  final storyMin = math.max(
    300.0,
    size.shortestSide >= 600 ? math.min(h - g - matHeight, storyMost) : share,
  );
  final doneTop = safe.top;
  final whole = _wholeMat(
    _atLeast(matWidth - 2 * VintageLayout.matPadding, 0),
    _atLeast(matHeight - 2 * VintageLayout.matPadding, 0),
    wholeAspect,
  );
  final scale = whole.width <= 0 || whole.height <= 0
      ? 0.0
      : math.max(
          0.0,
          math.min(w / whole.width, (h - g - storyMin) / whole.height),
        );
  final doneWidth = whole.width * scale;
  final doneHeight = whole.height * scale;
  final doneMatRect = Rect.fromLTWH(
    safe.left + (w - doneWidth) / 2,
    doneTop,
    doneWidth,
    doneHeight,
  );
  final storyTop = math.min(doneTop + doneHeight + g, safe.bottom);
  final storyRect = Rect.fromLTRB(safe.left, storyTop, safe.right, safe.bottom);
  final doneBadgeCenter = Offset(
    storyRect.right -
        VintageLayout.doneBadgeGap -
        VintageLayout.badgeDiameter / 2,
    storyRect.top +
        VintageLayout.doneBadgeGap +
        VintageLayout.badgeDiameter / 2,
  );

  return (
    matRect: doneMatRect,
    storyRect: storyRect,
    badgeCenter: doneBadgeCenter,
  );
}
