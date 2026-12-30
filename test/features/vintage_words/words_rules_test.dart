// What the harness asks of every screen, asked of the Words
// screen: the largest text on the smallest phone, a name on
// everything that can be tapped, light and dark with the
// same names in the same places, and contrast measured on
// what is drawn (harness/thresholds.yaml, S2-04 §7, UI-2
// §4 T2, MENU-1 §0.1 item 8).
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_words/words_play_screen.dart';

import 'words_test_harness.dart';

Finder _key(String key) => find.byKey(ValueKey<String>(key));

/// Every state of the screen, one after the other: the
/// first game's note, a word down, Preview held, the menu,
/// its question, its Settings, every place taken but some
/// words wrong, the finish on its way, the finish at its
/// end. [look] is called in each, with its name.
Future<void> _everyState(
  WidgetTester tester,
  Future<void> Function(String state) look, {
  required Device device,
  double textScale = 1,
  bool dark = false,
}) async {
  await pumpWords(
    tester,
    device: device,
    told: false,
    settings: true,
    dark: dark,
    textScale: textScale,
    // No time passes: "Time played" reads the same in every
    // run.
    clock: () => Duration.zero,
    onNext: () {},
    onBack: () {},
  );
  await rest(tester);
  expect(find.text(WordsPlayScreen.firstNote), findsOneWidget);
  await look('first note');
  await tapRight(tester, 0);
  await look('a word down');
  final eye = await tester.startGesture(
    tester.getCenter(_key('vintage-preview-button')),
  );
  await rest(tester, 200);
  expect(_key('words-preview'), findsOneWidget);
  await look('Preview');
  await eye.up();
  await rest(tester, 200);
  await tester.tap(_key('vintage-menu-button'));
  await rest(tester, 500);
  await look('menu');
  await tester.tap(_key('vintage-menu-restart'));
  await rest(tester, 500);
  await look('question');
  await tester.tap(_key('vintage-menu-restart-no'));
  await rest(tester, 500);
  await tester.tap(_key('vintage-menu-button'));
  await rest(tester, 500);
  await tester.tap(_key('vintage-menu-settings'));
  await rest(tester, 500);
  await look('Settings');
  await tester.ensureVisible(_key('vintage-settings-done'));
  await tester.tap(_key('vintage-settings-done'));
  await rest(tester, 500);
  // `lip.` before `last`.
  for (final word in [1, 2, 3, 4, 6, 5]) {
    final slot = await bringIn(tester, () => slotFor(tester, word));
    await tester.tapAt(slot.center);
    await rest(tester);
  }
  expect(find.text(WordsPlayScreen.almostNote), findsOneWidget);
  await look('almost');
  for (final place in [5, 6]) {
    await tester.tapAt(placeOf(tester, place).center);
    await rest(tester);
  }
  await solveTo(tester, 0);
  await look('finishing');
  await rest(tester, 2600);
  await tester.tap(find.text('Skip \u203A'));
  await rest(tester);
  await look('finished');
  await leaveScreen(tester);
}

/// The names a screen reader finds, in its order, with what
/// it says of each and where it stands.
List<String> _read(WidgetTester tester) {
  final found = <String>[];
  void visit(SemanticsNode node, Matrix4 to) {
    final here = to.multiplied(node.transform ?? Matrix4.identity());
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty || data.value.isNotEmpty) {
      final at = MatrixUtils.transformRect(here, node.rect);
      found.add(
        '${data.label} | ${data.value} | ${data.hint} | '
        '${data.flagsCollection.toStrings()} | ${data.actions} | '
        '${at.left.toStringAsFixed(1)} ${at.top.toStringAsFixed(1)} '
        '${at.width.toStringAsFixed(1)} ${at.height.toStringAsFixed(1)}',
      );
    }
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      visit(child, here);
    }
  }

  visit(
    tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ??
        tester.getSemantics(find.byType(WordsPlayScreen)),
    Matrix4.identity(),
  );
  return found;
}

/// The screen as it is drawn, three pixels to a point.
const double _ratio = 3;

typedef _Shot = ({int width, ByteData bytes});

Future<_Shot> _shot(WidgetTester tester) async =>
    (await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(shotRootKey),
      );
      final image = await boundary.toImage(pixelRatio: _ratio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final shot = (width: image.width, bytes: bytes!);
      image.dispose();
      return shot;
    }))!;

/// The luminance (WCAG 2) of every pixel of [rect].
List<double> _lights(_Shot shot, Rect rect) => [
  for (var y = (rect.top * _ratio).ceil(); y < rect.bottom * _ratio; y++)
    for (var x = (rect.left * _ratio).ceil(); x < rect.right * _ratio; x++)
      Color(
        0xFF000000 |
            shot.bytes.getUint32((y * shot.width + x) * 4, Endian.big) >> 8,
      ).computeLuminance(),
]..sort();

double _contrast(double a, double b) =>
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

void main() {
  setUpAll(() async {
    await loadGameFonts();
    await loadTestPicture();
  });

  for (final device in const [
    Device('320x568', Size(320, 568)),
    Device('568x320', Size(568, 320)),
    a23Portrait,
    a23Landscape,
  ]) {
    testWidgets('WID-WJA-45 ${device.name}, text x2: no state of the screen '
        'runs over', (tester) async {
      await _everyState(tester, device: device, textScale: 2, (state) async {
        expect(tester.takeException(), isNull, reason: state);
      });
    });
  }

  for (final device in const [a23Portrait, a23Landscape, tabletPortrait]) {
    testWidgets('WID-WJA-46 ${device.name}: whatever can be tapped has a '
        'name, in every state', (tester) async {
      final handle = tester.ensureSemantics();
      await _everyState(tester, device: device, (state) async {
        await expectLater(
          tester,
          meetsGuideline(labeledTapTargetGuideline),
          reason: state,
        );
      });
      handle.dispose();
    });

    testWidgets('WID-WJA-47 ${device.name}: light and dark read the same, in '
        'the same places, in every state', (tester) async {
      final handle = tester.ensureSemantics();
      final light = <String, List<String>>{};
      await _everyState(tester, device: device, (state) async {
        light[state] = _read(tester);
        expect(light[state], isNotEmpty, reason: state);
      });
      await _everyState(tester, device: device, dark: true, (state) async {
        expect(_read(tester), light[state], reason: state);
      });
      handle.dispose();
    });
  }

  for (final dark in [false, true]) {
    testWidgets('WID-WJA-48 ${dark ? 'dark' : 'light'}, measured on the '
        'pixels drawn: the line of an empty place and the brass one of the '
        'next, and what the empty tray says', (tester) async {
      await pumpWords(tester, dark: dark);
      await rest(tester);
      final layout = layoutOf(tester);
      var shot = await _shot(tester);
      for (final place in [0, 1]) {
        // The middle of the line, away from the brass mark,
        // and the bed a little above it.
        final at = layout
            .placeRect(place)
            .center
            .translate(
              -math.min(layout.placeRect(place).width * 0.5, 64) / 2 + 6,
              layout.boardFont * 0.42,
            );
        final line = _lights(
          shot,
          Rect.fromCenter(center: at, width: 6, height: 3),
        );
        final bed = _lights(
          shot,
          Rect.fromCenter(center: at.translate(0, -6), width: 6, height: 3),
        );
        final middle = bed[bed.length ~/ 2];
        expect(
          math.max(_contrast(line.first, middle), _contrast(line.last, middle)),
          greaterThanOrEqualTo(3),
          reason: 'place ${place + 1}',
        );
      }
      // `lip.` before `last`.
      for (final word in [0, 1, 2, 3, 4, 6, 5]) {
        final slot = await bringIn(tester, () => slotFor(tester, word));
        await tester.tapAt(slot.center);
        await rest(tester);
      }
      shot = await _shot(tester);
      final words = tester.getRect(_key('words-almost'));
      final letters = _lights(shot, words);
      final wood = _lights(
        shot,
        Rect.fromLTRB(words.left - 8, words.top, words.left - 2, words.bottom),
      );
      expect(
        _contrast(letters.last, wood.last),
        greaterThanOrEqualTo(7),
        reason: 'the letters on the lightest wood beside them',
      );
      await leaveScreen(tester);
    });
  }
}
