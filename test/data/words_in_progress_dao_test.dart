// UNIT-WJA-27..33: the table of unfinished Words games
// (docs/proposals/WORDS-JIGSAW-APP.md, row 9), its reads
// and writes, and the way there from every older file.
//
// Every database is a real temporary file, never in-memory
// (the pattern of S1-02 and SAVE-1). Old files are built
// with raw SQL at their real user_version, never through
// AppDatabase, which can no longer make them.
import 'dart:io';

import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';

/// Whole seconds: drift keeps a DateTime as epoch seconds.
final _t1 = DateTime.fromMillisecondsSinceEpoch(1764316800000);
final _t2 = DateTime.fromMillisecondsSinceEpoch(1764320400000);

/// Stamps [schemaVersion] on a new file, so that a test can
/// build a genuine old one.
class _SchemaUser extends QueryExecutorUser {
  _SchemaUser(this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

// The tables as schema 1 and 2 have them on `main`.
const _ddlProgress =
    'CREATE TABLE IF NOT EXISTS progress ('
    'image_id TEXT NOT NULL, mode TEXT NOT NULL, '
    'solved_at INTEGER NOT NULL, best_time INTEGER NULL, '
    'PRIMARY KEY (image_id, mode))';
const _ddlSettings =
    'CREATE TABLE IF NOT EXISTS settings ('
    'key TEXT NOT NULL, value TEXT NOT NULL, '
    'PRIMARY KEY (key))';
const _ddlInProgress =
    'CREATE TABLE IF NOT EXISTS in_progress ('
    'image_id TEXT NOT NULL, grid_size INTEGER NOT NULL, '
    'placed TEXT NOT NULL, tray_order TEXT NOT NULL, '
    'elapsed_ms INTEGER NOT NULL, updated_at INTEGER NOT NULL, '
    'PRIMARY KEY (image_id, grid_size))';

/// The columns of `words_in_progress`, each with its type,
/// whether it must have a value, and its place in the key.
const _wordsColumns = [
  ('image_id', 'TEXT', 1, 1),
  ('sentence_hash', 'TEXT', 1, 0),
  ('tray_order', 'TEXT', 1, 0),
  ('placed', 'TEXT', 1, 0),
  ('hints_used', 'INTEGER', 1, 0),
  ('elapsed_ms', 'INTEGER', 1, 0),
  ('updated_at', 'INTEGER', 1, 0),
];

WordsInProgressSave _game(
  String imageId, {
  List<int> placed = const [0, -1, 5, -1, -1, -1, -1],
  int hintsUsed = 2,
  int elapsedMs = 61500,
  DateTime? updatedAt,
}) => WordsInProgressSave(
  imageId: imageId,
  sentenceHash: '1a2b3c4d',
  trayOrder: const [3, 1, 4, 0, 6, 5, 2],
  placed: placed,
  hintsUsed: hintsUsed,
  elapsedMs: elapsedMs,
  updatedAt: updatedAt ?? _t1,
);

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
    dir = await Directory.systemTemp.createTemp('words_in_progress_dao_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  void expectGame(WordsInProgressSave? read, WordsInProgressSave want) {
    expect(read, isNotNull);
    expect(read!.imageId, want.imageId);
    expect(read.sentenceHash, want.sentenceHash);
    expect(read.trayOrder, want.trayOrder);
    expect(read.placed, want.placed);
    expect(read.hintsUsed, want.hintsUsed);
    expect(read.elapsedMs, want.elapsedMs);
    expect(
      read.updatedAt.millisecondsSinceEpoch,
      want.updatedAt.millisecondsSinceEpoch,
    );
  }

  /// The version the file is stamped with, read from the
  /// file and not from the getter, which is a constant.
  Future<int> stampOf(AppDatabase db) async {
    final row = await db.customSelect('PRAGMA user_version').getSingle();
    return row.read<int>('user_version');
  }

  Future<List<(String, String, int, int)>> wordsColumnsOf(
    AppDatabase db,
  ) async {
    final rows = await db
        .customSelect('PRAGMA table_info(words_in_progress)')
        .get();
    return [
      for (final row in rows)
        (
          row.read<String>('name'),
          row.read<String>('type'),
          row.read<int>('notnull'),
          row.read<int>('pk'),
        ),
    ];
  }

  /// A file of schema [version], 1 or 2, with a solve, two
  /// settings and, from 2 on, a Jigsaw left half way.
  Future<void> buildOldFile(int version) async {
    final secs = _t1.millisecondsSinceEpoch ~/ 1000;
    final raw = NativeDatabase(dbFile);
    await raw.ensureOpen(_SchemaUser(version));
    await raw.runCustom(_ddlProgress);
    await raw.runCustom(_ddlSettings);
    await raw.runCustom(
      'INSERT INTO progress (image_id, mode, solved_at, best_time) '
      'VALUES (?, ?, ?, ?)',
      ['animals_1_01', 'word', secs, 95],
    );
    for (final (key, value) in const [
      ('theme_mode', 'dark'),
      // A test build before schema 3 kept its games here.
      ('vintage_words_game/animals_1_02', '{"v":1}'),
    ]) {
      await raw.runCustom('INSERT INTO settings (key, value) VALUES (?, ?)', [
        key,
        value,
      ]);
    }
    if (version >= 2) {
      await raw.runCustom(_ddlInProgress);
      await raw.runCustom(
        'INSERT INTO in_progress (image_id, grid_size, placed, tray_order, '
        'elapsed_ms, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
        ['animals_1_01', 3, '{"gridSize":3}', '[1,0]', 437000, secs],
      );
    }
    final stamp = await raw.runSelect('PRAGMA user_version', []);
    expect(stamp.single['user_version'], version);
    await raw.close();
  }

  Future<void> expectOldRows(AppDatabase db, {required bool jigsaw}) async {
    final solves = await db.select(db.progress).get();
    expect(solves, hasLength(1));
    expect(solves.single.imageId, 'animals_1_01');
    expect(solves.single.mode, 'word');
    expect(solves.single.bestTime, 95);
    expect(
      solves.single.solvedAt.millisecondsSinceEpoch,
      _t1.millisecondsSinceEpoch,
    );
    expect(await db.select(db.settings).get(), hasLength(2));
    expect(await db.progressDao.getSetting('theme_mode'), 'dark');
    final games = await db.select(db.inProgress).get();
    expect(games, hasLength(jigsaw ? 1 : 0));
    if (!jigsaw) return;
    expect(games.single.placed, '{"gridSize":3}');
    expect(games.single.trayOrder, '[1,0]');
    expect(games.single.elapsedMs, 437000);
  }

  test('UNIT-WJA-27 a game reads back field by field after the file was '
      'closed; another painting has none', () async {
    var db = openDb();
    await db.progressDao.saveWordsInProgress(_game('animals_1_01'));
    await closeDb(db);
    db = openDb();
    expectGame(
      await db.progressDao.wordsInProgressFor('animals_1_01'),
      _game('animals_1_01'),
    );
    expect(await db.progressDao.wordsInProgressFor('animals_1_02'), isNull);
  });

  test('UNIT-WJA-28 one game a painting: the last write stands, and a game '
      'that is deleted takes nothing else with it', () async {
    final db = openDb();
    final dao = db.progressDao;
    await dao.setSetting('theme_mode', 'dark');
    await dao.saveInProgress(
      InProgressSave(
        imageId: 'animals_1_01',
        gridSize: 3,
        placed: const {'gridSize': 3, 'placed': <String, Object?>{}},
        trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
        elapsedMs: 5,
        updatedAt: _t1,
      ),
    );
    await dao.saveWordsInProgress(_game('animals_1_01'));
    await dao.saveWordsInProgress(_game('animals_1_02'));
    final later = _game(
      'animals_1_01',
      placed: const [0, 1, 5, -1, -1, -1, -1],
      hintsUsed: 3,
      elapsedMs: 90000,
      updatedAt: _t2,
    );
    await dao.saveWordsInProgress(later);
    expect(await db.select(db.wordsInProgress).get(), hasLength(2));
    expectGame(await dao.wordsInProgressFor('animals_1_01'), later);

    await dao.deleteWordsInProgress('animals_1_01');
    expect(await dao.wordsInProgressFor('animals_1_01'), isNull);
    expectGame(
      await dao.wordsInProgressFor('animals_1_02'),
      _game('animals_1_02'),
    );
    // The Jigsaw of the same painting, and the settings.
    expect(await db.select(db.inProgress).get(), hasLength(1));
    expect(await dao.getSetting('theme_mode'), 'dark');
    // Nothing there: nothing happens.
    await dao.deleteWordsInProgress('animals_1_01');
  });

  test('UNIT-WJA-29 a row that cannot be read back throws, for the shell to '
      'delete it; the next write puts it right', () async {
    final db = openDb();
    final dao = db.progressDao;
    for (final column in ['tray_order', 'placed']) {
      for (final broken in ['', 'x', '{', '{}', 'null', '7', '[0,"1"]']) {
        await dao.saveWordsInProgress(_game('animals_1_01'));
        await db.customStatement('UPDATE words_in_progress SET $column = ?', [
          broken,
        ]);
        await expectLater(
          dao.wordsInProgressFor('animals_1_01'),
          throwsFormatException,
          reason: '$column = $broken',
        );
      }
    }
    await dao.saveWordsInProgress(_game('animals_1_01'));
    expectGame(
      await dao.wordsInProgressFor('animals_1_01'),
      _game('animals_1_01'),
    );
  });

  test('UNIT-WJA-30 a new file has the table, stamped 3', () async {
    final db = openDb();
    expect(await db.select(db.wordsInProgress).get(), isEmpty);
    expect(await wordsColumnsOf(db), _wordsColumns);
    expect(await stampOf(db), 3);
  });

  test('UNIT-WJA-31 a schema-2 file gets the table and keeps every row; '
      'opening it again changes nothing', () async {
    await buildOldFile(2);
    var db = openDb();
    await expectOldRows(db, jigsaw: true);
    expect(await db.select(db.wordsInProgress).get(), isEmpty);
    expect(await wordsColumnsOf(db), _wordsColumns);
    expect(await stampOf(db), 3);
    await db.progressDao.saveWordsInProgress(_game('animals_1_01'));
    for (var i = 0; i < 2; i++) {
      await closeDb(db);
      db = openDb();
      await expectOldRows(db, jigsaw: true);
      expect(await stampOf(db), 3);
      expectGame(
        await db.progressDao.wordsInProgressFor('animals_1_01'),
        _game('animals_1_01'),
      );
    }
  });

  test('UNIT-WJA-32 a schema-1 file gets both tables at once', () async {
    await buildOldFile(1);
    final db = openDb();
    await expectOldRows(db, jigsaw: false);
    expect(await wordsColumnsOf(db), _wordsColumns);
    expect(await stampOf(db), 3);
    await db.progressDao.saveWordsInProgress(_game('animals_1_01'));
    expectGame(
      await db.progressDao.wordsInProgressFor('animals_1_01'),
      _game('animals_1_01'),
    );
  });

  test('UNIT-WJA-33 a phone that went back to an older build and forward '
      'again: the table is there already, and its games stay', () async {
    var db = openDb();
    await db.progressDao.saveWordsInProgress(_game('animals_1_01'));
    // What the older build does to the file: it leaves the
    // table alone and stamps its own number.
    await db.customStatement('PRAGMA user_version = 2');
    await closeDb(db);
    db = openDb();
    expectGame(
      await db.progressDao.wordsInProgressFor('animals_1_01'),
      _game('animals_1_01'),
    );
    expect(await stampOf(db), 3);
  });
}
