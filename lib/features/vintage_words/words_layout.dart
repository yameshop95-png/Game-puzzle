/// Where everything stands on the Words screen: the web
/// draft settled in the chat on 29 Dec 2026 (chat words,
/// not section 0), built on the Jigsaw's screen
/// (`vintage_layout.dart`).
///
/// One [WordsLayout] is worked out for a screen, and the
/// painters, the pointer machine, the screen reader's
/// layer and the widgets on top all read the same one.
///
/// It differs from the Jigsaw's where words need it:
///
/// * The board has as many places as the sentence has
///   words, in rows and columns that need not be the same
///   number ([wordsGridFor]).
/// * Upright, the name stands wholly under the menu key.
///   The pieces of the tray grow with the phone's text size
///   only while the words on the board stay easy to read.
/// * The pieces of the tray are one size, as the Jigsaw's
///   are ([WordsPieceSize]), and lower than wide. On its
///   side, a sentence with a very long word has a wider
///   tray.
///
/// The finish stands where the Jigsaw's does
/// ([vintageDoneUpright], [vintageDoneOnItsSide]).
library;

import 'dart:math' as math;
import 'dart:ui';

import '../vintage_play/vintage_layout.dart';
import 'words_type.dart';

/// What a layout is worked out for. Two equal ones have
/// the same layout, so the screen keeps the last.
class WordsScreen {
  const WordsScreen({
    required this.size,
    required this.insets,
    required this.rows,
    required this.columns,
    required this.widths,
    required this.aspect,
    required this.wholeAspect,
    required this.textScale,
    required this.labelScale,
  });

  final Size size;

  /// The device's own insets.
  final ({double left, double top, double right, double bottom}) insets;
  final int rows;
  final int columns;

  /// The width of every word of the sentence, in its own
  /// size ([WordsType.em]), in the sentence's order.
  final List<double> widths;

  /// The board's shape and the whole painting's, width
  /// over height.
  final double aspect;
  final double? wholeAspect;

  /// The phone's text size, and the chrome's (capped).
  final double textScale;
  final double labelScale;

  @override
  bool operator ==(Object other) {
    if (other is! WordsScreen ||
        other.size != size ||
        other.insets != insets ||
        other.rows != rows ||
        other.columns != columns ||
        other.aspect != aspect ||
        other.wholeAspect != wholeAspect ||
        other.textScale != textScale ||
        other.labelScale != labelScale ||
        other.widths.length != widths.length) {
      return false;
    }
    for (var i = 0; i < widths.length; i++) {
      if (other.widths[i] != widths[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    size,
    insets,
    rows,
    columns,
    aspect,
    wholeAspect,
    textScale,
    labelScale,
    Object.hashAll(widths),
  );
}

class WordsLayout implements VintageTable {
  WordsLayout._({
    required this.screen,
    required this.landscape,
    required this.bodyRect,
    required this.safeRect,
    required this.menuRect,
    required this.nameRect,
    required this.boardRect,
    required this.previewCenter,
    required this.badgeCenter,
    required this.hintCenter,
    required this.labelTop,
    required this.labelHeight,
    required this.controlWidth,
    required this.trayRect,
    required this.wellRect,
    required this.trayTop,
    required this.piece,
    required this.boardFont,
    required this.trayFont,
    required this.arrowBackRect,
    required this.arrowForwardRect,
    required this.scrollBarRect,
    required this.leadFont,
  });

  /// The gaps between two pieces of the tray: room for a
  /// knob and the blank beside it.
  static const double gapAcross = 14;
  static const double gapDown = 15;

  final WordsScreen screen;
  @override
  final bool landscape;

  Size get size => screen.size;
  int get rows => screen.rows;
  int get columns => screen.columns;

  /// The number of places: the words of the sentence.
  int get count => screen.widths.length;

  /// The screen without the device's insets, and without
  /// the margins the screen keeps clear.
  @override
  final Rect bodyRect;
  final Rect safeRect;

  /// The menu key as drawn, and the painting's name.
  final Rect menuRect;
  final Rect nameRect;

  /// The board, and the paper mat around it.
  @override
  final Rect boardRect;
  Rect get matRect => boardRect.isEmpty
      ? boardRect
      : boardRect.inflate(VintageLayout.matPadding);

  Size get cell => Size(boardRect.width / columns, boardRect.height / rows);

  final Offset previewCenter;
  final Offset badgeCenter;
  final Offset hintCenter;
  final double labelTop;
  final double labelHeight;
  final double controlWidth;

  /// The wooden tray, its frame and the bed the pieces lie
  /// in.
  @override
  final Rect trayRect;
  Rect get trayFrameRect => trayRect.deflate(7);
  @override
  final Rect wellRect;

  /// Upright, how far under the bed's top the pieces lie.
  final double trayTop;

  /// The size of a piece in the tray: one for every word of
  /// the sentence, as the Jigsaw's tray has one for every
  /// piece (chat, 30 Dec 2026).
  final Size piece;

  /// The size of the words on the board and in the tray,
  /// where a word has the room (see [boardFontOf] and
  /// [trayFontOf]).
  final double boardFont;
  final double trayFont;

  final Rect arrowBackRect;
  final Rect arrowForwardRect;
  final Rect? scrollBarRect;

  /// The size of the finished sentence at the head of the
  /// story, before the phone's text size.
  final double leadFont;

  /// The finish: where the painting's mat, the story and
  /// the count badge come to rest.
  late final VintageDone done = landscape
      ? vintageDoneOnItsSide(
          size: size,
          safe: safeRect,
          matSize: matRect.size,
          wholeAspect: screen.wholeAspect,
        )
      : vintageDoneUpright(
          size: size,
          safe: safeRect,
          matSize: matRect.size,
          wholeAspect: screen.wholeAspect,
        );

  bool get largeTablet => VintageLayout.isLargeTablet(size);

  /// The side a knob is drawn on (`vintageKnobUnit`), on
  /// the board, where a flat cell keeps it shorter, and in
  /// the tray.
  double get boardKnob =>
      math.min(math.sqrt(cell.width * cell.height), cell.shortestSide * 0.95);
  double get trayKnob => math.min(piece.height * 0.9, 62);

  /// The rect of [place] on the board.
  Rect placeRect(int place) => Rect.fromLTWH(
    boardRect.left + cell.width * (place % columns),
    boardRect.top + cell.height * (place ~/ columns),
    cell.width,
    cell.height,
  );

  /// The place that holds [at], or null off the board and
  /// on the painting left over after the last word.
  int? placeAt(Offset at) {
    if (boardRect.isEmpty || !boardRect.contains(at)) return null;
    final column = ((at.dx - boardRect.left) / cell.width).floor();
    final row = ((at.dy - boardRect.top) / cell.height).floor();
    if (row < 0 || row >= rows || column < 0 || column >= columns) return null;
    final place = row * columns + column;
    return place < count ? place : null;
  }

  /// The size a word [em] wide is set in on the board: a
  /// long word is set a little smaller, never cut.
  double boardFontOf(double em) =>
      math.min(boardFont, (cell.width - 10) / (em + WordsType.stripPad));

  /// The same in the tray, where the piece is one size and
  /// the word is set to fit it.
  double trayFontOf(double em) => math.min(
    trayFont,
    math.min(
      (piece.height - 6) / WordsType.stripTall,
      WordsPieceSize.longestIn(piece.width, em),
    ),
  );

  /// On its side, the width of one of the two columns of a
  /// tray, and the tray two such columns make.
  static double _columnIn(double trayWidth) =>
      (trayWidth - 17 - 22 - gapAcross) / 2;
  static double _trayFor(double column) => column * 2 + 17 + 22 + gapAcross;

  /// From the top of one row of pieces to the next, on its
  /// side: a finger has 48 for each at least.
  double get _rowPitch =>
      math.max(VintageLayout.touchFloor, piece.height + gapDown);

  /// Where the pieces of the tray lie, packed together from
  /// its start, for [count] of them at [scroll].
  List<Rect> slots(int count, double scroll) {
    if (landscape) {
      final left = wellRect.center.dx - gapAcross / 2 - piece.width;
      return [
        for (var index = 0; index < count; index++)
          Offset(
                left + (index % 2) * (piece.width + gapAcross),
                wellRect.top +
                    VintageLayout.arrowBand +
                    (index ~/ 2) * _rowPitch -
                    scroll,
              ) &
              piece,
      ];
    }
    return [
      for (var index = 0; index < count; index++)
        Offset(
              wellRect.left + 8 - scroll + index * (piece.width + gapAcross),
              wellRect.top + trayTop,
            ) &
            piece,
    ];
  }

  /// Where a touch counts for the piece lying at [slot]: half
  /// of the gaps beside it, and 48 at least.
  Rect touchOf(Rect slot) => Rect.fromCenter(
    center: slot.center,
    width: slot.width + gapAcross,
    height: landscape
        ? _rowPitch
        : math.max(VintageLayout.touchFloor, slot.height + gapDown),
  );

  /// The piece lying at [slot] as a screen reader finds it:
  /// the piece, 48 high at least.
  Rect nodeOf(Rect slot) => Rect.fromCenter(
    center: slot.center,
    width: slot.width,
    height: math.max(VintageLayout.touchFloor, slot.height),
  );

  /// The furthest the tray may scroll with [count] words in
  /// it.
  double maxTrayScroll(int count) {
    if (count == 0) return 0;
    if (landscape) {
      final content =
          2 * VintageLayout.arrowBand +
          ((count + 1) ~/ 2 - 1) * _rowPitch +
          piece.height;
      return math.max(0, content - wellRect.height);
    }
    final content = 8 + 4 + count * (piece.width + gapAcross);
    return math.max(0, content - wellRect.width);
  }

  /// How far a press of an arrow moves the tray: seven
  /// tenths of what is in view, as on the Jigsaw's.
  @override
  double get arrowStep => (landscape ? wellRect.height : wellRect.width) * 0.7;

  /// The touch target of an arrow drawn at [drawn]: at
  /// least 48 each way, inside the tray.
  Rect arrowTouchRect(Rect drawn) {
    final grown = Rect.fromCenter(
      center: drawn.center,
      width: math.max(drawn.width, VintageLayout.touchFloor),
      height: math.max(drawn.height, VintageLayout.touchFloor),
    );
    final down = math.min(0.0, trayRect.bottom - grown.bottom);
    return grown.shift(Offset(0, down));
  }
}

double _atLeast(double value, double floor) => value < floor ? floor : value;

/// The layout for [screen].
///
/// [nameHeight], upright, tells how tall the painting's
/// name block is at a width; [nameWidth], on its side, how
/// wide the name needs its column to be at a height. The
/// screen measures its own text.
WordsLayout wordsLayoutFor(
  WordsScreen screen, {
  required double Function(double width) nameHeight,
  required double Function(double height) nameWidth,
}) => screen.size.width > screen.size.height
    ? _onItsSide(screen, nameWidth)
    : _upright(screen, nameHeight);

/// The one size of the pieces in the tray: upright [base]
/// wide, on its side as wide as the Jigsaw's column, and
/// half of [base] high; larger on a tablet and at a large
/// text size. Where the places on the board are small, so
/// are the pieces ([share] of a place, [lowest] high at the
/// least), for a piece is to grow in the hand. Where the
/// longest word would be set small they are wider, up to
/// [cap]: as wide as a place at the most, or as wide as
/// sets it at [least], which on a very small phone is wider
/// than a place.
abstract final class WordsPieceSize {
  static const double base = 96;
  static const double share = 0.84;
  static const double least = 13;
  static const double cap = 112;
  static const double lowest = 32;

  /// What is left of a piece's width beside its strip.
  static const double edge = 8;

  /// The largest a word [em] wide can be in a piece this
  /// [wide].
  static double longestIn(double wide, double em) =>
      (wide - edge) / (em + WordsType.trayStripPad);

  /// How wide a piece is that sets a word [em] wide at [size].
  static double _wideFor(double size, double em) =>
      size * (em + WordsType.trayStripPad) + edge;

  static Size of({
    required Size cell,
    required double widest,
    required double grow,
    required double wide,
  }) => Size(
    math
        .min(
          cap * grow,
          math.max(
            math.min(wide, share * cell.width),
            math.min(
              _wideFor(least * grow, widest),
              math.max(cell.width.floorToDouble(), _wideFor(least, widest)),
            ),
          ),
        )
        .ceilToDouble(),
    (share * cell.height)
        .clamp(lowest, math.max(lowest, base / 2 * grow))
        .roundToDouble(),
  );
}

/// The numbers both ways share.
class _Common {
  _Common(this.screen, {required double side, required double end})
    : safe = Rect.fromLTRB(
        _atLeast(screen.insets.left, side),
        _atLeast(screen.insets.top, side > 10 ? 8 : 10),
        screen.size.width - _atLeast(screen.insets.right, side),
        screen.size.height - _atLeast(screen.insets.bottom, end),
      ),
      body = Rect.fromLTRB(
        screen.insets.left,
        screen.insets.top,
        _atLeast(screen.size.width - screen.insets.right, screen.insets.left),
        _atLeast(screen.size.height - screen.insets.bottom, screen.insets.top),
      ),
      tablet = screen.size.shortestSide >= 600,
      large = VintageLayout.isLargeTablet(screen.size),
      widest = screen.widths.reduce(math.max);

  final WordsScreen screen;
  final Rect safe;
  final Rect body;
  final bool tablet;
  final bool large;

  /// The widest word, in its own size.
  final double widest;

  double get w => _atLeast(safe.width, 0);
  double get h => _atLeast(safe.height, 0);
  double get text => screen.textScale;

  /// The largest a word is set, at the phone's text size.
  double get most => (large ? 27 : (tablet ? 23 : 19)) * text;

  /// The size of the words in places of [cw] x [ch]: every
  /// one of them alike, but for the few longest.
  double fontIn(double cw, double ch) => math.max(
    1,
    math.min(
      most,
      math.min(
        (ch - 5) / WordsType.stripTall,
        (cw - 10) / (widest + WordsType.stripPad) / 0.86,
      ),
    ),
  );

  /// The largest the widest word can be in a place [cw]
  /// wide.
  double longestIn(double cw) => (cw - 10) / (widest + WordsType.stripPad);
}

WordsLayout _upright(
  WordsScreen screen,
  double Function(double width) nameHeight,
) {
  final c = _Common(screen, side: 8, end: 10);
  final safe = c.safe;
  final w = c.w;
  final h = c.h;
  final text = c.text;
  const pad = VintageLayout.matPadding;
  final aspect = screen.aspect;

  // The menu key, top right, and the name wholly under it
  // (chat, 29 Dec 2026: the name stood too close to the
  // key).
  final menu = Rect.fromLTWH(safe.right - 40, safe.top, 40, 40);
  var nameTop = menu.bottom + 4;
  var nameWide = _atLeast(w - 16, 0);
  var name = nameHeight(nameWide);
  final low = h < 600;
  final navHeight = low ? 42.0 : 52.0;

  // The tray for pieces [grow] times their plain size: a
  // piece, room over it for a knob and under it for one,
  // and the row of keys.
  ({double grow, double piece, double top, double height}) trayOf(double grow) {
    final piece = (WordsPieceSize.base / 2 * grow).roundToDouble();
    final top = low ? 6.0 : 9.0;
    final knob = (math.min(piece * 0.9, 62) * 0.2).ceilToDouble();
    return (
      grow: grow,
      piece: piece,
      top: top,
      height: 17 + top + piece + knob + (low ? 5 : 8) + navHeight,
    );
  }

  final plain = c.large ? 1.6 : (c.tablet ? 1.3 : 1.0);
  final wanted = plain * text.clamp(1.0, 1.35);

  final labelHeight = (16 * screen.labelScale).ceilToDouble();
  final controls = 8 + 48 + 3 + labelHeight;
  double boardWidth(double trayHeight) => _atLeast(
    math.min(
      w - 2 * pad,
      (safe.bottom -
              (nameTop + name + 8) -
              controls -
              8 -
              10 -
              2 * pad -
              trayHeight) *
          aspect,
    ),
    0,
  );
  // The smallest word on the board, over a tray that tall.
  double smallest(double trayHeight) {
    final wide = boardWidth(trayHeight);
    final cw = wide / screen.columns;
    return math.min(c.fontIn(cw, wide / aspect / screen.rows), c.longestIn(cw));
  }

  // The words in the tray grow with the phone's text size
  // only as far as leaves those on the board easy to read.
  var least = wanted;
  while (least > plain && smallest(trayOf(least).height) < _easyToRead) {
    least = math.max(plain, least - 0.03);
  }
  // In a window too low for all that (half a screen, a very
  // small phone) the name goes beside the key, as it does on
  // the Jigsaw's screen.
  if (smallest(trayOf(least).height) < _hardToRead) {
    nameWide = _atLeast(menu.left - 8 - safe.left - 8, 0);
    nameTop = safe.top;
    name = math.max(nameHeight(nameWide), menu.height);
  }
  final tray = trayOf(least);

  final trayRect = Rect.fromLTWH(
    safe.left,
    safe.bottom - tray.height,
    w,
    tray.height,
  );
  final controlsTop = trayRect.top - 8 - controls;
  // In a window with no room for all of it, the name's
  // area ends where the controls begin.
  name = math.min(name, _atLeast(controlsTop - nameTop, 0));
  final board = boardWidth(tray.height);
  final boardTall = board / aspect;
  final top = nameTop + name + 8;
  final spare = controlsTop - top - boardTall - 2 * pad;
  final boardRect = board <= 0
      ? Rect.fromLTWH(safe.left + w / 2, math.min(top, controlsTop), 0, 0)
      : Rect.fromLTWH(
          safe.left + (w - board) / 2,
          top + spare / 2 + pad,
          board,
          boardTall,
        );

  final piece = WordsPieceSize.of(
    cell: Size(board / screen.columns, boardTall / screen.rows),
    widest: c.widest,
    grow: tray.grow,
    wide: WordsPieceSize.base * tray.grow,
  );

  final middle = safe.left + w / 2;
  final reach = w >= 480 ? 170.0 : w / 2 - 46;
  final discY = controlsTop + 8 + 24;

  final well = Rect.fromLTRB(
    trayRect.left + 8.5,
    trayRect.top + 8.5,
    trayRect.right - 8.5,
    trayRect.bottom - 8.5 - navHeight,
  );
  final keyHeight = navHeight - 14;
  final back = Rect.fromLTWH(well.left + 8, well.bottom + 6, 52, keyHeight);
  final forward = Rect.fromLTWH(
    well.right - 60,
    well.bottom + 6,
    52,
    keyHeight,
  );

  return WordsLayout._(
    screen: screen,
    landscape: false,
    bodyRect: c.body,
    safeRect: safe,
    menuRect: menu,
    nameRect: Rect.fromLTWH(safe.left + 8, nameTop, nameWide, name),
    boardRect: boardRect,
    previewCenter: Offset(middle - reach, discY),
    badgeCenter: Offset(middle, controlsTop + 8 + 32),
    hintCenter: Offset(middle + reach, discY),
    labelTop: controlsTop + 8 + 48 + 3,
    labelHeight: labelHeight,
    controlWidth: 70,
    trayRect: trayRect,
    wellRect: well,
    trayTop: tray.top + (tray.piece - piece.height) / 2,
    piece: piece,
    boardFont: c.fontIn(board / screen.columns, boardTall / screen.rows),
    trayFont: c.most / text * 0.9 * tray.grow / plain,
    arrowBackRect: back,
    arrowForwardRect: forward,
    scrollBarRect: Rect.fromLTRB(
      back.right + 12,
      back.center.dy - 3,
      math.max(back.right + 12, forward.left - 12),
      back.center.dy + 3,
    ),
    leadFont: c.large ? 26 : (c.tablet ? 23 : 20),
  );
}

/// Sizes of the smallest word on the board, as drawn: from
/// the first on it is easy to read, under the second hard.
const double _easyToRead = 14;
const double _hardToRead = 10;

WordsLayout _onItsSide(
  WordsScreen screen,
  double Function(double height) nameWidth,
) {
  final c = _Common(screen, side: 14, end: 10);
  final safe = c.safe;
  final w = c.w;
  final h = c.h;
  final text = c.text;
  const pad = VintageLayout.matPadding;
  final aspect = screen.aspect;

  final menu = Rect.fromLTWH(safe.left, safe.top, 48, 48);
  final labelHeight = (16 * screen.labelScale).ceilToDouble();
  final trayTop = 8 + 48 + 3 + labelHeight + 8;
  final trayTall = _atLeast(h - trayTop, 0);

  // The name's column, the board and the tray share the
  // width. The column is as wide as the name needs it, as
  // long as the board keeps the most of what it could be.
  final avail = _atLeast(w - 26, 0);
  final trayLeast = (w * 0.25).clamp(211.0, 340.0);
  final trayMost = c.tablet ? 400.0 : 340.0;
  final columnLeast = c.tablet ? 120.0 : 96.0;
  final tallest = _atLeast((h - 2 * pad) * aspect, 0);
  double boardMost(double column) =>
      _atLeast(math.min(tallest, avail - column - trayLeast - 2 * pad), 0);
  final alone = boardMost(columnLeast);
  final wanted = nameWidth(_atLeast(h - 8 - (48 + 12), 0));
  final column = wanted
      .clamp(
        columnLeast,
        math.max(
          columnLeast,
          avail - trayLeast - 2 * pad - alone * (1 - _nameTakes),
        ),
      )
      .toDouble();
  final widestBoard = boardMost(column);

  // The tray is as wide as the Jigsaw's. A long word makes
  // the pieces wider and the tray with them, as long as it
  // is set smaller there than on the board, and never at
  // more than a tenth of the board's width.
  final plain = c.large ? 1.25 : (c.tablet ? 1.15 : 1.0);
  final grow = plain * text.clamp(1.0, 1.35);
  final jigsaws = WordsLayout._columnIn(trayLeast);
  Size pieceAt(double board) => WordsPieceSize.of(
    cell: Size(board / screen.columns, board / aspect / screen.rows),
    widest: c.widest,
    grow: grow,
    wide: jigsaws,
  );
  final shared = avail - column - 2 * pad;
  final least = widestBoard * (1 - _trayTakes);
  // The longest word on a board that wide.
  double longestAt(double board) {
    final cw = board / screen.columns;
    return math.min(
      c.fontIn(cw, board / aspect / screen.rows),
      c.longestIn(cw),
    );
  }

  var board = widestBoard;
  var tray = trayLeast;
  while (true) {
    final left = shared - board;
    final wanted = WordsLayout._trayFor(
      pieceAt(board).width,
    ).clamp(trayLeast, trayMost).toDouble();
    tray = math.max(trayLeast, math.min(wanted, left));
    if (wanted <= left + 0.01 ||
        board <= least ||
        WordsPieceSize.longestIn(WordsLayout._columnIn(tray), c.widest) >=
            longestAt(board)) {
      break;
    }
    board = math.max(least, board - 0.5);
  }
  final fits = pieceAt(board);
  final piece = Size(
    math.min(fits.width, WordsLayout._columnIn(tray).floorToDouble()),
    fits.height,
  );

  final boardTall = board / aspect;
  final columnNow = _atLeast(avail - tray - board - 2 * pad, 0);
  final boardLeft = safe.left + columnNow + 13 + pad;
  final boardRect = board <= 0
      ? Rect.fromLTWH(boardLeft, safe.top + h / 2, 0, 0)
      : Rect.fromLTWH(
          boardLeft,
          safe.top + (h - boardTall) / 2,
          board,
          boardTall,
        );
  final trayLeft = safe.left + columnNow + 26 + board + 2 * pad;
  final trayRect = Rect.fromLTWH(trayLeft, safe.top + trayTop, tray, trayTall);
  final well = trayRect.deflate(8.5);
  final edge = math.max(37.0, tray / 2 - 118);
  final discY = safe.top + 8 + 24;
  const band = VintageLayout.arrowBand;

  return WordsLayout._(
    screen: screen,
    landscape: true,
    bodyRect: c.body,
    safeRect: safe,
    menuRect: menu,
    nameRect: Rect.fromLTRB(
      safe.left,
      menu.bottom + 12,
      safe.left + columnNow,
      _atLeast(safe.bottom - 8, menu.bottom + 12),
    ),
    boardRect: boardRect,
    previewCenter: Offset(trayLeft + edge, discY),
    badgeCenter: Offset(trayLeft + tray / 2, safe.top + 32),
    hintCenter: Offset(trayLeft + tray - edge, discY),
    labelTop: safe.top + 8 + 48 + 3,
    labelHeight: labelHeight,
    controlWidth: 70,
    trayRect: trayRect,
    wellRect: well,
    trayTop: 0,
    piece: piece,
    boardFont: c.fontIn(board / screen.columns, boardTall / screen.rows),
    trayFont: c.most / text * 0.9 * grow / plain,
    arrowBackRect: Rect.fromLTWH(well.left, well.top, well.width, band),
    arrowForwardRect: Rect.fromLTWH(
      well.left,
      well.bottom - band,
      well.width,
      band,
    ),
    scrollBarRect: null,
    leadFont: c.large ? 26 : (c.tablet ? 23 : 18),
  );
}

/// On its side, the most of its width the board gives up
/// to a tray made wider by a long word.
const double _trayTakes = 0.1;

/// On its side, the most of its width the board gives up
/// to a long name's column. Past it the name gets smaller,
/// as the Jigsaw's does.
const double _nameTakes = 0.25;
