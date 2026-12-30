import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'progress_dao.dart';

part 'app_database.g.dart';

/// One solved puzzle in one play mode (contract S1-02, SA-DB-1).
///
/// The physical table name is `progress` and the physical
/// columns are `image_id`, `mode`, `solved_at`, `best_time`,
/// exactly as MUSE_STEPS §S1-02 spells them.
class Progress extends Table {
  TextColumn get imageId => text().named('image_id')();
  TextColumn get mode => text()();

  /// Stored by drift as epoch seconds (SA-DB-1 note in
  /// contract §3): sub-second precision is dropped and the
  /// value read back may be local time, so callers compare
  /// moments, not wall-clock fields.
  DateTimeColumn get solvedAt => dateTime().named('solved_at')();

  /// Best solve time in whole seconds; null when the solve
  /// was not timed (SA-DB-1).
  IntColumn get bestTime => integer().named('best_time').nullable()();

  @override
  Set<Column> get primaryKey => {imageId, mode};
}

/// Free-form key-value settings (contract S1-02, SA-DB-3).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// One in-progress jigsaw board (contract SAVE-1 §2.1,
/// OP-6(a)): at most one save per (image_id, grid_size).
/// `placed` holds the Board.toMap() JSON and `tray_order`
/// the TrayOrder.toList() JSON — the physical encoding is
/// the SAVE-1 feat's choice (§2.1); the columns and the
/// key are pinned by the contract.
class InProgress extends Table {
  TextColumn get imageId => text().named('image_id')();
  IntColumn get gridSize => integer().named('grid_size')();
  TextColumn get placed => text()();
  TextColumn get trayOrder => text().named('tray_order')();
  IntColumn get elapsedMs => integer().named('elapsed_ms')();
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {imageId, gridSize};
}

/// One unfinished game of the Words screen that plays
/// like the Jigsaw (docs/proposals/WORDS-JIGSAW-APP.md,
/// row 9): at most one per painting, since a painting
/// has one sentence. A table of its own, as SAVE-1
/// OP-6(a) chose for the Jigsaw, and not text in
/// `settings`. Only that screen writes to it, so it
/// stays empty while the screen is switched off.
class WordsInProgress extends Table {
  TextColumn get imageId => text().named('image_id')();

  /// Which sentence it is a game of, as a short number: a
  /// sentence that has changed since is a new game.
  TextColumn get sentenceHash => text().named('sentence_hash')();

  /// JSON: the words in the order of the tray, placed
  /// ones too, each as its place in the sentence.
  TextColumn get trayOrder => text().named('tray_order')();

  /// JSON: place by place the word that lies there, or -1.
  TextColumn get placed => text()();
  IntColumn get hintsUsed => integer().named('hints_used')();
  IntColumn get elapsedMs => integer().named('elapsed_ms')();
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {imageId};
}

@DriftDatabase(
  tables: [Progress, Settings, InProgress, WordsInProgress],
  daos: [ProgressDao],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the database on an executor supplied by the
  /// caller — tests pass a NativeDatabase on a real file
  /// through this constructor (SA-DB-5).
  AppDatabase(super.e);

  /// Production opening through drift_flutter (SA-DB-5):
  /// `driftDatabase(name: 'game_puzzle')` resolves to the
  /// file `game_puzzle.sqlite` in the app documents
  /// directory.
  AppDatabase.production() : super(driftDatabase(name: 'game_puzzle'));

  @override
  int get schemaVersion => 3;

  /// onUpgrade only ADDS tables; what is there is never
  /// touched, dropped or recreated. Schema 2 (contract
  /// SAVE-1 §2.8, OP-6(a) pinned mechanism) added the
  /// Jigsaw's in-progress table, schema 3 adds the one of
  /// Words.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(inProgress);
      }
      if (from < 3) {
        await m.createTable(wordsInProgress);
      }
    },
  );
}
