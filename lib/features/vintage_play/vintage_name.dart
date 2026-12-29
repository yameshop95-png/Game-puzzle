/// The painting's name on the vintage play screens, on
/// its side and upright, and what goes with it: the brass
/// rule, the theme line and the count.
///
/// The Jigsaw screen (`vintage_play_screen.dart`) and the
/// Words screen (`../vintage_words/`) both show it. It was
/// part of the Jigsaw screen's own file until Words came;
/// the code moved here as it stood.
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme/vintage_palette.dart';
import 'vintage_layout.dart';
import 'vintage_text_measure.dart';

/// The name block of the landscape left column: the
/// painting's name (large serif), a small brass rule
/// with a diamond, the theme in spaced capitals and
/// the number of pieces.
///
/// The name starts at 25. A long name wraps; it only
/// shrinks (not under what reads as 17) when a word is
/// too wide or it needs more than three lines. When the
/// column is too short for it at 17, it shrinks to its
/// least size ([_nameLeast]: what reads as 17 at every
/// text size, 12.6 at 1.35, 20 at 0.85), the board
/// having given way first. With the board as small as it may
/// be, the rule, theme and pieces under the name go
/// and the name takes the whole column; a word too
/// wide for it breaks inside itself rather than the
/// name reading under 17 (review of 5262fa3,
/// PR205C-01). Short of room even so, the gaps around
/// the mat close up (review of 996fe3b, PR205F-04); only
/// then does the name get smaller, down to what reads as
/// 14 ([_nameLast]).
/// The smallest size the painting's name takes on the
/// play screen before the board gives way for it: 17
/// as it reads at the usual text size. At a larger text
/// size a long name gets smaller than 17 times that
/// size, down to what reads as 17 ("Nếu v thì cho cỡ
/// chữ nhỏ đi nhé", chat, 24 Dec 2026): the board then
/// keeps nearly the size it has at the usual text size.
/// So at a large text size such a name does not grow
/// with the phone's text size, against the rule that
/// text does; a short name with room to spare still
/// does. At a text size below 1 it is larger than 17,
/// so that it still reads as 17 (20 at 0.85; review of
/// 586b21e, PR205E-05; issue #2 8058922266, answer 4:
/// the user's answer in the main chat, 25 Dec 2026,
/// 5:40 PM). The story panel keeps its own rule.
double _nameLeast(TextScaler scaler) => _readingAs(17, scaler);

/// The size at which a name of the play screen reads as
/// [seen] at the phone's text size.
double _readingAs(double seen, TextScaler scaler) {
  final drawn = scaler.scale(seen);
  return drawn <= 0 ? seen : seen * seen / drawn;
}

/// The very last size of the name on its side, when it
/// is short of room even at what reads as 17 with the
/// lines under it gone, the board as small as it may be
/// and the gaps around the mat closed up: what reads as
/// 14, at every text size (issue #2 8064528592, answer
/// 3, and 8065008296, Q3: the user's answers, 25 Dec
/// 2026, 10:00 and 10:44 PM). It was 12 at the size
/// itself, which read as 16.2 at 1.35, so that a name
/// was cut there rather than drawn smaller. The user
/// keeps names under 17 to the windows spared by VLN-17
/// (those whose board cannot be played, or that take
/// 35% of the screen or less by area, the phone's bars
/// left out), where any name may read as 14, and to larger
/// windows on their side where the board is already at
/// four tenths and the gaps closed, for the names of
/// landscapes_1_10 and landscapes_1_13 only (review of
/// 83ae8f4, PR205G-01; issue #2 8075652330, answers 1
/// and 2; 8079404084, points 1 and 2). This floor is not
/// tied to those two names: nothing here tells a spared
/// window from a larger one, and tied to the names it
/// would cut every other name in a spared window. The
/// tests hold the rule by name instead: VLN-17 and VLN-25
/// show that in every larger window they measure, no
/// other name needs it, and a name that would turns
/// VLN-17 red.
double _nameLast(TextScaler scaler) => _readingAs(14, scaler);

class VintageLandscapeName extends StatelessWidget {
  const VintageLandscapeName({
    super.key,
    required this.palette,
    required this.title,
    required this.theme,
    required this.pieces,
    this.atFloor = false,
    this.unit = 'pieces',
    this.largest = 25,
    this.themeWhole = false,
  });

  final VintagePalette palette;
  final String title;
  final String theme;
  final int pieces;

  /// What [pieces] counts ("pieces", or the Words
  /// screen's "words").
  final String unit;

  /// The size the name starts at, where it has the room.
  final double largest;

  /// Whether the theme's line gets smaller where the column
  /// is too narrow for it, as the count's line does, and is
  /// never cut short. The Words screen asks for it.
  final bool themeWhole;

  /// Whether the board is at its floor for this name and
  /// the gaps around the mat have closed up
  /// ([VintageLayout.nameGapsClosed]): the name then keeps
  /// its least size, even where the closed gaps leave room
  /// for it to draw larger (review of the board's geometry
  /// at 4c83326, H-02).
  final bool atFloor;

  /// The name's style; [bare] is the last resort of a
  /// name short of room, without the lines under it:
  /// its lines close up too.
  static TextStyle _style(double size, {bool bare = false}) => TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: bare ? 1.0 : 1.12,
  );

  TextStyle _titleStyle(double size, {bool bare = false}) =>
      _style(size, bare: bare).copyWith(color: palette.ink);

  /// The theme under the name ("LANDSCAPES"), at [size].
  static TextStyle _themeStyle(double size) => TextStyle(
    fontSize: size,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: size * 0.16,
  );

  /// Its size where it has the room.
  static const double _themeSize = 12;

  /// The width [theme]'s line takes at its full size.
  static double themeWidth(
    String theme,
    TextScaler scaler, {
    TextStyle base = const TextStyle(),
    bool bold = false,
  }) => VintageTextMeasure.of(
    theme.toUpperCase(),
    VintageTextMeasure.drawn(base, _themeStyle(_themeSize), bold: bold),
    scaler: scaler,
    maxLines: 1,
  ).width;

  /// The count under the theme ("36 PIECES"), at [size].
  static TextStyle _countStyle(double size) =>
      TextStyle(fontSize: size, height: 1.3);

  /// Its size where it has the room.
  static const double _countSize = 13;

  /// What goes under the name: gap 8, rule 5, gap 8,
  /// theme and pieces (about 36 at scale 1).
  static double _below(TextScaler scaler) =>
      8 + 5 + 8 + scaler.scale(12) * 1.3 + 3 + scaler.scale(13) * 1.3;

  /// The smallest width at which [title], at its least
  /// size ([_nameLeast]: 17 at the usual text size),
  /// fits a name column [height] tall: every word on a
  /// line of its own at most, and all the lines above
  /// what goes under the name. 400 when no width up to
  /// it does.
  /// The layout widens the column (the board giving
  /// way) when it is narrower than this.
  static double neededWidth(
    String title,
    TextScaler scaler,
    double height, {
    TextStyle base = const TextStyle(),
    bool bold = false,
    bool bare = false,
  }) {
    const most = 400.0;
    // Measured as drawn: on the screen's own text style,
    // in bold where the phone asks for bold text. With
    // [bare], the name alone, its lines closed up, as it
    // is drawn when the lines under it have gone.
    final style = VintageTextMeasure.drawn(
      base,
      _style(_nameLeast(scaler), bare: bare),
      bold: bold,
    );
    final room = bare ? height : height - _below(scaler);
    var word = 0.0;
    for (final part in VintageTextMeasure.unbreakable(title)) {
      final m = VintageTextMeasure.of(part, style, scaler: scaler, maxLines: 1);
      if (m.width > word) word = m.width;
    }
    bool fits(double width) =>
        VintageTextMeasure.of(
          title,
          style,
          scaler: scaler,
          maxWidth: width,
          textAlign: TextAlign.center,
        ).height <=
        room;
    var lo = (word + 1).ceilToDouble();
    if (lo >= most) return most;
    if (fits(lo)) return lo;
    if (!fits(most)) return most;
    var hi = most;
    while (hi - lo > 1) {
      final mid = ((lo + hi) / 2).floorToDouble();
      if (fits(mid)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return hi;
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // The name is measured on the style it is drawn
    // with: the screen's own, under the name's.
    final base = DefaultTextStyle.of(context).style;
    final bold = MediaQuery.boldTextOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final column = constraints.maxWidth;
        final room = constraints.maxHeight - _below(scaler);

        // Measured once for each size and width: the
        // column is built again on every frame of the
        // finish.
        // The pieces a line never breaks inside: words, and
        // the parts of a word on each side of an em dash
        // ([VintageTextMeasure.unbreakable]). Which of the
        // two widths the name takes is still chosen on
        // whole words, as before, so that no name is drawn
        // smaller for it (PR205C-09).
        final parts = VintageTextMeasure.unbreakable(title);
        final words = <String>[
          for (final word in title.split(RegExp(r'\s+')))
            if (word.isNotEmpty) word,
        ];
        var bare = false;
        ({double height, bool wordsFit, int lines}) measureAt(
          double size,
          double width, {
          bool wholeWords = false,
        }) {
          final whole = VintageTextMeasure.of(
            title,
            VintageTextMeasure.drawn(
              base,
              _titleStyle(size, bare: bare),
              bold: bold,
            ),
            scaler: scaler,
            maxWidth: width,
            textAlign: TextAlign.center,
          );
          var wordsFit = true;
          for (final word in wholeWords ? words : parts) {
            final single = VintageTextMeasure.of(
              word,
              VintageTextMeasure.drawn(base, _titleStyle(size), bold: bold),
              scaler: scaler,
              maxLines: 1,
            );
            // A word as wide as the column to the pixel
            // would still be broken by rounding: keep one
            // pixel clear.
            if (single.width > width - 1) {
              wordsFit = false;
              break;
            }
          }
          return (height: whole.height, wordsFit: wordsFit, lines: whole.lines);
        }

        // 140 on a phone, as in the mock; a wide column
        // (tablet) lets the name breathe. A name that
        // does not fit there at 17 takes the whole
        // column, before the board gives way for it.
        final preferred = (column - 40 > 140 ? column - 40 : 140.0).clamp(
          0.0,
          column,
        );
        // Tried at 17 itself, not at the least size: at a
        // large text size the least size is under 17
        // ([_nameLeast]), and a name that fits the narrow
        // width only there would be drawn under 17 with the
        // column's room left unused (review of 5bc1fc4,
        // PR205B-05).
        final least = _nameLeast(scaler);
        // At a text size below 1 the least size is over 17.
        final top = max(17.0, least);
        final atPreferred = measureAt(top, preferred, wholeWords: true);
        final width = atPreferred.wordsFit && atPreferred.height <= room
            ? preferred
            : column;
        ({double height, bool wordsFit, int lines}) measure(double size) =>
            measureAt(size, width);

        ({double size, ({double height, bool wordsFit, int lines}) m}) fitIn(
          double room, {
          required double largest,
        }) {
          var size = largest;
          var m = measure(size);
          while ((!m.wordsFit || m.lines > 3) && size > top + 0.001) {
            size = max(top, size - 1);
            m = measure(size);
          }
          // Smaller, to fit the room, down to its least
          // size; the board has given way for that.
          while ((m.height > room || !m.wordsFit) && size > least + 0.001) {
            size = max(least, size - 1);
            m = measure(size);
          }
          return (size: size, m: m);
        }

        var (:size, :m) = fitIn(room, largest: atFloor ? least : largest);
        // With the board as small as it may be and the
        // name still short of room at its least size, the
        // rule, theme and pieces under it go, and the name
        // takes the whole column (review of 5262fa3,
        // PR205C-01; issue #2 8052005632, item 2, option
        // (a): the user's answer in the main chat, 25 Dec
        // 2026, 12:19 PM). A word still too wide for the
        // column at the least size then breaks inside
        // itself: the name does not read under 17 and is
        // not cut (in a split window the column can be
        // under 100 wide, the board being as small as it
        // may be). Only a name too tall even so gets
        // smaller still, down to what reads as 14
        // ([_nameLast]): that happens only where the board
        // cannot be played, the window is 35% of the
        // screen or less by area, or, in a larger window,
        // for the
        // two names of landscapes_1_10 and landscapes_1_13
        // with the board already at its floor and the gaps
        // closed (issue #2 8075652330, answers 1 and 2;
        // 8079404084; doc 17.14 to 17.16, VLN-17 and
        // VLN-25). Why the floor is not tied to the names:
        // see [_nameLast].
        // The name then keeps its least size: the board is
        // at its floor for it, so it does not draw larger
        // into the room the lines leave (review of the
        // board's geometry at 4c83326, H-02: at 568 x 320
        // and text size 1.35 two names read as 20.3 with
        // the board at its floor).
        if (m.height > room || !m.wordsFit) {
          bare = true;
          (:size, :m) = fitIn(constraints.maxHeight, largest: least);
        }
        final last = min(_nameLast(scaler), least);
        final roomNow = bare ? constraints.maxHeight : room;
        while (m.height > roomNow && size > last + 0.001) {
          size = max(last, size - 1);
          m = measure(size);
        }

        return Center(
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      key: const ValueKey('vintage-landscape-name'),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.fade,
                      style: _titleStyle(size, bare: bare),
                    ),
                  ),
                ),
                if (!bare) ...[
                  const SizedBox(height: 8),
                  const VintageOrnament(),
                  const SizedBox(height: 8),
                  Text(
                    theme.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    strutStyle: themeWhole
                        ? StrutStyle.fromTextStyle(
                            base.merge(_themeStyle(_themeSize)),
                            forceStrutHeight: true,
                          )
                        : null,
                    style: _themeStyle(
                      themeWhole
                          ? VintageTextMeasure.sizeOnOneLine(
                              theme.toUpperCase(),
                              _themeStyle,
                              largest: _themeSize,
                              maxWidth: width,
                              scaler: scaler,
                              base: base,
                              bold: bold,
                            )
                          : _themeSize,
                    ).copyWith(color: palette.sub),
                  ),
                  const SizedBox(height: 3),
                  // In capitals, as the line at the head of the
                  // finished story is (chat, 29 Dec 2026); a
                  // screen reader is given the words, so it
                  // reads them as words and does not spell
                  // them out. Smaller only where it would not
                  // otherwise keep to its one line: on a 568 x
                  // 320 phone the column can be as narrow as
                  // 62, and at the larger text sizes only the
                  // number showed for many paintings.
                  Text(
                    '$pieces ${unit.toUpperCase()}',
                    key: const ValueKey('vintage-landscape-count'),
                    semanticsLabel: '$pieces $unit',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    // As tall as at 13 however small it is
                    // drawn, so the name above keeps its place.
                    strutStyle: StrutStyle.fromTextStyle(
                      base.merge(_countStyle(_countSize)),
                      forceStrutHeight: true,
                    ),
                    style: _countStyle(
                      VintageTextMeasure.sizeOnOneLine(
                        '$pieces ${unit.toUpperCase()}',
                        _countStyle,
                        largest: _countSize,
                        maxWidth: width,
                        scaler: scaler,
                        base: base,
                        bold: bold,
                      ),
                    ).copyWith(color: palette.sub),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A short brass rule with a diamond in the middle.
class VintageOrnament extends StatelessWidget {
  const VintageOrnament({super.key});

  @override
  Widget build(BuildContext context) {
    final line = VintagePalette.brass.withValues(alpha: 0.7);
    return ExcludeSemantics(
      child: SizedBox(
        width: 70,
        height: 5,
        child: Row(
          children: [
            Expanded(child: Container(height: 1, color: line)),
            const SizedBox(width: 6),
            Transform.rotate(
              angle: pi / 4,
              child: Container(
                width: 5,
                height: 5,
                color: VintagePalette.brass,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(child: Container(height: 1, color: line)),
          ],
        ),
      ),
    );
  }
}

/// The portrait top bar's middle: the painting's name,
/// whole on as many lines as it needs, and "THEME · N
/// PIECES" under it. On the smallest screens, with the
/// board as small as it may be, the theme line goes so
/// that the whole name shows (review of 5262fa3,
/// PR205C-01).
class VintagePortraitName extends StatelessWidget {
  const VintagePortraitName({
    super.key,
    required this.palette,
    required this.title,
    required this.theme,
    required this.pieces,
    this.unit = 'pieces',
    this.largest = 21,
  });

  final VintagePalette palette;
  final String title;
  final String theme;
  final int pieces;

  /// What [pieces] counts ("pieces", or the Words
  /// screen's "words").
  final String unit;

  /// The size the name starts at, where it has the room.
  final double largest;

  /// The sizes the name may take, largest first: a
  /// long name first goes onto more lines at the
  /// mock's size, and only gets smaller when the room
  /// above the board runs out; at a large text size,
  /// down to what reads as 17 ([_nameLeast]).
  static List<double> _sizesFor(TextScaler scaler, {double largest = 21}) {
    final least = _nameLeast(scaler);
    return <double>[
      for (var size = largest; size > 21.01; size -= 2)
        if (size > least + 0.01) size,
      for (final size in const <double>[21, 19, 17])
        if (size > least + 0.01) size,
      for (var size = 15.0; size > least + 0.01; size -= 2) size,
      least,
    ];
  }

  /// Room kept above and below the two lines of text,
  /// when there is room for it.
  static const double _top = 7;
  static const double _bottom = 6;
  static const double _gap = 3;

  static String kickerFor(String theme, int pieces, {String unit = 'pieces'}) =>
      '${theme.toUpperCase()} \u00B7 $pieces ${unit.toUpperCase()}';

  /// The name's style; [bare] is the last resort of a
  /// name short of room, without its theme line: its
  /// lines close up too.
  static TextStyle _titleStyle(double size, {bool bare = false}) => TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: bare ? 1.0 : 1.1,
  );

  static const TextStyle _kickerStyle = TextStyle(
    fontSize: 11,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.76,
  );

  /// Measured once for each text, size and width: the
  /// layout asks on every build, which is every frame
  /// while the tray scrolls or the finish plays.
  static double _textHeight(
    String text,
    TextStyle style,
    double width,
    TextScaler scaler, {
    int? maxLines,
  }) => VintageTextMeasure.of(
    text,
    style,
    scaler: scaler,
    maxWidth: width,
    textAlign: TextAlign.center,
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '\u2026',
  ).height;

  /// How tall the name and the line under it are at
  /// [size], the name on as many lines as it needs (or
  /// at most [maxLines]). With [bare], the name alone,
  /// its lines closed up: the last resort of a name
  /// short of room (see [_titleStyle]).
  static double _blockHeight({
    required String title,
    required String kicker,
    required double width,
    required TextStyle base,
    required bool bold,
    required TextScaler scaler,
    required double size,
    int? maxLines,
    bool bare = false,
  }) =>
      _textHeight(
        title,
        VintageTextMeasure.drawn(
          base,
          _titleStyle(size, bare: bare),
          bold: bold,
        ),
        width,
        scaler,
        maxLines: maxLines,
      ) +
      (bare
          ? 0
          : _gap +
                _textHeight(
                  kicker,
                  VintageTextMeasure.drawn(base, _kickerStyle, bold: bold),
                  width,
                  scaler,
                  maxLines: 1,
                ));

  /// Whether a word of [title] (a piece a line never
  /// breaks inside) is wider than the line at [size],
  /// so that it would be broken in the middle. One
  /// layout, every piece on a line of its own, gives
  /// the widest; a word as wide as the line to the
  /// pixel would still be broken by rounding, so one is
  /// kept clear, as on its side.
  static bool _breaksAWord({
    required String title,
    required double width,
    required TextStyle base,
    required bool bold,
    required TextScaler scaler,
    required double size,
  }) =>
      VintageTextMeasure.of(
        VintageTextMeasure.unbreakable(title).join('\n'),
        VintageTextMeasure.drawn(base, _titleStyle(size), bold: bold),
        scaler: scaler,
      ).width >
      width - 1;

  /// The height the name area would like at [width]:
  /// the whole name at the mock's size, with its room
  /// above and below.
  static double areaHeight({
    required String title,
    required String kicker,
    required double width,
    required TextStyle base,
    required TextScaler scaler,
    bool bold = false,
  }) {
    if (width <= 0) return 0;
    return _top +
        _blockHeight(
          title: title,
          kicker: kicker,
          width: width,
          base: base,
          bold: bold,
          scaler: scaler,
          size: 21,
        ) +
        _bottom;
  }

  /// The height the name area needs at the least: the
  /// whole name at its least size (17 as drawn, at any
  /// text size) and the line under it (the room
  /// below may go: the name is still whole without
  /// it). The layout lets the board give way when the
  /// room above it is less. With [bare], the name
  /// alone, without the theme line: the layout asks
  /// this to decide whether the labels under Preview
  /// and Hint must make way too.
  static double leastHeight({
    required String title,
    required String kicker,
    required double width,
    required TextStyle base,
    required TextScaler scaler,
    bool bold = false,
    bool bare = false,
  }) {
    if (width <= 0) return 0;
    return _blockHeight(
      title: title,
      kicker: kicker,
      width: width,
      base: base,
      bold: bold,
      scaler: scaler,
      size: _sizesFor(scaler).last,
      bare: bare,
    );
  }

  /// The height of a name area that keeps the name to one
  /// line: at the largest size, from [largest] down to its
  /// least, at which it does. A name too long for one line
  /// even at its least size takes the lines it needs there.
  /// The Words screen, whose name stands on its own under
  /// the menu key, asks this.
  static double oneLineHeight({
    required String title,
    required String kicker,
    required double width,
    required TextStyle base,
    required TextScaler scaler,
    bool bold = false,
    double largest = 21,
  }) {
    if (width <= 0) return 0;
    final sizes = _sizesFor(scaler, largest: largest);
    var size = sizes.last;
    for (final candidate in sizes) {
      final drawn = VintageTextMeasure.of(
        title,
        VintageTextMeasure.drawn(base, _titleStyle(candidate), bold: bold),
        scaler: scaler,
        maxWidth: width,
        textAlign: TextAlign.center,
      );
      if (drawn.lines <= 1) {
        size = candidate;
        break;
      }
    }
    return _blockHeight(
          title: title,
          kicker: kicker,
          width: width,
          base: base,
          bold: bold,
          scaler: scaler,
          size: size,
        ) +
        _bottom;
  }

  @override
  Widget build(BuildContext context) {
    final kicker = kickerFor(theme, pieces, unit: unit);
    return LayoutBuilder(
      builder: (context, box) {
        final base = DefaultTextStyle.of(context).style;
        final bold = MediaQuery.boldTextOf(context);
        final scaler = MediaQuery.textScalerOf(context);
        final width = box.maxWidth;
        final room = box.maxHeight;
        // The largest size at which the whole name fits;
        // failing that, the smallest size, cut after the
        // lines that fit (only for a name too long for
        // any room the screen has).
        final sizes = _sizesFor(scaler, largest: largest);
        var size = sizes.last;
        int? maxLines;
        var block = 0.0;
        var fits = false;
        // A size at which a word is wider than the line
        // would break it in the middle, and so take fewer
        // lines than it should: the next size down is
        // tried first, down to the least size. Where the
        // name stands beside the menu key its line is 16
        // narrower than it was (52 in from each side, not
        // 44), and at the larger text sizes a long word
        // was broken there (an independent review of this
        // change, 29 Dec 2026). The board is sized as before:
        // only the size the name is drawn at changes.
        bool breaks(double candidate) =>
            candidate > sizes.last + 0.001 &&
            _breaksAWord(
              title: title,
              width: width,
              base: base,
              bold: bold,
              scaler: scaler,
              size: candidate,
            );
        for (final candidate in sizes) {
          if (breaks(candidate)) continue;
          block = _blockHeight(
            title: title,
            kicker: kicker,
            width: width,
            base: base,
            bold: bold,
            scaler: scaler,
            size: candidate,
          );
          if (block <= room - _bottom + 0.01) {
            size = candidate;
            fits = true;
            break;
          }
        }
        // Short of that, the whole name at its least size
        // with the line under it may take the room kept
        // below it ([leastHeight]: what the board gives
        // way for).
        if (!fits) {
          final least = _blockHeight(
            title: title,
            kicker: kicker,
            width: width,
            base: base,
            bold: bold,
            scaler: scaler,
            size: sizes.last,
          );
          if (least <= room + 0.01) {
            size = sizes.last;
            block = least;
            fits = true;
          }
        }
        // Still short at the least size, with the board as
        // small as it may be: the theme line goes, and so
        // does the room kept above and below, so that the
        // whole name shows (review of 5262fa3, PR205C-01;
        // issue #2 8052005632, item 2, option (a): the
        // user's answer in the main chat, 25 Dec 2026,
        // 12:19 PM). Still short even so, the labels
        // under Preview and Hint go too (see
        // [vintageLayoutFor]'s portraitNameBareLeast).
        var bare = false;
        if (!fits) {
          bare = true;
          for (final candidate in sizes) {
            if (breaks(candidate)) continue;
            block = _blockHeight(
              title: title,
              kicker: kicker,
              width: width,
              base: base,
              bold: bold,
              scaler: scaler,
              size: candidate,
              bare: true,
            );
            if (block <= room + 0.01) {
              size = candidate;
              fits = true;
              break;
            }
          }
        }
        if (!fits) {
          maxLines = 1;
          for (var lines = 2; lines < 12; lines++) {
            final tall = _blockHeight(
              title: title,
              kicker: kicker,
              width: width,
              base: base,
              bold: bold,
              scaler: scaler,
              size: size,
              maxLines: lines,
              bare: bare,
            );
            if (tall > room + 0.01) break;
            maxLines = lines;
          }
          block = _blockHeight(
            title: title,
            kicker: kicker,
            width: width,
            base: base,
            bold: bold,
            scaler: scaler,
            size: size,
            maxLines: maxLines,
            bare: bare,
          );
        }
        final top = ((room - block) / 2).clamp(0.0, _top).toDouble();
        return Padding(
          padding: EdgeInsets.only(top: top),
          child: Align(
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    key: const ValueKey('vintage-portrait-name'),
                    maxLines: maxLines,
                    overflow: maxLines == null
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: _titleStyle(
                      size,
                      bare: bare,
                    ).copyWith(color: palette.ink),
                  ),
                ),
                if (!bare) ...[
                  const SizedBox(height: _gap),
                  Text(
                    kicker,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: _kickerStyle.copyWith(color: palette.sub),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
