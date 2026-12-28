// Contract S3-04a (SA-MP-5/SA-MP-6) — the masterpiece
// flow in the real shell: the card shows its pill and
// suffix, the guard hands the flag to ModeSelect, and
// Jigsaw opens at the largest grid size. Uses
// DebugFakeStore on a real file database (the SA-PS-9
// pattern: no real RevenueCat, no production DB in the
// fake zone). The manifest is the real a1p1 record
// plus the flag, so the bundled play image exists.
// Written and hash-locked BEFORE the wiring exists
// (stacked-PR process).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';

/// The real S1-05 puzzle record plus `masterpiece`
/// and a word sentence (SA-MP-2: a masterpiece must
/// carry one).
String _manifestMasterpieceA1p1() => jsonEncode([
  {
    'image_id': 'a1p1',
    'theme': 'animals',
    'level': 1,
    'title': 'Weaning the Calves',
    'masterpiece': true,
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
    'text': {
      'en': 'A sample picture.',
      'en_word': 'Every calf in the picture has its own pose and mood.',
    },
    'reviewed_by': 'James',
    'reviewed_on': '2026-12-02',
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

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('masterpiece_flow_test');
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
    'INT-MP-01 masterpiece card: no pill on the wall, locked grid at ModeSelect, Jigsaw opens at the largest size',
    (tester) async {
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
          assetLoader: AssetLoader(
            loadString: (_) async => _manifestMasterpieceA1p1(),
          ),
          entitlementService: fake,
          storeService: fake,
        ),
      );
      await _pumpReal(tester);

      // ALBUM-1 port: the road in is Home → the
      // Collection Archive line → the Gallery wall.
      await tester.tap(find.textContaining('Collection Archive'));
      await _pumpReal(tester);
      expect(find.byKey(const ValueKey('wall-tile-a1p1')), findsOneWidget);
      // ALBUM-1 §3 E5: the wall tile carries NO
      // "Masterpiece" pill — the black "?" cell and
      // the gold frame are its only dress.
      expect(find.text('Masterpiece'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('wall-tile-a1p1')),
          matching: find.text('?'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 1, masterpiece' /* SHELF-VIS-1 §4.12 re-lock: title hidden */),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('wall-tile-a1p1')));
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      final chip6 = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '6×6'),
      );
      final chip3 = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '3×3'),
      );
      expect(chip6.selected, isTrue);
      expect(chip3.onSelected, isNull);

      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      final play = tester.widget<JigsawPlayScreen>(
        find.byType(JigsawPlayScreen),
      );
      expect(play.gridSize, 6);
    },
  );
}
