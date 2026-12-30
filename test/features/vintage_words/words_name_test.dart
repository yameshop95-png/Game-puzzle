// The painting's name on the Words screen, as it is drawn,
// for every painting of the game at the shape of its own
// picture: no word of it is broken in two, and the theme
// and the count of words stand whole under it
// (lib/features/vintage_words/words_play_screen.dart).
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import 'words_test_harness.dart';

/// The words of [text] that [drawn] breaks in two. A line
/// may end at a space, and on a dash or a hyphen.
List<String> _broken(RenderParagraph drawn, String text) {
  final broken = <String>[];
  for (final part in RegExp(r'[^\s\u2014-]+').allMatches(text)) {
    final boxes = drawn.getBoxesForSelection(
      TextSelection(baseOffset: part.start, extentOffset: part.end),
    );
    // On a line of its own a box lies wholly under the one
    // before.
    if (boxes.any((box) => box.top > boxes.first.bottom - 4)) {
      broken.add(part.group(0)!);
    }
  }
  return broken;
}

RenderParagraph _paragraph(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)).first,
    );

void main() {
  late List<PuzzleAsset> paintings;
  late Map<String, double> shapes;

  setUpAll(() async {
    await loadGameFonts();
    paintings = await gamePaintings();
    shapes = await paintingShapes(paintings);
  });

  for (final (device, text) in const [
    (a23Portrait, 1.0),
    (a23Portrait, 1.3),
    (a23Landscape, 1.0),
    (a23Landscape, 1.3),
    (mockLandscape, 1.0),
    (Device('360x640', Size(360, 640), top: 24), 1.0),
    (Device('640x360', Size(640, 360)), 1.0),
    (Device('800x360 bars', Size(800, 360), left: 24, right: 48), 1.0),
    (Device('841x673', Size(841, 673), top: 24), 1.0),
    (tabletPortrait, 1.0),
  ]) {
    testWidgets('WID-WJA-01 ${device.name}, text x$text: every name whole, '
        'with its two lines', (tester) async {
      for (final painting in paintings) {
        final shape = shapes[painting.id]!;
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawColor(const Color(0xFF7799AA), BlendMode.src);
        final picture = recorder.endRecording().toImageSync(
          (100 * shape).round(),
          100,
        );
        final theme =
            painting.theme[0].toUpperCase() + painting.theme.substring(1);
        await pumpWords(
          tester,
          device: device,
          asset: painting,
          themeName: theme,
          image: TestImage.ready(picture),
          textScale: text,
        );
        await tester.pump();
        final layout = layoutOf(tester);
        final why = '${painting.id} "${painting.title}"';
        final name = find.text(painting.title);
        expect(name, findsOneWidget, reason: why);
        final drawn = _paragraph(tester, name);
        expect(_broken(drawn, painting.title), isEmpty, reason: why);
        expect(
          layout.nameRect.inflate(1).contains(tester.getBottomRight(name)),
          isTrue,
          reason: why,
        );
        final lines = layout.landscape
            ? [find.text(theme.toUpperCase()), find.textContaining(' WORDS')]
            : [find.textContaining('${theme.toUpperCase()} \u00B7 ')];
        for (final line in lines) {
          expect(line, findsOneWidget, reason: why);
          expect(
            _paragraph(tester, line).didExceedMaxLines,
            isFalse,
            reason: '$why: a line under the name is cut',
          );
        }
        await tester.pumpWidget(const SizedBox());
        picture.dispose();
      }
      await leaveScreen(tester);
    });
  }
}
