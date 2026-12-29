// The finished screen of the vintage play screen against
// three rules it did not meet when PR #205 was merged:
// rows 4.22, 4.23 and 4.24 of table A in PR #205's
// description. The owner account's review comment on
// PR #212 (8171071368) lets the code be changed for all
// three. These tests were written by the session that
// wrote the change.
//
// VFR-01, row 4.22, UI-3 §2.3: with
// `MediaQuery.disableAnimations` or
// `MediaQuery.accessibleNavigation` (a screen reader)
// on, the finish runs no animation and its last state
// is drawn from the first frame. A screen reader turned
// on while the finish runs takes it to its last state at
// once; turned off on the finished screen it starts
// nothing again.
//
// VFR-02, row 4.23, INSET-1 §2.2(b): the lowest button's
// bottom is the design gap from the safe area's edge (the
// screen less MediaQuery.padding): 24 upright, 16 on its
// side, within 0.5, with and without system bars, at the
// end of the buttons' scroll. The button is its touch
// area, as INSET-1's own test measures the old screen's
// buttons; all three lie wholly inside the safe area.
//
// VFR-03, row 4.24, `spacing_min_dp` 12 in
// harness/thresholds.yaml: "Back to themes" and "Play
// again" are 12 apart, drawn and to the touch.
//
// VFR-04, the same 12 between the two rows: what is
// drawn of the plank ("Next painting") and of the row of
// ivory keys is 12 apart or more at every text size, and
// their touch areas do not meet (2 apart). Without the
// 2 the user chose in chat on 29 Dec 2026, large text
// left 10 drawn and the touch areas abutting.
//
// VFR-01b to VFR-01f and VFR-02b were written by an
// independent reader of the change, and read again here
// before they were added. VFR-01g and VFR-04, like the
// rest, by the session that wrote the change.
//
// The game's own fonts are loaded, so that what is drawn
// is measured as on a phone.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import 'vintage_test_harness.dart';

const _skip = 'Skip \u203A';
const _buttons = <String>['Next painting', 'Back to themes', 'Play again'];
const _eps = 0.5;

/// VFR-02b: how far the lowest button stands from the
/// safe edge where the panel stops short of it, as
/// measured on 9bcc3b4 (VINTAGE-PLAY section 19).
const _farther = <String, double>{
  '821x440': 42.5,
  '640x360': 22.5,
  '960x600': 53,
  '841x673': 149,
};

Finder _timeLine() => find.bySemanticsLabel(RegExp(r'^Time played '));

double _fade(WidgetTester tester, String label) => tester
    .widget<FadeTransition>(
      find
          .ancestor(of: find.text(label), matching: find.byType(FadeTransition))
          .first,
    )
    .opacity
    .value;

/// The story layer's own fade.
double _storyOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find
          .descendant(
            of: find.byKey(const ValueKey('vintage-layer-story')),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

/// The touch area of a finish button.
Rect _touch(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(of: find.text(label), matching: find.byType(GestureDetector))
      .first,
);

/// What is drawn of a finish button.
Rect _drawn(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(CustomPaint)).first,
);

/// The screen as the harness builds it, with the two
/// motion settings live, so a test can turn them on or
/// off while the screen is up.
Future<void> _pumpLive(
  WidgetTester tester, {
  required Device device,
  required ValueNotifier<bool> screenReader,
  required ValueNotifier<bool> reduceMotion,
  bool dark = false,
}) async {
  useDevice(tester, device);
  final save = almostSolved(3);
  final image = readyImage();
  await tester.pumpWidget(
    ListenableBuilder(
      listenable: Listenable.merge([screenReader, reduceMotion]),
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildPaperFoxTheme(PaperFoxTokens.light),
        darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion.value,
            accessibleNavigation: screenReader.value,
          ),
          child: child!,
        ),
        home: VintagePlayScreen(
          asset: testAsset,
          image: image,
          themeName: 'Landmarks',
          gridSize: 3,
          rng: Random(7),
          initialSave: save,
        ),
      ),
    ),
  );
  await tester.pump();
}

/// The story's own scroll.
ScrollPosition _story(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('vintage-story-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// The screen with both motion settings live, as
/// [_pumpLive] builds it; [screenReader] is on from the
/// start when asked.
Future<(ValueNotifier<bool>, ValueNotifier<bool>)> _up(
  WidgetTester tester,
  Device device, {
  bool screenReader = false,
}) async {
  final reader = ValueNotifier<bool>(screenReader);
  final motion = ValueNotifier<bool>(false);
  addTearDown(reader.dispose);
  addTearDown(motion.dispose);
  await _pumpLive(
    tester,
    device: device,
    screenReader: reader,
    reduceMotion: motion,
  );
  return (reader, motion);
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File(file).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  }
  await loader.load();
}

/// The finish at its last state: the board and tray have
/// gone, the badge's run is over, the story is in full,
/// and with a screen reader the time and the three
/// buttons are there, at full strength, with no Skip.
void _expectFinished(WidgetTester tester, {required bool screenReader}) {
  expect(
    find.byKey(const ValueKey('vintage-tray-painter')),
    findsNothing,
    reason: 'the tray has gone',
  );
  expect(badge(tester).shown, 9, reason: 'the count is done');
  expect(badge(tester).finish, 1, reason: 'the badge\'s run is over');
  expect(_storyOpacity(tester), 1, reason: 'the story in full');
  if (screenReader) {
    expect(_timeLine(), findsOneWidget);
    expect(find.text(_skip), findsNothing);
    for (final label in _buttons) {
      expect(find.text(label), findsOneWidget, reason: label);
      expect(_fade(tester, label), 1, reason: label);
    }
  } else {
    expect(find.text(_skip).hitTestable(), findsOneWidget);
  }
}

void main() {
  setUpAll(() async {
    await loadTestPicture();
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

  group('VFR-01 row 4.22 (UI-3 §2.3): with a screen reader the finish '
      'shows its last state at once', () {
    for (final device in <Device>[barsPortrait, barsLandscape]) {
      testWidgets('VFR-01 ${device.name}: screen reader on from the start, '
          'reduce motion off: the last state on the first frame', (
        tester,
      ) async {
        final reader = ValueNotifier<bool>(true);
        final motion = ValueNotifier<bool>(false);
        addTearDown(reader.dispose);
        addTearDown(motion.dispose);
        await _pumpLive(
          tester,
          device: device,
          screenReader: reader,
          reduceMotion: motion,
        );
        await placeFirstHome(tester);
        expect(boardOf(tester).isComplete, isTrue);
        _expectFinished(tester, screenReader: true);
        // Nothing moves on later either.
        await frames(tester, 3000);
        _expectFinished(tester, screenReader: true);
        expect(tester.takeException(), isNull);
      });

      testWidgets('VFR-01 ${device.name}: screen reader turned on while the '
          'finish runs: its last state at once', (tester) async {
        final reader = ValueNotifier<bool>(false);
        final motion = ValueNotifier<bool>(false);
        addTearDown(reader.dispose);
        addTearDown(motion.dispose);
        await _pumpLive(
          tester,
          device: device,
          screenReader: reader,
          reduceMotion: motion,
        );
        await placeFirstHome(tester);
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.byKey(const ValueKey('vintage-tray-painter')),
          findsOneWidget,
          reason: 'the finish is still running',
        );
        reader.value = true;
        await tester.pump();
        _expectFinished(tester, screenReader: true);
        await frames(tester, 3000);
        _expectFinished(tester, screenReader: true);
        expect(tester.takeException(), isNull);
      });

      testWidgets('VFR-01 ${device.name}: screen reader turned off on the '
          'finished screen: nothing starts again', (tester) async {
        final reader = ValueNotifier<bool>(true);
        final motion = ValueNotifier<bool>(false);
        addTearDown(reader.dispose);
        addTearDown(motion.dispose);
        await _pumpLive(
          tester,
          device: device,
          screenReader: reader,
          reduceMotion: motion,
        );
        await placeFirstHome(tester);
        _expectFinished(tester, screenReader: true);
        reader.value = false;
        await tester.pump();
        _expectFinished(tester, screenReader: true);
        await frames(tester, 3000);
        _expectFinished(tester, screenReader: true);
        expect(tester.takeException(), isNull);
      });

      testWidgets('VFR-01 ${device.name}: reduce motion turned on while the '
          'finish runs: its last state at once, Skip there', (tester) async {
        final reader = ValueNotifier<bool>(false);
        final motion = ValueNotifier<bool>(false);
        addTearDown(reader.dispose);
        addTearDown(motion.dispose);
        await _pumpLive(
          tester,
          device: device,
          screenReader: reader,
          reduceMotion: motion,
        );
        await placeFirstHome(tester);
        await tester.pump(const Duration(milliseconds: 200));
        motion.value = true;
        await tester.pump();
        _expectFinished(tester, screenReader: false);
        expect(tester.takeException(), isNull);
      });

      testWidgets('VFR-01b ${device.name}: with a screen reader the last '
          'piece is home in the first frame', (tester) async {
        await _up(tester, device, screenReader: true);
        await placeFirstHome(tester);
        expect(boardOf(tester).isComplete, isTrue);
        expect(motionOf(tester).gliding, isEmpty);
        expect(tester.takeException(), isNull);
      });

      testWidgets('VFR-01c ${device.name}: turned on while the count runs, '
          'the count is done at once', (tester) async {
        final (reader, _) = await _up(tester, device);
        await placeFirstHome(tester);
        for (var i = 0; i < 300 && badge(tester).shown <= 8; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(badge(tester).shown, inExclusiveRange(8, 9));
        reader.value = true;
        await tester.pump();
        expect(badge(tester).shown, 9);
        expect(tester.takeException(), isNull);
      });

      for (final which in <String>['screen reader', 'reduce motion']) {
        testWidgets('VFR-01d ${device.name}: $which turned on while the time '
            'and the buttons come in: all of them in view', (tester) async {
          final (reader, motion) = await _up(tester, device);
          await placeFirstHome(tester);
          await settleFinish(tester);
          _story(tester).jumpTo(_story(tester).maxScrollExtent);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          (which == 'screen reader' ? reader : motion).value = true;
          await tester.pump();
          await tester.pump();
          final view = tester.getRect(
            find.byKey(const ValueKey('vintage-story-scroll')),
          );
          final time = tester.getRect(_timeLine().first);
          expect(time.bottom, lessThanOrEqualTo(view.bottom + _eps));
          for (final label in _buttons) {
            expect(_fade(tester, label), 1, reason: label);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('VFR-01g ${device.name}: $which turned on while the last '
            'piece is still in the air: it is home at once, with no '
            'error', (tester) async {
          final (reader, motion) = await _up(tester, device);
          await placeFirstHome(tester);
          expect(boardOf(tester).isComplete, isTrue);
          expect(
            motionOf(tester).gliding,
            isNotEmpty,
            reason: 'the last piece is still on its way',
          );
          final screenReader = which == 'screen reader';
          (screenReader ? reader : motion).value = true;
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(motionOf(tester).gliding, isEmpty);
          _expectFinished(tester, screenReader: screenReader);
          await frames(tester, 1000);
          expect(motionOf(tester).gliding, isEmpty);
          _expectFinished(tester, screenReader: screenReader);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('VFR-01e ${device.name}: reduce motion turned on once the '
          'story is up: nothing moves any more', (tester) async {
        final (_, motion) = await _up(tester, device);
        await placeFirstHome(tester);
        await settleFinish(tester);
        expect(tester.hasRunningAnimations, isTrue, reason: 'the chevron nods');
        motion.value = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('VFR-01f ${device.name}: screen reader turned on while the '
          'finish runs: the buttons can be pressed', (tester) async {
        final (reader, _) = await _up(tester, device);
        await placeFirstHome(tester);
        await settleFinish(tester);
        reader.value = true;
        await tester.pump();
        await frames(tester, 1000);
        await tester.tap(find.text('Play again'));
        await tester.pump();
        expect(boardOf(tester).isComplete, isFalse);
      });
    }
  });

  group('VFR-02 row 4.23 (INSET-1 §2.2(b)): the lowest button is the '
      'design gap from the safe area\'s edge', () {
    const devices = <Device>[
      Device('384x856 nav 48', Size(384, 856), top: 24, bottom: 48),
      Device('384x856 gesture 24', Size(384, 856), top: 24, bottom: 24),
      Device('384x856 bare', Size(384, 856)),
      Device('440x821', Size(440, 821)),
      barsPortrait,
      a23Portrait,
      mockPortrait,
      tabletPortrait,
      Device('856x384 nav 48', Size(856, 384), top: 24, bottom: 48),
      Device('856x384 right 48', Size(856, 384), top: 24, right: 48),
      Device('856x384 left 48', Size(856, 384), top: 24, left: 48),
      Device('856x384 bare', Size(856, 384)),
      barsLandscape,
      a23Landscape,
      mockLandscape,
    ];
    for (final device in devices) {
      for (final textScale in <double>[1, 1.35, 2]) {
        testWidgets('VFR-02 ${device.name} at text size $textScale: '
            '${device.landscape ? 16 : 24} from the safe edge, all three '
            'inside', (tester) async {
          await pumpVintage(
            tester,
            device: device,
            save: almostSolved(3),
            textScale: textScale,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          await skipToButtons(tester);
          // At the end of the buttons' own scroll, where
          // they scroll at all.
          final foot = find.ancestor(
            of: find.byKey(const ValueKey('vintage-story-foot')),
            matching: find.byType(Scrollable),
          );
          if (foot.evaluate().isNotEmpty) {
            final position = tester.state<ScrollableState>(foot.first).position;
            position.jumpTo(position.maxScrollExtent);
            await tester.pump();
          }
          final safe = Rect.fromLTRB(
            device.left,
            device.top,
            device.size.width - device.right,
            device.size.height - device.bottom,
          );
          var lowest = double.negativeInfinity;
          for (final label in _buttons) {
            final touch = _touch(tester, label);
            expect(touch.left, greaterThanOrEqualTo(safe.left - _eps));
            expect(touch.top, greaterThanOrEqualTo(safe.top - _eps));
            expect(touch.right, lessThanOrEqualTo(safe.right + _eps));
            expect(touch.bottom, lessThanOrEqualTo(safe.bottom + _eps));
            lowest = max(lowest, touch.bottom);
          }
          expect(
            safe.bottom - lowest,
            closeTo(device.landscape ? 16 : 24, _eps),
            reason: 'lowest button bottom $lowest, safe edge ${safe.bottom}',
          );
          for (final label in _buttons) {
            expect(find.text(label).hitTestable(), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    // Where the panel stops short of the safe area's
    // edge, the buttons cannot come down to it: they keep
    // to the panel, 16 from the edge or more (section 19
    // of docs/proposals/VINTAGE-PLAY.md lists these).
    for (final device in const <Device>[
      Device('821x440', Size(821, 440)),
      Device('640x360', Size(640, 360)),
      Device('960x600', Size(960, 600)),
      Device('841x673', Size(841, 673)),
    ]) {
      testWidgets('VFR-02b ${device.name}: the panel stops short of the safe '
          'edge, the lowest button is 16 from it or more, as measured', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await placeFirstHome(tester);
        await settleFinish(tester);
        await skipToButtons(tester);
        final lowest = _buttons
            .map((l) => _touch(tester, l).bottom)
            .reduce(max);
        final gap = device.size.height - device.bottom - lowest;
        expect(gap, greaterThanOrEqualTo(16 - _eps));
        // Both ways (review of 9bcc3b4 on issue #2,
        // 8177816064): the gap measured on each window,
        // so that a larger one is caught too.
        expect(gap, closeTo(_farther[device.name]!, _eps));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VFR-03 row 4.24 (spacing_min_dp 12): "Back to themes" and '
      '"Play again" are 12 apart', () {
    for (final device in <Device>[
      barsPortrait,
      barsLandscape,
      a23Portrait,
      a23Landscape,
      const Device('440x821', Size(440, 821)),
      tabletPortrait,
    ]) {
      testWidgets('VFR-03 ${device.name}: 12 to the touch and as drawn', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await placeFirstHome(tester);
        await settleFinish(tester);
        await skipToButtons(tester);
        final back = _touch(tester, 'Back to themes');
        final again = _touch(tester, 'Play again');
        expect(again.left - back.right, closeTo(12, _eps), reason: 'touch');
        final backDrawn = _drawn(tester, 'Back to themes');
        final againDrawn = _drawn(tester, 'Play again');
        expect(
          againDrawn.left - backDrawn.right,
          closeTo(12, _eps),
          reason: 'drawn',
        );
        expect(back.center.dy, closeTo(again.center.dy, _eps), reason: 'row');
      });
    }
  });

  group('VFR-04 (spacing_min_dp 12): the plank and the row of ivory keys '
      'are 12 apart as drawn, and their touch areas do not meet', () {
    for (final device in <Device>[
      const Device('320x568', Size(320, 568)),
      const Device('360x640', Size(360, 640)),
      a23Portrait,
      const Device('384x856 nav 48', Size(384, 856), top: 24, bottom: 48),
      barsPortrait,
      const Device('440x821', Size(440, 821)),
      const Device('800x1280 bars', Size(800, 1280), top: 24, bottom: 48),
      const Device('568x320', Size(568, 320)),
      const Device('640x360', Size(640, 360)),
      a23Landscape,
      const Device('821x440', Size(821, 440)),
      barsLandscape,
      const Device('1280x800 bars', Size(1280, 800), top: 24, bottom: 48),
    ]) {
      for (final textScale in <double>[1, 1.35, 2]) {
        testWidgets('VFR-04 ${device.name} at text size $textScale: 12 or '
            'more as drawn, 2 to the touch', (tester) async {
          await pumpVintage(
            tester,
            device: device,
            save: almostSolved(3),
            textScale: textScale,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          await skipToButtons(tester);
          final plank = _drawn(tester, 'Next painting');
          final keysTop = min(
            _drawn(tester, 'Back to themes').top,
            _drawn(tester, 'Play again').top,
          );
          expect(
            keysTop - plank.bottom,
            greaterThanOrEqualTo(12 - 0.05),
            reason: 'drawn',
          );
          final touchKeysTop = min(
            _touch(tester, 'Back to themes').top,
            _touch(tester, 'Play again').top,
          );
          expect(
            touchKeysTop - _touch(tester, 'Next painting').bottom,
            closeTo(2, 0.05),
            reason: 'touch',
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
