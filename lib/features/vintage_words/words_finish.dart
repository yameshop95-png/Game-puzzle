/// The finish of a Words game: the words leave the
/// painting, one after another as they are read, and
/// become the opening line of its story.
///
/// It runs inside the Jigsaw's finish, on its clock: the
/// board moves to its place (0 to 500 ms), the painting
/// opens out (550 to 1150), the story comes in. The first
/// word leaves at 330.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import '../../theme/vintage_palette.dart';
import '../../theme/vintage_words_palette.dart';
import '../vintage_play/vintage_board_painter.dart';
import '../vintage_play/vintage_layout.dart';
import 'words_art.dart';
import 'words_layout.dart';
import 'words_type.dart';

/// When each word leaves the painting and when it is home
/// in the story.
class WordsFlight {
  WordsFlight(this.count);

  /// The words of the sentence.
  final int count;

  static const double firstMs = 330;
  static const double flyMs = 480;

  /// A word's strip goes on fading after it has landed; the
  /// line of the story takes the word over when it is gone.
  static const double homeAt = 1.25;

  /// How high a word's way bends.
  static const double arc = 12;

  /// Where the time on the finish's clock is.
  double ms = 0;

  /// The words that are home, from the first: the line of
  /// the story shows as many.
  final ValueNotifier<int> home = ValueNotifier<int>(0);

  /// Where each word stands in the line of the story, on
  /// the screen; null until it is laid out.
  List<WordsLanding>? landings;

  bool _over = false;

  /// Every word is home.
  bool get over => _over;

  double _start(int word) =>
      firstMs + word * math.min(46.0, 760 / math.max(1, count));

  /// How far [word] is on its way: under 0 while it is on
  /// the painting, 1 when it has landed, [homeAt] when the
  /// line has taken it over.
  double at(int word) {
    if (_over) return homeAt;
    return landings == null ? -1 : (ms - _start(word)) / flyMs;
  }

  void advanceTo(double now) {
    if (_over) return;
    ms = now;
    var landed = 0;
    while (landed < count && at(landed) >= homeAt) {
      landed++;
    }
    home.value = landed;
    if (landed == count) _over = true;
  }

  /// Every word is in the line at once: the story was
  /// moved or skipped, the screen turned, or nothing is to
  /// move.
  void land() {
    _over = true;
    home.value = count;
  }

  void dispose() => home.dispose();
}

/// Where a word stands in the story's opening line.
class WordsLanding {
  const WordsLanding({
    required this.centre,
    required this.font,
    required this.baseline,
    required this.covered,
  });

  final Offset centre;

  /// Its size there, and how far under [centre] its letters
  /// stand.
  final double font;
  final double baseline;

  /// It lies under the edge of what the story shows: the
  /// word fades out on its way.
  final bool covered;
}

/// The sentence at the head of the story, word by word,
/// with a short brass rule under it. A word shows once it
/// is home ([home] counts them from the first); its place
/// is kept for it from the start, so nothing moves when it
/// lands.
class WordsLead extends StatelessWidget {
  const WordsLead({
    super.key,
    required this.words,
    required this.wordKeys,
    required this.home,
    required this.type,
    required this.size,
    required this.palette,
  });

  final List<String> words;

  /// One key a word, for the finish to ask where it is.
  final List<GlobalKey> wordKeys;
  final ValueListenable<int> home;
  final WordsType type;

  /// The size of the words, before the phone's text size.
  final double size;
  final VintagePalette palette;

  static const double lineHeight = 1.36;

  @override
  Widget build(BuildContext context) {
    final drawn = MediaQuery.textScalerOf(context).scale(size);
    // The gap a space makes between two words.
    final space = (type.em('a a') - type.em('aa')) * drawn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 2),
        // Read out as the sentence it is.
        Semantics(
          label: words.join(' '),
          excludeSemantics: true,
          child: ValueListenableBuilder<int>(
            valueListenable: home,
            builder: (context, landed, _) => Wrap(
              key: const ValueKey('words-lead'),
              spacing: space,
              children: [
                for (var i = 0; i < words.length; i++)
                  Text(
                    words[i],
                    key: wordKeys[i],
                    textScaler: TextScaler.noScaling,
                    style: type
                        .style(
                          drawn,
                          i < landed
                              ? palette.ink
                              : palette.ink.withValues(alpha: 0),
                        )
                        .copyWith(height: lineHeight),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 11),
        const ColoredBox(
          color: VintagePalette.brass,
          child: SizedBox(width: 26, height: 1),
        ),
      ],
    );
  }
}

/// Where the board of play lies while its sheet of paper
/// goes to its place at the finish and opens out: as large
/// as fits the painting on [sheet] now, in its middle. The
/// words still on it stay on the painting, whatever shape
/// it takes.
Rect wordsBoardNow(VintageSheet sheet) {
  final mat = sheet.matOnScreen;
  final play = sheet.matRect.width;
  final board = sheet.boardSize;
  if (play <= 0 || board.isEmpty) return mat;
  final inside = mat.deflate(
    VintageLayout.matPadding * sheet.matNow.width / play,
  );
  final fitted = applyBoxFit(BoxFit.contain, board, inside.size).destination;
  return Rect.fromCenter(
    center: inside.center,
    width: fitted.width,
    height: fitted.height,
  );
}

/// Paints the words at the finish: those still on the
/// painting on their strips, and those on their way.
class WordsFlightPainter extends CustomPainter {
  WordsFlightPainter({
    required this.art,
    required this.layout,
    required this.boardNow,
    required this.words,
    required this.flight,
    required this.ms,
    required this.aloft,
  });

  final WordsArt art;
  final WordsLayout layout;

  /// Where the board is in this frame: see
  /// [wordsBoardNow].
  final Rect boardNow;
  final List<String> words;
  final WordsFlight flight;

  /// The finish's clock, to tell one frame from another.
  final double ms;

  /// The places whose pieces are still on their way to
  /// them: those carry their own word.
  final Set<int> aloft;

  @override
  void paint(Canvas canvas, Size size) {
    final board = layout.boardRect;
    if (board.isEmpty || flight.over) return;
    final k = boardNow.width / board.width;
    // Those on their way pass over those still lying.
    for (final flying in const [false, true]) {
      for (var i = 0; i < words.length; i++) {
        if (aloft.contains(i)) continue;
        final at = flight.at(i);
        final landings = flight.landings;
        final left = at >= 0 && landings != null;
        if (left != flying || at >= WordsFlight.homeAt) continue;
        final word = words[i];
        final place = layout.placeRect(i).center;
        final from = boardNow.topLeft + (place - board.topLeft) * k;
        final font = layout.boardFontOf(art.em(word)) * k;
        if (left) {
          _paintFlying(canvas, word, from, font, landings[i], at);
        } else {
          art.paintLabel(canvas, word, from, font);
        }
      }
    }
  }

  void _paintFlying(
    Canvas canvas,
    String word,
    Offset from,
    double fromFont,
    WordsLanding to,
    double at,
  ) {
    double mix(double a, double b, double t) => a + (b - a) * t;
    double part(double from, double to, double value) =>
        ((value - from) / (to - from)).clamp(0.0, 1.0);
    final t = at.clamp(0.0, 1.0);
    final e = Curves.easeInOutCubic.transform(t);
    final font = mix(fromFont, to.font, e);
    final centre =
        Offset.lerp(from, to.centre, e)! -
        Offset(0, math.sin(math.pi * t) * WordsFlight.arc);
    // The strip goes once the word is all but there; the
    // ink turns to the story's as it does.
    final seen = to.covered ? 1 - e : 1.0;
    final strip = (1 - part(0.88, WordsFlight.homeAt, at)) * seen;
    final ink = Color.lerp(
      VintageWordsPalette.stripInk,
      art.palette.ink,
      1 - part(0.46, 0.62, strip / math.max(seen, 0.001)),
    )!;
    if (strip > 0) {
      final height = font * mix(WordsType.stripTall, 1.3, e);
      final rect = Rect.fromCenter(
        center: centre,
        width: (art.em(word) + mix(WordsType.stripPad, 0.3, e)) * font,
        height: height,
      );
      final shape = RRect.fromRectAndRadius(
        rect,
        Radius.circular(height * mix(WordsType.stripRound, 0.24, e)),
      );
      final high = math.sin(math.pi * t);
      const shadow = VintageWordsPalette.stripShadow;
      canvas.drawRRect(
        shape.shift(Offset(0, 1 + 3 * high)),
        Paint()
          ..color = shadow.withValues(alpha: shadow.a * strip)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 + 3 * high),
      );
      canvas.drawRRect(
        shape,
        Paint()..color = art.words.strip.withValues(alpha: strip),
      );
    }
    art.paintWord(
      canvas,
      word,
      font,
      ink.withValues(alpha: ink.a * seen),
      x: centre.dx,
      baseline: centre.dy + mix(fromFont * WordsType.baseline, to.baseline, e),
    );
  }

  @override
  bool shouldRepaint(WordsFlightPainter old) =>
      old.art != art ||
      old.layout != layout ||
      old.boardNow != boardNow ||
      old.words != words ||
      old.flight != flight ||
      old.ms != ms ||
      old.aloft.length != aloft.length;
}

/// Where [sentence] stands in [story]: at its head, further
/// on, or not at all.
///
/// The story does not say its opening line twice: where it
/// opens with the sentence, [rest] goes on after it; where
/// it holds the sentence further on, [mark] is where.
({String rest, TextRange? mark}) wordsStoryAfter(
  String story,
  String sentence,
) {
  final at = sentence.isEmpty ? -1 : story.indexOf(sentence);
  if (at < 0) return (rest: story, mark: null);
  final end = at + sentence.length;
  if (at == 0) return (rest: story.substring(end).trimLeft(), mark: null);
  return (rest: story, mark: TextRange(start: at, end: end));
}
