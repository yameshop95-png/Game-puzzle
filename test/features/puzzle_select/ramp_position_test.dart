// Contract RAMP-1 §4 — the pure half of the ramp:
// the single position definition, the band lookup
// behind the mode select default, and the
// computePuzzleCards regression pin. Written and
// hash-locked BEFORE the feat exists (stacked-PR
// process): on this branch the two functions are
// the §4.1 stubs (position lookup always "not
// found", band lookup always the fallback), so the
// cases pinning a real position or a band size are
// red by design and the fallback cases are green.
// The widget and shell cases live in their own
// files per §4.1.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';

PuzzleAsset _asset(String id, {int level = 1}) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: level,
  title: 'Title $id',
  textEn: 'A sentence for $id.',
  playPath: 'packs/animals/1/$id/play.webp',
  thumbPath: 'packs/animals/1/$id/thumb.webp',
  creator: 'A Creator',
  institution: 'a_museum',
);

/// [count] level-1 assets of one theme, in
/// manifest order.
List<PuzzleAsset> _themeOf(int count) => [
  for (var i = 1; i <= count; i++)
    _asset('ramp_1_${i.toString().padLeft(2, '0')}'),
];

/// One manifest record with the full key set the
/// S1-01 parser requires; id/theme/level vary.
Map<String, dynamic> _record(String id, String theme, {int level = 1}) {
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

void main() {
  test(
    'RAMP-T1-01 positions 1 and 8 default to 3 under both config orders',
    () {
      for (final sizes in [
        [3, 4, 6],
        [6, 4, 3],
      ]) {
        for (final position in [1, 8]) {
          expect(
            rampDefaultGridSize(
              level: 1,
              position: position,
              gridSizes: sizes,
            ),
            3,
            reason:
                'position $position with gridSizes $sizes '
                'must open at 3 (the band size, never just '
                'the first entry)',
          );
        }
      }
    },
  );

  test('RAMP-T1-02 positions 9 and 17 default to 4', () {
    for (final position in [9, 17]) {
      expect(
        rampDefaultGridSize(
          level: 1,
          position: position,
          gridSizes: const [3, 4, 6],
        ),
        4,
        reason: 'position $position must open at 4',
      );
    }
  });

  test('RAMP-T1-03 positions 18 and 25 default to 6', () {
    for (final position in [18, 25]) {
      expect(
        rampDefaultGridSize(
          level: 1,
          position: position,
          gridSizes: const [3, 4, 6],
        ),
        6,
        reason: 'position $position must open at 6',
      );
    }
  });

  test(
    'RAMP-T1-04 a position past 25 in a 27-piece theme defaults to 6',
    () {
      final assets = _themeOf(27);
      for (final entry in [(26, 'ramp_1_26'), (27, 'ramp_1_27')]) {
        final position = positionInLevel(assets, entry.$2, 1);
        expect(
          position,
          entry.$1,
          reason: '${entry.$2} is level-1 piece ${entry.$1} of 27',
        );
        expect(
          rampDefaultGridSize(
            level: 1,
            position: position,
            gridSizes: const [3, 4, 6],
          ),
          6,
          reason: 'position ${entry.$1} stays in the top band',
        );
      }
    },
  );

  test(
    'RAMP-T1-07 a level outside the ramp set keeps the first size at ramp positions',
    () {
      for (final position in [10, 20]) {
        expect(
          rampDefaultGridSize(
            level: 2,
            position: position,
            gridSizes: const [3, 4, 6],
          ),
          3,
          reason:
              'level 2 at position $position must NOT ramp '
              '(the band would give ${position == 10 ? 4 : 6})',
        );
      }
    },
  );

  test(
    'RAMP-T1-08 an unknown puzzle id resolves to no position and the first size',
    () {
      final assets = _themeOf(5);
      final position = positionInLevel(assets, 'ramp_1_99', 1);
      expect(position, isNull);
      expect(
        rampDefaultGridSize(
          level: 1,
          position: position,
          gridSizes: const [3, 4, 6],
        ),
        3,
      );
      expect(
        rampDefaultGridSize(
          level: 1,
          position: null,
          gridSizes: const [3, 4, 6],
        ),
        3,
      );
      expect(
        rampDefaultGridSize(
          level: 1,
          position: null,
          gridSizes: const [6, 4, 3],
        ),
        6,
        reason:
            'no position falls back to the FIRST entry — '
            'never a constant 3 and never the first band',
      );
    },
  );

  test(
    'RAMP-T1-09 a missing band size falls back to the first configured size',
    () {
      // (gridSizes, position, expected): the fallback
      // is the FIRST entry, never a constant and
      // never the nearest offered size.
      final cases = <(List<int>, int, int)>[
        ([3, 6], 10, 3),
        ([6, 3], 10, 6),
        ([3, 4], 20, 3),
        ([4, 3], 20, 4),
      ];
      for (final (sizes, position, expected) in cases) {
        expect(
          rampDefaultGridSize(level: 1, position: position, gridSizes: sizes),
          expected,
          reason:
              'gridSizes $sizes at position $position must '
              'fall back to its first entry $expected',
        );
      }
    },
  );

  test(
    'RAMP-T1-12 interleaved level-2 records never shift the level-1 positions',
    () {
      final assets = [
        _asset('A'),
        _asset('B'),
        _asset('C', level: 2),
        _asset('D'),
        _asset('E', level: 2),
      ];
      expect(positionInLevel(assets, 'D', 1), 3);
      expect(positionInLevel(assets, 'E', 2), 2);
      expect(positionInLevel(assets, 'B', 1), 2);
    },
  );

  group('computePuzzleCards regression', () {
    late Directory tmpDir;
    late AppDatabase db;
    late ProgressDao dao;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('ramp_position_test');
      db = AppDatabase(NativeDatabase(File('${tmpDir.path}/test.sqlite')));
      dao = ProgressDao(db);
    });

    tearDown(() async {
      await db.close();
      await tmpDir.delete(recursive: true);
    });

    test(
      'RAMP-T1-14 computePuzzleCards output is unchanged by the shared position definition',
      () async {
        final loader = AssetLoader(
          loadString: (_) async => jsonEncode([
            _record('animals_1_01', 'animals'),
            _record('animals_2_01', 'animals', level: 2),
            _record('animals_1_02', 'animals'),
            _record('animals_1_03', 'animals'),
            _record('space_1_01', 'space'),
          ]),
        );
        await dao.markSolved(
          'animals_1_02',
          ProgressModes.jigsaw,
          solvedAt: DateTime.utc(2026, 2, 3),
        );
        await dao.markSolved(
          'animals_1_03',
          ProgressModes.word,
          solvedAt: DateTime.utc(2026, 3, 4),
        );
        final save = InProgressSave(
          imageId: 'animals_1_03',
          gridSize: 3,
          placed: const {
            'gridSize': 3,
            'placed': {
              '0': [0, 0],
              '1': [0, 1],
            },
          },
          trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
          elapsedMs: 42000,
          updatedAt: DateTime.utc(2026, 4, 5),
        );

        final cards = await computePuzzleCards(
          'animals',
          assetLoader: loader,
          progressDao: dao,
          ownsBasePack: false,
          freeCount: 2,
          saves: [save],
          solvedAts: {
            'animals_1_02': DateTime.utc(2026, 2, 3),
            'animals_1_03': DateTime.utc(2026, 3, 4),
          },
        );

        expect(cards.map((c) => c.asset.id), [
          'animals_1_01',
          'animals_1_02',
          'animals_1_03',
        ]);
        expect(cards.map((c) => c.position), [1, 2, 3]);
        expect(cards.map((c) => c.solved), [false, true, true]);
        expect(cards.map((c) => c.locked), [false, false, true]);
        expect(cards.map((c) => c.inProgressPercent), [null, null, 22]);
        expect(cards.map((c) => c.solvedAt), [
          null,
          DateTime.utc(2026, 2, 3),
          DateTime.utc(2026, 3, 4),
        ]);
      },
    );
  });
}
