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

/// One unfinished game of the Words screen that plays
/// like the Jigsaw, as its row holds it. What the numbers
/// mean, and whether they make a game, is for `WordsGame`
/// to say.
class WordsInProgressSave {
  const WordsInProgressSave({
    required this.imageId,
    required this.sentenceHash,
    required this.trayOrder,
    required this.placed,
    required this.hintsUsed,
    required this.elapsedMs,
    required this.updatedAt,
  });

  final String imageId;
  final String sentenceHash;
  final List<int> trayOrder;
  final List<int> placed;
  final int hintsUsed;
  final int elapsedMs;
  final DateTime updatedAt;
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
///
/// The function is total (verdict PR #129 part 2, §C):
/// it runs inside the Continue popup's builder on a
/// map that has not been cross-checked yet, so it
/// must never throw. A missing, non-int or
/// non-positive grid size, a non-map placed payload,
/// or an unparseable piece key yields 0; a cell value
/// of the wrong shape simply earns nothing. A grid
/// size whose square overflows to a non-positive
/// total also yields 0. The result is clamped to
/// [0, 100]. On a valid map the §2.6 formula above
/// is unchanged.
int inProgressPercent(Map<String, Object?> placed) {
  final gridSize = placed['gridSize'];
  if (gridSize is! int || gridSize <= 0) return 0;
  final cells = placed['placed'];
  if (cells is! Map) return 0;
  var home = 0;
  for (final entry in cells.entries) {
    final key = entry.key;
    if (key is! String) return 0;
    final id = int.tryParse(key);
    if (id == null) return 0;
    final cell = entry.value;
    if (cell is! List || cell.length != 2) continue;
    final row = cell[0];
    final col = cell[1];
    if (row is! int || col is! int) continue;
    if (row == id ~/ gridSize && col == id % gridSize) home++;
  }
  final total = gridSize * gridSize;
  if (total <= 0) return 0;
  final percent = (100 * home) ~/ total;
  return percent.clamp(0, 100);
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
@DriftAccessor(tables: [Progress, Settings, InProgress, WordsInProgress])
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

  /// Contract UI-4 §2.4: the first completion moment
  /// of every solved image — the earliest `solved_at`
  /// across the two modes for each image that has a
  /// progress row. Read-only (one scan of the
  /// progress table, no migration); images with no
  /// row are absent from the map.
  Future<Map<String, DateTime>> solvedAts() async {
    final rows = await select(progress).get();
    final result = <String, DateTime>{};
    for (final row in rows) {
      final previous = result[row.imageId];
      if (previous == null || row.solvedAt.isBefore(previous)) {
        result[row.imageId] = row.solvedAt;
      }
    }
    return result;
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

  // Unfinished games of Words, one row a painting.

  /// Writes the game of [WordsInProgressSave.imageId] over
  /// the one kept before: one insert-or-replace on one row.
  Future<void> saveWordsInProgress(WordsInProgressSave save) {
    return into(wordsInProgress).insert(
      WordsInProgressCompanion.insert(
        imageId: save.imageId,
        sentenceHash: save.sentenceHash,
        trayOrder: jsonEncode(save.trayOrder),
        placed: jsonEncode(save.placed),
        hintsUsed: save.hintsUsed,
        elapsedMs: save.elapsedMs,
        updatedAt: save.updatedAt,
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  /// The game kept of this painting, or null when there is
  /// none, or when one of its two lists is not a list of
  /// whole numbers.
  Future<WordsInProgressSave?> wordsInProgressFor(String imageId) async {
    final row = await (select(
      wordsInProgress,
    )..where((t) => t.imageId.equals(imageId))).getSingleOrNull();
    if (row == null) return null;
    final trayOrder = _intList(row.trayOrder);
    final placed = _intList(row.placed);
    if (trayOrder == null || placed == null) return null;
    return WordsInProgressSave(
      imageId: row.imageId,
      sentenceHash: row.sentenceHash,
      trayOrder: trayOrder,
      placed: placed,
      hintsUsed: row.hintsUsed,
      elapsedMs: row.elapsedMs,
      updatedAt: row.updatedAt,
    );
  }

  /// The game of this painting is over, or starts again.
  Future<void> deleteWordsInProgress(String imageId) {
    return (delete(
      wordsInProgress,
    )..where((t) => t.imageId.equals(imageId))).go();
  }

  static List<int>? _intList(String text) {
    try {
      final value = jsonDecode(text);
      if (value is! List || value.any((item) => item is! int)) return null;
      return value.cast<int>();
    } on FormatException {
      return null;
    }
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

  /// Decodes one row and applies every §2.5 cross-check;
  /// null when the row is corrupt. The list readers skip
  /// corrupt rows (deleting them stays with the caller
  /// that opens the board, §2.5), so one bad row never
  /// hides the valid saves.
  InProgressSave? _validSaveFromRow(InProgressData row) {
    try {
      final save = _saveFromRow(row);
      return tryDecodeInProgressSave(save, gridSize: save.gridSize) == null
          ? null
          : save;
    } catch (_) {
      return null;
    }
  }

  /// Every valid in-progress save (contract §2.8: UI-4
  /// lists them from here); corrupt rows are skipped.
  Future<List<InProgressSave>> allInProgress() async {
    final rows = await select(inProgress).get();
    return [for (final row in rows) ?_validSaveFromRow(row)];
  }

  /// The valid save with the greatest updatedAt, or null
  /// when there is none (contract OP-4(a)). Ties break
  /// on (imageId, gridSize) so the pick is
  /// deterministic; a corrupt newest row falls through
  /// to the next valid one.
  Future<InProgressSave?> latestInProgress() async {
    final rows =
        await (select(inProgress)..orderBy([
              (t) => OrderingTerm.desc(t.updatedAt),
              (t) => OrderingTerm.asc(t.imageId),
              (t) => OrderingTerm.asc(t.gridSize),
            ]))
            .get();
    for (final row in rows) {
      final save = _validSaveFromRow(row);
      if (save != null) return save;
    }
    return null;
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
