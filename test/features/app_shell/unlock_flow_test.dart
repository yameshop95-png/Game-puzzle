// Contract S3-04 (SA-PS-2/SA-PS-5/SA-PS-8) — the unlock
// flows in the real shell: PuzzleSelect between the theme
// card and ModeSelect, the single guard at _openPuzzle,
// purchase/restore making cards and the theme card open
// on return (the S3-03 §12 obligation), revocation, and
// the config wiring. Uses DebugFakeStore on a real file
// database (SA-DB-5 pattern). Written and hash-locked
// BEFORE the wiring exists (stacked-PR process).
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
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/menu/menu_store_screen.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';
import 'package:game_puzzle/services/game_config.dart';

/// One manifest record with the full key set the S1-01
/// parser requires; only image_id varies.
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

AssetLoader _loaderFor(List<String> ids) {
  return AssetLoader(
    loadString: (_) async => jsonEncode([for (final id in ids) _record(id)]),
  );
}

/// The real S1-05 puzzle record (full key set), so the
/// play image exists in the bundled content (INT-UL-06
/// solves the actual 3x3).
String _manifestA1p1() => jsonEncode([
  {
    'image_id': 'a1p1',
    'theme': 'animals',
    'level': 1,
    'title': 'Weaning the Calves',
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
      'file': 'images/a1p1.jpg',
      'sha256':
          'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
      'short_side_px': 3085,
      'phash': '4d1d169899908684',
    },
    'text': {'en': 'A sample picture.'},
    'reviewed_by': 'James',
    'reviewed_on': '2026-11-28',
  },
]);

/// drift answers from a background isolate; give the real
/// event loop a turn so pending DB work lands, then settle.
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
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
    dir = await Directory.systemTemp.createTemp('unlock_flow_test');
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

  /// Pumps the shell with one DebugFakeStore playing both
  /// store roles over a fresh DAO on the file database.
  /// Returns the DAO and the fake for seeding/asserting.
  Future<({ProgressDao dao, DebugFakeStore fake})> pumpFakeApp(
    WidgetTester tester, {
    required AssetLoader loader,
    bool seedRestorable = false,
    GameConfig? gameConfig,
  }) async {
    final dao = ProgressDao(openDb());
    final fake = DebugFakeStore(
      dao: dao,
      entitlementId: 'level1',
      productId: 'level1_pack',
      seedRestorable: seedRestorable,
    );
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: loader,
        entitlementService: fake,
        storeService: fake,
        gameConfig: gameConfig,
      ),
    );
    await _pumpReal(tester);
    return (dao: dao, fake: fake);
  }

  // ALBUM-1 port: the road in is Home → the
  // Collection Archive line → the Gallery wall
  // (first room: Animals).
  Future<void> openAnimals(WidgetTester tester) async {
    await tester.tap(find.text('COLLECTION ARCHIVE'));
    await _pumpReal(tester);
    expect(find.bySemanticsLabel(RegExp(r'^Puzzle 1, ')), findsOneWidget);
  }

  /// MENU-1 §4.3 item 9: the store is reached
  /// through the Menu (Home → Menu → Store) and
  /// left by two backs (Store → Menu → Home); the
  /// destination is the Menu store screen.
  Future<void> buyViaThemeStore(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Menu'));
    await _pumpReal(tester);
    expect(find.byType(MenuScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-row-store')));
    await _pumpReal(tester);
    expect(find.byType(MenuStoreScreen), findsOneWidget);
    await tester.tap(find.text('Buy for FAKE STORE'));
    await _pumpReal(tester);
    expect(find.text('Owned'), findsOneWidget);
    await tester.pageBack();
    await _pumpReal(tester);
    expect(find.byType(MenuStoreScreen), findsNothing);
    await tester.pageBack();
    await _pumpReal(tester);
    expect(find.byType(MenuScreen), findsNothing);
  }

  Future<void> restoreViaThemeStore(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Menu'));
    await _pumpReal(tester);
    expect(find.byType(MenuScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-row-store')));
    await _pumpReal(tester);
    expect(find.byType(MenuStoreScreen), findsOneWidget);
    await tester.tap(find.text('Restore'));
    await _pumpReal(tester);
    // A completed restore leaves the card Owned.
    expect(find.text('Owned'), findsOneWidget);
    await tester.pageBack();
    await _pumpReal(tester);
    expect(find.byType(MenuStoreScreen), findsNothing);
    await tester.pageBack();
    await _pumpReal(tester);
    expect(find.byType(MenuScreen), findsNothing);
  }

  testWidgets(
    'INT-UL-01 three puzzles: buy via the store, come back, all three cards open',
    (tester) async {
      await pumpFakeApp(
        tester,
        loader: _loaderFor(['animals_1_01', 'animals_1_02', 'animals_1_03']),
      );

      await openAnimals(tester);
      expect(find.text('0 of 3 solved'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 3, Title animals_1_03, locked'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await _pumpReal(tester);

      await buyViaThemeStore(tester);

      await openAnimals(tester);
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel('Puzzle 3, Title animals_1_03'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'INT-UL-02 three puzzles: restore via the store, come back, all three cards open',
    (tester) async {
      await pumpFakeApp(
        tester,
        loader: _loaderFor(['animals_1_01', 'animals_1_02', 'animals_1_03']),
        seedRestorable: true,
      );

      await openAnimals(tester);
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await _pumpReal(tester);

      await restoreViaThemeStore(tester);

      await openAnimals(tester);
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel('Puzzle 3, Title animals_1_03'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'INT-UL-03 the theme card label loses locked after a purchase (S3-03 section 12)',
    (tester) async {
      // ALBUM-1 port: the folio theme card and its
      // label are gone; the S3-03 §12 obligation —
      // a purchase makes the theme read open on
      // return — is asserted on the wall: before
      // the purchase the room past the free band
      // reads locked (tile + pack banner); after
      // it, neither stands. The fixture gains a
      // third, unsolved painting past the free
      // band so the wall has a lock to lose.
      final dao = ProgressDao(openDb());
      final solvedAt = DateTime.utc(2026, 1, 1);
      await dao.markSolved(
        'animals_1_01',
        ProgressModes.jigsaw,
        solvedAt: solvedAt,
      );
      await dao.markSolved(
        'animals_1_02',
        ProgressModes.word,
        solvedAt: solvedAt,
      );
      final fake = DebugFakeStore(
        dao: dao,
        entitlementId: 'level1',
        productId: 'level1_pack',
      );
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _loaderFor([
            'animals_1_01',
            'animals_1_02',
            'animals_1_03',
          ]),
          entitlementService: fake,
          storeService: fake,
        ),
      );
      await _pumpReal(tester);

      await openAnimals(tester);
      expect(
        find.bySemanticsLabel('Puzzle 3, Title animals_1_03, locked'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await _pumpReal(tester);

      await buyViaThemeStore(tester);

      await openAnimals(tester);
      expect(
        find.bySemanticsLabel('Puzzle 3, Title animals_1_03'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsNothing,
      );
    },
  );

  testWidgets('INT-UL-04 the theme card label loses locked after a restore', (
    tester,
  ) async {
    // ALBUM-1 port: as INT-UL-03, through Restore.
    final dao = ProgressDao(openDb());
    final solvedAt = DateTime.utc(2026, 1, 1);
    await dao.markSolved(
      'animals_1_01',
      ProgressModes.jigsaw,
      solvedAt: solvedAt,
    );
    await dao.markSolved(
      'animals_1_02',
      ProgressModes.word,
      solvedAt: solvedAt,
    );
    final fake = DebugFakeStore(
      dao: dao,
      entitlementId: 'level1',
      productId: 'level1_pack',
      seedRestorable: true,
    );
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: _loaderFor([
          'animals_1_01',
          'animals_1_02',
          'animals_1_03',
        ]),
        entitlementService: fake,
        storeService: fake,
      ),
    );
    await _pumpReal(tester);

    await openAnimals(tester);
    expect(
      find.bySemanticsLabel('Puzzle 3, Title animals_1_03, locked'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('The Level 1 Pack unlocks all remaining prints'),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await _pumpReal(tester);

    await restoreViaThemeStore(tester);

    await openAnimals(tester);
    expect(
      find.bySemanticsLabel('Puzzle 3, Title animals_1_03'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('The Level 1 Pack unlocks all remaining prints'),
      findsNothing,
    );
  });

  testWidgets(
    'INT-UL-05 entitlement revoked in the background: tapping the card goes to the store, never to mode select',
    (tester) async {
      final app = await pumpFakeApp(
        tester,
        loader: _loaderFor(['animals_1_01', 'animals_1_02', 'animals_1_03']),
      );
      await app.dao.setSetting(DebugFakeStore.ownedKey, 'true');

      await openAnimals(tester);
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsNothing,
      );

      // The store revokes the entitlement while the list
      // is on screen; the displayed cards do not change,
      // but the guard re-asks at tap time.
      await app.dao.setSetting(DebugFakeStore.ownedKey, 'false');
      await tester.tap(find.byKey(const ValueKey('wall-tile-animals_1_03')));
      await _pumpReal(tester);

      expect(find.byType(StoreScreen), findsOneWidget);
      expect(find.byType(ModeSelectScreen), findsNothing);
    },
  );

  testWidgets(
    'INT-UL-06 solving updates puzzle select and the theme card on return',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // S3-04 (SA-PS-9 appendix, verdict 7339520404):
      // INT-UL-06 runs on the DebugFakeStore like the
      // rest of this file (SA-PS-8) — unowned, so the
      // theme card ends locked; a1p1 is a free puzzle,
      // so the solve path is unchanged.
      await pumpFakeApp(
        tester,
        loader: AssetLoader(loadString: (_) async => _manifestA1p1()),
      );

      await openAnimals(tester);
      await tester.tap(find.byKey(const ValueKey('wall-tile-a1p1')));
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);

      // Solve the 3x3 by dragging every piece home; the
      // geometry and painter reads are the INT-CS pattern
      // from completion_flow_test.
      double boardSide =
          tester.view.physicalSize.width / tester.view.devicePixelRatio - 32;
      double cell = boardSide / 3;
      Offset cellCenter(int row, int col) =>
          Offset(16 + cell * (col + 0.5), 56 + cell * (row + 0.5));
      var trayScroll = 0.0;
      double trayCenterY = 56 + boardSide + 8 + 56;
      JigsawBoardPainter painter() =>
          tester
                  .widget<CustomPaint>(
                    find.byKey(const ValueKey('jigsaw-board-painter')),
                  )
                  .painter!
              as JigsawBoardPainter;
      Future<void> scrollTrayTo(int slot) async {
        final contentCenter = 16 + cell * (slot + 0.5);
        final maxScroll = cell * 9 - boardSide;
        final desired = (contentCenter - (16 + boardSide / 2)).clamp(
          0.0,
          maxScroll,
        );
        final delta = desired - trayScroll;
        if (delta == 0) return;
        final gesture = await tester.startGesture(
          Offset(16 + boardSide / 2, trayCenterY),
        );
        await gesture.moveBy(Offset(-delta, 0));
        await tester.pump();
        await gesture.up();
        await tester.pump();
        trayScroll = desired;
      }

      for (var piece = 0; piece < 9; piece++) {
        final p = painter();
        final home = p.board.homeOf(piece);
        final slot = p.trayOrder.indexOf(piece);
        await scrollTrayTo(slot);
        final from = Offset(16 + cell * (slot + 0.5) - trayScroll, trayCenterY);
        final gesture = await tester.startGesture(from);
        await tester.pump(const Duration(milliseconds: 600));
        await gesture.moveTo(cellCenter(home.row, home.col));
        await tester.pump();
        await gesture.up();
        await tester.pump();
      }
      expect(painter().board.isComplete, isTrue);
      await _pumpReal(tester);
      expect(find.byType(CompletionScreen), findsOneWidget);

      await tester.pageBack();
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await tester.pageBack();
      await _pumpReal(tester);
      // Back on the wall, the tile itself carries
      // the solve and the heading counts it.
      expect(find.byKey(const ValueKey('wall-tile-a1p1')), findsOneWidget);
      expect(
        find.bySemanticsLabel('Puzzle 1, Weaning the Calves, solved'),
        findsOneWidget,
      );
      expect(find.text('1 of 1 solved'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await _pumpReal(tester);
      // ALBUM-1: the return surface on Home is the
      // Collection Archive line, and it counts the
      // solve.
      expect(find.text('COLLECTION ARCHIVE'), findsOneWidget);
      expect(find.text('1 of 1 Prints Restored'), findsOneWidget);
    },
  );

  testWidgets(
    'INT-UL-07 a locked card tap opens the store; an open card tap opens mode select and never the store',
    (tester) async {
      await pumpFakeApp(
        tester,
        loader: _loaderFor(['animals_1_01', 'animals_1_02', 'animals_1_03']),
      );

      await openAnimals(tester);
      await tester.tap(find.byKey(const ValueKey('wall-tile-animals_1_03')));
      await _pumpReal(tester);
      expect(find.byType(StoreScreen), findsOneWidget);

      await tester.pageBack();
      await _pumpReal(tester);
      await tester.tap(find.byKey(const ValueKey('wall-tile-animals_1_01')));
      await _pumpReal(tester);
      // NO-ANALYTICS-1 §4.2: the visible surface
      // replaces the removed event count — an
      // open card must never route to the store.
      // Asserted first so the store-routing mutant
      // dies on this line, not on the one below.
      expect(find.byType(StoreScreen), findsNothing);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
    },
  );

  testWidgets(
    'INT-UL-08 a non-default config drives the shell end to end (free 3, threshold 0.5, grids 3 and 4)',
    (tester) async {
      final dao = ProgressDao(openDb());
      final solvedAt = DateTime.utc(2026, 1, 1);
      for (final id in ['animals_1_01', 'animals_1_02', 'animals_1_03']) {
        await dao.markSolved(id, ProgressModes.jigsaw, solvedAt: solvedAt);
      }
      final fake = DebugFakeStore(
        dao: dao,
        entitlementId: 'level1',
        productId: 'level1_pack',
      );
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _loaderFor([
            'animals_1_01',
            'animals_1_02',
            'animals_1_03',
            'animals_1_04',
          ]),
          entitlementService: fake,
          storeService: fake,
          gameConfig: const GameConfig(
            gridSizes: [3, 4],
            gateThreshold: 0.5,
            freePuzzlesPerTheme: 3,
          ),
        ),
      );
      await _pumpReal(tester);

      await openAnimals(tester);
      // freePuzzlesPerTheme 3: three open cards, one
      // locked tile — read on its semantics and on
      // the pack banner standing over the room.
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 4, Title animals_1_04, locked'),
        findsOneWidget,
      );

      // ModeSelect offers exactly the configured grids,
      // first one selected.
      await tester.tap(find.byKey(const ValueKey('wall-tile-animals_1_01')));
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      expect(find.text('3×3'), findsOneWidget);
      expect(find.text('4×4'), findsOneWidget);
      expect(find.text('6×6'), findsNothing);
      final chip3 = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '3×3'),
      );
      final chip4 = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '4×4'),
      );
      expect(chip3.selected, isTrue);
      expect(chip4.selected, isFalse);
      await tester.pageBack();
      await _pumpReal(tester);
      await tester.binding.handlePopRoute();
      await _pumpReal(tester);

      // At threshold 0.5, 3 of 4 owned solves open the
      // gate (the default 0.75 would need all 4).
      // ALBUM-1: the folio label's "loses locked" is
      // read on the wall — the fourth tile stands
      // open after the purchase.
      await buyViaThemeStore(tester);
      await openAnimals(tester);
      expect(
        find.bySemanticsLabel('Puzzle 4, Title animals_1_04'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        findsNothing,
      );
    },
  );
}
