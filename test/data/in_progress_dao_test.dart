// SAV1-T1-01, 05, 06, 07, 11 — contract
// harness/contracts/SAVE-1.md §4 (data layer: the DAO
// round-trip, the upsert key, parallel saves, the
// schema 1 → 2 migration, the §2.6 percent function).
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process): on the test branch the
// DAO cases are RED because the stub DAO throws
// UnimplementedError (no save behaviour yet), the
// percent case is RED because the stub function throws,
// and SAV1-T1-07 + UNIT-DB-15 are GREEN because the
// §2.8 mechanism itself (table + schemaVersion 2 +
// additive migration) is pinned verbatim by the
// contract and already carried by the stub — the
// LAND-1 stub precedent. The Generator must not edit,
// skip, or loosen these tests.
//
// Every database opens through NativeDatabase on a real
// temporary file (never in-memory, never
// AppDatabase.production()), per the S1-02 pattern;
// persistence cases close and reopen the same file
// before asserting.
import 'dart:io';

import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';

/// The fixed write moment of the round-trip fixture:
/// whole seconds, because drift stores DateTime as
/// epoch seconds (contract S1-02 §3), so a whole-second
/// moment compares exactly after a round-trip.
final _t1 = DateTime.fromMillisecondsSinceEpoch(1764316800000);
final _t2 = DateTime.fromMillisecondsSinceEpoch(1764320400000);
final _t3 = DateTime.fromMillisecondsSinceEpoch(1764324000000);

/// Builds a Board.toMap()-shaped placed map without
/// going through the engine, so the fixture states its
/// cells literally: {pieceId: [row, col]}.
Map<String, Object?> _placedMap(int gridSize, Map<int, List<int>> placed) => {
  'gridSize': gridSize,
  'placed': {for (final e in placed.entries) '${e.key}': e.value},
};

/// A [QueryExecutorUser] that only stamps schema
/// version 1 on a fresh file, so SAV1-T1-07 can build a
/// genuine schema-1 file with raw SQL — never through
/// AppDatabase (contract §4: by the time the feat
/// exists, AppDatabase IS version 2, so it can no
/// longer produce a v1 file).
class _SchemaOneUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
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
    dir = await Directory.systemTemp.createTemp('in_progress_dao_test');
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

  test('SAV1-T1-01 DAO round-trip: every field reads back exactly; '
      'other keys are empty', () async {
    // Fixture (contract §4): piece 0 home at (0,0);
    // piece 1 placed WRONG at (1,0) — its home is
    // (0,1), and row != column so a row/col swap is
    // observable; the tray permutation is neither
    // ascending nor descending.
    final save = InProgressSave(
      imageId: 'animals_1_01',
      gridSize: 3,
      placed: _placedMap(3, {
        0: [0, 0],
        1: [1, 0],
      }),
      trayOrder: const [3, 1, 4, 0, 2, 5, 8, 6, 7],
      elapsedMs: 437000,
      updatedAt: _t1,
    );
    var db = openDb();
    await db.progressDao.saveInProgress(save);
    await db.close();
    opened.remove(db);

    db = openDb();
    final read = await db.progressDao.inProgressFor('animals_1_01', 3);
    expect(read, isNotNull);
    expect(read!.imageId, 'animals_1_01');
    expect(read.gridSize, 3);
    expect(read.placed, save.placed);
    expect(read.trayOrder, save.trayOrder);
    expect(read.elapsedMs, 437000);
    expect(read.updatedAt.millisecondsSinceEpoch, _t1.millisecondsSinceEpoch);
    // Mutant guards: a read that ignores the grid, or
    // a write that sorts the tray, turns these red.
    expect(await db.progressDao.inProgressFor('animals_1_01', 4), isNull);
    expect(await db.progressDao.inProgressFor('animals_1_02', 3), isNull);
  });

  test('SAV1-T1-05 upsert on the same key: the second save wins, '
      'one row remains', () async {
    final db = openDb();
    final dao = db.progressDao;
    await dao.saveInProgress(
      InProgressSave(
        imageId: 'animals_1_01',
        gridSize: 3,
        placed: _placedMap(3, {
          0: [0, 0],
        }),
        trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
        elapsedMs: 1000,
        updatedAt: _t1,
      ),
    );
    await dao.saveInProgress(
      InProgressSave(
        imageId: 'animals_1_01',
        gridSize: 3,
        placed: _placedMap(3, {
          0: [0, 0],
          1: [0, 1],
          2: [0, 2],
        }),
        trayOrder: const [8, 7, 6, 5, 4, 3, 2, 1, 0],
        elapsedMs: 2000,
        updatedAt: _t2,
      ),
    );

    final read = await dao.inProgressFor('animals_1_01', 3);
    expect(read, isNotNull);
    expect(
      read!.placed,
      _placedMap(3, {
        0: [0, 0],
        1: [0, 1],
        2: [0, 2],
      }),
    );
    expect(read.trayOrder, const [8, 7, 6, 5, 4, 3, 2, 1, 0]);
    expect(read.elapsedMs, 2000);
    expect(read.updatedAt.millisecondsSinceEpoch, _t2.millisecondsSinceEpoch);
    // Mutant guard: an insert-instead-of-upsert write
    // leaves two rows for the key.
    expect(await dao.allInProgress(), hasLength(1));
    final rows = await db.select(db.inProgress).get();
    expect(rows, hasLength(1));
  });

  test('SAV1-T1-06 parallel saves per (puzzle, grid); latest is by '
      'updated_at', () async {
    var db = openDb();
    InProgressSave save(String id, int grid, DateTime at) => InProgressSave(
      imageId: id,
      gridSize: grid,
      placed: _placedMap(grid, {
        0: [0, 0],
      }),
      trayOrder: [for (var i = 0; i < grid * grid; i++) i],
      elapsedMs: 500,
      updatedAt: at,
    );
    // Puzzle A = animals_1_02 (grids 3 and 6), puzzle
    // B = animals_1_01 (grid 3). The newest save
    // (A @ 3, _t3) is deliberately the MIDDLE insert
    // (neither first nor last rowid) and is never the
    // sole extreme of image_id or grid, while the
    // first-inserted row (B @ 3) is also the smallest
    // image_id and the oldest. So a "latest" with no
    // ORDER BY (rowid or PK-index scan), by insertion
    // order either way, by updated_at ASC, by smallest
    // image_id or by largest grid picks another row.
    await db.progressDao.saveInProgress(save('animals_1_01', 3, _t1));
    await db.progressDao.saveInProgress(save('animals_1_02', 3, _t3));
    await db.progressDao.saveInProgress(save('animals_1_02', 6, _t2));
    await db.close();
    opened.remove(db);

    db = openDb();
    final dao = db.progressDao;
    // Mutant guard: a key of image_id alone lets the
    // grid-6 write clobber the grid-3 save of A.
    final all = await dao.allInProgress();
    expect(all, hasLength(3));
    expect(all.map((s) => '${s.imageId}@${s.gridSize}').toSet(), {
      'animals_1_01@3',
      'animals_1_02@3',
      'animals_1_02@6',
    });
    // Mutant guard: a missing ORDER BY, insertion
    // order, updated_at ASC or smallest image_id picks
    // animals_1_01@3; last insert, largest grid or
    // updated_at-of-grid-6 picks animals_1_02@6.
    final latest = await dao.latestInProgress();
    expect(latest, isNotNull);
    expect(latest!.imageId, 'animals_1_02');
    expect(latest.gridSize, 3);
    expect(latest.updatedAt.millisecondsSinceEpoch, _t3.millisecondsSinceEpoch);
    final b3 = await dao.inProgressFor('animals_1_01', 3);
    expect(b3, isNotNull);
    expect(b3!.updatedAt.millisecondsSinceEpoch, _t1.millisecondsSinceEpoch);
    final a6 = await dao.inProgressFor('animals_1_02', 6);
    expect(a6, isNotNull);
    expect(a6!.trayOrder, hasLength(36));
    expect(a6.updatedAt.millisecondsSinceEpoch, _t2.millisecondsSinceEpoch);
  });

  test('SAV1-T1-07 migration: a raw-SQL schema-1 file opens at '
      'schema 4 with every old row intact', () async {
    // The schema-1 DDL, transcribed as constants from
    // the schema definition in lib/data/app_database.g.dart
    // of main at commit 3ac621159c8aad0236585d398ed5436dba559d2f, the last
    // commit BEFORE SAVE-1 (sha256 of that file:
    // 2ef23f167f367135819ba565e422105826e3b75de5459e2d07e07413db554015;
    // drift_schemas/drift_schema_v1.json carries the
    // same two tables). DateTime columns are INTEGER
    // epoch seconds (contract S1-02 §3).
    const ddlProgress =
        'CREATE TABLE IF NOT EXISTS progress ('
        'image_id TEXT NOT NULL, mode TEXT NOT NULL, '
        'solved_at INTEGER NOT NULL, best_time INTEGER NULL, '
        'PRIMARY KEY (image_id, mode))';
    const ddlSettings =
        'CREATE TABLE IF NOT EXISTS settings ('
        'key TEXT NOT NULL, value TEXT NOT NULL, '
        'PRIMARY KEY (key))';
    final solvedSecs = _t1.millisecondsSinceEpoch ~/ 1000;
    final raw = NativeDatabase(dbFile);
    await raw.ensureOpen(_SchemaOneUser());
    await raw.runCustom(ddlProgress);
    await raw.runCustom(ddlSettings);
    await raw.runCustom(
      'INSERT INTO progress (image_id, mode, solved_at, best_time) '
      'VALUES (?, ?, ?, ?)',
      ['animals_1_01', 'jigsaw', solvedSecs, 95],
    );
    await raw.runCustom(
      'INSERT INTO progress (image_id, mode, solved_at, best_time) '
      'VALUES (?, ?, ?, ?)',
      ['animals_1_02', 'word', solvedSecs, null],
    );
    await raw.runCustom('INSERT INTO settings (key, value) VALUES (?, ?)', [
      'theme_mode',
      'dark',
    ]);
    await raw.runCustom('INSERT INTO settings (key, value) VALUES (?, ?)', [
      'khoa_a',
      'gia_tri_1',
    ]);
    // Premise: the file really is stamped version 1
    // before the app code touches it.
    final versionRows = await raw.runSelect('PRAGMA user_version', []);
    expect(versionRows.single['user_version'], 1);
    await raw.close();

    var db = openDb();
    // Mutant guard: a drop-and-recreate migration
    // loses these rows. (This first query also opens
    // the file and runs the migration.)
    final progress = await db.select(db.progress).get();
    expect(progress, hasLength(2));
    final byId = {for (final r in progress) r.imageId: r};
    expect(byId['animals_1_01']!.mode, 'jigsaw');
    expect(
      byId['animals_1_01']!.solvedAt.millisecondsSinceEpoch,
      _t1.millisecondsSinceEpoch,
    );
    expect(byId['animals_1_01']!.bestTime, 95);
    expect(byId['animals_1_02']!.mode, 'word');
    expect(byId['animals_1_02']!.bestTime, isNull);
    expect(await db.progressDao.getSetting('theme_mode'), 'dark');
    expect(await db.progressDao.getSetting('khoa_a'), 'gia_tri_1');
    // The new table exists, starts empty, and takes a
    // write that reads back.
    expect(await db.select(db.inProgress).get(), isEmpty);
    await db
        .into(db.inProgress)
        .insert(
          InProgressCompanion.insert(
            imageId: 'animals_1_01',
            gridSize: 3,
            placed: '{}',
            trayOrder: '[]',
            elapsedMs: 1,
            updatedAt: _t1,
          ),
        );
    final written = await db.select(db.inProgress).get();
    expect(written, hasLength(1));
    expect(written.single.imageId, 'animals_1_01');
    // The FILE is stamped 2 — read from the file via
    // the app's own connection, never via the
    // schemaVersion getter (a constant).
    final v2 = await db.customSelect('PRAGMA user_version').getSingle();
    // PLAY-1 controlled edit (review delta verdict
    // 19/12/2026): stamp 2 -> 4, hints_used column
    // (FIT renumber: schema 4 for PR #196 per
    // adjudication 8216543297 / 8218880896);
    // red by design on the test-PR stub.
    expect(v2.read<int>('user_version'), 4);
    await db.close();
    opened.remove(db);

    // Mutant guard: a migration that re-runs or wipes
    // in_progress on every open loses the row here.
    db = openDb();
    final again = await db.customSelect('PRAGMA user_version').getSingle();
    expect(again.read<int>('user_version'), 4);
    final kept = await db.select(db.inProgress).get();
    expect(kept, hasLength(1));
    expect(kept.single.imageId, 'animals_1_01');
    expect(await db.select(db.progress).get(), hasLength(2));
    expect(await db.progressDao.getSetting('theme_mode'), 'dark');
  });

  test('SAV1-T1-11 percent: home pieces only, rounded down', () {
    // Grid 3: piece 0 home, pieces 1 and 2 placed on
    // each other's home cells (both wrong).
    final mixed = _placedMap(3, {
      0: [0, 0],
      1: [0, 2],
      2: [0, 1],
    });
    // Mutant guards: counting every placed piece gives
    // 33; rounding up gives 12. The pinned value is
    // floor(100 x 1 / 9) = 11.
    expect(inProgressPercent(mixed), 11);
    // Mutant guard: round-to-nearest agrees with floor
    // at 11.1, so pin a fraction >= .5: 5 of 9 home is
    // 55.5…; floor 55, round and ceil 56.
    final fiveHome = _placedMap(3, {
      for (var id = 0; id < 5; id++) id: [id ~/ 3, id % 3],
    });
    expect(inProgressPercent(fiveHome), 55);
    final noneHome = _placedMap(3, {
      0: [1, 1],
    });
    expect(inProgressPercent(noneHome), 0);
    final allHome = _placedMap(3, {
      for (var id = 0; id < 9; id++) id: [id ~/ 3, id % 3],
    });
    expect(inProgressPercent(allHome), 100);
  });
}
