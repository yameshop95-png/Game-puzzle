// SAV1-T1-02, 03, 04, 08, 09, 10, 12, 13 — contract
// harness/contracts/SAVE-1.md §4 (restore on the play
// screen, delete-on-solved, corrupt saves, the
// accumulated clock, the OP-3 entry path, the save
// points). Written and hash-locked BEFORE the
// implementation exists (stacked-PR process): on the
// test branch every case is RED through missing
// behaviour — the stub DAO throws UnimplementedError,
// the play screen accepts `initialSave`/`progressDao`
// but does not read them, and the app has no OP-3
// popup — never through a compile error. The Generator
// must not edit, skip, or loosen these tests.
//
// Board state is read through the painter and the
// semantics overlay, exactly like the locked S1-04 /
// LAND-1 suites; placements go through semantics taps
// (the SA-J4-5 TalkBack path) except where a case
// explicitly exercises a physical drag. Databases are
// real files (NativeDatabase), per the S1-02 pattern.
//
// Two contract readings pinned by this file, for the
// feat to honour (both flagged in the PR report):
//  * SAV1-T1-10 follows §2.3 (the API-Opus ruling on
//    PR #128: §2.3 beats §4's first draft, and §4 was
//    rewritten to match): the popup is queried for the
//    CONFIRMED grid only — a save at another grid shows
//    no popup, and Continue restores the save of the
//    grid the chip selected.
//  * SAV1-T1-09's Δ (the session time in the contract's
//    window) is measured by a test-side Stopwatch
//    started right after the restore pump — the decode
//    point at which the screen's own stopwatch starts —
//    and read immediately before the triggering move.
//
// PLAY-1 section 2.13(C) migration (Opus-approved
// 19/12/2026, this file + these 8 IDs): the per-file
// 112 dp strip / long-press / Random(42) helpers are
// gone; placements and drags go through
// test/helpers/play1_widget_helper.dart (real semantics
// rects, real scroll buttons, inverse L48). Intent and
// save/clock/popup assertions are unchanged. Off-frame
// M pieces have no semantics node, so tray completeness
// is proved by revealing every piece, not by counting
// ghost nodes. RED by design on the pre-PLAY-1 screen
// where a case needs the M buttons or the new grab.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';
import 'package:game_puzzle/features/mode_select/progress_piece.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/play1_widget_helper.dart';

const PuzzleAsset _asset = PuzzleAsset(
  id: 'animals_1_01',
  theme: 'animals',
  level: 1,
  title: 'Red Fox',
  textEn: 'A red fox sits in the grass.',
  playPath: 'packs/animals/1/animals_1_01/play.webp',
  thumbPath: 'packs/animals/1/animals_1_01/thumb.webp',
  creator: 'John James Audubon',
  institution: 'Smithsonian Institution',
);

/// Whole-second write moment for save fixtures (drift
/// stores DateTime as epoch seconds, S1-02 §3).
final _t1 = DateTime.fromMillisecondsSinceEpoch(1764316800000);

Map<String, Object?> _placedMap(int gridSize, Map<int, List<int>> placed) => {
  'gridSize': gridSize,
  'placed': {for (final e in placed.entries) '${e.key}': e.value},
};

void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// A deterministic 3x3 image (nine coloured cells),
/// generated in memory exactly like the S1-04 suite.
Future<MemoryImage> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const colors = <Color>[
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.brown,
  ];
  for (var i = 0; i < 9; i++) {
    canvas.drawRect(
      Rect.fromLTWH((i % 3) * 100.0, (i ~/ 3) * 100.0, 100, 100),
      Paint()..color = colors[i],
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(300, 300);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<void> _pumpPlayScreen(
  WidgetTester tester, {
  InProgressSave? save,
  ProgressDao? dao,
  void Function(Duration)? onCompleted,
}) async {
  final image = await tester.runAsync(_testImage);
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _asset,
        image: image!,
        gridSize: 3,
        onCompleted: onCompleted,
        initialSave: save,
        progressDao: dao,
      ),
    ),
  );
  // Let the screen's own image stream resolve from the cache.
  await tester.runAsync(() async {
    await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
  });
  await tester.pump();
  await waitPlay1Dealt(tester);
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

/// drift answers from a background isolate; give the
/// real event loop a turn so pending DB work lands,
/// then settle (the completion-flow pattern).
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// Places [pieceId] home through the shared PLAY-1
/// helper (reveal via the real buttons, semantics tap).
Future<void> _placeViaSemantics(WidgetTester tester, int pieceId) async {
  final before = _painter(tester).board.placedCount;
  await placeHomeViaSemantics(tester, pieceId);
  expect(
    _painter(tester).board.isHome(pieceId),
    isTrue,
    reason: 'piece $pieceId placed home via semantics',
  );
  expect(_painter(tester).board.placedCount, before + 1);
}

/// A [ProgressDao] that records every markSolved call
/// and then performs it for real (the completion-flow
/// pattern) — SAV1-T1-09 reads the recorded timeSeconds
/// as the value app.dart's completion wiring received.
class _RecordingDao extends ProgressDao {
  _RecordingDao(super.db);

  final List<({String imageId, String mode, int? timeSeconds})> calls = [];

  @override
  Future<void> markSolved(
    String imageId,
    String mode, {
    required DateTime solvedAt,
    int? timeSeconds,
  }) {
    calls.add((imageId: imageId, mode: mode, timeSeconds: timeSeconds));
    return super.markSolved(
      imageId,
      mode,
      solvedAt: solvedAt,
      timeSeconds: timeSeconds,
    );
  }
}

/// The first two real manifest records (a1p1, a1p2) as
/// the app-test content set: real records, so the
/// loader's validation passes and the bundled images
/// exist.
String _twoPuzzleManifest() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
  final picked = [
    for (final id in ['a1p1', 'a1p2'])
      records.firstWhere((r) => r['image_id'] == id),
  ];
  return jsonEncode(picked);
}

Future<void> _pumpApp(WidgetTester tester, ProgressDao dao) async {
  // A fresh key unmounts any previous MyApp subtree
  // (navigator stack included) — each call is a real
  // cold start over the same database, not a rebuild
  // that keeps the previous part's routes on top.
  await tester.pumpWidget(
    KeyedSubtree(
      key: UniqueKey(),
      child: MyApp(
        dao: dao,
        assetLoader: AssetLoader(loadString: (_) async => _twoPuzzleManifest()),
        entitlementService: FakeEntitlementService(const {}),
      ),
    ),
  );
  await _pumpReal(tester);
  expect(
    find.byType(JigsawPlayScreen),
    findsNothing,
    reason: 'cold start shows no play screen from a previous part',
  );
}

/// Theme screen → puzzle card → mode select.
Future<void> _openModeSelect(WidgetTester tester, String imageId) async {
  await tester.tap(find.text('Animals'));
  await _pumpReal(tester);
  await tester.tap(find.byKey(ValueKey('puzzle-card-$imageId')));
  await _pumpReal(tester);
  expect(find.byType(ModeSelectScreen), findsOneWidget);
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
    dir = await Directory.systemTemp.createTemp('jigsaw_restore_test');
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

  /// The SAV1-T1-02 fixture: piece 0 home, piece 1
  /// wrong at (1,0) (row != column), the tray the full
  /// reverse permutation — its visible sequence differs
  /// (SAV1-T1-02 itself restores the reverse of the
  /// colour order dealt in the test; this fixed reverse
  /// serves SAV1-T1-03).
  InProgressSave fixtureT102() => InProgressSave(
    imageId: 'animals_1_01',
    gridSize: 3,
    placed: _placedMap(3, {
      0: [0, 0],
      1: [1, 0],
    }),
    trayOrder: const [8, 7, 6, 5, 4, 3, 2, 1, 0],
    elapsedMs: 61000,
    updatedAt: _t1,
  );

  testWidgets('SAV1-T1-02 restore: placed pieces, tray numbers and order '
      'match the save exactly', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());

    // Premise without a seed: deal a fresh board of the
    // same image first and record its colour order O,
    // then restore the REVERSE of O. A recompute-colour
    // or reshuffle-on-restore mutant is red by
    // construction, whatever the colour law deals.
    await _pumpPlayScreen(tester, dao: dao);
    final fresh = _painter(tester).trayOrder.order.toList();
    expect(fresh.toSet(), {for (var i = 0; i < 9; i++) i});
    final reversed = fresh.reversed.toList();
    expect(reversed, isNot(fresh));
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();

    final base = fixtureT102();
    final save = InProgressSave(
      imageId: base.imageId,
      gridSize: base.gridSize,
      placed: base.placed,
      trayOrder: reversed,
      elapsedMs: base.elapsedMs,
      updatedAt: base.updatedAt,
    );
    await _pumpPlayScreen(tester, save: save, dao: dao);

    final painter = _painter(tester);
    expect(painter.trayOrder.order, save.trayOrder);
    expect(painter.board.placedCount, 2);
    expect(painter.board.isHome(0), isTrue);
    expect(painter.board.positionOf(1), const CellPos(1, 0));

    // Semantics: numbers follow the SAVE's tray order.
    int numberOf(int id) => save.trayOrder.indexOf(id) + 1;
    expect(
      find.bySemanticsLabel(
        'Piece ${numberOf(0)}, row 1 column 1, placed correctly',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Piece ${numberOf(1)}, row 2 column 1, placed'),
      findsOneWidget,
    );
    // No placed piece leaks into the tray.
    for (final id in [0, 1]) {
      expect(
        find.bySemanticsLabel('Piece ${numberOf(id)}, in tray, not placed'),
        findsNothing,
      );
    }
    // Section 2.12: off-frame pieces have no ghost node,
    // so completeness is proved by reaching every piece
    // through the real buttons. Visible tray labels are
    // always a duplicate-free subset of the saved seven.
    final want = {for (var id = 2; id < 9; id++) numberOf(id)};
    final seen = <int>{};
    for (var id = 2; id < 9; id++) {
      final rect = await revealTrayPiece(tester, id);
      expect(rect.isEmpty, isFalse);
      var visible = 0;
      for (var n = 1; n <= 9; n++) {
        final c = find
            .bySemanticsLabel('Piece $n, in tray, not placed')
            .evaluate()
            .length;
        expect(c, lessThanOrEqualTo(1), reason: 'label $n at most once');
        if (!want.contains(n)) {
          expect(c, 0, reason: 'placed label $n never in tray');
        }
        visible += c;
        if (c == 1) seen.add(n);
      }
      expect(visible, greaterThan(0));
    }
    expect(seen, want);
    expect(_painter(tester).board.placedCount, 2);
    handle.dispose();
  });

  testWidgets('SAV1-T1-03 play continues on a restored board: the save '
      'keeps old and new pieces', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    final save = fixtureT102();
    await dao.saveInProgress(save);
    await _pumpPlayScreen(tester, save: save, dao: dao);

    // First half: a pause before any move must not
    // rewrite the save with a fresh board (the
    // save-point-before-restore mutant).
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await _pumpReal(tester);
    final afterPause = await dao.inProgressFor('animals_1_01', 3);
    expect(afterPause, isNotNull);
    expect(afterPause!.placed, save.placed);
    expect(afterPause.trayOrder, save.trayOrder);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    // Place one more piece (id 2, home (0,2)) by
    // tap-to-place through the semantics overlay.
    await _placeViaSemantics(tester, 2);
    expect(_painter(tester).board.isHome(2), isTrue);
    await _pumpReal(tester);

    final read = await dao.inProgressFor('animals_1_01', 3);
    expect(read, isNotNull);
    expect(
      read!.placed,
      _placedMap(3, {
        0: [0, 0],
        1: [1, 0],
        2: [0, 2],
      }),
      reason: 'the save holds the restored pieces AND the new one',
    );
    // Placing never changes the full permutation; the
    // visible tray only loses the placed piece.
    expect(read.trayOrder, save.trayOrder);
    handle.dispose();
  });

  testWidgets('SAV1-T1-04 solving a restored board deletes its save (I3), '
      'keeps the other grid\u2019s save', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    // One piece short of solved at grid 3, plus a
    // bystander save of the same puzzle at grid 6.
    await dao.saveInProgress(
      InProgressSave(
        imageId: 'a1p1',
        gridSize: 3,
        placed: _placedMap(3, {
          for (var id = 0; id < 8; id++) id: [id ~/ 3, id % 3],
        }),
        trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
        elapsedMs: 45000,
        updatedAt: _t1,
      ),
    );
    await dao.saveInProgress(
      InProgressSave(
        imageId: 'a1p1',
        gridSize: 6,
        placed: _placedMap(6, {
          0: [0, 0],
        }),
        trayOrder: [for (var i = 0; i < 36; i++) i],
        elapsedMs: 1000,
        updatedAt: _t1,
      ),
    );

    await _pumpApp(tester, dao);
    await _openModeSelect(tester, 'a1p1');
    await tester.tap(find.text('Jigsaw'));
    await _pumpReal(tester);
    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await _pumpReal(tester);
    expect(find.byType(JigsawPlayScreen), findsOneWidget);
    expect(_painter(tester).board.placedCount, 8);

    await _placeViaSemantics(tester, 8);
    await _pumpReal(tester);
    expect(find.byType(CompletionScreen), findsOneWidget);

    // Solved ⇒ the (a1p1, 3) save is gone, the grid-6
    // bystander is untouched, progress recorded the
    // solve as usual.
    expect(await dao.inProgressFor('a1p1', 3), isNull);
    expect(await dao.inProgressFor('a1p1', 6), isNotNull);
    expect(await dao.isSolved('a1p1', ProgressModes.jigsaw), isTrue);

    // Mutant guards: a late save-point write (the
    // final move's, or a pause after solving) must not
    // resurrect the save.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await _pumpReal(tester);
    expect(await dao.inProgressFor('a1p1', 3), isNull);

    // Leaving the app (dispose of every screen) must
    // not resurrect the save either.
    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpReal(tester);
    expect(await dao.inProgressFor('a1p1', 3), isNull);
    expect(tester.takeException(), isNull);

    // And the deletion survives a reopen.
    final db = dao.attachedDatabase;
    await db.close();
    opened.remove(db);
    final dao2 = ProgressDao(openDb());
    expect(await dao2.inProgressFor('a1p1', 3), isNull);
    expect(await dao2.inProgressFor('a1p1', 6), isNotNull);
    handle.dispose();
  });

  testWidgets('SAV1-T1-08 corrupt saves: six variants open a fresh board, '
      'are deleted, never crash', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    InProgressSave variant(Map<int, List<int>> placed, List<int> tray) =>
        InProgressSave(
          imageId: 'a1p1',
          gridSize: 3,
          placed: _placedMap(3, placed),
          trayOrder: tray,
          elapsedMs: 1000,
          updatedAt: _t1,
        );
    const identity = [0, 1, 2, 3, 4, 5, 6, 7, 8];
    final variants = <String, InProgressSave>{
      // (a) two pieces in one cell.
      'a': variant({
        0: [0, 0],
        1: [0, 0],
      }, identity),
      // (b) a cell outside the grid.
      'b': variant({
        0: [3, 0],
      }, identity),
      // (c) a placed id outside 0..8.
      'c': variant({
        9: [0, 0],
      }, identity),
      // (d) tray_order missing an id (length 8).
      'd': variant(
        {
          0: [0, 0],
        },
        const [0, 1, 2, 3, 4, 5, 6, 7],
      ),
      // (e) tray_order length 9 with a duplicated id.
      'e': variant(
        {
          0: [0, 0],
        },
        const [0, 1, 2, 3, 4, 5, 6, 7, 7],
      ),
      // (f) tray_order length 9 with an out-of-range id.
      'f': variant(
        {
          0: [0, 0],
        },
        const [0, 1, 2, 3, 4, 5, 6, 7, 9],
      ),
    };
    // Premise (contract §4): the (e)/(f) trays are
    // exactly n² long, so a length-only validator
    // cannot catch them.
    expect(variants['e']!.trayOrder.length, 9);
    expect(variants['f']!.trayOrder.length, 9);

    for (final entry in variants.entries) {
      // One file per variant inside the setUp temp
      // dir (a fresh directory per variant would need
      // real-IO awaits, which deadlock the fake-async
      // test zone — the reason every DB in this file
      // lives under the setUp dir).
      final vDb = AppDatabase(
        NativeDatabase(File('${dir.path}/t108_${entry.key}.sqlite')),
      );
      opened.add(vDb);
      final vDao = ProgressDao(vDb);
      await vDao.saveInProgress(entry.value);

      await _pumpApp(tester, vDao);
      await _openModeSelect(tester, 'a1p1');
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      // The OP-3 path is taken; Continue hands the
      // corrupt save to the restore path, which
      // discards it and deals a fresh board.
      expect(
        find.text('Continue'),
        findsOneWidget,
        reason: 'variant ${entry.key}: popup appears',
      );
      await tester.tap(find.text('Continue'));
      await _pumpReal(tester);
      expect(
        find.byType(JigsawPlayScreen),
        findsOneWidget,
        reason: 'variant ${entry.key}: play screen opens',
      );
      expect(
        _painter(tester).board.placedCount,
        0,
        reason: 'variant ${entry.key}: fresh board, nothing restored',
      );
      await waitPlay1Dealt(tester);
      final order = _painter(tester).trayOrder.order;
      expect(order.toSet(), {
        for (var i = 0; i < 9; i++) i,
      }, reason: 'variant ${entry.key}: full fresh permutation');
      // Off-frame pieces have no node (section 2.12):
      // reach both ends of the strip through the real
      // buttons instead of counting ghost nodes.
      void uniqueVisibleLabels() {
        for (var n = 1; n <= 9; n++) {
          expect(
            find
                .bySemanticsLabel('Piece $n, in tray, not placed')
                .evaluate()
                .length,
            lessThanOrEqualTo(1),
            reason: 'variant ${entry.key}: label $n at most once',
          );
        }
      }

      await revealTrayPiece(tester, order.first);
      uniqueVisibleLabels();
      await revealTrayPiece(tester, order.last);
      uniqueVisibleLabels();
      expect(tester.takeException(), isNull);

      // The corrupt save was deleted, so a second
      // entry shows no popup at all.
      await tester.tap(find.byType(BackButton));
      await _pumpReal(tester);
      expect(
        await vDao.inProgressFor('a1p1', 3),
        isNull,
        reason: 'variant ${entry.key}: corrupt save deleted',
      );
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      expect(
        find.text('Continue'),
        findsNothing,
        reason: 'variant ${entry.key}: no popup on second entry',
      );
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Unmount before closing this variant's DB, so a
      // dispose-time save point never hits a closed DB.
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpReal(tester);
      expect(tester.takeException(), isNull);
      await vDb.close();
      opened.remove(vDb);
    }
    handle.dispose();
  });

  testWidgets('SAV1-T1-09 restored clock accumulates: onCompleted and '
      'best_time carry the saved offset', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);

    // Phase 1 (play screen): the millisecond window
    // of §4, read at the onCompleted boundary.
    final dao = ProgressDao(openDb());
    final save = InProgressSave(
      imageId: 'animals_1_01',
      gridSize: 3,
      placed: _placedMap(3, {
        for (var id = 0; id < 7; id++) id: [id ~/ 3, id % 3],
      }),
      trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
      elapsedMs: 600000,
      updatedAt: _t1,
    );
    Duration? captured;
    await _pumpPlayScreen(
      tester,
      save: save,
      dao: dao,
      onCompleted: (d) => captured = d,
    );
    // Δ: session time on the test-side stopwatch,
    // started at the decode point (see file header).
    final watch = Stopwatch()..start();
    final dBeforeMove = watch.elapsedMilliseconds;
    expect(
      visibleTrayPieceRect(tester, 7),
      isNotNull,
      reason:
          'SAV1-T1-09: head-of-strip piece visible, no scroll button '
          'pressed inside the clock window',
    );
    await _placeViaSemantics(tester, 7);
    await _pumpReal(tester);
    final mid = await dao.inProgressFor('animals_1_01', 3);
    expect(mid, isNotNull);
    expect((mid!.placed['placed'] as Map), hasLength(8));
    expect(
      mid.elapsedMs,
      inInclusiveRange(600000 + dBeforeMove, 600000 + dBeforeMove + 2000),
      reason: 'mid-session save carries offset + session time',
    );
    final dBeforeFinal = watch.elapsedMilliseconds;
    expect(
      visibleTrayPieceRect(tester, 8),
      isNotNull,
      reason:
          'SAV1-T1-09: head-of-strip piece visible, no scroll button '
          'pressed inside the clock window',
    );
    await _placeViaSemantics(tester, 8);
    await _pumpReal(tester);
    expect(captured, isNotNull);
    expect(
      captured!.inMilliseconds,
      inInclusiveRange(600000 + dBeforeFinal, 600000 + dBeforeFinal + 2000),
      reason: 'onCompleted carries offset + session time',
    );

    // Phase 2 (app shell): the same total lands in
    // best_time through app.dart's markSolved call,
    // rounded by .inSeconds there and nowhere else.
    final db2 = AppDatabase(
      NativeDatabase(File('${dir.path}/t109_app.sqlite')),
    );
    opened.add(db2);
    final recording = _RecordingDao(db2);
    await recording.saveInProgress(
      InProgressSave(
        imageId: 'a1p1',
        gridSize: 3,
        placed: _placedMap(3, {
          for (var id = 0; id < 7; id++) id: [id ~/ 3, id % 3],
        }),
        trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
        elapsedMs: 600000,
        updatedAt: _t1,
      ),
    );
    await _pumpApp(tester, recording);
    await _openModeSelect(tester, 'a1p1');
    await tester.tap(find.text('Jigsaw'));
    await _pumpReal(tester);
    expect(find.text('Continue'), findsOneWidget);
    final watch2 = Stopwatch()..start();
    await tester.tap(find.text('Continue'));
    await _pumpReal(tester);
    expect(
      visibleTrayPieceRect(tester, 7),
      isNotNull,
      reason:
          'SAV1-T1-09: head-of-strip piece visible, no scroll button '
          'pressed inside the clock window',
    );
    await _placeViaSemantics(tester, 7);
    expect(
      visibleTrayPieceRect(tester, 8),
      isNotNull,
      reason:
          'SAV1-T1-09: head-of-strip piece visible, no scroll button '
          'pressed inside the clock window',
    );
    await _placeViaSemantics(tester, 8);
    await _pumpReal(tester);
    expect(find.byType(CompletionScreen), findsOneWidget);
    expect(recording.calls, hasLength(1));
    final recorded = recording.calls.single.timeSeconds;
    expect(recorded, isNotNull);
    // Mutant guards: a dropped offset records only
    // the session (~0 s); a doubled offset records
    // >= 1200 s. The pinned total is 600 s + session.
    expect(recorded!, greaterThanOrEqualTo(600));
    expect(recorded, lessThanOrEqualTo(602 + watch2.elapsed.inSeconds));
    final rows = await db2.select(db2.progress).get();
    expect(rows, hasLength(1));
    expect(rows.single.bestTime, recorded);
    handle.dispose();
  });

  testWidgets('SAV1-T1-10 entry path: the OP-3 popup is keyed to the '
      'confirmed grid (§2.3)', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);

    // P = a1p1, Q = a1p2; G1 = 3, G2 = 6 (two distinct
    // elements of GameConfig.gridSizes). The grid-3
    // fixture has 3 pieces home of 9, so its §2.6
    // percent is 33.
    InProgressSave saveP3() => InProgressSave(
      imageId: 'a1p1',
      gridSize: 3,
      placed: _placedMap(3, {
        0: [0, 0],
        1: [0, 1],
        2: [0, 2],
      }),
      trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
      elapsedMs: 5000,
      updatedAt: _t1,
    );
    InProgressSave saveP6() => InProgressSave(
      imageId: 'a1p1',
      gridSize: 6,
      placed: _placedMap(6, {
        0: [0, 0],
      }),
      trayOrder: [for (var i = 0; i < 36; i++) i],
      elapsedMs: 1000,
      updatedAt: _t1,
    );

    void expectSaveFields(InProgressSave? read, InProgressSave want) {
      expect(read, isNotNull);
      expect(read!.imageId, want.imageId);
      expect(read.gridSize, want.gridSize);
      expect(read.placed, want.placed);
      expect(read.trayOrder, want.trayOrder);
      expect(read.elapsedMs, want.elapsedMs);
      expect(
        read.updatedAt.millisecondsSinceEpoch,
        want.updatedAt.millisecondsSinceEpoch,
      );
    }

    Future<void> openPopup(ProgressDao dao) async {
      await _pumpApp(tester, dao);
      await _openModeSelect(tester, 'a1p1');
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
    }

    // (a) Save at (P, G1), chip on G1: the popup shows
    // the puzzle name and the §2.6 percent, scoped to
    // the dialog itself; back and tap-outside dismiss
    // it without touching the save; Continue restores
    // the G1 board.
    final dbA = AppDatabase(NativeDatabase(File('${dir.path}/t110_a.sqlite')));
    opened.add(dbA);
    final daoA = ProgressDao(dbA);
    final fixtureA = saveP3();
    await daoA.saveInProgress(fixtureA);
    await openPopup(daoA);
    final dialog = find.byType(ContinueGameDialog);
    expect(dialog, findsOneWidget);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('Continue'), findsOneWidget);
    expect(inDialog('New game'), findsOneWidget);
    expect(inDialog('Weaning the Calves'), findsOneWidget);
    // FIT (PR #192 fit onto main 9f92b81): PR #219 /
    // erratum #220 changed this dialog on main after
    // the December branch was written -- the percent
    // is drawn as a piece and read aloud once. The
    // December text assert below is replaced by main's
    // current assert, byte-identical to main; the rest
    // of this case is the December rewrite unchanged.
    // Drawn as a piece, read aloud as the percent.
    final piece = find.descendant(
      of: dialog,
      matching: find.byType(ProgressPiece),
    );
    expect(tester.widget<ProgressPiece>(piece).percent, 33);
    expect(
      find.descendant(of: dialog, matching: find.bySemanticsLabel('33%')),
      findsOneWidget,
    );

    // (a-back) Dismiss by system back: nothing is
    // deleted and no board opens.
    await tester.binding.handlePopRoute();
    await _pumpReal(tester);
    expect(find.byType(ContinueGameDialog), findsNothing);
    expect(find.byType(ModeSelectScreen), findsOneWidget);
    expect(find.byType(JigsawPlayScreen), findsNothing);
    expectSaveFields(await daoA.inProgressFor('a1p1', 3), fixtureA);

    // (a-outside) Dismiss by tapping outside: same.
    await tester.tap(find.text('Jigsaw'));
    await _pumpReal(tester);
    expect(find.byType(ContinueGameDialog), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await _pumpReal(tester);
    expect(find.byType(ContinueGameDialog), findsNothing);
    expect(find.byType(ModeSelectScreen), findsOneWidget);
    expect(find.byType(JigsawPlayScreen), findsNothing);
    expectSaveFields(await daoA.inProgressFor('a1p1', 3), fixtureA);

    // (a-continue) Continue enters the restored board
    // at grid G1; the placed piece carries its saved
    // cell label.
    await tester.tap(find.text('Jigsaw'));
    await _pumpReal(tester);
    expect(find.byType(ContinueGameDialog), findsOneWidget);
    await tester.tap(inDialog('Continue'));
    await _pumpReal(tester);
    expect(find.byType(JigsawPlayScreen), findsOneWidget);
    expect(
      tester.widget<JigsawPlayScreen>(find.byType(JigsawPlayScreen)).gridSize,
      3,
    );
    expect(_painter(tester).board.placedCount, 3);
    expect(
      find.bySemanticsLabel('Piece 1, row 1 column 1, placed correctly'),
      findsOneWidget,
    );

    // (b) Saves at (P, G1) and (P, G2), chip on G1:
    // New game deletes ONLY the (P, G1) save, leaves
    // (P, G2) intact field for field, and deals a
    // fresh board at grid G1.
    final dbB = AppDatabase(NativeDatabase(File('${dir.path}/t110_b.sqlite')));
    opened.add(dbB);
    final daoB = ProgressDao(dbB);
    await daoB.saveInProgress(saveP3());
    final fixtureB6 = saveP6();
    await daoB.saveInProgress(fixtureB6);
    await openPopup(daoB);
    expect(find.byType(ContinueGameDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(ContinueGameDialog),
        matching: find.text('New game'),
      ),
    );
    await _pumpReal(tester);
    expect(find.byType(JigsawPlayScreen), findsOneWidget);
    expect(
      tester.widget<JigsawPlayScreen>(find.byType(JigsawPlayScreen)).gridSize,
      3,
    );
    expect(_painter(tester).board.placedCount, 0);
    expect(
      find.semantics.byLabel(RegExp(r'^Piece \d+, row \d+ column \d+')),
      findsNothing,
    );
    expect(await daoB.inProgressFor('a1p1', 3), isNull);
    expectSaveFields(await daoB.inProgressFor('a1p1', 6), fixtureB6);

    // (c) Save only at (P, G1), chip set to G2: NO
    // popup — entry goes straight to a fresh board at
    // grid G2, and the (P, G1) save is untouched.
    final dbC = AppDatabase(NativeDatabase(File('${dir.path}/t110_c.sqlite')));
    opened.add(dbC);
    final daoC = ProgressDao(dbC);
    final fixtureC = saveP3();
    await daoC.saveInProgress(fixtureC);
    await _pumpApp(tester, daoC);
    await _openModeSelect(tester, 'a1p1');
    await tester.tap(find.widgetWithText(ChoiceChip, '6×6'));
    await _pumpReal(tester);
    await tester.tap(find.text('Jigsaw'));
    await _pumpReal(tester);
    expect(find.byType(ContinueGameDialog), findsNothing);
    expect(find.byType(JigsawPlayScreen), findsOneWidget);
    expect(
      tester.widget<JigsawPlayScreen>(find.byType(JigsawPlayScreen)).gridSize,
      6,
    );
    expect(_painter(tester).board.placedCount, 0);
    expect(
      find.semantics.byLabel(RegExp(r'^Piece \d+, row \d+ column \d+')),
      findsNothing,
    );
    expectSaveFields(await daoC.inProgressFor('a1p1', 3), fixtureC);

    // (d) Q has no save at all: the entry path is
    // exactly today's — no popup, no extra step.
    final dbD = AppDatabase(NativeDatabase(File('${dir.path}/t110_d.sqlite')));
    opened.add(dbD);
    await _pumpApp(tester, ProgressDao(dbD));
    await _openModeSelect(tester, 'a1p2');
    await tester.tap(find.text('Jigsaw'));
    await _pumpReal(tester);
    expect(find.byType(ContinueGameDialog), findsNothing);
    expect(find.byType(JigsawPlayScreen), findsOneWidget);
    handle.dispose();
  });

  testWidgets('SAV1-T1-12 no save for an empty board; unplacing the '
      'only piece deletes the save at once', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());

    // Open, pause, leave — without a single placement
    // there is nothing to continue.
    await _pumpPlayScreen(tester, dao: dao);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await _pumpReal(tester);
    expect(await dao.inProgressFor('animals_1_01', 3), isNull);

    // Place one piece: the save exists (positive
    // anchor). Unplace it: the save is gone
    // immediately, before leaving the screen.
    await _pumpPlayScreen(tester, dao: dao);
    // The binding is still in the `paused` state sent
    // above; a player tapping pieces means the app is
    // foregrounded again, so say so — otherwise the
    // (correctly) paused screen ignores the tap.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    final piece = _painter(tester).trayOrder.order.first;
    final home0 = _painter(tester).board.homeOf(piece);
    final cellRect = emptyCellRect(tester, home0.row, home0.col);
    await _placeViaSemantics(tester, piece);
    // PR-test pin (section 2.12): M compaction after a
    // placement settles within 300 ms.
    await tester.pump(const Duration(milliseconds: 300));
    await _pumpReal(tester);
    final placed = await dao.inProgressFor('animals_1_01', 3);
    expect(placed, isNotNull);
    expect((placed!.placed['placed'] as Map), hasLength(1));

    // Unplace by dragging the displayed centre into the
    // strip, anchored on a real visible tray piece.
    final trayPiece = _painter(tester).trayOrder.order.firstWhere(
      (id) => id != piece && visibleTrayPieceRect(tester, id) != null,
      orElse: () => -1,
    );
    expect(
      trayPiece,
      isNot(-1),
      reason: 'SAV1-T1-12 precondition: a visible tray piece anchors the drop',
    );
    await dragBoardPieceToCentre(
      tester,
      piece,
      cellRect,
      visibleTrayPieceRect(tester, trayPiece)!.center,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(_painter(tester).board.isPlaced(piece), isFalse);
    await _pumpReal(tester);
    expect(await dao.inProgressFor('animals_1_01', 3), isNull);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await _pumpReal(tester);
    expect(await dao.inProgressFor('animals_1_01', 3), isNull);
    handle.dispose();
  });

  testWidgets('SAV1-T1-13 saves happen at the move, not at exit; pause '
      'refreshes the clock only', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    await _pumpPlayScreen(tester, dao: dao);
    final order = _painter(tester).trayOrder.order;
    final pieceA = order[0];
    final pieceB = order[1];

    // One piece by tap-to-place, one by drag — and
    // the save already holds both, without leaving
    // the screen.
    await _placeViaSemantics(tester, pieceA);
    final homeB = _painter(tester).board.homeOf(pieceB);
    // M compacts with no holes (section 2.12): reveal
    // pieceB by id through the real buttons and drag its
    // displayed centre, inverse L48, onto its home cell.
    // PR-test pin (section 2.12): M compaction after a
    // placement settles within 300 ms.
    await tester.pump(const Duration(milliseconds: 300));
    await dragTrayPieceToCentre(
      tester,
      pieceB,
      emptyCellRect(tester, homeB.row, homeB.col).center,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(_painter(tester).board.isPlaced(pieceB), isTrue);
    expect(_painter(tester).board.isHome(pieceB), isTrue);
    await _pumpReal(tester);
    final afterMoves = await dao.inProgressFor('animals_1_01', 3);
    expect(afterMoves, isNotNull);
    expect((afterMoves!.placed['placed'] as Map), hasLength(2));
    expect((afterMoves.placed['placed'] as Map).keys.cast<String>().toSet(), {
      '$pieceA',
      '$pieceB',
    });

    // No board change; time passes; a pause refreshes
    // elapsed_ms and nothing else.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await _pumpReal(tester);
    final afterPause = await dao.inProgressFor('animals_1_01', 3);
    expect(afterPause, isNotNull);
    expect(
      afterPause!.elapsedMs,
      greaterThan(afterMoves.elapsedMs + 200),
      reason: 'the pause write carries the newly elapsed time',
    );
    expect(afterPause.placed, afterMoves.placed);
    expect(afterPause.trayOrder, afterMoves.trayOrder);
    handle.dispose();
  });
}
