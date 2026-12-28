// Contract RAMP-1 §4 — the ramp through the real
// shell: opening a puzzle hands the mode select
// the default of THAT puzzle's position (computed
// fresh on every open, never carried over), and a
// puzzle with an in-progress save at another size
// still opens at its ramp default while the save
// stays untouched. Uses DebugFakeStore on a real
// file database (the SA-PS-9 pattern). Written and
// hash-locked BEFORE the wiring exists (stacked-PR
// process): on this branch the shell passes no
// default at all (§4.1 — lib/app.dart is untouched
// by the test PR), so both cases are red by
// design: every mode select opens at the first
// configured size.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';

/// One manifest record with the full key set the
/// S1-01 parser requires; only image_id varies.
Map<String, dynamic> _record(String id) {
  return {
    'image_id': id,
    'theme': 'animals',
    'level': 1,
    'title': 'Title $id',
    'creator': {'name': 'A Creator'},
    'creation_year': 1900,
    'source': {'institution': 'A Museum'},
    'rights': {'status': 'cc0'},
    'image': {'file': 'animals/$id.jpg'},
    'text': {'en': 'A sentence for $id.'},
    'reviewed_by': 'James',
    'reviewed_on': '2026-12-02',
  };
}

/// A twenty-piece level-1 theme: positions 1..20
/// in manifest order.
AssetLoader _loader20() {
  final ids = [
    for (var i = 1; i <= 20; i++) 'ramp_1_${i.toString().padLeft(2, '0')}',
  ];
  return AssetLoader(
    loadString: (_) async => jsonEncode([for (final id in ids) _record(id)]),
  );
}

/// drift answers from a background isolate; give the real
/// event loop a turn so pending DB work lands, then settle.
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

ChoiceChip _chip(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ramp_shell_test');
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

  /// Pumps the shell over a fresh DAO on the file
  /// database, with the base pack already owned so
  /// all twenty cards are open.
  Future<ProgressDao> pumpOwnedApp(WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    final dao = ProgressDao(db);
    final fake = DebugFakeStore(
      dao: dao,
      entitlementId: 'level1',
      productId: 'level1_pack',
    );
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: _loader20(),
        entitlementService: fake,
        storeService: fake,
      ),
    );
    await _pumpReal(tester);
    await dao.setSetting(DebugFakeStore.ownedKey, 'true');
    // ALBUM-1 port: Home → the Collection Archive
    // line → the Gallery wall (first room: Animals).
    await tester.tap(find.textContaining('Collection Archive'));
    await _pumpReal(tester);
    expect(
      find.bySemanticsLabel('Puzzle 1, Title ramp_1_01', skipOffstage: false),
      findsOneWidget,
    );
    return dao;
  }

  Future<void> openPuzzle(WidgetTester tester, String id) async {
    final tile = find.byKey(ValueKey('wall-tile-$id'));
    await tester.tap(tile);
    await _pumpReal(tester);
    expect(find.byType(ModeSelectScreen), findsOneWidget);
  }

  testWidgets(
    'RAMP-T1-11 each open through the shell carries its own position default',
    (tester) async {
      await pumpOwnedApp(tester);

      await openPuzzle(tester, 'ramp_1_05');
      expect(
        _chip(tester, '3×3').selected,
        isTrue,
        reason: 'position 5 is in the first band',
      );
      await tester.pageBack();
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsNothing);

      await openPuzzle(tester, 'ramp_1_20');
      expect(
        _chip(tester, '6×6').selected,
        isTrue,
        reason:
            'position 20 opens at 6 — the default of the '
            'first open (3) must not leak into this one',
      );
      expect(_chip(tester, '3×3').selected, isFalse);
    },
  );

  testWidgets(
    'RAMP-T1-13 a save at another size never moves the open default and stays untouched',
    (tester) async {
      final db = AppDatabase(NativeDatabase(dbFile));
      opened.add(db);
      final dao = ProgressDao(db);
      // The position-10 puzzle already has a game in
      // progress at size 3, saved before the app opens.
      await dao.saveInProgress(
        InProgressSave(
          imageId: 'ramp_1_10',
          gridSize: 3,
          placed: const {
            'gridSize': 3,
            'placed': {
              '0': [0, 0],
            },
          },
          trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
          elapsedMs: 60000,
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
      final fake = DebugFakeStore(
        dao: dao,
        entitlementId: 'level1',
        productId: 'level1_pack',
      );
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _loader20(),
          entitlementService: fake,
          storeService: fake,
        ),
      );
      await _pumpReal(tester);
      await dao.setSetting(DebugFakeStore.ownedKey, 'true');
      // ALBUM-1 port: Home → the Collection Archive
      // line → the Gallery wall (first room: Animals).
      await tester.tap(find.textContaining('Collection Archive'));
      await _pumpReal(tester);
      expect(
        find.bySemanticsLabel('Puzzle 1, Title ramp_1_01', skipOffstage: false),
        findsOneWidget,
      );

      await openPuzzle(tester, 'ramp_1_10');
      expect(
        _chip(tester, '4×4').selected,
        isTrue,
        reason:
            'position 10 opens at its ramp default 4, '
            'not at the size of the waiting save',
      );

      // Picking the save's own size again meets the
      // same Continue/New game popup as today.
      await tester.tap(find.widgetWithText(ChoiceChip, '3×3'));
      await tester.pump();
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      expect(find.byType(ContinueGameDialog), findsOneWidget);
      expect(find.text('New game'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // Dismissing the popup deletes nothing.
      await tester.pageBack();
      await _pumpReal(tester);
      expect(find.byType(ContinueGameDialog), findsNothing);
      final save = await dao.inProgressFor('ramp_1_10', 3);
      expect(save, isNotNull);
      expect(save!.gridSize, 3);
      expect(
        save.elapsedMs,
        60000,
        reason: 'the waiting size-3 save keeps its own clock',
      );
      expect(save.trayOrder, const [0, 1, 2, 3, 4, 5, 6, 7, 8]);
      expect(
        await dao.inProgressFor('ramp_1_10', 4),
        isNull,
        reason: 'opening at the ramp default 4 creates no save',
      );
    },
  );
}
