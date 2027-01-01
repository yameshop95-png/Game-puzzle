// P0 widget tests of the vintage play screen inside the
// app shell (lib/app.dart), with the switch on.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), from the P0 test list on
// issue #2 (comment 7964381066): cases CLS-09, VGR-11,
// WF-01, WF-02 and WF-03 — and the shell half of
// VBUG-02 (bug 2 of the review, comment 7964270312).
// The Generator must not edit, skip or loosen these
// tests.
//
// These run the whole app: a real database in a
// temporary folder, the real pictures of two paintings
// from content/, and the shell's own navigation. The
// switch is the `vintagePlay` argument of MyApp, which
// the build sets from PAPERFOX_VINTAGE_PLAY (off unless
// the build turns it on).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_layout.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/menu/sound_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/settings/settings_screen.dart';
import 'package:game_puzzle/features/vintage_play/vintage_flag.dart';
import 'package:game_puzzle/features/vintage_play/vintage_hint_count.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/services/wakelock_service.dart';
import 'package:game_puzzle/theme/theme_mode_store.dart';

import '../../helpers/fake_entitlement.dart';
import 'vintage_test_harness.dart';

/// The order PLAY-1 §2.13(A) pins for a1p1 at 3 x 3.
const _a1p1Colour = <int>[1, 2, 0, 4, 8, 7, 5, 6, 3];

Map<String, Object?> _record(
  String id,
  String title, {
  List<double>? focal,
  String theme = 'animals',
}) => {
  'image_id': id,
  'theme': theme,
  'level': 1,
  'title': title,
  'creator': {'name': 'Rosa Bonheur', 'anonymous': false, 'death_year': 1899},
  'creation_year': 1879,
  'source': {
    'institution': 'the_met',
    'object_url': 'https://www.metmuseum.org/art/collection/search/435703',
    'record_id': '435703',
    'license_text': 'CC0 1.0 (The Met Open Access policy)',
    'license_evidence_url':
        'https://www.metmuseum.org/about-the-met/policies-and-documents/open-access',
    'retrieved_on': '2026-11-28',
  },
  'rights': {
    'status': 'cc0',
    'contains_identifiable_person': false,
    'trademark_or_logo': false,
  },
  'image': {
    'file': 'images/$id.jpg',
    'sha256':
        'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
    'short_side_px': 3085,
    'phash': '4d1d169899908684',
  },
  'focal': ?focal,
  if (focal != null) 'jigsaw_framing': 'focal_crop',
  'text': {'en': 'A sample picture.'},
  'reviewed_by': 'James',
  'reviewed_on': '2026-11-28',
};

/// Two paintings of one theme and one of another:
/// a1p1 carries the focal point the real manifest
/// gives it; space_1_01 stands outside Animals so
/// the ALB-T1-18 exit cases can tell the wall OF A
/// THEME from the wall's first room (review round
/// 3, item 8 — with an Animals painting the two
/// are the same room and the cases could not
/// fail).
AssetLoader _loader() => AssetLoader(
  loadString: (_) async => jsonEncode([
    _record('a1p1', 'Weaning the Calves', focal: const [-0.15, -0.1]),
    _record('a1p2', 'Second Painting'),
    _record('space_1_01', 'First Space Painting', theme: 'space'),
  ]),
);

/// The shell's own DAO, writing to a real database, that
/// also writes down what it was asked.
class _ShellDao extends ProgressDao {
  _ShellDao(super.db);

  final List<String> log = <String>[];
  final List<({String imageId, String mode, int? timeSeconds})> solved =
      <({String imageId, String mode, int? timeSeconds})>[];

  @override
  Future<void> markSolved(
    String imageId,
    String mode, {
    required DateTime solvedAt,
    int? timeSeconds,
  }) {
    log.add('solved $imageId');
    solved.add((imageId: imageId, mode: mode, timeSeconds: timeSeconds));
    return super.markSolved(
      imageId,
      mode,
      solvedAt: solvedAt,
      timeSeconds: timeSeconds,
    );
  }

  @override
  Future<void> deleteInProgress(String imageId, int gridSize) {
    log.add('delete $imageId $gridSize');
    return super.deleteInProgress(imageId, gridSize);
  }

  @override
  Future<void> saveInProgress(InProgressSave save) {
    log.add('save ${save.imageId} ${save.gridSize}');
    return super.saveInProgress(save);
  }
}

/// A shell database whose writes of a hints count fail
/// (round 23: the save and its count are one
/// transaction).
class _CountFailsDao extends _ShellDao {
  _CountFailsDao(super.db);

  int countWrites = 0;

  @override
  Future<void> setSetting(String key, String value) {
    if (key.startsWith('vintage_hints_used/')) {
      countWrites++;
      throw StateError('the disk is full');
    }
    return super.setSetting(key, value);
  }
}

/// A shell database whose save of one painting cannot
/// be read (round 23: the shell deletes it, and ends its
/// hints used with it).
class _SaveUnreadableDao extends _ShellDao {
  _SaveUnreadableDao(super.db);

  @override
  Future<InProgressSave?> inProgressFor(String imageId, int gridSize) =>
      Future<InProgressSave?>.error(StateError('the row is unreadable'));
}

class _Wakelock implements WakelockService {
  final List<bool> calls = <bool>[];

  @override
  void setKeepScreenOn(bool on) => calls.add(on);
}

/// Lets real work (the database, the pictures) run, then
/// draws.
Future<void> _real(WidgetTester tester, [int ms = 50]) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  await tester.pump();
}

/// For the shell's own screens (nothing there animates
/// for ever).
Future<void> _settle(WidgetTester tester) async {
  await _real(tester);
  await tester.pumpAndSettle();
}

/// For the vintage screen, where pumpAndSettle would
/// wait for ever on the story's nodding chevron.
Future<void> _run(WidgetTester tester, [int ms = 3000]) async {
  await _real(tester);
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await _real(tester);
}

/// Waits until the vintage screen is up and its tray is
/// dealt (a new game first measures the picture's
/// colours, which is real work).
Future<void> _untilDealt(WidgetTester tester) async {
  for (var i = 0; i < 400; i++) {
    final painter = find.byType(VintagePlayScreen).evaluate().isEmpty
        ? null
        : trayPainterOrNull(tester);
    if (painter != null && painter.trayPieces.isNotEmpty) return;
    await _real(tester, 25);
    await tester.pump(const Duration(milliseconds: 25));
  }
  fail('the vintage screen never dealt its tray');
}

VintagePlayScreen _vintage(WidgetTester tester) =>
    tester.widget<VintagePlayScreen>(find.byType(VintagePlayScreen));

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
    dir = await Directory.systemTemp.createTemp('vintage_shell_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  Future<void> startApp(
    WidgetTester tester,
    ProgressDao dao, {
    required bool vintagePlay,
    SoundRecorder? sound,
    _Wakelock? wakelock,
  }) async {
    phone(tester);
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: _loader(),
        entitlementService: FakeEntitlementService(const {}),
        soundService: sound,
        wakelockService: wakelock,
        vintagePlay: vintagePlay,
      ),
    );
    await _settle(tester);
  }

  /// Home, the Collection Archive line, the
  /// Gallery wall (Animals first), the painting,
  /// its mode select. (ALBUM-1 port.)
  Future<void> openModeSelect(WidgetTester tester, String id) async {
    // Home is one unscrolling screen (the approved
    // layout): the Archive line stands at its foot.
    await _settle(tester);
    await tester.tap(find.textContaining('Collection Archive'));
    await _settle(tester);
    await tester.tap(find.byKey(ValueKey('wall-tile-$id')));
    await _settle(tester);
    expect(find.byType(ModeSelectScreen), findsOneWidget);
  }

  Future<void> startJigsaw(WidgetTester tester, {String? grid}) async {
    if (grid != null) {
      await tester.tap(find.text(grid));
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.tap(find.text('Jigsaw'));
    await _real(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await _real(tester);
  }

  InProgressSave save8(int elapsedMs) => InProgressSave(
    imageId: 'a1p1',
    gridSize: 3,
    placed: {
      'gridSize': 3,
      'placed': {
        for (final id in [0, 1, 2, 3, 4, 5, 6, 7]) '$id': [id ~/ 3, id % 3],
      },
    },
    trayOrder: const [8, 0, 1, 2, 3, 4, 5, 6, 7],
    elapsedMs: elapsedMs,
    updatedAt: DateTime(2026, 12, 22),
  );

  /// The same one-piece-left save for the Space
  /// painting (ALB-T1-18, review round 3 item 8).
  InProgressSave saveSpace8(int elapsedMs) => InProgressSave(
    imageId: 'space_1_01',
    gridSize: 3,
    placed: {
      'gridSize': 3,
      'placed': {
        for (final id in [0, 1, 2, 3, 4, 5, 6, 7]) '$id': [id ~/ 3, id % 3],
      },
    },
    trayOrder: const [8, 0, 1, 2, 3, 4, 5, 6, 7],
    elapsedMs: elapsedMs,
    updatedAt: DateTime(2026, 12, 22),
  );

  test('WF-01 the switch is off unless the build turns it on', () {
    expect(kVintagePlayDefault, isFalse);
  });

  group('WF-01 switch on: the shell opens the vintage screen', () {
    testWidgets('WF-01 switch off: the current play screen, as before', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: false);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      expect(find.byType(VintagePlayScreen), findsNothing);
    });

    testWidgets('WF-01 switch on, from the mode select: the vintage screen '
        'instead, with everything wired — the grid chosen, the shell\'s '
        'database, its sounds, its Sound sheet, the keep-awake hold, the '
        'theme\'s name, and a tray dealt by colour', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(
        () => dao.setSetting(keepScreenOnSettingKey, menuSettingOn),
      );
      final sound = SoundRecorder();
      final wakelock = _Wakelock();
      await startApp(
        tester,
        dao,
        vintagePlay: true,
        sound: sound,
        wakelock: wakelock,
      );
      await openModeSelect(tester, 'a1p1');
      expect(
        wakelock.calls.where((on) => on),
        isEmpty,
        reason: 'not in a game',
      );
      await startJigsaw(tester, grid: '4\u00D74');
      await _untilDealt(tester);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      expect(find.byType(JigsawPlayScreen), findsNothing);

      final screen = _vintage(tester);
      expect(screen.asset.id, 'a1p1');
      expect(screen.gridSize, 4);
      expect(screen.themeName, 'Animals');
      expect(screen.progressDao, same(dao));
      expect(screen.soundService, same(sound));
      expect(screen.initialSave, isNull);
      expect(screen.onSoundAction, isNotNull);
      expect(screen.soundOverlayOpen, isNotNull);
      expect(screen.trayOrderSource, isNotNull);
      expect(screen.onSolved, isNotNull);
      expect(screen.onNextPainting, isNotNull);
      expect(screen.onPlayingChanged, isNotNull);
      expect(boardOf(tester).gridSize, 4);
      expect(trayOf(tester), hasLength(16));
      expect(find.text('Weaning the Calves'), findsWidgets);
      expect(wakelock.calls, <bool>[true], reason: 'held for the game');

      // The sound service is the shell's: a piece put
      // home sounds through it.
      await placeFirstHome(tester);
      expect(sound.places, 1);
      await _run(tester, 300);
      // The database is the shell's: the move is saved.
      final saved = await tester.runAsync(() => dao.inProgressFor('a1p1', 4));
      expect(saved, isNotNull);
      expect(placedOf(saved!), hasLength(1));
      expect(saved.trayOrder.toSet(), hasLength(16));

      // The box's Settings show the shell's own theme and
      // Keep screen on (round 11).
      expect(screen.themeMode, ThemeMode.light);
      expect(screen.onThemeModeChanged, isNotNull);
      expect(screen.keepScreenOn, isTrue);
      expect(screen.onKeepScreenOnChanged, isNotNull);

      // The menu, Settings, Sound: the shell's Sound sheet
      // opens over the game.
      await tester.tap(find.byKey(menuKey));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-settings')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-settings-sound')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SoundScreen), findsOneWidget);
      expect(screen.soundOverlayOpen!.value, isTrue);
      expect(
        find.byType(VintagePlayScreen),
        findsOneWidget,
        reason: 'same route',
      );

      // Leaving the game gives the hold back.
      await tester.pumpWidget(const SizedBox());
      await _real(tester);
      expect(wakelock.calls.last, isFalse);
    });

    testWidgets('WF-01 a new game in the shell is dealt in the colour '
        'order PLAY-1 pins for this painting', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await _untilDealt(tester);
      expect(_vintage(tester).gridSize, 3);
      expect(trayOf(tester), _a1p1Colour);
      // The first save carries that order.
      await placeFirstHome(tester);
      await _run(tester, 300);
      final saved = await tester.runAsync(() => dao.inProgressFor('a1p1', 3));
      expect(saved!.trayOrder, _a1p1Colour);
    });
  });

  group('WF-02 switch on: a solve in the shell', () {
    testWidgets('WF-02 VGR-11 one markSolved with the right painting, mode '
        'and time, then the save of that painting and grid is deleted; no '
        'completion screen; Play again and a second solve record exactly '
        'one more', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await _untilDealt(tester);

      // One piece in: there is a save.
      await placeFirstHome(tester);
      await _run(tester, 300);
      expect(
        await tester.runAsync(() => dao.inProgressFor('a1p1', 3)),
        isNotNull,
      );
      dao.log.clear();

      await solveByTaps(tester);
      await _run(tester);
      expect(find.byType(CompletionScreen), findsNothing);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      expect(find.text('9 PIECES \u00B7 FINISHED'), findsOneWidget);
      expect(dao.solved, hasLength(1));
      expect(dao.solved.single.imageId, 'a1p1');
      expect(dao.solved.single.mode, ProgressModes.jigsaw);
      expect(dao.solved.single.timeSeconds, isNotNull);
      expect(dao.solved.single.timeSeconds, greaterThanOrEqualTo(0));
      // The record first, then the save goes — and no
      // save is written after the solve.
      final afterSolve = dao.log.sublist(dao.log.indexOf('solved a1p1'));
      expect(afterSolve, <String>['solved a1p1', 'delete a1p1 3']);
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
      expect(
        await tester.runAsync(() => dao.isSolved('a1p1', ProgressModes.jigsaw)),
        isTrue,
      );

      // Play again, solve again: one more record.
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      await tester.tap(find.text('Play again'));
      await _run(tester, 600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      expect(boardOf(tester).placedCount, 0);
      expect(trayOf(tester), _a1p1Colour, reason: 'the same colour order');
      expect(dao.solved, hasLength(1));
      await solveByTaps(tester);
      await _run(tester);
      expect(dao.solved, hasLength(2));
      expect(dao.solved.last.imageId, 'a1p1');
      expect(find.byType(CompletionScreen), findsNothing);
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
    });

    testWidgets('WF-02 "Next painting" opens the next painting of the '
        'theme; Back to Home in the menu leaves the game', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(0)));
      await startApp(tester, dao, vintagePlay: true);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      await solveByTaps(tester);
      await _run(tester);
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      await tester.tap(find.text('Next painting'));
      await _settle(tester);
      await _settle(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await startJigsaw(tester);
      await _untilDealt(tester);
      expect(_vintage(tester).asset.id, 'a1p2');
      expect(find.text('Second Painting'), findsWidgets);
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-home')));
      await _settle(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
      expect(find.byType(ModeSelectScreen), findsNothing);
    });

    testWidgets('ALB-T1-18 a game opened from Continue, finished: '
        '"Back to themes" lands on the WALL of its theme, not Home '
        '(review round 2 item 5; rebuilt round 3 item 8)', (
      tester,
    ) async {
      // The painting is a SPACE painting: Animals
      // is the wall's first room, so an Animals
      // game could land on the right room by the
      // wrong road and this case could not tell
      // (round 3, item 8). The tile key is the
      // assert: tiles stand only for the room on
      // screen, while the theme names all stand
      // on the I–V bar whatever room is up.
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(saveSpace8(0)));
      await startApp(tester, dao, vintagePlay: true);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      expect(_vintage(tester).asset.id, 'space_1_01');
      await solveByTaps(tester);
      await _run(tester);
      // The vintage screen runs its own ritual —
      // no CompletionScreen (WF-02 pins that);
      // Skip brings the story panel with its
      // buttons, "Back to themes" among them.
      await skipToButtons(tester);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      await tester.tap(find.text('Back to themes'));
      await _settle(tester);
      // The button names the wall: the wall
      // stands, in the solved painting's theme —
      // Home does not. (Before the fix the
      // entry's default decided, and a Continue
      // entry landed Home.)
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(
        find.byKey(const ValueKey('wall-tile-space_1_01')),
        findsOneWidget,
        reason: 'the wall stands in the Space room',
      );
      expect(
        find.byKey(const ValueKey('wall-tile-a1p1')),
        findsNothing,
        reason: 'the Animals room does not stand',
      );
    });

    testWidgets('ALB-T1-18 a game opened from the wall: "Back to '
        'Home" in its menu lands on HOME, not back on the wall '
        '(review round 2 item 5; rebuilt round 3 item 8)', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      // Into the wall, across to the Space room,
      // and into the Space painting's game — the
      // exit must name Home although the game was
      // opened from the wall (round 3, item 8:
      // the same non-Animals stage as its pair).
      await _settle(tester);
      await tester.tap(find.textContaining('Collection Archive'));
      await _settle(tester);
      await tester.tap(find.bySemanticsLabel('Space'));
      await _settle(tester);
      expect(
        find.byKey(const ValueKey('wall-tile-space_1_01')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('wall-tile-space_1_01')));
      await _settle(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await startJigsaw(tester);
      await _untilDealt(tester);
      expect(_vintage(tester).asset.id, 'space_1_01');
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-home')));
      await _settle(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(GalleryWallScreen), findsNothing);
    });

    testWidgets('ALB-T1-18 the newest save belongs to a SOLVED painting '
        'that still holds a save: the Continue card names that painting, '
        'and the wall opens in ITS theme', (tester) async {
      // Fixture (iii) of ALB-T1-18 (contract §1):
      // the picker does not pass over a painting
      // for being solved — the newest save rules
      // the card, solved or not, and the wall's
      // first room follows the card. The DAO-half
      // pins stand at UI4-T1-01/02; this is the
      // shell half (verdict 8275534629 blocker 3).
      final dao = _ShellDao(openDb());
      await tester.runAsync(() async {
        await dao.markSolved(
          'space_1_01',
          ProgressModes.jigsaw,
          solvedAt: DateTime(2026, 12, 22),
          timeSeconds: 90,
        );
        // The solved painting's own save, NEWER
        // than the Animals save below.
        await dao.saveInProgress(
          InProgressSave(
            imageId: 'space_1_01',
            gridSize: 3,
            placed: {
              'gridSize': 3,
              'placed': {
                for (final id in [0, 1, 2, 3, 4, 5, 6, 7])
                  '$id': [id ~/ 3, id % 3],
              },
            },
            trayOrder: const [8, 0, 1, 2, 3, 4, 5, 6, 7],
            elapsedMs: 0,
            updatedAt: DateTime(2026, 12, 23),
          ),
        );
        await dao.saveInProgress(save8(0));
      });
      await startApp(tester, dao, vintagePlay: true);
      // The card names the solved Space painting,
      // not the older Animals save.
      expect(find.text('First Space Painting'), findsOneWidget);
      expect(find.text('SPACE · NO. 1'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      // And the wall opens in that painting's
      // theme — Space first, not Animals.
      await tester.tap(find.textContaining('Collection Archive'));
      await _settle(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('wall-tile-space_1_01')),
        findsOneWidget,
        reason: 'the wall opens in the Space room',
      );
      expect(
        find.byKey(const ValueKey('wall-tile-a1p1')),
        findsNothing,
        reason: 'the Animals room does not stand',
      );
    });

    testWidgets('VBUG-02 the display is kept awake for the game, let go at '
        'the last piece, held again by Play again, and let go on leaving', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() async {
        await dao.setSetting(keepScreenOnSettingKey, menuSettingOn);
        await dao.saveInProgress(save8(0));
      });
      final wakelock = _Wakelock();
      await startApp(tester, dao, vintagePlay: true, wakelock: wakelock);
      expect(wakelock.calls.where((on) => on), isEmpty);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      expect(wakelock.calls, <bool>[true]);
      await solveByTaps(tester);
      await _run(tester, 500);
      expect(wakelock.calls, <bool>[true, false], reason: 'the story');
      await _run(tester, 3000);
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      expect(wakelock.calls, <bool>[true, false]);
      await tester.tap(find.text('Play again'));
      await _run(tester, 600);
      expect(wakelock.calls, <bool>[true, false, true], reason: 'a new game');
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-home')));
      await _settle(tester);
      expect(wakelock.calls.last, isFalse);
    });

    testWidgets('VBUG-02 with the setting off the display is never held', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(0)));
      final wakelock = _Wakelock();
      await startApp(tester, dao, vintagePlay: true, wakelock: wakelock);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      await solveByTaps(tester);
      await _run(tester);
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      await tester.tap(find.text('Play again'));
      await _run(tester, 600);
      expect(wakelock.calls.where((on) => on), isEmpty);
    });
  });

  group('ALB-T1-18 switch off: the classic road home', () {
    // This case stood inside the 'WF-02 switch on' group
    // until verdict 8278284704 caught the contradiction:
    // a switch-OFF case under a switch-on name. It lives
    // in its own group now; the case itself is unchanged.
    testWidgets('ALB-T1-18 switch OFF: a classic game opened from '
        'Continue, finished: "Back to themes" on the shared completion '
        'screen lands on the WALL of its theme, not Home', (tester) async {
      // The flag-off half of ALB-T1-18 (contract
      // §1, §8 step 2): with PAPERFOX_VINTAGE_PLAY
      // off, the game opened from Home's Continue
      // card is the CLASSIC screen, and its
      // completion screen is the shared one — its
      // "Back to themes" button is not behind the
      // flag, so it must name the wall of the
      // painting's theme exactly as the vintage
      // road does. The game is opened FROM HOME:
      // opened from the wall, the entry's default
      // would land on the wall anyway and a
      // behind-the-flag wiring could not be told
      // (verdict 8275534629 blocker 3). The
      // painting is the Space one, so the wall's
      // standing room itself is the assert.
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(saveSpace8(0)));
      await startApp(tester, dao, vintagePlay: false);
      await tester.tap(find.text('Continue'));
      // The last piece flies home first (item 5
      // of 8166379728) — the run carries the
      // flight, then the classic screen stands.
      await _run(tester, 1600);
      await _settle(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      expect(find.byType(VintagePlayScreen), findsNothing);
      // One piece stands in the tray (the save
      // holds eight placed): drag it home. The
      // points are read off the rendered board —
      // piece 8's slot is tray index 0, its home
      // cell is (2, 2) — the completion_flow
      // drag protocol (a held lift, then the
      // move) on this shell's own surface.
      final boardFinder = find.byKey(
        const ValueKey('jigsaw-board-painter'),
      );
      final boardOrigin = tester.getTopLeft(boardFinder);
      final layout = jigsawLayoutFor(tester.getSize(boardFinder), 3);
      final slotCenter =
          boardOrigin + layout.slotRect(0, 0).center;
      final homeCenter =
          boardOrigin +
          Offset(
            layout.boardRect.left + layout.cell * 2.5,
            layout.boardRect.top + layout.cell * 2.5,
          );
      final gesture = await tester.startGesture(slotCenter);
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveTo(homeCenter);
      await tester.pump();
      await gesture.up();
      await tester.pump();
      await _run(tester, 1000);
      await _settle(tester);
      // The classic road ends on the shared
      // completion screen.
      expect(find.byType(CompletionScreen), findsOneWidget);
      await tester.tap(find.text('Back to themes'));
      await _settle(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(
        find.byKey(const ValueKey('wall-tile-space_1_01')),
        findsOneWidget,
        reason: 'the wall stands in the Space room',
      );
      expect(
        find.byKey(const ValueKey('wall-tile-a1p1')),
        findsNothing,
        reason: 'the Animals room does not stand',
      );
    });
  });

  group('WF-03 switch on: a saved game is continued', () {
    testWidgets('WF-03 CLS-09 the Continue card on the shelf opens the '
        'vintage screen with the saved board, order and time', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(125000)));
      dao.log.clear();
      await startApp(tester, dao, vintagePlay: true);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      expect(find.byType(JigsawPlayScreen), findsNothing);
      final screen = _vintage(tester);
      expect(screen.initialSave, isNotNull);
      expect(screen.gridSize, 3);
      expect(boardOf(tester).correctlyPlacedCount, 8);
      expect(trayOf(tester), <int>[
        8,
      ], reason: 'the saved order, not a new deal');
      expect(badge(tester).shown, 8);
      // Opening it wrote nothing over the save.
      expect(dao.log.where((entry) => entry.startsWith('save')), isEmpty);
      expect(dao.log.where((entry) => entry.startsWith('delete')), isEmpty);

      await solveByTaps(tester);
      await _run(tester);
      expect(find.byType(CompletionScreen), findsNothing);
      expect(dao.solved, hasLength(1));
      expect(dao.solved.single.imageId, 'a1p1');
      expect(dao.solved.single.mode, ProgressModes.jigsaw);
      // The time played before is counted in.
      expect(dao.solved.single.timeSeconds, greaterThanOrEqualTo(125));
      expect(dao.solved.single.timeSeconds, lessThan(140));
      expect(dao.log.last, 'delete a1p1 3');
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      expect(
        find.bySemanticsLabel(RegExp(r'^Time played 2:\d\d$')),
        findsOneWidget,
      );
    });

    testWidgets('WF-03 CLS-09 from the mode select the usual question '
        'comes first; "Continue" opens the saved board', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(61000)));
      dao.log.clear();
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await _settle(tester);
      expect(
        find.byType(VintagePlayScreen),
        findsNothing,
        reason: 'asked first',
      );
      expect(find.text('New game'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      expect(boardOf(tester).correctlyPlacedCount, 8);
      expect(trayOf(tester), <int>[8]);
      expect(dao.log.where((entry) => entry.startsWith('delete')), isEmpty);
      await solveByTaps(tester);
      await _run(tester);
      expect(dao.solved.single.timeSeconds, greaterThanOrEqualTo(61));
      expect(dao.solved.single.timeSeconds, lessThan(75));
    });

    testWidgets('WF-03 "New game" deletes that save and deals a fresh '
        'board', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(61000)));
      dao.log.clear();
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await _settle(tester);
      await tester.tap(find.text('New game'));
      await _real(tester);
      await _untilDealt(tester);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      expect(_vintage(tester).initialSave, isNull);
      expect(boardOf(tester).placedCount, 0);
      expect(trayOf(tester), _a1p1Colour);
      expect(dao.log, contains('delete a1p1 3'));
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
    });

    testWidgets('WF-03 a game saved by the current play screen (switch '
        'off) is continued by the vintage screen (switch on)', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: false);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await tester.pump(const Duration(milliseconds: 600));
      await _real(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      // The current screen's geometry (its own locked
      // tests use the same numbers): the board starts
      // 16 from the left and 56 from the top and is the
      // screen width less 32; the tray's pieces are one
      // cell wide, 64 below the board.
      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final side = width - 32;
      final cell = side / 3;
      await tester.tapAt(Offset(16 + cell * 0.5, 56 + side + 8 + 56));
      await tester.pump();
      await tester.tapAt(Offset(16 + cell * 1.5, 56 + cell * 1.5));
      await tester.pump();
      await _real(tester);
      await _real(tester);
      final written = await tester.runAsync(() => dao.inProgressFor('a1p1', 3));
      expect(written, isNotNull, reason: 'the current screen saved the move');
      final placed = placedOf(written!);
      expect(placed, hasLength(1));
      expect(placed.values.single, const CellPos(1, 1));

      // The same database, the switch now on.
      await tester.pumpWidget(const SizedBox());
      await _real(tester);
      await startApp(tester, dao, vintagePlay: true);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      final board = boardOf(tester);
      expect(board.placedCount, 1);
      expect(board.positionOf(placed.keys.single), const CellPos(1, 1));
      expect(
        trayOf(tester),
        written.trayOrder.where((id) => id != placed.keys.single).toList(),
      );
    });
  });

  // Round 22 (the user's choice in the chat, 26 Dec 2026,
  // "block the hints now"; not section 0): the hints used
  // go with the saved game (PLAY-1 §2.12), kept in one
  // settings row beside the save until PR #196's column.
  group('WF-05 switch on: the hints used go with the saved game', () {
    final key = vintageHintsKey('a1p1', 3);

    Future<void> useHint(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await tester.pump();
      await _run(tester, 1800);
    }

    // "Continue" (the shelf's card, or the question of
    // the mode select) looks the save up (real work):
    // wait until the screen is there, its picture in.
    Future<void> continueFromShelf(WidgetTester tester) async {
      await tester.tap(find.text('Continue'));
      for (var i = 0; i < 200; i++) {
        if (find.byType(VintagePlayScreen).evaluate().isNotEmpty) break;
        await _real(tester, 25);
        // The flight runs on the fake clock: the
        // wait must advance it, not only pump.
        await tester.pump(const Duration(milliseconds: 25));
      }
      await _run(tester, 600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
    }

    testWidgets('WF-05 a hint used, the game left by Back to Home and '
        'continued: two left, not three', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(30000)));
      await startApp(tester, dao, vintagePlay: true);
      await continueFromShelf(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      await useHint(tester);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      await openMenu(tester);
      await tester.tap(find.text('Back to Home'));
      await _settle(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
      // Home again: the wall, the painting, its mode
      // select, and the usual question. (ALBUM-1: a
      // game left by Back to Home ends on Home.)
      await _settle(tester);
      await tester.tap(find.textContaining('Collection Archive'));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('wall-tile-a1p1')));
      await _settle(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await startJigsaw(tester);
      await _settle(tester);
      await continueFromShelf(tester);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      expect(boardOf(tester).correctlyPlacedCount, 8);
      expect(await tester.runAsync(() => dao.getSetting(key)), '1');
    });

    testWidgets('WF-05 the app closed right after a hint: the count is '
        'already written, and the game continued in a new app has two left', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(30000)));
      await startApp(tester, dao, vintagePlay: true);
      await continueFromShelf(tester);
      await useHint(tester);
      await _real(tester);
      // Written as it was counted, before any leaving.
      expect(await tester.runAsync(() => dao.getSetting(key)), '1');
      // The app is gone; a new one opens the same file.
      await tester.pumpWidget(const SizedBox());
      await _real(tester);
      await startApp(tester, dao, vintagePlay: true);
      await continueFromShelf(tester);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    });

    testWidgets('WF-05 a game saved before the count was kept has used '
        'none: three left', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(30000)));
      expect(await tester.runAsync(() => dao.getSetting(key)), isNull);
      await startApp(tester, dao, vintagePlay: true);
      await continueFromShelf(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    });

    for (final (stored, left) in const <(String, int)>[
      ('9', 0),
      ('-1', 3),
      ('two', 3),
    ]) {
      testWidgets('WF-05 a stored count of "$stored": $left left, and the '
          'game is continued as saved', (tester) async {
        final dao = _ShellDao(openDb());
        await tester.runAsync(() async {
          await dao.saveInProgress(save8(30000));
          await dao.setSetting(key, stored);
        });
        dao.log.clear();
        await startApp(tester, dao, vintagePlay: true);
        await continueFromShelf(tester);
        expect(find.bySemanticsLabel('Hint, $left left'), findsOneWidget);
        expect(boardOf(tester).correctlyPlacedCount, 8);
        expect(dao.log.where((entry) => entry.startsWith('delete')), isEmpty);
      });
    }

    testWidgets('WF-05 Restart in the menu: three hints, the save gone and '
        'its count back to none', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() async {
        await dao.saveInProgress(save8(30000));
        await dao.setSetting(key, '2');
      });
      await startApp(tester, dao, vintagePlay: true);
      await continueFromShelf(tester);
      expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
      await restartFromMenu(tester);
      await _real(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
      expect(await tester.runAsync(() => dao.getSetting(key)), '0');
    });

    testWidgets('WF-05 "New game" from the mode select: three hints, '
        'whatever the old game had used', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() async {
        await dao.saveInProgress(save8(30000));
        await dao.setSetting(key, '3');
      });
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await _settle(tester);
      await tester.tap(find.text('New game'));
      await _real(tester);
      await _untilDealt(tester);
      // The picture in: until then a hint is held.
      await _run(tester, 600);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      await useHint(tester);
      await _real(tester);
      expect(await tester.runAsync(() => dao.getSetting(key)), '1');
    });
  });

  // Round 23 (review 8089070763, point 1; the user's
  // choice in the chat, recorded as 8086893429): a game
  // with nothing placed has no save, and its hints used
  // stay with it all the same. The mode select is the
  // way back to such a game (the shelf's Continue card
  // shows only a save).
  group('WF-06 switch on: the hints used stay with a game that has nothing '
      'placed', () {
    final key = vintageHintsKey('a1p1', 3);

    Future<void> useHint(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await tester.pump();
      await _run(tester, 1800);
    }

    // The game is up, its tray dealt and its picture in
    // (until then a hint is held).
    Future<void> intoGame(WidgetTester tester) async {
      await _untilDealt(tester);
      await _run(tester, 600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
    }

    Future<void> backToHome(WidgetTester tester) async {
      await openMenu(tester);
      await tester.tap(find.text('Back to Home'));
      await _settle(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
    }

    // From Home: the wall, the painting, its mode
    // select, Jigsaw. (ALBUM-1 port: Back to Home
    // always lands on Home, so the wall is entered
    // afresh each time.)
    Future<void> openAgain(WidgetTester tester) async {
      await _settle(tester);
      await tester.tap(find.textContaining('Collection Archive'));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('wall-tile-a1p1')));
      await _settle(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await startJigsaw(tester);
    }

    Future<String?> stored(WidgetTester tester, ProgressDao dao) =>
        tester.runAsync(() => dao.getSetting(key)).then((value) => value);

    // The rows of the in-progress table for this game, read
    // with a plain select: a test dao may make its own
    // inProgressFor fail, and the list readers skip a row
    // they cannot decode (review 8090996908, nit 3).
    Future<int> rows(WidgetTester tester, ProgressDao dao) async {
      final all = await tester.runAsync(() => dao.select(dao.inProgress).get());
      return all!.where((r) => r.imageId == 'a1p1' && r.gridSize == 3).length;
    }

    testWidgets('WF-06 a hint used, nothing placed, Back to Home and the '
        'painting opened again: two left, not three', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      await useHint(tester);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      await backToHome(tester);
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
      expect(await stored(tester, dao), '1');
      await openAgain(tester);
      // No save: no question, the board straight away.
      expect(find.text('New game'), findsNothing);
      await intoGame(tester);
      expect(boardOf(tester).placedCount, 0);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    });

    testWidgets('WF-06 a hint used, a piece placed and taken back off the '
        'board, the game left and opened again: two left', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      await useHint(tester);
      final piece = await placeFirstHome(tester);
      await _run(tester, 300);
      expect(
        await tester.runAsync(() => dao.inProgressFor('a1p1', 3)),
        isNotNull,
      );
      await dragFromBoard(
        tester,
        boardOf(tester).positionOf(piece)!,
        slotNow(tester, 0).center,
      );
      await _run(tester, 600);
      expect(boardOf(tester).placedCount, 0);
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
      expect(await stored(tester, dao), '1');
      await backToHome(tester);
      await openAgain(tester);
      await intoGame(tester);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    });

    testWidgets('WF-06 two hints used, nothing placed, the app sent away '
        'and closed: a new app opening the painting has one left', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      await useHint(tester);
      await useHint(tester);
      expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await _real(tester);
      expect(await stored(tester, dao), '2');
      // The app is gone; a new one opens the same file.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(const SizedBox());
      await _real(tester);
      expect(await stored(tester, dao), '2');
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
    });

    testWidgets('WF-06 Restart with nothing placed: three hints, the count '
        'back to none, and three again when the painting is opened again', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      await useHint(tester);
      await restartFromMenu(tester);
      await _real(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(await stored(tester, dao), '0');
      await backToHome(tester);
      await openAgain(tester);
      await intoGame(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    });

    testWidgets('WF-06 solved after a hint: the count back to none; Play '
        'again has three, and so has the painting opened again', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      await useHint(tester);
      await solveByTaps(tester);
      await _run(tester);
      expect(find.text('9 PIECES \u00B7 FINISHED'), findsOneWidget);
      expect(await stored(tester, dao), '0');
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      await tester.tap(find.text('Play again'));
      await _run(tester, 600);
      expect(boardOf(tester).placedCount, 0);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      await backToHome(tester);
      await openAgain(tester);
      await intoGame(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    });

    testWidgets('WF-06 "New game" from the mode select ends the old game\'s '
        'count with its save: left at once and opened again, three', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() async {
        await dao.saveInProgress(save8(30000));
        await dao.setSetting(key, '3');
      });
      expect(await rows(tester, dao), 1);
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await _settle(tester);
      await tester.tap(find.text('New game'));
      await _real(tester);
      await intoGame(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(await stored(tester, dao), '0');
      expect(await rows(tester, dao), 0, reason: 'the old save is deleted');
      await backToHome(tester);
      await openAgain(tester);
      await intoGame(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    });

    testWidgets('WF-06 a save the shell cannot read, from the mode select: '
        'deleted with its count, and the new game has three', (tester) async {
      final dao = _SaveUnreadableDao(openDb());
      await tester.runAsync(() async {
        await dao.saveInProgress(save8(30000));
        await dao.setSetting(key, '2');
      });
      expect(await rows(tester, dao), 1);
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      expect(find.text('New game'), findsNothing);
      expect(boardOf(tester).placedCount, 0);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(await stored(tester, dao), '0');
      expect(await rows(tester, dao), 0, reason: 'the save is deleted');
    });

    testWidgets('WF-06 a save the shell cannot read, from the shelf\'s '
        'Continue card: deleted with its count, and the new game has three', (
      tester,
    ) async {
      final dao = _SaveUnreadableDao(openDb());
      await tester.runAsync(() async {
        await dao.saveInProgress(save8(30000));
        await dao.setSetting(key, '2');
      });
      expect(await rows(tester, dao), 1);
      await startApp(tester, dao, vintagePlay: true);
      await tester.tap(find.text('Continue'));
      for (var i = 0; i < 200; i++) {
        if (find.byType(VintagePlayScreen).evaluate().isNotEmpty) break;
        await _real(tester, 25);
        // The flight runs on the fake clock: the
        // wait must advance it, not only pump.
        await tester.pump(const Duration(milliseconds: 25));
      }
      await intoGame(tester);
      expect(boardOf(tester).placedCount, 0);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(await stored(tester, dao), '0');
      expect(await rows(tester, dao), 0, reason: 'the save is deleted');
    });

    testWidgets('WF-06 the save and its count are one transaction: when the '
        'count cannot be written, the save is not kept either', (tester) async {
      final dao = _CountFailsDao(openDb());
      await startApp(tester, dao, vintagePlay: true);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await intoGame(tester);
      await placeFirstHome(tester);
      await _run(tester, 300);
      // The save went in first, then the count failed:
      // the save was rolled back with it.
      expect(dao.countWrites, greaterThan(0));
      expect(await tester.runAsync(() => dao.inProgressFor('a1p1', 3)), isNull);
      expect(boardOf(tester).placedCount, 1, reason: 'the game goes on');
    });
  });

  // Round 11 (chat, 24 Dec 2026, "Dựng cả ba mục"; issue
  // #2 comment 8009163431): the menu box's Settings
  // share the app's own theme and Keep screen on
  // settings, and changing either changes nothing in the
  // game.
  group('WF-04 switch on: the box\'s Settings are the app\'s settings', () {
    testWidgets('WF-04 Theme and Keep screen on, changed in the box, change '
        'the whole app and its saved settings at once, take and give back '
        'the hold, and leave the game as it was: the same pieces, the same '
        'tray, the clock carried on; the main menu\'s Settings then show '
        'them', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(() => dao.saveInProgress(save8(5000)));
      final wakelock = _Wakelock();
      await startApp(tester, dao, vintagePlay: true, wakelock: wakelock);
      await tester.tap(find.text('Continue'));
      // Item 5 of 8166379728: the last piece flies home
      // first (0.94s of travel, the game opens 0.3s after
      // the fit) — the run must carry the flight's 1.24s.
      await _run(tester, 1600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      expect(wakelock.calls.where((on) => on), isEmpty, reason: 'off');
      final board = boardOf(tester);
      final before = <int, CellPos?>{
        for (var id = 0; id < 9; id++) id: board.positionOf(id),
      };
      final trayBefore = List<int>.of(trayOf(tester));
      final screenContext = tester.element(find.byType(VintagePlayScreen));
      expect(Theme.of(screenContext).brightness, Brightness.light);

      await tester.tap(find.byKey(menuKey));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-settings')));
      await tester.pump(const Duration(milliseconds: 300));

      // Theme: dark, for the whole app, and kept.
      await tester.tap(
        find.byKey(const ValueKey('vintage-settings-theme-dark')),
      );
      await _run(tester, 400);
      expect(
        Theme.of(tester.element(find.byType(VintagePlayScreen))).brightness,
        Brightness.dark,
      );
      expect(_vintage(tester).themeMode, ThemeMode.dark);
      expect(
        await tester.runAsync(() => dao.getSetting(themeModeSettingKey)),
        themeModeSettingValue(ThemeMode.dark),
      );
      expect(
        find.byKey(const ValueKey('vintage-settings-done')),
        findsOneWidget,
        reason: 'the box stays open on its Settings',
      );

      // Keep screen on: on takes the hold now, off gives
      // it back now; each is kept.
      final keep = find.byKey(
        const ValueKey('vintage-settings-keep-screen-on'),
      );
      await tester.tap(keep);
      await _run(tester, 300);
      expect(wakelock.calls.last, isTrue);
      expect(_vintage(tester).keepScreenOn, isTrue);
      expect(
        await tester.runAsync(() => dao.getSetting(keepScreenOnSettingKey)),
        menuSettingOn,
      );
      await tester.tap(keep);
      await _run(tester, 300);
      expect(wakelock.calls.last, isFalse);
      expect(
        await tester.runAsync(() => dao.getSetting(keepScreenOnSettingKey)),
        isNot(menuSettingOn),
      );
      await tester.tap(keep);
      await _run(tester, 300);
      expect(wakelock.calls.last, isTrue);

      await tester.tap(find.byKey(const ValueKey('vintage-settings-done')));
      await _run(tester, 300);
      final after = boardOf(tester);
      expect(<int, CellPos?>{
        for (var id = 0; id < 9; id++) id: after.positionOf(id),
      }, before);
      expect(trayOf(tester), trayBefore);
      expect(dao.log.where((line) => line.startsWith('delete')), isEmpty);

      // Back to Home: the game is saved with its clock carried
      // on from 5 s, never started again.
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-home')));
      await _settle(tester);
      final saved = await tester.runAsync(() => dao.inProgressFor('a1p1', 3));
      expect(saved, isNotNull);
      expect(saved!.elapsedMs, greaterThanOrEqualTo(5000));
      expect(placedOf(saved), hasLength(8));
      expect(wakelock.calls.last, isFalse, reason: 'let go on leaving');

      // The main menu's Settings show what the box set.
      await tester.tap(find.bySemanticsLabel('Menu'));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('menu-row-setting')));
      await _settle(tester);
      final settings = tester.widget<SettingsScreen>(
        find.byType(SettingsScreen),
      );
      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.keepScreenOn, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WF-04 a game opened from the mode select: Keep screen on, '
        'changed in the box, takes and gives back the hold at once, as it '
        'stands now, not as it stood when the game opened', (tester) async {
      final dao = _ShellDao(openDb());
      final wakelock = _Wakelock();
      await startApp(tester, dao, vintagePlay: true, wakelock: wakelock);
      await openModeSelect(tester, 'a1p1');
      await startJigsaw(tester);
      await _untilDealt(tester);
      expect(wakelock.calls.where((on) => on), isEmpty, reason: 'off');
      await tester.tap(find.byKey(menuKey));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-settings')));
      await tester.pump(const Duration(milliseconds: 300));
      final keep = find.byKey(
        const ValueKey('vintage-settings-keep-screen-on'),
      );
      await tester.tap(keep);
      await _run(tester, 300);
      expect(wakelock.calls.last, isTrue, reason: 'held now');
      expect(_vintage(tester).keepScreenOn, isTrue);
      await tester.tap(keep);
      await _run(tester, 300);
      expect(wakelock.calls.last, isFalse, reason: 'let go now');
      expect(_vintage(tester).keepScreenOn, isFalse);
      // The theme too follows from this route.
      await tester.tap(
        find.byKey(const ValueKey('vintage-settings-theme-dark')),
      );
      await _run(tester, 400);
      expect(_vintage(tester).themeMode, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.byType(VintagePlayScreen))).brightness,
        Brightness.dark,
      );
    });
  });
}
