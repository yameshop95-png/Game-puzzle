/// PlacePiece and UnplacePiece commands for the jigsaw
/// engine — contracts E3 (harness/contracts/E3.md) and
/// S3-07 (harness/contracts/S3-07.md). Pure Dart: no
/// Flutter imports, no dart:io, no clock, no randomness.
library;

import 'board.dart';

/// What a [PlacePiece] command did with the piece.
enum PlaceOutcome { placed, moved, noop, swapped }

/// The result of applying a [PlacePiece] command. Compared by value
/// so the drag and tap entry paths can be checked for producing the
/// same result (contract E3, decision 2).
class PlaceResult {
  final PlaceOutcome outcome;

  /// Whether the piece is on its home cell after the command.
  final bool isCorrect;

  /// Whether this command just completed the board:
  /// `!before.isComplete && after.isComplete`, computed in apply.
  final bool justCompleted;

  /// The piece displaced by a swap; only non-null when
  /// [outcome] is [PlaceOutcome.swapped].
  final int? displacedId;

  const PlaceResult({
    required this.outcome,
    required this.isCorrect,
    required this.justCompleted,
    this.displacedId,
  });

  @override
  bool operator ==(Object other) =>
      other is PlaceResult &&
      other.outcome == outcome &&
      other.isCorrect == isCorrect &&
      other.justCompleted == justCompleted &&
      other.displacedId == displacedId;

  @override
  int get hashCode =>
      Object.hash(outcome, isCorrect, justCompleted, displacedId);

  @override
  String toString() =>
      'PlaceResult($outcome, isCorrect: $isCorrect, '
      'justCompleted: $justCompleted, displacedId: $displacedId)';
}

/// The one command that places a piece, shared by drag-and-drop and
/// tap-to-place (MUSE_STEPS §E3). Immutable: the piece and the
/// target cell are fixed at construction.
class PlacePiece {
  final int pieceId;
  final CellPos slot;

  const PlacePiece(this.pieceId, this.slot);

  /// Applies the command to [board] and reports what happened.
  ///
  /// Everything is read and validated BEFORE any change (contract
  /// E1 decision 9, contract E3 decision 1): an unknown [pieceId] or
  /// an out-of-grid [slot] throws [ArgumentError] with the board
  /// untouched. An occupied target cell never throws: since
  /// contract S3-07 the two pieces SWAP — the displaced piece takes
  /// the dragged piece's origin cell, or returns to the tray when
  /// the dragged piece came from the tray. The target cell is
  /// always freed before the dragged piece is placed, so the
  /// StateError guard inside Board.place is a safety net for
  /// programming errors, never control flow, and the board is
  /// never left half-moved.
  PlaceResult apply(Board board) {
    final beforeComplete = board.isComplete;
    final occupant = board.pieceAt(slot);
    final current = board.positionOf(pieceId);
    if (current == slot) {
      return PlaceResult(
        outcome: PlaceOutcome.noop,
        isCorrect: board.isHome(pieceId),
        justCompleted: !beforeComplete && board.isComplete,
      );
    }
    if (occupant != null) {
      if (current == null) {
        board.unplace(occupant);
        board.place(pieceId, slot);
      } else {
        board.unplace(occupant);
        board.unplace(pieceId);
        board.place(pieceId, slot);
        board.place(occupant, current);
      }
      return PlaceResult(
        outcome: PlaceOutcome.swapped,
        isCorrect: board.isHome(pieceId),
        justCompleted: !beforeComplete && board.isComplete,
        displacedId: occupant,
      );
    }
    final outcome = current == null ? PlaceOutcome.placed : PlaceOutcome.moved;
    if (current != null) {
      board.unplace(pieceId);
    }
    board.place(pieceId, slot);
    return PlaceResult(
      outcome: outcome,
      isCorrect: board.isHome(pieceId),
      justCompleted: !beforeComplete && board.isComplete,
    );
  }
}

/// What an [UnplacePiece] command did with the piece.
enum UnplaceOutcome { unplaced, noop }

/// The result of applying an [UnplacePiece] command. Compared by
/// value, like [PlaceResult]. Unplacing can never complete a
/// board, so there is no justCompleted field (contract S3-07 §4).
class UnplaceResult {
  final UnplaceOutcome outcome;

  /// Whether the board is complete after the command.
  final bool isComplete;

  const UnplaceResult({required this.outcome, required this.isComplete});

  @override
  bool operator ==(Object other) =>
      other is UnplaceResult &&
      other.outcome == outcome &&
      other.isComplete == isComplete;

  @override
  int get hashCode => Object.hash(outcome, isComplete);

  @override
  String toString() => 'UnplaceResult($outcome, isComplete: $isComplete)';
}

/// The command that returns a placed piece to the tray
/// (contract S3-07 §4): the safety net that frees a cell on a
/// full board. Immutable: the piece is fixed at construction.
class UnplacePiece {
  final int pieceId;

  const UnplacePiece(this.pieceId);

  /// Applies the command to [board]. A piece that is not on the
  /// board is a [UnplaceOutcome.noop]; an unknown [pieceId]
  /// throws [ArgumentError] with the board untouched (the id is
  /// validated by the read before any change).
  UnplaceResult apply(Board board) {
    if (board.positionOf(pieceId) == null) {
      return UnplaceResult(
        outcome: UnplaceOutcome.noop,
        isComplete: board.isComplete,
      );
    }
    board.unplace(pieceId);
    return UnplaceResult(
      outcome: UnplaceOutcome.unplaced,
      isComplete: board.isComplete,
    );
  }
}
