import 'dart:convert';

import 'package:drift/drift.dart';

import '../engine/jigsaw/board.dart';
import '../engine/jigsaw/tray_order.dart';
import '../services/game_config.dart';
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
/// A piece is home when its saved cell is its own
/// home cell — piece id `i` lives at row `i ~/ grid`,
/// column `i % grid` (the engine's home rule). Placed
/// pieces on wrong cells earn nothing (OP-5).
int inProgressPercent(Map<String, Object?> placed) {
  final gridSize = placed['gridSize'] as int;
  final cells = (placed['placed'] as Map).cast<String, Object?>();
  var home = 0;
  for (final entry in cells.entries) {
    final id = int.parse(entry.key);
    final cell = (entry.value as List).cast<int>();
    if (cell[0] == id ~/ gridSize && cell[1] == id % gridSize) home++;
  }
  return (100 * home) ~/ (gridSize * gridSize);
}

/// Decodes a save back into engine state, applying
/// every cross-check of contract SAVE-1 §2.5: any
/// decode step throwing (a JSON/shape error in the
/// stored map, an [ArgumentError] from the engine
/// factories) or any failed cross-check — (i) the
/// placed map's gridSize, the row's grid_size and the
/// chosen grid all agree; (ii) the grid is one of the
/// configured sizes; (iii) the tray length is exactly
/// grid², the board's total; (iv) at least one piece
/// is placed and the board is not complete; (v) the
/// accumulated time is non-negative — marks the save
/// corrupt, and this returns null. The caller deletes
/// a corrupt save and deals a fresh board (§2.5); a
/// valid save returns its board and tray order.
({Board board, TrayOrder trayOrder})? tryDecodeInProgressSave(
  InProgressSave save, {
  required int gridSize,
}) {
  try {
    if (save.elapsedMs < 0) return null; // (v)
    if (save.gridSize != gridSize) return null; // (i)
    if (!const GameConfig().gridSizes.contains(save.gridSize)) {
      return null; // (ii)
    }
    final placedGrid = save.placed['gridSize'];
    if (placedGrid is! int || placedGrid != save.gridSize) {
      return null; // (i)
    }
    final board = Board.fromMap(save.placed);
    final trayOrder = TrayOrder.fromList(save.trayOrder);
    if (save.trayOrder.length != save.gridSize * save.gridSize) {
      return null; // (iii)
    }
    if (board.totalPieces != save.gridSize * save.gridSize) {
      return null; // (iii)
    }
    if (board.placedCount < 1) return null; // (iv), OP-7(a)
    if (board.isComplete) return null; // (iv), I3
    return (board: board, trayOrder: trayOrder);
  } catch (_) {
    return null;
  }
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

  // In-progress jigsaw saves (contract SAVE-1 §2).
  // The physical encoding is JSON text (§2.1): the
  // placed column carries the Board.toMap() JSON and
  // tray_order the TrayOrder.toList() JSON, so a save
  // round-trips through the engine's own shapes.

  /// Decodes one stored row. A malformed JSON payload
  /// throws here — §2.5 counts any decode failure as a
  /// corrupt save, and the callers handle it.
  InProgressSave _saveFromRow(InProgressData row) {
    return InProgressSave(
      imageId: row.imageId,
      gridSize: row.gridSize,
      placed: (jsonDecode(row.placed) as Map).cast<String, Object?>(),
      trayOrder: (jsonDecode(row.trayOrder) as List)
          .map((id) => id as int)
          .toList(),
      elapsedMs: row.elapsedMs,
      updatedAt: row.updatedAt,
    );
  }

  /// Upserts one in-progress save under its
  /// (imageId, gridSize) key (contract §2.2: one atomic
  /// write per save — a single insert-or-replace on
  /// one row).
  Future<void> saveInProgress(InProgressSave save) {
    return into(inProgress).insert(
      InProgressCompanion.insert(
        imageId: save.imageId,
        gridSize: save.gridSize,
        placed: jsonEncode(save.placed),
        trayOrder: jsonEncode(save.trayOrder),
        elapsedMs: save.elapsedMs,
        updatedAt: save.updatedAt,
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  /// The save for exactly (imageId, gridSize), or null
  /// when there is none (contract §2.3).
  Future<InProgressSave?> inProgressFor(String imageId, int gridSize) async {
    final row =
        await (select(inProgress)..where(
              (t) => t.imageId.equals(imageId) & t.gridSize.equals(gridSize),
            ))
            .getSingleOrNull();
    return row == null ? null : _saveFromRow(row);
  }

  /// Every in-progress save (contract §2.8: UI-4 lists
  /// them from here).
  Future<List<InProgressSave>> allInProgress() async {
    final rows = await select(inProgress).get();
    return rows.map(_saveFromRow).toList();
  }

  /// The save with the greatest updatedAt, or null when
  /// there are no saves (contract OP-4(a)).
  Future<InProgressSave?> latestInProgress() async {
    final row =
        await (select(inProgress)
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _saveFromRow(row);
  }

  /// Deletes exactly the (imageId, gridSize) save
  /// (contract §2.4); other grids of the same puzzle
  /// are untouched.
  Future<void> deleteInProgress(String imageId, int gridSize) {
    return (delete(inProgress)..where(
          (t) => t.imageId.equals(imageId) & t.gridSize.equals(gridSize),
        ))
        .go();
  }
}
