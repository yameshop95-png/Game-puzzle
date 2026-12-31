// The progress piece of the Continue/New game popup
// (contract SAVE-1 §2.3 and §2.6): how far the puzzle has
// come, told by how high a jigsaw piece is filled. Read
// off the pixels it draws, in both themes.
//
// ux_rubric §5.1 and thresholds contrast_ui 3.0: the fill
// is told from the empty part by a line, not by its
// colour alone.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/mode_select/progress_piece.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

const _side = 56.0;

/// Picture pixels to one logical pixel.
const _scale = 4;

/// Clear room around the piece, so that what it draws
/// outside its own box shows.
const _around = 12.0;

final _key = GlobalKey();

class _Drawn {
  _Drawn(this._bytes, this._width);

  final Uint8List _bytes;
  final int _width;

  /// The colour at a spot of the piece's box.
  Color at(double x, double y) {
    final column = ((x + _around) * _scale).floor();
    final row = ((y + _around) * _scale).floor();
    final i = (row * _width + column) * 4;
    return Color.fromARGB(
      _bytes[i + 3],
      _bytes[i],
      _bytes[i + 1],
      _bytes[i + 2],
    );
  }
}

Future<_Drawn> _draw(
  WidgetTester tester,
  int percent, {
  bool dark = false,
  double side = _side,
}) async {
  await tester.pumpWidget(
    Theme(
      data: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: _key,
            child: Padding(
              padding: const EdgeInsets.all(_around),
              child: ProgressPiece(percent: percent, side: side),
            ),
          ),
        ),
      ),
    ),
  );
  late _Drawn drawn;
  await tester.runAsync(() async {
    final boundary =
        _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: _scale.toDouble());
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    drawn = _Drawn(bytes!.buffer.asUint8List(), image.width);
    image.dispose();
  });
  return drawn;
}

double _contrast(Color a, Color b) {
  final light = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (light[1] + 0.05) / (light[0] + 0.05);
}

double _chroma(Color c) =>
    [c.r, c.g, c.b].reduce(math.max) - [c.r, c.g, c.b].reduce(math.min);

/// A column of the body that meets neither blank nor
/// knob, from the body's top to its foot.
List<Color> _column(_Drawn drawn, {double side = _side}) => [
  for (var y = 0.5 / _scale; y < side; y += 1 / _scale)
    drawn.at(side * (0.32 + 0.22), side * 0.07 + y),
];

/// How much of the body is filled, by the pixels.
double _filled(List<Color> column) =>
    column.where((c) => _chroma(c) > 0.3).length / column.length;

void main() {
  testWidgets('PPC-01 the fill is as high as the percent, in both themes', (
    tester,
  ) async {
    for (final dark in const [false, true]) {
      for (final percent in const [10, 22, 36, 50, 75, 92]) {
        final column = _column(await _draw(tester, percent, dark: dark));
        expect(
          _filled(column),
          closeTo(percent / 100, 0.05),
          reason: '$percent% dark $dark',
        );
      }
    }
  });

  testWidgets('PPC-02 not begun is empty, done is full, and nothing in '
      'between looks like either', (tester) async {
    // The least a save can hold above nothing is 1 of 36
    // pieces, the most is 35 of 36.
    for (final dark in const [false, true]) {
      for (final side in const [34.0, 44.0, _side]) {
        final at = 'dark $dark, side $side';
        // The strip that is filled, or empty, in dp,
        // without the outline at the top and the foot.
        Future<(double, double)> strips(int percent) async {
          final column = _column(
            await _draw(tester, percent, dark: dark, side: side),
            side: side,
          );
          final inner = column.sublist(4, column.length - 4);
          final filled = _filled(inner) * inner.length / _scale;
          return (filled, inner.length / _scale - filled);
        }

        expect((await strips(0)).$1, 0, reason: at);
        expect((await strips(2)).$1, greaterThan(1.5), reason: at);
        expect((await strips(97)).$2, greaterThan(1.5), reason: at);
        expect((await strips(100)).$2, 0, reason: at);
      }
    }
  });

  test('PPC-03 more progress never fills less, at the largest '
      'and the least side', () {
    // The share is the percent, held to a strip of 3.4 at
    // either end (progress_piece.dart). That strip is
    // 3.4/56 of the largest side but 3.4/34 = a tenth of
    // the least, so at the least side 1% fills a tenth and
    // 99% fills nine tenths. Between the strip's two ends
    // the share is the percent itself, so it is compared
    // with the percent held to the strip, exactly, and
    // not with the percent loosely: a share rounded to
    // whole 5% steps would pass a loose comparison
    // across the middle, and must fail this one.
    for (final side in const [_side, 34.0]) {
      var before = -1.0;
      for (var percent = 0; percent <= 100; percent++) {
        final share = ProgressPiece.filledShare(percent, side);
        expect(
          share,
          greaterThanOrEqualTo(before),
          reason: '$percent% at side $side',
        );
        final want = switch (percent) {
          0 => 0.0,
          100 => 1.0,
          _ => (percent / 100).clamp(3.4 / side, 1 - 3.4 / side),
        };
        expect(share, closeTo(want, 1e-9), reason: '$percent% at side $side');
        before = share;
      }
    }
    expect(ProgressPiece.filledShare(1, 34), closeTo(0.10, 0.001));
    expect(ProgressPiece.filledShare(99, 34), closeTo(0.90, 0.001));
  });

  testWidgets('PPC-04 a line tells the fill from the empty part, and the '
      'outline tells the piece from its paper', (tester) async {
    for (final dark in const [false, true]) {
      for (final side in const [34.0, _side]) {
        final drawn = await _draw(tester, 36, dark: dark, side: side);
        final column = _column(drawn, side: side);
        final empty = column[(column.length * 0.4).round()];
        final filled = column[(column.length * 0.85).round()];
        final level = (column.length * 0.64).round();
        final near = column.sublist(level - 10, level + 10);
        // The line is the only thing in the band around
        // the level that stands off BOTH sides of it. The
        // fill alone already stands 3.04 off the empty
        // part in the light theme, so standing off the
        // empty part cannot prove the line is drawn; but
        // nothing in the filled half of the band stands
        // more than about 1.07 off the filled part below
        // unless the line is there — the line itself
        // stands 1.53 (light) and 1.69 (dark) off the
        // filled part, and 4.96 / 4.08
        // off the empty part. Drop the line from the
        // painter and this fails.
        expect(
          near.where(
            (c) => _contrast(c, empty) >= 3.0 && _contrast(c, filled) >= 1.3,
          ),
          isNotEmpty,
          reason: 'the level, dark $dark, side $side',
        );
        // The paper edge, then the outline, at the left of
        // the body above its knob. This is measured in the
        // empty part, at 0.2 of the body's height: at 36%
        // the fill starts at 0.64 of the body, so down
        // there the fill would lend the scan its own
        // contrast with the paper (in the light theme it
        // stands over 3.0 off it) and dropping the outline
        // would still pass. Up here nothing but the
        // outline stands off the paper. Drop the outline
        // from the painter and this fails, in both themes.
        final y = side * (0.07 + 0.2);
        final paper = drawn.at(side * (0.32 - 0.04), y);
        final across = [
          for (var x = side * 0.28; x < side * 0.36; x += 1 / _scale)
            _contrast(drawn.at(x, y), paper),
        ];
        expect(
          across.reduce(math.max),
          greaterThanOrEqualTo(3.0),
          reason: 'the outline, dark $dark, side $side',
        );
      }
    }
  });

  testWidgets('PPC-05 it fills its box, and only its shadow falls outside', (
    tester,
  ) async {
    for (final dark in const [false, true]) {
      final drawn = await _draw(tester, 36, dark: dark);
      final box = ProgressPiece.sizeFor(_side);
      expect(box.width, closeTo(_side * 1.64, 0.01));
      expect(box.height, closeTo(_side * 1.14, 0.01));
      final paper = drawn.at(_side * 0.28, _side * 0.87);
      expect(paper.a, 1);
      // The knobs' heads left and right, and the body
      // above and below, reach the box.
      final middle = box.height / 2;
      expect(drawn.at(0.6, middle), paper);
      expect(drawn.at(box.width - 0.6, middle), paper);
      expect(drawn.at(_side * 0.55, 0.6), paper);
      expect(drawn.at(_side * 0.55, box.height - 0.6), paper);
      for (var i = -_around + 1; i < box.width + _around - 1; i += 0.5) {
        for (final y in [-0.6, box.height + 0.6]) {
          expect(drawn.at(i, y).a, lessThan(0.4), reason: '$i, $y');
        }
      }
      for (var i = -_around + 1; i < box.height + _around - 1; i += 0.5) {
        for (final x in [-0.6, box.width + 0.6]) {
          expect(drawn.at(x, i).a, lessThan(0.4), reason: '$x, $i');
        }
      }
    }
  });

  testWidgets('PPC-06 a new percent and a new theme are drawn at once', (
    tester,
  ) async {
    final low = _filled(_column(await _draw(tester, 10)));
    final high = _filled(_column(await _draw(tester, 90)));
    expect(high - low, closeTo(0.8, 0.06));
    final light = (await _draw(tester, 90)).at(_side * 0.54, _side * 0.8);
    final dark = (await _draw(
      tester,
      90,
      dark: true,
    )).at(_side * 0.54, _side * 0.8);
    expect(light, isNot(dark));
  });

  testWidgets('PPC-07 a screen reader is given the percent, exactly', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final percent in const [0, 2, 36, 97]) {
      await _draw(tester, percent);
      expect(find.bySemanticsLabel('$percent%'), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    }
    handle.dispose();
  });
}
