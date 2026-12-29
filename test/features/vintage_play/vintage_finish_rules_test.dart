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
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import 'vintage_test_harness.dart';

const _skip = 'Skip \u203A';
const _buttons = <String>['Next painting', 'Back to themes', 'Play again'];
const _eps = 0.5;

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
  setUpAll(loadTestPicture);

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
}
