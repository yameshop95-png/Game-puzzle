// Contract SOUND-1 §4.2 Nhóm 2/3 tests — the
// completion chime (§2.3.2): exactly one
// playCompletion from CompletionScreen.initState,
// at the ritual's first frame (Paul's Q5 t=0),
// for both modes and both picture kinds; tap-to-
// skip never touches it; every ritual tier plays
// it the same. The flow cases drive the real
// shell (the INT-WP / completion-flow pattern);
// the sync cases pump the screen alone with a
// FakeSoundService.
// Written and hash-locked BEFORE the feat exists
// (stacked-PR process): on the test branch the
// shell and the screen ignore the service, so
// every case pinning a chime command is RED by
// design; T1-13 (no service, no chime, no throw)
// already holds and guards the feat. The
// Generator must not edit, skip, or loosen these
// tests.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import '../../helpers/fake_entitlement.dart';
import '../../services/fake_sound_service.dart';

/// The first puzzle and the Animals masterpiece,
/// as real manifest records (the loader's
/// validation passes and the bundled images
/// exist — the jigsaw_restore_test pattern).
String _manifest() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
  final picked = [
    for (final id in ['a1p1', 'a1p24'])
      records.firstWhere((r) => r['image_id'] == id),
  ];
  return jsonEncode(picked);
}

int _wordCount(String imageId) {
  final records = (jsonDecode(_manifest()) as List)
      .cast<Map<String, dynamic>>();
  final record = records.firstWhere((r) => r['image_id'] == imageId);
  final sentence = (record['text'] as Map<String, dynamic>)['en_word'];
  return (sentence as String).split(' ').length;
}

AssetLoader _fakeLoader() => AssetLoader(loadString: (_) async => _manifest());

void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(
  WidgetTester tester,
  ProgressDao dao,
  FakeSoundService sound,
) async {
  await tester.pumpWidget(
    MyApp(
      dao: dao,
      assetLoader: _fakeLoader(),
      entitlementService: FakeEntitlementService(const {'level1'}),
      soundService: sound,
    ),
  );
  await _pumpReal(tester);
}

/// Home -> the Collection Archive line -> the
/// Gallery wall -> the painting's tile -> mode
/// select -> the mode named [modeLabel]
/// (ALBUM-1 port).
Future<void> _openPuzzle(
  WidgetTester tester,
  String imageId,
  String modeLabel,
) async {
  await tester.tap(find.textContaining('Collection Archive'));
  await _pumpReal(tester);
  final card = find.byKey(ValueKey('wall-tile-$imageId'));
  expect(card, findsOneWidget);
  await tester.tap(card);
  await _pumpReal(tester);
  expect(find.byType(ModeSelectScreen), findsOneWidget);
  await tester.tap(find.text(modeLabel));
  await _pumpReal(tester);
}

Future<void> _solveWords(WidgetTester tester, String imageId) async {
  expect(find.byType(WordPlayScreen), findsOneWidget);
  final count = _wordCount(imageId);
  for (var i = 0; i < count; i++) {
    final chip = find.byKey(ValueKey('pool_$i'));
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await tester.pump();
  }
  await _pumpReal(tester);
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

double _boardSide(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio - 32;

double _trayCenterY(WidgetTester tester) => 56 + _boardSide(tester) + 8 + 56;

bool _fullyInFrame(Rect frame, Rect rect) =>
    rect.left >= frame.left &&
    rect.top >= frame.top &&
    rect.right <= frame.right &&
    rect.bottom <= frame.bottom;

/// Solves the jigsaw on screen through the
/// semantics overlay (SA-J4-5): pieces are taken
/// in tray order, so the tray only ever scrolls
/// forward; each piece is selected by its tray
/// node and placed by its home cell's node.
Future<void> _solveJigsawViaSemantics(
  WidgetTester tester,
  int gridSize,
) async {
  expect(find.byType(JigsawPlayScreen), findsOneWidget);
  final order = List<int>.of(_painter(tester).trayOrder.order);
  final total = gridSize * gridSize;
  expect(order, hasLength(total));
  final screen =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  for (var slot = 0; slot < total; slot++) {
    final pieceId = order[slot];
    final label = 'Piece ${slot + 1}, in tray, not placed';
    final home = _painter(tester).board.homeOf(pieceId);
    var rect = tester.getRect(find.bySemanticsLabel(label));
    var drags = 0;
    while (drags < 60 && !_fullyInFrame(screen, rect)) {
      await tester.dragFrom(
        Offset(screen.width / 2, _trayCenterY(tester)),
        const Offset(-120, 0),
      );
      await tester.pump();
      drags++;
      rect = tester.getRect(find.bySemanticsLabel(label));
    }
    expect(
      _fullyInFrame(screen, rect),
      isTrue,
      reason: 'tray node "$label" fully in frame before activation',
    );
    tester.semantics.tap(find.semantics.byLabel(label));
    await tester.pump();
    tester.semantics.tap(
      find.semantics.byLabel(
        'Empty cell, row ${home.row + 1} column ${home.col + 1}',
      ),
    );
    await tester.pump();
    expect(
      _painter(tester).board.isPlaced(pieceId),
      isTrue,
      reason: 'piece $pieceId placed via semantics',
    );
  }
  await _pumpReal(tester);
}

void main() {
  late Directory dir;
  final opened = <AppDatabase>[];

  AppDatabase openDb(String name) {
    final db = AppDatabase(NativeDatabase(File('${dir.path}/$name')));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sound_chime_test');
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
    'SOUND-T1-10 completing Words reaches the completion screen with one C2',
    (tester) async {
      _useEmulatorSurface(tester);
      final sound = FakeSoundService();
      await _pumpApp(tester, ProgressDao(openDb('t10.sqlite')), sound);
      await _openPuzzle(tester, 'a1p1', 'Words');
      await _solveWords(tester, 'a1p1');

      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(sound.playCompletionCalls, [false]);
      // Words never grew a per-token hook (Q6).
      expect(sound.playPlaceCount, 0);
    },
  );

  testWidgets(
    'SOUND-T1-11 completing a jigsaw reaches the completion screen with one C2',
    (tester) async {
      _useEmulatorSurface(tester);
      final handle = tester.ensureSemantics();
      final sound = FakeSoundService();
      await _pumpApp(tester, ProgressDao(openDb('t11.sqlite')), sound);
      await _openPuzzle(tester, 'a1p1', 'Jigsaw');
      await _solveJigsawViaSemantics(tester, 3);

      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(sound.playCompletionCalls, [false]);
      handle.dispose();
    },
  );

  testWidgets(
    'SOUND-T1-12 completing a masterpiece on either path lands one M1 and no C2',
    (tester) async {
      _useEmulatorSurface(tester);
      final handle = tester.ensureSemantics();

      // Words path.
      final wordSound = FakeSoundService();
      await _pumpApp(tester, ProgressDao(openDb('t12w.sqlite')), wordSound);
      await _openPuzzle(tester, 'a1p24', 'Words');
      await _solveWords(tester, 'a1p24');
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(wordSound.playCompletionCalls, [true]);

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await _pumpReal(tester);

      // Jigsaw path (the masterpiece grid is
      // locked at 6x6, RAMP-1).
      final jigsawSound = FakeSoundService();
      await _pumpApp(tester, ProgressDao(openDb('t12j.sqlite')), jigsawSound);
      await _openPuzzle(tester, 'a1p24', 'Jigsaw');
      await _solveJigsawViaSemantics(tester, 6);
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(jigsawSound.playCompletionCalls, [true]);
      handle.dispose();
    },
  );

  testWidgets(
    'SOUND-T1-13 a completion screen without a service is silent and unharmed',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CompletionScreen(
            puzzleName: 'Weaning the Calves',
            elapsed: Duration(seconds: 65),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Weaning the Calves'), findsOneWidget);
      expect(find.bySemanticsLabel('Completed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('SOUND-T1-14 the chime is commanded on the very first frame', (
    tester,
  ) async {
    final sound = FakeSoundService();
    await tester.pumpWidget(
      MaterialApp(
        home: CompletionScreen(
          puzzleName: 'Weaning the Calves',
          elapsed: const Duration(seconds: 65),
          soundService: sound,
        ),
      ),
    );
    // No ritual time has been pumped: the command
    // must already stand (initState, t=0 — Q5).
    await tester.pump();
    expect(sound.playCompletionCalls, [false]);
  });

  testWidgets(
    'SOUND-T1-15 tapping to skip the ritual never stops or repeats the chime',
    (tester) async {
      final sound = FakeSoundService();
      await tester.pumpWidget(
        MaterialApp(
          home: CompletionScreen(
            puzzleName: 'Weaning the Calves',
            elapsed: const Duration(seconds: 65),
            soundService: sound,
          ),
        ),
      );
      await tester.pump();
      expect(sound.playCompletionCalls, [false]);
      final callsBefore = sound.totalCalls;

      await tester.tap(find.byType(CompletionScreen));
      await tester.pump();
      await tester.pumpAndSettle();

      // The ritual is at its final state and the
      // service heard nothing more: no stop, no
      // second chime (§2.3.3).
      expect(find.bySemanticsLabel('Completed'), findsOneWidget);
      expect(sound.playCompletionCalls, [false]);
      expect(sound.totalCalls, callsBefore);
    },
  );

  testWidgets('SOUND-T1-16 the chime is the same at every ritual tier', (
    tester,
  ) async {
    addTearDown(() => CompletionScreen.debugRitualTierOverride = null);
    for (final tier in CompletionRitualTier.values) {
      CompletionScreen.debugRitualTierOverride = tier;
      final sound = FakeSoundService();
      await tester.pumpWidget(
        MaterialApp(
          home: CompletionScreen(
            puzzleName: 'Weaning the Calves',
            elapsed: const Duration(seconds: 65),
            soundService: sound,
          ),
        ),
      );
      await tester.pump();
      expect(
        sound.playCompletionCalls,
        [false],
        reason: 'tier $tier commands exactly one C2',
      );
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
    }
    CompletionScreen.debugRitualTierOverride = null;
  });
}
