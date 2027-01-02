// PLAY-1 step 2 (review delta verdict on PR #192,
// 19/12/2026): the hints_used migration on the REAL
// DAO. Contract PLAY-1 section 2.12, hint paragraph,
// one reading: exactly one additive column
// `hints_used`, default 0, on the InProgress table --
// the only migration of PLAY-1; an old game reads as
// 0; a stored value outside 0..3 is clamped to 0..3
// on decode, never a reason to throw the game away;
// leaving and re-entering, rotating or restoring
// never gives a hint back. Section 2.13(C) restore/
// save row: old = 0, clamp 0..3, restore never
// refills. The "no 0-piece save is created" half is
// screen behaviour (the count lives in the session
// until the first real save) and belongs to the
// widget slice; H09 below only pins the DAO half
// that already exists (a 0-piece save never decodes),
// it does not claim the screen case.
//
// RED BY DESIGN on this test branch: the stub carries
// the column and the InProgressSave field (default 0,
// so every old fixture still means an old save) but
// NOT the schema bump, the migration, or the DAO
// read/write wiring -- those are feat work. Two
// locked asserts move with the schema bump: the
// review delta verdict of 19/12/2026 approved adding
// exactly
// UNIT-DB-15 and SAV1-T1-07 to section 2.13(C), only
// the version literal (plus names carrying the
// number), edited in THIS test PR so the feat never
// touches a test file; both are red by design on the
// stub. Any other test red because of the schema
// bump is outside the table: stop and ask.
//
// FIT RENUMBER (PR #192 fit onto main 9f92b81): the
// December branch aimed at schema 3; the recorded
// adjudication (issue #2 comments 8216543297 and
// 8218880896) gives schema 3 to PR #218 (Words) and
// schema 4 to PR #196, so every "current schema"
// literal in this file and in UNIT-DB-15 /
// SAV1-T1-07 now reads 4. Old-file literals (schema
// 1 and 2 fixtures) are untouched.
//
// Every database is a real temporary file, never
// in-memory (S1-02 / SAVE-1 pattern). Old files are
// built with raw SQL at their real user_version,
// never through AppDatabase, which by feat time can
// no longer produce them.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';

final _t1 = DateTime.fromMillisecondsSinceEpoch(1764316800000);

Map<String, Object?> _placedMap(int gridSize, Map<int, List<int>> placed) => {
  'gridSize': gridSize,
  'placed': {for (final e in placed.entries) '${e.key}': e.value},
};

/// Stamps exactly [version] on a fresh file so a case
/// can build a genuine old file with raw SQL.
class _SchemaUser extends QueryExecutorUser {
  _SchemaUser(this.version);
  final int version;

  @override
  int get schemaVersion => version;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

/// Opens at 2 but records what the file carried
/// BEFORE drift re-stamps user_version.
class _VersionProbe extends QueryExecutorUser {
  int? seen;

  @override
  int get schemaVersion => 2;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {
    seen = details.versionBefore;
  }
}

// Physical DDL of schema 1 and 2, transcribed from
// lib/data/app_database.dart on main fc61bbf (table
// InProgress, physical name in_progress in
// app_database.g.dart; DateTime = INTEGER epoch
// seconds, S1-02 section 3). Schema 2 has NO
// hints_used column: that absence is the case.
const _ddlProgress =
    'CREATE TABLE IF NOT EXISTS progress ('
    'image_id TEXT NOT NULL, mode TEXT NOT NULL, '
    'solved_at INTEGER NOT NULL, best_time INTEGER NULL, '
    'PRIMARY KEY (image_id, mode))';
const _ddlSettings =
    'CREATE TABLE IF NOT EXISTS settings ('
    'key TEXT NOT NULL, value TEXT NOT NULL, '
    'PRIMARY KEY (key))';
const _ddlInProgressV2 =
    'CREATE TABLE IF NOT EXISTS in_progress ('
    'image_id TEXT NOT NULL, grid_size INTEGER NOT NULL, '
    'placed TEXT NOT NULL, tray_order TEXT NOT NULL, '
    'elapsed_ms INTEGER NOT NULL, updated_at INTEGER NOT NULL, '
    'PRIMARY KEY (image_id, grid_size))';

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  Future<void> closeDb(AppDatabase db) async {
    await db.close();
    opened.remove(db);
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('play1_hints_used_test');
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

  InProgressSave save({int hintsUsed = 0, String id = 'animals_1_01'}) =>
      InProgressSave(
        imageId: id,
        gridSize: 3,
        placed: _placedMap(3, {
          0: [0, 0],
          1: [1, 0],
        }),
        trayOrder: const [3, 1, 4, 0, 2, 5, 8, 6, 7],
        elapsedMs: 437000,
        updatedAt: _t1,
        hintsUsed: hintsUsed,
      );

  /// A genuine schema-2 file: one progress row, one
  /// setting, one in-progress save with no hints_used
  /// column at all.
  Future<void> buildV2File({bool withInProgress = true}) async {
    final secs = _t1.millisecondsSinceEpoch ~/ 1000;
    final raw = NativeDatabase(dbFile);
    await raw.ensureOpen(_SchemaUser(2));
    await raw.runCustom(_ddlProgress);
    await raw.runCustom(_ddlSettings);
    if (withInProgress) await raw.runCustom(_ddlInProgressV2);
    await raw.runCustom(
      'INSERT INTO progress (image_id, mode, solved_at, best_time) '
      'VALUES (?, ?, ?, ?)',
      ['animals_1_01', 'jigsaw', secs, 95],
    );
    await raw.runCustom('INSERT INTO settings (key, value) VALUES (?, ?)', [
      'theme_mode',
      'dark',
    ]);
    if (withInProgress) {
      final s = save();
      await raw.runCustom(
        'INSERT INTO in_progress (image_id, grid_size, placed, '
        'tray_order, elapsed_ms, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
        [
          s.imageId,
          s.gridSize,
          jsonEncode(s.placed),
          jsonEncode(s.trayOrder),
          s.elapsedMs,
          secs,
        ],
      );
    }
    final v = await raw.runSelect('PRAGMA user_version', []);
    expect(v.single['user_version'], 2);
    await raw.close();
  }

  Future<int> userVersion(AppDatabase db) async {
    final r = await db.customSelect('PRAGMA user_version').getSingle();
    return r.read<int>('user_version');
  }

  Future<List<String>> inProgressColumns(AppDatabase db) async {
    final rows = await db.customSelect('PRAGMA table_info(in_progress)').get();
    return [for (final r in rows) r.read<String>('name')];
  }

  test('PLAY-T1-H04 hints_used round-trips; reopening never refills', () async {
    var db = openDb();
    await db.progressDao.saveInProgress(save(hintsUsed: 2));
    await closeDb(db);

    // Leave and re-enter twice: 2 stays 2, never 0
    // (refill mutant) and never 3 (count-on-open).
    for (var i = 0; i < 2; i++) {
      db = openDb();
      final read = await db.progressDao.inProgressFor('animals_1_01', 3);
      expect(read, isNotNull);
      expect(read!.hintsUsed, 2);
      expect(read.placed, save().placed);
      expect(read.trayOrder, save().trayOrder);
      expect(read.elapsedMs, 437000);
      await closeDb(db);
    }

    // The count only moves when a save writes it, and
    // an upsert on the same key carries the new count
    // in the same single row.
    db = openDb();
    await db.progressDao.saveInProgress(save(hintsUsed: 3));
    expect(
      (await db.progressDao.inProgressFor('animals_1_01', 3))!.hintsUsed,
      3,
    );
    expect(await db.select(db.inProgress).get(), hasLength(1));
    // A different puzzle is a different game: its own
    // count, starting at 0.
    await db.progressDao.saveInProgress(save(id: 'animals_1_02'));
    expect(
      (await db.progressDao.inProgressFor('animals_1_02', 3))!.hintsUsed,
      0,
    );
    expect(
      (await db.progressDao.inProgressFor('animals_1_01', 3))!.hintsUsed,
      3,
    );
  });

  test('PLAY-T1-H05 old schema-2 save: column absent reads as 0, '
      'every old row intact', () async {
    await buildV2File();
    final db = openDb();
    final read = await db.progressDao.inProgressFor('animals_1_01', 3);
    expect(read, isNotNull);
    expect(read!.hintsUsed, 0);
    expect(read.placed, save().placed);
    expect(read.trayOrder, save().trayOrder);
    expect(read.elapsedMs, 437000);
    // No data loss: a drop-and-recreate migration
    // loses these.
    final progress = await db.select(db.progress).get();
    expect(progress, hasLength(1));
    expect(progress.single.bestTime, 95);
    expect(await db.progressDao.getSetting('theme_mode'), 'dark');
    // Exactly one additive column, file stamped 4.
    final cols = await inProgressColumns(db);
    expect(cols.where((c) => c == 'hints_used'), hasLength(1));
    expect(cols, hasLength(7));
    expect(await userVersion(db), 4);
    // And the migrated row can now spend a hint.
    await db.progressDao.saveInProgress(save(hintsUsed: 1));
    expect(
      (await db.progressDao.inProgressFor('animals_1_01', 3))!.hintsUsed,
      1,
    );
  });

  test('PLAY-T1-H06 migration is idempotent across reopens', () async {
    await buildV2File();
    for (var i = 0; i < 3; i++) {
      final db = openDb();
      // First query opens the file and runs any
      // migration; later opens must be no-ops: no
      // second column, no wiped row, version stable.
      expect(await db.select(db.inProgress).get(), hasLength(1));
      final cols = await inProgressColumns(db);
      expect(cols.where((c) => c == 'hints_used'), hasLength(1));
      expect(await userVersion(db), 4);
      expect(
        (await db.progressDao.inProgressFor('animals_1_01', 3))!.hintsUsed,
        0,
      );
      await closeDb(db);
    }
  });

  test('PLAY-T1-H07 schema-1 file upgrades straight to current', () async {
    // Trap this pins: from < 2 creates in_progress
    // (already carrying hints_used in the new table
    // definition), so an unguarded from < 4 addColumn
    // would add the column twice and throw.
    final secs = _t1.millisecondsSinceEpoch ~/ 1000;
    final raw = NativeDatabase(dbFile);
    await raw.ensureOpen(_SchemaUser(1));
    await raw.runCustom(_ddlProgress);
    await raw.runCustom(_ddlSettings);
    await raw.runCustom(
      'INSERT INTO progress (image_id, mode, solved_at, best_time) '
      'VALUES (?, ?, ?, ?)',
      ['animals_1_01', 'jigsaw', secs, 95],
    );
    await raw.close();

    final db = openDb();
    expect(await db.select(db.progress).get(), hasLength(1));
    expect(await db.select(db.inProgress).get(), isEmpty);
    final cols = await inProgressColumns(db);
    expect(cols.where((c) => c == 'hints_used'), hasLength(1));
    expect(await userVersion(db), 4);
    await db.progressDao.saveInProgress(save(hintsUsed: 2));
    expect(
      (await db.progressDao.inProgressFor('animals_1_01', 3))!.hintsUsed,
      2,
    );
  });

  test('PLAY-T1-H08 stored value outside 0..3 is clamped, '
      'the game is never thrown away', () async {
    final db = openDb();
    await db.progressDao.saveInProgress(save(hintsUsed: 1));
    await db.progressDao.saveInProgress(save(id: 'animals_1_02'));
    // Corrupt the stored column directly, as a future
    // bug or a hand-edited file would: 9 and -2.
    // Decode clamps through the same clampHintsUsed
    // H03 pins; tryDecode must still accept the game
    // (discard mutant), and the list readers must
    // still list it.
    await db.customStatement(
      "UPDATE in_progress SET hints_used = 9 "
      "WHERE image_id = 'animals_1_01'",
    );
    await db.customStatement(
      "UPDATE in_progress SET hints_used = -2 "
      "WHERE image_id = 'animals_1_02'",
    );
    final high = await db.progressDao.inProgressFor('animals_1_01', 3);
    final low = await db.progressDao.inProgressFor('animals_1_02', 3);
    expect(high!.hintsUsed, 3);
    expect(low!.hintsUsed, 0);
    expect(tryDecodeInProgressSave(high, gridSize: 3), isNotNull);
    expect(tryDecodeInProgressSave(low, gridSize: 3), isNotNull);
    final all = await db.progressDao.allInProgress();
    expect(all, hasLength(2));
    expect(
      {for (final s in all) s.imageId: s.hintsUsed},
      {'animals_1_01': 3, 'animals_1_02': 0},
    );
    // Raw out-of-range value straight into decode:
    // accepted, never discarded.
    expect(tryDecodeInProgressSave(save(hintsUsed: 9), gridSize: 3), isNotNull);
    expect(
      tryDecodeInProgressSave(save(hintsUsed: -2), gridSize: 3),
      isNotNull,
    );
  });

  test('PLAY-T1-H09 a failed migration leaves the file at 2 '
      'with its rows, and a 0-piece save never decodes', () async {
    // Rollback half (review step-2 condition): a
    // schema-2 file whose in_progress table is missing
    // cannot take the additive column. Opening must
    // fail loudly and leave the file stamped 2 with
    // progress/settings intact -- never a half-stamped
    // 4, never a wiped file. Declared for the reviewing
    // side: if the
    // feat guards this corrupt shape instead of
    // throwing, this case is re-pinned by verdict, not
    // loosened here.
    await buildV2File(withInProgress: false);
    final db = openDb();
    await expectLater(db.select(db.progress).get(), throwsA(anything));
    await closeDb(db);

    final raw = NativeDatabase(dbFile);
    final probe = _VersionProbe();
    await raw.ensureOpen(probe);
    // drift re-stamps user_version to the opener's
    // schemaVersion after beforeOpen, so a PRAGMA read
    // here would always say 2; versionBefore is what
    // the file actually carried after the failed open.
    expect(probe.seen, 2);
    final rows = await raw.runSelect(
      'SELECT image_id, best_time FROM progress',
      [],
    );
    expect(rows, hasLength(1));
    expect(rows.single['best_time'], 95);
    final st = await raw.runSelect(
      "SELECT value FROM settings WHERE key = 'theme_mode'",
      [],
    );
    expect(st.single['value'], 'dark');
    await raw.close();

    // DAO half of "no 0-piece save": even carrying a
    // hint count, a 0-piece save is corrupt on decode
    // (SAVE-1 section 2.5(iv)), so the screen can
    // never restore one. The screen half -- not
    // creating it, keeping the count in the session
    // until the first real save -- is the widget slice.
    final empty = InProgressSave(
      imageId: 'animals_1_01',
      gridSize: 3,
      placed: _placedMap(3, const {}),
      trayOrder: const [3, 1, 4, 0, 2, 5, 8, 6, 7],
      elapsedMs: 0,
      updatedAt: _t1,
      hintsUsed: 1,
    );
    expect(tryDecodeInProgressSave(empty, gridSize: 3), isNull);
  });

  /// A genuine schema-3 file (the stamp PR #218's
  /// Words work leaves behind): progress, settings and
  /// an in_progress table WITHOUT the hints_used
  /// column, at user_version 3. What schema 3 itself
  /// changed elsewhere is PR #218's own record; this
  /// fixture pins only what PR #196's step to 4 must do
  /// FROM a stamped-3 file.
  Future<void> buildV3File({bool withVintageRows = false}) async {
    final secs = _t1.millisecondsSinceEpoch ~/ 1000;
    final raw = NativeDatabase(dbFile);
    await raw.ensureOpen(_SchemaUser(3));
    await raw.runCustom(_ddlProgress);
    await raw.runCustom(_ddlSettings);
    await raw.runCustom(_ddlInProgressV2);
    await raw.runCustom(
      'INSERT INTO progress (image_id, mode, solved_at, best_time) '
      'VALUES (?, ?, ?, ?)',
      ['animals_1_01', 'jigsaw', secs, 95],
    );
    await raw.runCustom('INSERT INTO settings (key, value) VALUES (?, ?)', [
      'theme_mode',
      'dark',
    ]);
    final s = save();
    await raw.runCustom(
      'INSERT INTO in_progress (image_id, grid_size, placed, '
      'tray_order, elapsed_ms, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
      [
        s.imageId,
        s.gridSize,
        jsonEncode(s.placed),
        jsonEncode(s.trayOrder),
        s.elapsedMs,
        secs,
      ],
    );
    if (withVintageRows) {
      // The vintage screen's per-game hint rows
      // (lib/features/vintage_play/vintage_hint_count
      // .dart): one for the saved game above, one for
      // a game with no save at all.
      await raw.runCustom('INSERT INTO settings (key, value) VALUES (?, ?)', [
        'vintage_hints_used/animals_1_01/3',
        '2',
      ]);
      await raw.runCustom('INSERT INTO settings (key, value) VALUES (?, ?)', [
        'vintage_hints_used/animals_1_02/3',
        '1',
      ]);
    }
    final v = await raw.runSelect('PRAGMA user_version', []);
    expect(v.single['user_version'], 3);
    await raw.close();
  }

  test('PLAY-T1-H10 schema-3 file upgrades to current: '
      'column added once, rows intact', () async {
    await buildV3File();
    final db = openDb();
    expect(await userVersion(db), 4);
    final cols = await inProgressColumns(db);
    expect(cols.where((c) => c == 'hints_used'), hasLength(1));
    expect(cols, hasLength(7));
    final read = await db.progressDao.inProgressFor('animals_1_01', 3);
    expect(read, isNotNull);
    expect(read!.hintsUsed, 0);
    expect(read.placed, save().placed);
    expect(read.trayOrder, save().trayOrder);
    expect(read.elapsedMs, 437000);
    final progress = await db.select(db.progress).get();
    expect(progress, hasLength(1));
    expect(progress.single.bestTime, 95);
    expect(await db.progressDao.getSetting('theme_mode'), 'dark');
  });

  test('PLAY-T1-H11 migration moves vintage hint rows '
      'into the column; a row with no save is kept', () async {
    // Contract PLAY-1 section 2.12 (erratum 2.12,
    // renumbered): when PR #196 lands, the migration
    // reads each vintage_hints_used/<id>/<grid>
    // settings row into the hints_used column of the
    // save with the same (image_id, grid_size) and
    // deletes the row; a game with no save keeps its
    // row, never deleted.
    await buildV3File(withVintageRows: true);
    final db = openDb();
    expect(await userVersion(db), 4);
    final read = await db.progressDao.inProgressFor('animals_1_01', 3);
    expect(read, isNotNull);
    expect(
      read!.hintsUsed,
      2,
      reason: 'the settings count moved into the column',
    );
    expect(
      await db.progressDao.getSetting('vintage_hints_used/animals_1_01/3'),
      isNull,
      reason: 'the moved row is deleted',
    );
    expect(
      await db.progressDao.getSetting('vintage_hints_used/animals_1_02/3'),
      '1',
      reason: 'no save for this game: the row is kept',
    );
    expect(await db.progressDao.getSetting('theme_mode'), 'dark');
  });
}
