// Contract S3-04 (SA-PS-1/SA-PS-8) — the puzzle list
// view model behind PuzzleSelect: level-1 records of
// one theme in manifest order, solved as the union of
// both play modes, locked by the S3-01 accessible set.
// Written and hash-locked BEFORE the code exists
// (stacked-PR process).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/entitlement_service.dart';

import '../../helpers/fake_entitlement.dart';

/// One manifest record with the full key set the
/// S1-01 parser requires; id/theme/level vary.
Map<String, dynamic> record(String id, String theme, {int level = 1}) {
  return {
    'image_id': id,
    'theme': theme,
    'level': level,
    'title': 'Title $id',
    'creator': {'name': 'A Creator'},
    'creation_year': 1900,
    'source': {'institution': 'A Museum'},
    'rights': {'status': 'cc0'},
    'image': {'file': '$theme/$id.jpg'},
    'text': {'en': 'A sentence for $id.'},
    'reviewed_by': 'James',
    'reviewed_on': '2026-12-02',
  };
}

AssetLoader loaderFor(List<Map<String, dynamic>> records) {
  return AssetLoader(loadString: (_) async => jsonEncode(records));
}

/// An entitlement service whose answer the test can
/// flip between loads (UNIT-PS-05).
class _FlipEntitlementService implements EntitlementService {
  bool granted = false;
  int calls = 0;

  @override
  Future<bool> hasEntitlement(String id) async {
    calls++;
    return granted;
  }
}

void main() {
  late Directory tmpDir;
  late AppDatabase db;
  late ProgressDao dao;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('puzzle_vm_test');
    db = AppDatabase(NativeDatabase(File('${tmpDir.path}/test.sqlite')));
    dao = ProgressDao(db);
  });

  tearDown(() async {
    await db.close();
    await tmpDir.delete(recursive: true);
  });

  test(
    'UNIT-PS-01 order and position follow the manifest; an interleaved level-2 record is excluded and eats no free slot',
    () async {
      final loader = loaderFor([
        record('animals_1_01', 'animals'),
        record('animals_2_01', 'animals', level: 2),
        record('animals_1_02', 'animals'),
        record('animals_1_03', 'animals'),
        record('space_1_01', 'space'),
      ]);

      final cards = await computePuzzleCards(
        'animals',
        assetLoader: loader,
        progressDao: dao,
        ownsBasePack: false,
        freeCount: 2,
      );

      expect(cards.map((c) => c.asset.id), [
        'animals_1_01',
        'animals_1_02',
        'animals_1_03',
      ]);
      expect(cards.map((c) => c.position), [1, 2, 3]);
      // The level-2 record did not consume a free slot:
      // the first two level-1 cards are open.
      expect(cards.map((c) => c.locked), [false, false, true]);
    },
  );

  test(
    'UNIT-PS-02 unowned with free 2 opens the first two; solved is the union of both modes',
    () async {
      final loader = loaderFor([
        record('animals_1_01', 'animals'),
        record('animals_1_02', 'animals'),
        record('animals_1_03', 'animals'),
      ]);
      final solvedAt = DateTime.utc(2026, 1, 1);
      await dao.markSolved(
        'animals_1_02',
        ProgressModes.word,
        solvedAt: solvedAt,
      );
      await dao.markSolved(
        'animals_1_03',
        ProgressModes.jigsaw,
        solvedAt: solvedAt,
      );

      final cards = await computePuzzleCards(
        'animals',
        assetLoader: loader,
        progressDao: dao,
        ownsBasePack: false,
        freeCount: 2,
      );

      expect(cards.map((c) => c.locked), [false, false, true]);
      expect(cards.map((c) => c.solved), [false, true, true]);
    },
  );

  test('UNIT-PS-03 owned opens every level-1 card', () async {
    final loader = loaderFor([
      record('animals_1_01', 'animals'),
      record('animals_1_02', 'animals'),
      record('animals_1_03', 'animals'),
    ]);

    final cards = await computePuzzleCards(
      'animals',
      assetLoader: loader,
      progressDao: dao,
      ownsBasePack: true,
      freeCount: 2,
    );

    expect(cards.map((c) => c.locked), [false, false, false]);
  });

  test(
    'UNIT-PS-04 a theme with no level-1 records yields an empty list',
    () async {
      final loader = loaderFor([
        record('animals_2_01', 'animals', level: 2),
        record('space_1_01', 'space'),
      ]);

      final cards = await computePuzzleCards(
        'animals',
        assetLoader: loader,
        progressDao: dao,
        ownsBasePack: true,
        freeCount: 2,
      );

      expect(cards, isEmpty);
    },
  );

  test(
    'UNIT-PS-05 AssetPuzzleProgressProvider asks the entitlement service on every load',
    () async {
      final loader = loaderFor([
        record('animals_1_01', 'animals'),
        record('animals_1_02', 'animals'),
        record('animals_1_03', 'animals'),
      ]);
      final flip = _FlipEntitlementService();
      final provider = AssetPuzzleProgressProvider(
        assetLoader: loader,
        progressDao: dao,
        entitlementService: flip,
        entitlementId: 'level1',
        freeCount: 2,
      );

      final before = await provider.loadPuzzles('animals');
      expect(before.map((c) => c.locked), [false, false, true]);

      flip.granted = true;
      final after = await provider.loadPuzzles('animals');
      expect(after.map((c) => c.locked), [false, false, false]);
      expect(flip.calls, 2);
    },
  );

  test(
    'UNIT-PS-06 the provider treats an entitlement error as unowned',
    () async {
      final loader = loaderFor([
        record('animals_1_01', 'animals'),
        record('animals_1_02', 'animals'),
        record('animals_1_03', 'animals'),
      ]);
      final provider = AssetPuzzleProgressProvider(
        assetLoader: loader,
        progressDao: dao,
        entitlementService: FakeEntitlementService(
          const {},
          error: StateError('store unreachable'),
        ),
        entitlementId: 'level1',
        freeCount: 2,
      );

      final cards = await provider.loadPuzzles('animals');
      expect(cards.map((c) => c.locked), [false, false, true]);
    },
  );
}
