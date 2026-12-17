// Contract MENU-1 §4.2 — the MENU-1 shell cases:
// the four persistence scenarios (MENU-T1-32..35),
// the in-game Sound overlay (T1-36..38), the
// wakelock seam (T1-39), the no-seam shell (T1-40),
// the resize case (T1-49), the live summary sync
// (T1-50) and the paywall sync (T1-52). Written
// and hash-locked BEFORE the feat exists
// (stacked-PR process): every case that needs the
// shell to wire the Menu is RED by design on the
// stub branch; the pure-loader migration case
// (T1-34) and the no-seam case (T1-40) hold.
// Persistence cases use a REAL ProgressDao on a
// REAL database file — never a map fake (§5.1).
// The Generator must not edit, skip, or loosen
// these tests.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/menu/menu_store_screen.dart';
import 'package:game_puzzle/features/menu/sound_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/settings/settings_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/audioplayers_sound_service.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/services/analytics_service.dart';
import 'package:game_puzzle/services/sound_backend.dart';
import 'package:game_puzzle/services/sound_settings_store.dart';
import 'package:game_puzzle/theme/theme_mode_store.dart';

import '../services/fake_sound_service.dart';
import '../helpers/fake_analytics.dart';
import '../helpers/fake_entitlement.dart';
import '../helpers/fake_menu_services.dart';

String _manifestTwo() => _manifestOf(const ['a1p1', 'a1p2']);

/// MENU-T1-52 needs a print past the free band:
/// the first two prints of a theme are always open
/// (GameConfig.freePuzzlesPerTheme = 2, SA-ENT-2),
/// so only a third one is locked before the buy.
String _manifestOf(List<String> ids) => jsonEncode([
  for (final id in ids)
    {
      'image_id': id,
      'theme': 'animals',
      'level': 1,
      'title': 'Title $id',
      'creator': {'name': 'A Creator'},
      'creation_year': 1900,
      'source': {'institution': 'A Museum'},
      'rights': {'status': 'cc0'},
      'image': {'file': 'animals/$id.jpg'},
      'text': {'en': 'A sentence for $id.', 'en_word': 'One two.'},
      'reviewed_by': 'James',
      'reviewed_on': '2026-12-02',
    },
]);

AssetLoader _fakeLoader() =>
    AssetLoader(loadString: (_) async => _manifestTwo());

AssetLoader _fakeLoaderThree() => AssetLoader(
  loadString: (_) async => _manifestOf(const ['a1p1', 'a1p2', 'a1p3']),
);

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Menu'));
  await _pumpReal(tester);
  expect(find.byType(MenuScreen), findsOneWidget);
}

Future<void> _openSound(WidgetTester tester) async {
  await _openMenu(tester);
  await tester.tap(find.byKey(const ValueKey('menu-row-sound')));
  await _pumpReal(tester);
  expect(find.byType(SoundScreen), findsOneWidget);
}

Future<void> _openSetting(WidgetTester tester) async {
  await _openMenu(tester);
  await tester.tap(find.byKey(const ValueKey('menu-row-setting')));
  await _pumpReal(tester);
  expect(find.byType(SettingsScreen), findsOneWidget);
}

Future<void> _backViaDisc(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Back'));
  await _pumpReal(tester);
}

Future<void> _startJigsaw(WidgetTester tester) async {
  await tester.tap(find.text('Animals'));
  await _pumpReal(tester);
  await tester.tap(find.byKey(const ValueKey('puzzle-card-a1p1')));
  await _pumpReal(tester);
  expect(find.byType(ModeSelectScreen), findsOneWidget);
  await tester.tap(find.text('Jigsaw'));
  await _pumpReal(tester);
  expect(find.byType(JigsawPlayScreen), findsOneWidget);
}

// --- Board geometry (the locked sound_hook_test
// recipe: emulator surface 1080x2340 @ 2.75, a
// 3x3 board whose side is the width minus 32). ---

void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

double _boardSide(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio - 32;

double _cell(WidgetTester tester) => _boardSide(tester) / 3;

Offset _cellCenter(WidgetTester tester, int row, int col) {
  final cell = _cell(tester);
  return Offset(16 + cell * (col + 0.5), 56 + cell * (row + 0.5));
}

double _trayScroll = 0;

double _trayCenterY(WidgetTester tester) => 56 + _boardSide(tester) + 8 + 56;

Offset _slotCenter(WidgetTester tester, int slot) {
  final cell = _cell(tester);
  return Offset(16 + cell * (slot + 0.5) - _trayScroll, _trayCenterY(tester));
}

Future<void> _scrollTrayTo(WidgetTester tester, int slot) async {
  final cell = _cell(tester);
  final contentCenter = 16 + cell * (slot + 0.5);
  final maxScroll = cell * 9 - _boardSide(tester);
  final desired = contentCenter - (16 + _boardSide(tester) / 2);
  final target = desired.clamp(0.0, maxScroll);
  final delta = target - _trayScroll;
  if (delta == 0) return;
  final gesture = await tester.startGesture(
    Offset(16 + _boardSide(tester) / 2, _trayCenterY(tester)),
  );
  await gesture.moveBy(Offset(-delta, 0));
  await tester.pump();
  await gesture.up();
  await tester.pump();
  _trayScroll = target;
}

Future<void> _dragFromTray(WidgetTester tester, int slot, Offset to) async {
  await _scrollTrayTo(tester, slot);
  final gesture = await tester.startGesture(_slotCenter(tester, slot));
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

/// Drags the next not-yet-home tray piece onto
/// its home cell. Tray slots are stable: every
/// piece keeps its deal-order slot and a placed
/// piece leaves a gap (S3-08 §5.3; the painter and
/// the hit-test both use trayOrder.indexOf), so the
/// slot is the piece's index in the full deal order.
Future<void> _placeNextHome(WidgetTester tester) async {
  final painter = _painter(tester);
  final board = painter.board;
  final visible = painter.trayOrder.order
      .where((id) => !board.isHome(id))
      .toList();
  final piece = visible.first;
  final home = board.homeOf(piece);
  await _dragFromTray(
    tester,
    painter.trayOrder.order.indexOf(piece),
    _cellCenter(tester, home.row, home.col),
  );
}

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('menu_shell_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  testWidgets(
    'MENU-T1-32 P1 cold-kill: values changed through the UI are read back from a reopened database file',
    (tester) async {
      final dao = ProgressDao(openDb());
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await _pumpReal(tester);

      await _openSound(tester);
      await tester.tap(
        find.byKey(const ValueKey('settings-music-toggle')),
      );
      await _pumpReal(tester);
      await tester.tap(find.text('Off'));
      await _pumpReal(tester);
      await _backViaDisc(tester);
      await _openSetting(tester);
      await tester.tap(
        find.byKey(const ValueKey('settings-keep-screen-on-toggle')),
      );
      await _pumpReal(tester);

      // The process is killed: the tree goes away,
      // the database closes, a brand-new database
      // opens over the same file (§5.1 — <50ms
      // write-to-flush, read back whole).
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final dao2 = ProgressDao(openDb());
      final sound = await loadInitialSoundSettings(dao2);
      expect(sound.musicEnabled, isFalse);
      expect(sound.soundEnabled, isTrue);
      final menu = await loadInitialMenuSettings(dao2, hasVibrator: true);
      expect(menu.snapFeedback, SnapFeedback.off);
      expect(menu.keepScreenOn, isTrue);
    },
  );

  testWidgets(
    'MENU-T1-33 P2 rebuild: a brightness flip and a resize across the wide threshold keep the stored values',
    (tester) async {
      final dao = ProgressDao(openDb());
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await _pumpReal(tester);
      await _openSound(tester);
      await tester.tap(find.text('Off'));
      await _pumpReal(tester);
      expect(await dao.getSetting(snapFeedbackSettingKey), 'off');

      // A configuration change rebuilds the whole
      // tree (dark mode, then a resize across the
      // 1024dp wide threshold and back).
      tester.platformDispatcher.platformBrightnessTestValue =
          Brightness.dark;
      addTearDown(
        tester.platformDispatcher.clearPlatformBrightnessTestValue,
      );
      tester.view.physicalSize = const Size(1180, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpReal(tester);
      tester.view.physicalSize = const Size(800, 1280);
      await _pumpReal(tester);

      expect(await dao.getSetting(snapFeedbackSettingKey), 'off');
      expect(find.byType(SoundScreen), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Off')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
    },
  );

  testWidgets(
    'MENU-T1-34 P3 migration: a store holding only the old keys resolves the new defaults and gains no new key',
    (tester) async {
      final dao = ProgressDao(openDb());
      // Only pre-MENU-1 keys exist (the upgrade
      // case): music off, effects on, dark theme.
      await dao.setSetting(musicEnabledSettingKey, 'off');
      await dao.setSetting(soundEnabledSettingKey, 'on');
      await dao.setSetting(
        themeModeSettingKey,
        themeModeSettingValue(ThemeMode.dark),
      );

      final menu = await loadInitialMenuSettings(dao, hasVibrator: true);
      expect(menu.snapFeedback, SnapFeedback.haptic);
      expect(menu.keepScreenOn, isFalse);
      // The old loaders are untouched by the new
      // keys' absence.
      final sound = await loadInitialSoundSettings(dao);
      expect(sound.musicEnabled, isFalse);
      expect(sound.soundEnabled, isTrue);
      expect(await loadInitialThemeMode(dao), ThemeMode.dark);
      // Resolving a default writes nothing.
      expect(await dao.getSetting(snapFeedbackSettingKey), isNull);
      expect(await dao.getSetting(keepScreenOnSettingKey), isNull);
    },
  );

  testWidgets(
    'MENU-T1-35 P4 clear-cache: the settings survive the app cache being wiped, because they live in the database',
    (tester) async {
      final dao = ProgressDao(openDb());
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await _pumpReal(tester);
      await _openSound(tester);
      await tester.tap(
        find.byKey(const ValueKey('settings-sound-toggle')),
      );
      await _pumpReal(tester);
      await tester.tap(find.text('Off'));
      await _pumpReal(tester);

      // The temporary cache goes (the shape a
      // clear-cache takes); the database file,
      // which lives outside it, is untouched. The
      // wipe runs on the real event loop — a
      // dart:io await in the test body would
      // deadlock in the FakeAsync zone.
      await tester.runAsync(() async {
        final cacheDir = await Directory.systemTemp.createTemp(
          'menu_cache',
        );
        await cacheDir.delete(recursive: true);
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      final dao2 = ProgressDao(openDb());
      await tester.pumpWidget(
        MyApp(
          dao: dao2,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await _pumpReal(tester);
      await _openSound(tester);
      final soundSwitch = tester.widget<Switch>(
        find.byKey(const ValueKey('settings-sound-toggle')),
      );
      expect(soundSwitch.value, isFalse);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Off')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
    },
  );

  testWidgets(
    'MENU-T1-36 the in-game Sound action opens the Sound surface over the live game; a change lands on the service at once and closing returns to the same game',
    (tester) async {
      _useEmulatorSurface(tester);
      _trayScroll = 0;
      final sound = FakeSoundService();
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: sound,
        ),
      );
      await _pumpReal(tester);
      await _startJigsaw(tester);
      await _placeNextHome(tester);
      final placedBefore = _painter(tester).board.placedCount;
      expect(placedBefore, greaterThan(0));

      await tester.tap(find.bySemanticsLabel('Sound'));
      await _pumpReal(tester);
      // The surface is up AND the game is still
      // underneath it (§2.5 — an overlay, not a
      // navigation away).
      expect(find.byType(SoundScreen), findsOneWidget);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('settings-music-toggle')),
      );
      await _pumpReal(tester);
      expect(sound.setMusicEnabledCalls, contains(false));

      await _backViaDisc(tester);
      expect(find.byType(SoundScreen), findsNothing);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      expect(_painter(tester).board.placedCount, placedBefore);
    },
  );

  testWidgets(
    'MENU-T1-37 the Words overlay edits the same store: the Menu summary shows the new feedback after closing',
    (tester) async {
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await _pumpReal(tester);
      await tester.tap(find.text('Animals'));
      await _pumpReal(tester);
      await tester.tap(find.byKey(const ValueKey('puzzle-card-a1p1')));
      await _pumpReal(tester);
      await tester.tap(find.text('Words'));
      await _pumpReal(tester);
      expect(find.byType(WordPlayScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Sound'));
      await _pumpReal(tester);
      expect(find.byType(SoundScreen), findsOneWidget);
      await tester.tap(find.text('Off'));
      await _pumpReal(tester);
      await _backViaDisc(tester);
      expect(find.byType(WordPlayScreen), findsOneWidget);

      // Back out to Home and into the Menu: the
      // summary reads the value set in the game.
      await tester.pageBack();
      await _pumpReal(tester);
      await tester.pageBack();
      await _pumpReal(tester);
      await _openMenu(tester);
      expect(
        find.text('Music on · Effects on · Feedback: Off'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'MENU-T1-38 the feedback switch is live mid-game: Chime sounds the first placement, Haptic taps the second, with no restart',
    (tester) async {
      _useEmulatorSurface(tester);
      _trayScroll = 0;
      final backend = FakeSoundBackend();
      final haptics = FakeHapticsService();
      final snap = ValueNotifier<SnapFeedback>(SnapFeedback.chime);
      addTearDown(snap.dispose);
      final service = AudioplayersSoundService(
        backend: backend,
        snapFeedbackSource: snap,
        hapticsService: haptics,
      );
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: service,
          snapFeedbackSource: snap,
          hapticsService: haptics,
        ),
      );
      await _pumpReal(tester);
      await _startJigsaw(tester);

      int placeSounds() => backend.playSfxCalls
          .where((e) => e == SoundEffect.place)
          .length;

      await _placeNextHome(tester);
      await tester.pumpAndSettle();
      expect(placeSounds(), 1);
      expect(haptics.lightImpactCount, 0);

      // Flip to Haptic through the overlay, then
      // place the next piece in the same game.
      await tester.tap(find.bySemanticsLabel('Sound'));
      await _pumpReal(tester);
      await tester.tap(find.text('Haptic'));
      await _pumpReal(tester);
      await _backViaDisc(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);

      await _placeNextHome(tester);
      await tester.pumpAndSettle();
      expect(placeSounds(), 1);
      expect(haptics.lightImpactCount, 1);
      expect(_painter(tester).board.placedCount, 2);
    },
  );

  testWidgets(
    'MENU-T1-39 Keep screen on reaches the wakelock seam for the length of a game and is released on exit',
    (tester) async {
      final wakelock = FakeWakelockService();
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          wakelockService: wakelock,
        ),
      );
      await _pumpReal(tester);
      await _openSetting(tester);
      await tester.tap(
        find.byKey(const ValueKey('settings-keep-screen-on-toggle')),
      );
      await _pumpReal(tester);
      await _backViaDisc(tester);
      await _backViaDisc(tester);

      await _startJigsaw(tester);
      expect(wakelock.calls, contains(true));
      await tester.pageBack();
      await _pumpReal(tester);
      expect(find.byType(JigsawPlayScreen), findsNothing);
      expect(wakelock.calls.last, isFalse);
      // Off the mode select, back to Home.
      await tester.pageBack();
      await _pumpReal(tester);

      // With the setting off, entering a game
      // never asks for the screen.
      wakelock.calls.clear();
      await _openSetting(tester);
      await tester.tap(
        find.byKey(const ValueKey('settings-keep-screen-on-toggle')),
      );
      await _pumpReal(tester);
      await _backViaDisc(tester);
      await _backViaDisc(tester);
      // Home again with the Animals drawer still open
      // (UI-5 E5 + MENU-1 §2.2.4): start the game from
      // the open drawer — a tap on its open folio head
      // would close it (UI-5 §2.4.1).
      await tester.tap(find.byKey(const ValueKey('puzzle-card-a1p1')));
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      expect(wakelock.calls, isNot(contains(true)));
    },
  );

  testWidgets(
    'MENU-T1-40 the shell with no new seams builds and the new surfaces build standalone',
    (tester) async {
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await _pumpReal(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(MenuScreen), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: const SoundScreen(
            musicEnabled: true,
            soundEnabled: true,
            snapFeedback: SnapFeedback.off,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'MENU-T1-49 a resize while Settings is open keeps the screen and its place in the stack; the music starts exactly once',
    (tester) async {
      final sound = FakeSoundService();
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: sound,
        ),
      );
      await _pumpReal(tester);
      await _openSetting(tester);

      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpReal(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
      tester.view.physicalSize = const Size(1024, 768);
      await _pumpReal(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
      tester.view.physicalSize = const Size(1180, 820);
      await _pumpReal(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);

      await _backViaDisc(tester);
      expect(find.byType(MenuScreen), findsOneWidget);
      await _backViaDisc(tester);
      expect(find.byType(MenuScreen), findsNothing);
      // No rebuild of the tree restarted the
      // music stream (§2.1.2).
      expect(sound.startCount, 1);
    },
  );

  testWidgets(
    'MENU-T1-50 the Sound summary is re-read from the live values the first frame after returning — by the disc and by the system gesture',
    (tester) async {
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await _pumpReal(tester);
      await _openSound(tester);
      await tester.tap(
        find.byKey(const ValueKey('settings-music-toggle')),
      );
      await _pumpReal(tester);
      await tester.tap(find.text('Off'));
      await _pumpReal(tester);

      await _backViaDisc(tester);
      // The very first settled frame back on the
      // Menu already carries the new string —
      // the summary is built from the live values,
      // never a cached copy (§5.2).
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(
        find.text('Music off · Effects on · Feedback: Off'),
        findsOneWidget,
      );

      // Twin path: change again and come back by
      // the system back gesture instead.
      await tester.tap(find.byKey(const ValueKey('menu-row-sound')));
      await _pumpReal(tester);
      await tester.tap(
        find.byKey(const ValueKey('settings-music-toggle')),
      );
      await _pumpReal(tester);
      await tester.binding.handlePopRoute();
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(
        find.text('Music on · Effects on · Feedback: Off'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'MENU-T1-52 buying from the Menu store unlocks the locked print on Home and the open theme drawer survives the round trip',
    (tester) async {
      final dao = ProgressDao(openDb());
      final fake = DebugFakeStore(
        dao: dao,
        entitlementId: 'level1',
        productId: 'level1_pack',
      );
      final analytics = FakeAnalyticsSink();
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoaderThree(),
          entitlementService: fake,
          storeService: fake,
          analytics: SinkAnalyticsService(analytics),
        ),
      );
      await _pumpReal(tester);

      // Open the Animals drawer; a1p3 (past the free
      // band) is locked. The label sits on the tile's
      // Semantics wrapper, not on the keyed Card.
      await tester.tap(find.text('Animals'));
      await _pumpReal(tester);
      expect(
        find.bySemanticsLabel('Puzzle 3, Title a1p3, locked'),
        findsOneWidget,
      );

      await _openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('menu-row-store')));
      await _pumpReal(tester);
      expect(find.byType(MenuStoreScreen), findsOneWidget);
      expect(
        analytics.events.where((e) => e.name == 'paywall_view').length,
        1,
      );
      await tester.tap(find.text('Buy for FAKE STORE'));
      await _pumpReal(tester);
      expect(find.text('Owned'), findsOneWidget);

      await _backViaDisc(tester);
      await _backViaDisc(tester);
      // Home again: the drawer is still open and
      // the print is unlocked (SA-PS-5 via
      // §2.6.4).
      expect(
        find.bySemanticsLabel('Puzzle 3, Title a1p3'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 3, Title a1p3, locked'),
        findsNothing,
      );
    },
  );
}
