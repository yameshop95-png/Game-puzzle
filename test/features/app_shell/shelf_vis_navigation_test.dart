// SHELF-VIS-1 §4.8 — SHV-T1-08: navigation through the
// REAL shell guard (unlock_flow precedent), never tile
// callbacks. Locked rows go to the Store, open rows to
// ModeSelect.
//
// ALBUM-1 port (§3 classification: the tile half of
// SHV-T1-08 moves to the wall — ALB-T1-10/18; the
// triptych half is removed with the folio): the road
// in is Home → the Collection Archive line → the
// Gallery wall, and the guard is _openPuzzleFromWall.
// Returning from the Store or the mode select lands
// back on the wall in the same room (E5/E7).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';
import 'package:game_puzzle/services/game_config.dart';

Map<String, dynamic> _record(String id, {bool mp = false}) => {
  'image_id': id,
  'theme': 'animals',
  'level': 1,
  'title': 'Title $id',
  if (mp) 'masterpiece': true,
  'creator': {'name': 'A Creator'},
  'creation_year': 1900,
  'source': {'institution': 'A Museum'},
  'rights': {'status': 'cc0'},
  'image': {'file': 'animals/$id.jpg'},
  'text': {
    'en': 'A sentence for $id.',
    'en_word': 'Every calf in the picture has its own pose and mood.',
  },
  'reviewed_by': 'James',
  'reviewed_on': '2026-12-02',
};

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pumpAndSettle();
}

void main() {
  late Directory dir;
  final opened = <AppDatabase>[];
  var seq = 0;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shelf_vis_nav');
  });
  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  Future<ProgressDao> pumpApp(
    WidgetTester tester,
    List<Map<String, dynamic>> records, {
    int free = 2,
    Future<void> Function(ProgressDao)? seed,
  }) async {
    seq++;
    final db = AppDatabase(NativeDatabase(File('${dir.path}/db$seq.sqlite')));
    opened.add(db);
    final dao = ProgressDao(db);
    if (seed != null) await tester.runAsync(() => seed(dao));
    final fake = DebugFakeStore(
      dao: dao,
      entitlementId: 'level1',
      productId: 'level1_pack',
    );
    await tester.pumpWidget(
      KeyedSubtree(
        key: UniqueKey(),
        child: MyApp(
          dao: dao,
          assetLoader: AssetLoader(
            loadString: (_) async => jsonEncode(records),
          ),
          entitlementService: fake,
          storeService: fake,
          gameConfig: GameConfig(freePuzzlesPerTheme: free),
        ),
      ),
    );
    await _pumpReal(tester);
    return dao;
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.textContaining('Collection Archive'));
    await _pumpReal(tester);
  }

  Future<void> tapTile(WidgetTester tester, String id) async {
    final tile = find.byKey(ValueKey('wall-tile-$id'));
    await tester.tap(tile);
    await _pumpReal(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.pageBack();
    await _pumpReal(tester);
  }

  testWidgets('SHV-T1-08 guard: T4/T5/T7/T9 -> Store, T1/T2/T3/T6/T8 -> '
      'play road (wall port; the triptych clause died with the folio)', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(900, 1400);
    addTearDown(tester.view.reset);

    // Scenario A, free=2: p1 T1, p2 T2 (save), p3 T4,
    // p4 T5 (solved+locked), p5 T7 (masterpiece locked).
    await pumpApp(
      tester,
      [
        _record('p1'),
        _record('p2'),
        _record('p3'),
        _record('p4'),
        _record('p5', mp: true),
      ],
      seed: (dao) async {
        await dao.markSolved(
          'p4',
          ProgressModes.jigsaw,
          solvedAt: DateTime(2026, 12, 1),
        );
        await dao.saveInProgress(
          InProgressSave(
            imageId: 'p2',
            gridSize: 3,
            placed: {
              'gridSize': 3,
              'placed': {
                '0': [0, 0],
              },
            },
            trayOrder: [for (var i = 0; i < 9; i++) i],
            elapsedMs: 1000,
            updatedAt: DateTime(2026, 12, 2),
          ),
        );
      },
    );

    // ALBUM-1: entering the wall from Home shows the
    // room's tiles and opens no Store on the way.
    await openDrawer(tester);
    expect(find.byType(StoreScreen), findsNothing);
    expect(
      find.byKey(const ValueKey('wall-tile-p1')),
      findsOneWidget,
      reason: 'wall opened from Home',
    );

    for (final id in ['p3', 'p4', 'p5']) {
      await tapTile(tester, id);
      expect(
        find.byType(StoreScreen),
        findsOneWidget,
        reason: '$id locked row -> Store',
      );
      await back(tester);
      expect(
        find.byKey(ValueKey('wall-tile-$id')),
        findsOneWidget,
        reason: 'wall still standing after Store (E7)',
      );
    }
    for (final id in ['p1', 'p2']) {
      await tapTile(tester, id);
      expect(
        find.byType(ModeSelectScreen),
        findsOneWidget,
        reason: '$id open row -> play road',
      );
      await back(tester);
    }

    // Scenario B, all open: q1 T3 solved, q2 T6 masterpiece.
    await pumpApp(
      tester,
      [_record('q1'), _record('q2', mp: true)],
      free: 5,
      seed: (dao) async {
        await dao.markSolved(
          'q1',
          ProgressModes.jigsaw,
          solvedAt: DateTime(2026, 12, 1),
        );
      },
    );
    await openDrawer(tester);
    for (final id in ['q1', 'q2']) {
      await tapTile(tester, id);
      expect(
        find.byType(ModeSelectScreen),
        findsOneWidget,
        reason: '$id (T3/T6) -> play road as today',
      );
      await back(tester);
    }

    // Scenario C: r2 T8 masterpiece solved+open.
    await pumpApp(
      tester,
      [_record('r1'), _record('r2', mp: true)],
      free: 5,
      seed: (dao) async {
        await dao.markSolved(
          'r2',
          ProgressModes.jigsaw,
          solvedAt: DateTime(2026, 12, 1),
        );
      },
    );
    await openDrawer(tester);
    await tapTile(tester, 'r2');
    expect(find.byType(ModeSelectScreen), findsOneWidget, reason: 'T8 open');
    await back(tester);

    // Scenario D, free=1: s2 T9 masterpiece solved+locked.
    await pumpApp(
      tester,
      [_record('s1'), _record('s2', mp: true)],
      free: 1,
      seed: (dao) async {
        await dao.markSolved(
          's2',
          ProgressModes.jigsaw,
          solvedAt: DateTime(2026, 12, 1),
        );
      },
    );
    await openDrawer(tester);
    await tapTile(tester, 's2');
    expect(find.byType(StoreScreen), findsOneWidget, reason: 'T9 -> Store');
  });
}
