// VST — the Settings of the menu box (until round 13
// the Restart box), as built in round 11 of PR #205 (chat, 24 Dec 2026: "Dựng cả ba
// mục", after the pick of Sound, Theme and Keep screen
// on; issue #2 comment 8009163431 records it: share the
// app's theme and Keep screen on settings, and show that
// changing either changes nothing in the game). Chat
// words, not a §0 of Paul's. Round 13 opens the box from
// the one menu key (chat, 24 Dec 2026: "Cỡ 17 3 gạch",
// "settings bên trong vẫn như cũ"): the Settings inside
// are as before.
//
// "Settings" in the box shows, in the same box, the
// Settings: Sound (the shell's Sound sheet), Theme (the
// main menu's three choices) and Keep screen on, then
// "Done". The values are the app's own: the harness
// holds them as the shell does, and builds the app again
// when one changes, theme included.
//
// These tests are written and locked by the same
// session that wrote the code: not independent, and
// they need a code owner's review.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';

import 'vintage_test_harness.dart';

/// The key that opens the box: the menu key (round 13).
const _restart = menuKey;
const _settings = ValueKey<String>('vintage-menu-settings');
const _sheet = ValueKey<String>('vintage-layer-menu-sheet');
const _sound = ValueKey<String>('vintage-settings-sound');
const _keepOn = ValueKey<String>('vintage-settings-keep-screen-on');
const _done = ValueKey<String>('vintage-settings-done');
const _light = ValueKey<String>('vintage-settings-theme-light');
const _dark = ValueKey<String>('vintage-settings-theme-dark');
const _default = ValueKey<String>('vintage-settings-theme-default');

/// The menu's first row: shown when the box is not on
/// its Settings.
const _ask = ValueKey<String>('vintage-menu-home');

/// The screens the box is checked on: the pinned
/// phones and tablets, phones with system bars, and two
/// small phones on their side.
const _devices = <Device>[
  ...pinnedDevices,
  barsPortrait,
  barsLandscape,
  Device('640x360', Size(640, 360)),
  Device('568x320', Size(568, 320)),
];

double _distance(Color a, Color b) =>
    ((a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs()) * 255;

List<String> _sheetTexts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(of: find.byKey(_sheet), matching: find.byType(Text)),
    )
    .map((t) => t.data ?? '')
    .toList();

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(_restart));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(_settings));
  await tester.pump(const Duration(milliseconds: 300));
}

/// Where every piece is, on the board and in the tray.
({Map<int, CellPos?> board, List<int> tray}) _game(WidgetTester tester) {
  final board = boardOf(tester);
  final count = board.gridSize * board.gridSize;
  return (
    board: <int, CellPos?>{
      for (var id = 0; id < count; id++) id: board.positionOf(id),
    },
    tray: List<int>.of(trayOf(tester)),
  );
}

SemanticsNode _node(WidgetTester tester, ValueKey<String> key) =>
    tester.getSemantics(find.byKey(key));

/// The screen's own background: the theme's paper.
Color? _background(WidgetTester tester) =>
    tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;

void main() {
  setUpAll(loadTestPicture);

  group('VST-01 "Settings" shows the Settings in the box', () {
    for (final device in _devices) {
      for (final dark in <bool>[false, true]) {
        testWidgets('VST-01 ${device.name} ${dark ? 'dark' : 'light'}: '
            'Settings, Sound, Theme with its three choices, Keep screen on, '
            'Done; inside the screen, every row touched in 44 or more, the '
            'theme\'s card', (tester) async {
          final theme = ValueNotifier<ThemeMode>(
            dark ? ThemeMode.dark : ThemeMode.light,
          );
          final keep = ValueNotifier<bool>(false);
          addTearDown(theme.dispose);
          addTearDown(keep.dispose);
          await pumpVintage(
            tester,
            device: device,
            save: saveWith(3, const <int>[0, 1, 2]),
            onSoundAction: () {},
            themeSetting: theme,
            keepScreenOnSetting: keep,
          );
          await frames(tester, 600);
          await _openSettings(tester);
          final layout = liveLayout(tester);
          expect(_sheetTexts(tester), <String>[
            'Settings',
            'Sound',
            '\u203A',
            'Theme',
            'Light',
            'Dark',
            'Default',
            'Keep screen on',
            'Done',
          ]);
          expect(
            find.byKey(_ask),
            findsNothing,
            reason: 'the menu rows are gone',
          );
          final sheet = tester.getRect(find.byKey(_sheet));
          expect(sheet.width, 260);
          if (layout.landscape) {
            expect(sheet.left, layout.backRect.right + 8);
            expect(sheet.top, layout.safeRect.top);
          } else {
            // Upright the key is top right since the chat of
            // 29 Dec 2026: the box hangs under it, against
            // the right edge.
            expect(sheet.top - layout.backRect.bottom, 4);
            expect(sheet.right, closeTo(layout.safeRect.right, 0.01));
          }
          final safe = layout.safeRect.inflate(0.01);
          expect(safe.contains(sheet.topLeft), isTrue, reason: '$sheet');
          expect(safe.contains(sheet.bottomRight), isTrue, reason: '$sheet');
          for (final row in <ValueKey<String>>[_sound, _keepOn, _done]) {
            final rect = tester.getRect(find.byKey(row));
            expect(rect.height, greaterThanOrEqualTo(48), reason: '$row');
            expect(sheet.inflate(0.01).contains(rect.bottomRight), isTrue);
          }
          for (final choice in <ValueKey<String>>[_light, _dark, _default]) {
            final rect = tester.getRect(find.byKey(choice));
            // 48 tall, as every other key in the box (review
            // of the local round 13 build, section 3; it was
            // 44).
            expect(rect.height, greaterThanOrEqualTo(48), reason: '$choice');
            expect(rect.width, greaterThanOrEqualTo(44), reason: '$choice');
            expect(sheet.inflate(0.01).contains(rect.bottomRight), isTrue);
          }
          // The choice in force is filled with the deep
          // brass, its cream words at 4.5 to 1 or more; the
          // others are the card.
          final palette = VintagePalette.of(isDark: dark);
          final chosen = tester.getRect(find.byKey(dark ? _dark : _light));
          final other = tester.getRect(find.byKey(_default));
          final colours = await coloursAt(tester, <Offset>[
            chosen.centerLeft + const Offset(6, 0),
            other.centerLeft + const Offset(6, 0),
            Offset(
              sheet.right - 12,
              tester.getRect(find.byKey(_done)).center.dy,
            ),
          ]);
          expect(_distance(colours[0], VintagePalette.brassDeep), lessThan(12));
          final words = VintagePalette.onBrass.computeLuminance();
          final fill = colours[0].computeLuminance();
          expect((words + 0.05) / (fill + 0.05), greaterThanOrEqualTo(4.5));
          expect(_distance(colours[1], palette.card), lessThan(12));
          expect(_distance(colours[2], palette.card), lessThan(12));
          if (dark) {
            expect(colours[2].computeLuminance(), lessThan(0.1));
          } else {
            expect(colours[2].computeLuminance(), greaterThan(0.7));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('VST-02 Theme: the whole app at once, the game untouched', () {
    testWidgets('VST-02 a pick re-themes the screen behind the open box; no '
        'piece moves, nothing is saved or deleted, and the clock neither '
        'runs while the box is up nor starts again', (tester) async {
      var now = Duration.zero;
      final solved = <Duration>[];
      final dao = FakeDao();
      final theme = ValueNotifier<ThemeMode>(ThemeMode.light);
      final log = <Object>[];
      addTearDown(theme.dispose);
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3),
        dao: dao,
        clock: () => now,
        onSolved: solved.add,
        themeSetting: theme,
        settingsLog: log,
      );
      await frames(tester, 600);
      final before = _game(tester);
      final light = VintagePalette.of(isDark: false);
      final darkPalette = VintagePalette.of(isDark: true);
      expect(_background(tester), light.background);

      // Two seconds of play.
      now += const Duration(seconds: 2);
      await _openSettings(tester);
      final savesBefore = dao.saves.length;
      now += const Duration(seconds: 100);
      await tester.tap(find.byKey(_dark));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(log, <Object>[ThemeMode.dark]);
      expect(theme.value, ThemeMode.dark);
      // The screen behind the box is dark now, and the
      // box, still open on its Settings, is drawn dark.
      expect(_background(tester), darkPalette.background);
      expect(find.byKey(_done), findsOneWidget);
      final sheet = tester.getRect(find.byKey(_sheet));
      final card = await colourAt(
        tester,
        Offset(sheet.right - 12, tester.getRect(find.byKey(_done)).center.dy),
      );
      expect(_distance(card, darkPalette.card), lessThan(12), reason: '$card');
      expect(_node(tester, _dark).hasFlag(SemanticsFlag.isSelected), isTrue);
      expect(_node(tester, _light).hasFlag(SemanticsFlag.isSelected), isFalse);
      // The phone's own choice, then back to light.
      now += const Duration(seconds: 100);
      await tester.tap(find.byKey(_default));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(_light));
      await tester.pump(const Duration(milliseconds: 300));
      expect(log, <Object>[ThemeMode.dark, ThemeMode.system, ThemeMode.light]);
      // A second press on the choice in force changes
      // nothing.
      await tester.tap(find.byKey(_light));
      await tester.pump(const Duration(milliseconds: 300));
      expect(log, hasLength(3));
      now += const Duration(seconds: 100);
      await tester.tap(find.byKey(_done));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);

      final after = _game(tester);
      expect(after.board, before.board, reason: 'no piece moved');
      expect(after.tray, before.tray, reason: 'the tray as it was');
      await flushSaves(tester);
      expect(dao.deletes, isEmpty, reason: 'nothing deleted');
      expect(dao.saves.length, savesBefore, reason: 'nothing saved');

      // One more second of play, then the last piece:
      // three seconds in all.
      now += const Duration(seconds: 1);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 3)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('VST-02 "Default" follows the phone: dark when the phone is '
        'dark', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final theme = ValueNotifier<ThemeMode>(ThemeMode.light);
      addTearDown(theme.dispose);
      await pumpVintage(tester, device: a23Portrait, themeSetting: theme);
      await frames(tester, 600);
      await _openSettings(tester);
      await tester.tap(find.byKey(_default));
      // The app's theme takes a short animation.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(theme.value, ThemeMode.system);
      expect(_background(tester), VintagePalette.of(isDark: true).background);
    });
  });

  group('VST-03 Keep screen on: the hold follows at once', () {
    testWidgets('VST-03 on during a game: the screen asks for the hold now; '
        'off: it lets it go now; the game untouched', (tester) async {
      final keep = ValueNotifier<bool>(false);
      final log = <Object>[];
      final playing = <bool>[];
      addTearDown(keep.dispose);
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[0, 1, 2]),
        dao: dao,
        keepScreenOnSetting: keep,
        settingsLog: log,
        onPlayingChanged: playing.add,
      );
      await frames(tester, 600);
      final before = _game(tester);
      await _openSettings(tester);
      expect(_node(tester, _keepOn).hasFlag(SemanticsFlag.isToggled), isFalse);
      await tester.tap(find.byKey(_keepOn));
      await tester.pump(const Duration(milliseconds: 300));
      expect(log, <Object>[true]);
      expect(keep.value, isTrue);
      expect(playing, <bool>[true], reason: 'told again: a game is on');
      expect(_node(tester, _keepOn).hasFlag(SemanticsFlag.isToggled), isTrue);
      // The switch is drawn on: its knob is at the right.
      final knob = tester.getRect(
        find.descendant(
          of: find.byKey(_keepOn),
          matching: find.byKey(const ValueKey('vintage-settings-switch')),
        ),
      );
      final colours = await coloursAt(tester, <Offset>[
        knob.centerRight - const Offset(8, 0),
        knob.centerLeft + const Offset(6, 0),
      ]);
      expect(_distance(colours[0], VintagePalette.onBrass), lessThan(24));
      expect(_distance(colours[1], VintagePalette.brass), lessThan(24));
      // A tap anywhere on the row turns it off again.
      await tester.tapAt(
        tester.getRect(find.byKey(_keepOn)).centerLeft + const Offset(20, 0),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(log, <Object>[true, false]);
      expect(playing, <bool>[true, true]);
      await tester.tap(find.byKey(_done));
      await tester.pump(const Duration(milliseconds: 300));
      final after = _game(tester);
      expect(after.board, before.board);
      expect(after.tray, before.tray);
      await flushSaves(tester);
      expect(dao.deletes, isEmpty);
    });

    // Round 13: at 100% there is no top bar, so the box
    // and its Settings are not there to change anything
    // (chat, 24 Dec 2026: the two icons go).
    testWidgets('VST-03 at 100% (the story): the screen says no game is on, '
        'so the display is not held for the story; no menu is left to '
        'change it', (tester) async {
      final keep = ValueNotifier<bool>(true);
      final playing = <bool>[];
      addTearDown(keep.dispose);
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3),
        keepScreenOnSetting: keep,
        onPlayingChanged: playing.add,
      );
      await frames(tester, 600);
      await placeFirstHome(tester);
      await settleFinish(tester);
      expect(playing, <bool>[false]);
      expect(find.byKey(_restart).hitTestable(), findsNothing);
      await tester.tapAt(liveLayout(tester).backRect.center);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);
      expect(keep.value, isTrue);
      expect(playing, <bool>[false]);
    });
  });

  group('VST-04 Done, and every other way out', () {
    testWidgets('VST-04 Done, a touch outside, Restart again, the system '
        'back: each closes the box and leaves the game; the box opens on its '
        'question again', (tester) async {
      final theme = ValueNotifier<ThemeMode>(ThemeMode.light);
      addTearDown(theme.dispose);
      await pumpVintage(
        tester,
        device: a23Portrait,
        save: saveWith(3, const <int>[0, 1, 2]),
        themeSetting: theme,
      );
      await frames(tester, 600);
      final before = _game(tester);
      final ways = <String, Future<void> Function()>{
        'Done': () => tester.tap(find.byKey(_done)),
        'outside': () =>
            tester.tapAt(cellCentre(liveLayout(tester), const CellPos(2, 2))),
        'Restart again': () => tester.tap(find.bySemanticsLabel('Close')),
        'back': () async {
          await tester.binding.handlePopRoute();
        },
      };
      for (final way in ways.entries) {
        await _openSettings(tester);
        expect(find.byKey(_done), findsOneWidget, reason: way.key);
        await way.value();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byKey(_sheet), findsNothing, reason: way.key);
        expect(find.byKey(_restart), findsOneWidget, reason: way.key);
        await tester.tap(find.byKey(_restart));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byKey(_ask), findsOneWidget, reason: '${way.key}: asks');
        expect(find.byKey(_done), findsNothing, reason: way.key);
        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pump(const Duration(milliseconds: 300));
      }
      final after = _game(tester);
      expect(after.board, before.board);
      expect(after.tray, before.tray);
      expect(tester.takeException(), isNull);
    });
  });

  group('VST-05 what is wired, is shown', () {
    testWidgets('VST-05 only the Sound sheet wired: Settings has Sound and '
        'Done', (tester) async {
      await pumpVintage(tester, device: barsPortrait, onSoundAction: () {});
      await frames(tester, 600);
      await _openSettings(tester);
      expect(_sheetTexts(tester), <String>[
        'Settings',
        'Sound',
        '\u203A',
        'Done',
      ]);
    });

    testWidgets('VST-05 only Keep screen on wired: Settings has it and Done; '
        'without any, the box has no Settings', (tester) async {
      final keep = ValueNotifier<bool>(true);
      addTearDown(keep.dispose);
      await pumpVintage(
        tester,
        device: barsPortrait,
        keepScreenOnSetting: keep,
      );
      await frames(tester, 600);
      await _openSettings(tester);
      expect(_sheetTexts(tester), <String>[
        'Settings',
        'Keep screen on',
        'Done',
      ]);
      expect(_node(tester, _keepOn).hasFlag(SemanticsFlag.isToggled), isTrue);
      await leaveScreen(tester);
      await pumpVintage(tester, device: barsPortrait);
      await frames(tester, 600);
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_settings), findsNothing);
    });
  });

  group('VST-06 for a screen reader', () {
    testWidgets('VST-06 the box is named "Settings"; each theme choice is a '
        'button with its state and the main menu\'s name; Keep screen on is a '
        'switch', (tester) async {
      final handle = tester.ensureSemantics();
      final theme = ValueNotifier<ThemeMode>(ThemeMode.system);
      final keep = ValueNotifier<bool>(false);
      addTearDown(theme.dispose);
      addTearDown(keep.dispose);
      await pumpVintage(
        tester,
        device: mockPortrait,
        onSoundAction: () {},
        themeSetting: theme,
        keepScreenOnSetting: keep,
      );
      await frames(tester, 600);
      await _openSettings(tester);
      expect(find.bySemanticsLabel('Settings'), findsOneWidget);
      expect(find.bySemanticsLabel('Start this puzzle again?'), findsNothing);
      for (final (key, label, selected) in <(ValueKey<String>, String, bool)>[
        (_light, 'Theme: Light mode', false),
        (_dark, 'Theme: Dark mode', false),
        (_default, 'Theme: Default', true),
      ]) {
        final node = _node(tester, key);
        expect(node.label, label);
        expect(node.hasFlag(SemanticsFlag.isButton), isTrue, reason: label);
        expect(node.hasFlag(SemanticsFlag.isSelected), selected, reason: label);
        expect(
          node.hasFlag(SemanticsFlag.isInMutuallyExclusiveGroup),
          isTrue,
          reason: label,
        );
      }
      final keepNode = _node(tester, _keepOn);
      expect(keepNode.label, 'Keep screen on');
      expect(keepNode.hasFlag(SemanticsFlag.hasToggledState), isTrue);
      expect(_node(tester, _sound).label, 'Sound');
      expect(_node(tester, _done).label, 'Done');
      handle.dispose();
    });
  });

  group('VST-07 the largest text sizes', () {
    for (final device in <Device>[
      a23Landscape,
      Device('568x320', Size(568, 320)),
      a23Portrait,
    ]) {
      for (final scale in <double>[1.35, 2]) {
        testWidgets('VST-07 ${device.name} at text size $scale: the box stays '
            'inside the screen, scrolls if it must, and Done can be reached', (
          tester,
        ) async {
          final theme = ValueNotifier<ThemeMode>(ThemeMode.light);
          final keep = ValueNotifier<bool>(false);
          addTearDown(theme.dispose);
          addTearDown(keep.dispose);
          await pumpVintage(
            tester,
            device: device,
            textScale: scale,
            onSoundAction: () {},
            themeSetting: theme,
            keepScreenOnSetting: keep,
          );
          await frames(tester, 600);
          await _openSettings(tester);
          final layout = liveLayout(tester);
          final sheet = tester.getRect(find.byKey(_sheet));
          final safe = layout.safeRect.inflate(0.01);
          expect(safe.contains(sheet.topLeft), isTrue, reason: '$sheet');
          expect(
            sheet.bottom,
            lessThanOrEqualTo(layout.safeRect.bottom + 0.01),
            reason: '$sheet',
          );
          await tester.ensureVisible(find.byKey(_done));
          await tester.pump();
          final done = tester.getRect(find.byKey(_done));
          expect(
            math.min(done.bottom, sheet.bottom) - math.max(done.top, sheet.top),
            greaterThan(24),
            reason: 'Done in view',
          );
          await tester.tap(find.byKey(_done));
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byKey(_sheet), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
