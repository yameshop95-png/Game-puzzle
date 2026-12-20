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

  /// Hints already spent in this game, 0..3 (contract
  /// PLAY-1 section 2.12): the one additive column of
  /// PLAY-1, default 0 so a save written before schema
  /// 3 reads as no hint spent. The DAO clamps a stored
  /// value outside 0..3 on decode, never discarding
  /// the game.
  IntColumn get hintsUsed =>
      integer().named('hints_used').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {imageId, gridSize};
}

@DriftDatabase(tables: [Progress, Settings, InProgress], daos: [ProgressDao])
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

  /// Additive migrations only; progress/settings are
  /// never touched, dropped or recreated. Schema 2
  /// (contract SAVE-1 section 2.8, OP-6(a) pinned
  /// mechanism) added the in-progress table; schema 3
  /// (contract PLAY-1 section 2.12) adds exactly the
  /// hints_used column. A file older than 2 creates the
  /// table in its current shape, column included, so
  /// the column is added only to a schema-2 file --
  /// never twice. A schema-2 file missing the table is
  /// corrupt: the upgrade throws and the file stays at
  /// 2 with its rows, never silently repaired.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(inProgress);
      } else if (from == 2) {
        await m.addColumn(inProgress, inProgress.hintsUsed);
      }
    },
  );
}
