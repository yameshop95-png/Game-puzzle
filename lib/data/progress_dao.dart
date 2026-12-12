import 'package:drift/drift.dart';

import 'app_database.dart';

part 'progress_dao.g.dart';

/// Play-mode values stored in the progress table
/// (contract S1-02, SA-DB-2): plain string constants in
/// the DAO file, no enum — the E5 gate counts per mode at
/// the call layer, the database only stores.
abstract final class ProgressModes {
  static const String jigsaw = 'jigsaw';
  static const String word = 'word';
}

/// One saved in-progress jigsaw board (contract SAVE-1
/// §2.1): the logical content needed to restore a board
/// exactly — the engine map of placed pieces, the full
/// tray permutation, and the accumulated play time.
class InProgressSave {
  final String imageId;
  final int gridSize;

  /// The `Board.toMap()` map (gridSize plus the placed
  /// map of piece id to [row, col]) (contract §2.1 —
  /// the decoded form carries its own gridSize, §2.5(i)).
  final Map<String, Object?> placed;

  /// The full `TrayOrder.toList()` permutation of
  /// 0..gridSize²−1, placed pieces included (contract
  /// §2.1: placing a piece never changes it).
  final List<int> trayOrder;

  /// Accumulated play time across sessions, in whole
  /// milliseconds (contract §2.1, OP-2(a)).
  final int elapsedMs;

  /// When this save was last written (contract §2.1:
  /// UI-4 picks the newest save by this field).
  final DateTime updatedAt;

  const InProgressSave({
    required this.imageId,
    required this.gridSize,
    required this.placed,
    required this.trayOrder,
    required this.elapsedMs,
    required this.updatedAt,
  });
}

/// Progress percent of a saved board (contract SAVE-1
/// §2.6, OP-5): floor(100 × pieces home / total pieces),
/// computed from the decoded [placed] board map. One
/// definition for every surface (Continue card, tile
/// badge) — UI-4 never recomputes it from raw data.
///
/// SAVE-1 test-branch stub: signature only, the feat
/// implements the formula.
int inProgressPercent(Map<String, Object?> placed) {
  throw UnimplementedError('SAVE-1 stub: inProgressPercent is feat work');
}

/// Data access for the progress and settings tables
/// (contract S1-02 §5). The only DAO in S1-02; settings
/// access lives here too (contract §5.2).
@DriftAccessor(tables: [Progress, Settings, InProgress])
class ProgressDao extends DatabaseAccessor<AppDatabase>
    with _$ProgressDaoMixin {
  ProgressDao(super.db);

  /// Marks one image as solved in one mode (upsert,
  /// SA-DB-4): a new row is inserted; an existing row
  /// keeps its first `solved_at` and its `best_time`
  /// becomes the min of old and new, where a null on
  /// either side yields the non-null side (contract
  /// §5.1).
  Future<void> markSolved(
    String imageId,
    String mode, {
    required DateTime solvedAt,
    int? timeSeconds,
  }) {
    return into(progress).insert(
      ProgressCompanion.insert(
        imageId: imageId,
        mode: mode,
        solvedAt: solvedAt,
        bestTime: Value(timeSeconds),
      ),
      onConflict: DoUpdate(
        (_) => ProgressCompanion.custom(
          bestTime: CustomExpression<int>(
            timeSeconds == null
                ? 'best_time'
                : 'CASE WHEN best_time IS NULL OR $timeSeconds < best_time '
                      'THEN $timeSeconds ELSE best_time END',
          ),
        ),
        target: [progress.imageId, progress.mode],
      ),
    );
  }

  /// Whether this image has been solved in this mode.
  Future<bool> isSolved(String imageId, String mode) async {
    final row =
        await (select(progress)
              ..where((t) => t.imageId.equals(imageId) & t.mode.equals(mode)))
            .getSingleOrNull();
    return row != null;
  }

  /// Every image id solved in [mode], sorted ascending by
  /// image id (contract §5.2) so callers — and the E5
  /// gate counting at the call layer — get a deterministic
  /// list.
  Future<List<String>> solvedIds(String mode) {
    return (select(progress)
          ..where((t) => t.mode.equals(mode))
          ..orderBy([(t) => OrderingTerm.asc(t.imageId)]))
        .map((r) => r.imageId)
        .get();
  }

  /// Reads one settings key; null when the key is absent
  /// (SA-DB-3).
  Future<String?> getSetting(String key) async {
    final row = await (select(
      settings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Writes one settings key, overwriting any existing
  /// value (SA-DB-3).
  Future<void> setSetting(String key, String value) {
    return into(settings).insert(
      SettingsCompanion.insert(key: key, value: value),
      mode: InsertMode.insertOrReplace,
    );
  }

  // In-progress jigsaw saves (contract SAVE-1 §2). The
  // signatures below are the SAVE-1 test-branch stub:
  // the table exists (§2.8), the behaviour is feat work,
  // so every method throws until the feat lands.

  /// Upserts one in-progress save under its
  /// (imageId, gridSize) key (contract §2.2: one atomic
  /// write per save).
  Future<void> saveInProgress(InProgressSave save) {
    throw UnimplementedError('SAVE-1 stub: saveInProgress is feat work');
  }

  /// The save for exactly (imageId, gridSize), or null
  /// when there is none (contract §2.3).
  Future<InProgressSave?> inProgressFor(String imageId, int gridSize) {
    throw UnimplementedError('SAVE-1 stub: inProgressFor is feat work');
  }

  /// Every in-progress save (contract §2.8: UI-4 lists
  /// them from here).
  Future<List<InProgressSave>> allInProgress() {
    throw UnimplementedError('SAVE-1 stub: allInProgress is feat work');
  }

  /// The save with the greatest updatedAt, or null when
  /// there are no saves (contract OP-4(a)).
  Future<InProgressSave?> latestInProgress() {
    throw UnimplementedError('SAVE-1 stub: latestInProgress is feat work');
  }

  /// Deletes exactly the (imageId, gridSize) save
  /// (contract §2.4); other grids of the same puzzle
  /// are untouched.
  Future<void> deleteInProgress(String imageId, int gridSize) {
    throw UnimplementedError('SAVE-1 stub: deleteInProgress is feat work');
  }
}
