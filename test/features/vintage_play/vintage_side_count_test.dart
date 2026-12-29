// VSC: the count under the painting's name on its side, in
// capitals ("36 PIECES") as the line at the head of the finished
// story is (chat, 29 Dec 2026; chat words, not §0), and read out
// as words. It keeps to its one line and is never cut, on every
// screen on its side measured, at every text size, in light and
// dark: where it would not fit at 13 it is drawn smaller, just
// enough to fit. On a 568 x 320 phone at the larger text sizes
// the name column is 68 wide, and before this only the number
// showed.
//
// Written by the session that wrote the change, not
// independently.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'vintage_test_harness.dart';

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File(file).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  }
  await loader.load();
}

/// The line as drawn for [pieces] pieces.
String _count(int pieces) => '$pieces PIECES';

/// The line as a screen reader reads it.
String _spoken(int pieces) => '$pieces pieces';

void main() {
  setUpAll(() async {
    await loadTestPicture();
    // The game's own fonts, so the widths are the real ones.
    await _loadFamily('Fraunces', <String>[
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', <String>[
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });

  group('VSC-01 on its side, the count under the name whole on its one '
      'line, smaller only as far as it must be', () {
    for (final device in const <Device>[
      Device('568x320', Size(568, 320)),
      Device('640x360', Size(640, 360)),
      Device('a23-856x384', Size(856, 384), top: 27, right: 48),
      Device('732x412 t24 r48', Size(732, 412), top: 24, right: 48),
      Device('821x440', Size(821, 440)),
      Device('960x600', Size(960, 600)),
      Device('1280x800 t24', Size(1280, 800), top: 24),
    ]) {
      for (final grid in const <int>[3, 4, 6]) {
        for (final textScale in const <double>[1, 1.35, 2]) {
          for (final dark in const <bool>[false, true]) {
            testWidgets('VSC-01 ${device.name}, ${grid * grid} pieces, text '
                'size $textScale${dark ? ', dark' : ''}', (tester) async {
              await pumpVintage(
                tester,
                device: device,
                grid: grid,
                textScale: textScale,
                dark: dark,
              );
              final pieces = grid * grid;
              final drawn = find.byKey(
                const ValueKey('vintage-landscape-count'),
              );
              // On the smallest screens the theme and the count
              // may give way so the whole name shows; then the
              // line is not there at all.
              if (drawn.evaluate().isEmpty) {
                expect(find.bySemanticsLabel(_spoken(pieces)), findsNothing);
                return;
              }
              expect(drawn, findsOneWidget);
              final text = tester.widget<Text>(drawn);
              expect(text.data, _count(pieces));
              expect(
                find.bySemanticsLabel(_spoken(pieces)),
                findsOneWidget,
                reason: 'read out as words',
              );
              final paragraph = tester.renderObject<RenderParagraph>(
                find.descendant(of: drawn, matching: find.byType(RichText)),
              );
              expect(paragraph.didExceedMaxLines, isFalse, reason: 'one line');
              final room = paragraph.constraints.maxWidth;
              final context = tester.element(drawn);
              final scaler = MediaQuery.textScalerOf(context);
              final base = DefaultTextStyle.of(context).style;
              double widthAt(double size) {
                final painter = TextPainter(
                  text: TextSpan(
                    text: text.data,
                    style: base.merge(text.style!.copyWith(fontSize: size)),
                  ),
                  textDirection: TextDirection.ltr,
                  textScaler: scaler,
                )..layout();
                final width = painter.width;
                painter.dispose();
                return width;
              }

              final size = text.style!.fontSize!;
              expect(widthAt(size), lessThanOrEqualTo(room + 0.01));
              if (widthAt(13) <= room) {
                expect(size, 13, reason: 'there is room for it at 13 here');
              } else {
                expect(size, lessThan(13));
                expect(
                  widthAt(size + 0.1),
                  greaterThan(room),
                  reason: 'no smaller than it must be',
                );
              }
              expect(tester.takeException(), isNull);
            });
          }
        }
      }
    }
  });
}
