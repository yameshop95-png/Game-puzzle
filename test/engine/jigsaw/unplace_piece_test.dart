// Contract S3-07 tests — harness/contracts/S3-07.md §4/§8
// (UnplacePiece command: board -> tray). Written and hash-locked
// BEFORE the S3-07 engine code (stacked-PR process). The
// Generator must not edit, skip, or loosen these tests.
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/engine/jigsaw/commands.dart';

void main() {
  group('UnplacePiece S3-07', () {
    test('ENG-J-60 unplace returns a placed piece to the tray', () {
      final board = Board.square(3);
      board.place(4, const CellPos(1, 1));
      final result = const UnplacePiece(4).apply(board);
      expect(result.outcome, UnplaceOutcome.unplaced);
      expect(result.isComplete, isFalse);
      expect(board.positionOf(4), isNull);
      expect(board.isPlaced(4), isFalse);
      expect(board.placedCount, 0);
      // On a completed board, unplace reports the board is no
      // longer complete.
      final full = Board.square(3);
      for (var id = 0; id < full.totalPieces; id++) {
        full.place(id, full.homeOf(id));
      }
      expect(full.isComplete, isTrue);
      final undone = const UnplacePiece(8).apply(full);
      expect(undone.outcome, UnplaceOutcome.unplaced);
      expect(undone.isComplete, isFalse);
      expect(full.isComplete, isFalse);
    });

    test('ENG-J-61 unplace of a tray piece is a noop', () {
      final board = Board.square(3);
      board.place(4, const CellPos(1, 1));
      final before = board.toMap();
      final result = const UnplacePiece(0).apply(board);
      expect(result.outcome, UnplaceOutcome.noop);
      expect(result.isComplete, isFalse);
      expect(board.toMap(), before);
    });

    test('ENG-J-62 unplace of an unknown piece id throws '
        'ArgumentError', () {
      final board = Board.square(3);
      board.place(4, const CellPos(1, 1));
      final before = board.toMap();
      expect(() => const UnplacePiece(-1).apply(board),
          throwsArgumentError);
      expect(() => const UnplacePiece(9).apply(board),
          throwsArgumentError);
      expect(board.toMap(), before);
    });

    test('ENG-J-63 a full board with two exchanged pieces can be '
        'unstuck by unplace and then completed', () {
      final board = Board.square(3);
      for (var id = 0; id < 9; id++) {
        if (id == 0 || id == 4) continue;
        board.place(id, board.homeOf(id));
      }
      board.place(0, const CellPos(1, 1)); // piece 4's home
      board.place(4, const CellPos(0, 0)); // piece 0's home
      expect(board.placedCount, 9);
      expect(board.isComplete, isFalse);
      // The safety net: unplace one wrong piece, freeing a cell.
      final undone = const UnplacePiece(0).apply(board);
      expect(undone.outcome, UnplaceOutcome.unplaced);
      expect(board.placedCount, 8);
      // Now the board can be finished with plain placements.
      final moved = const PlacePiece(4, CellPos(1, 1)).apply(board);
      expect(moved.outcome, PlaceOutcome.moved);
      expect(moved.isCorrect, isTrue);
      final last = const PlacePiece(0, CellPos(0, 0)).apply(board);
      expect(last.outcome, PlaceOutcome.placed);
      expect(last.justCompleted, isTrue);
      expect(board.isComplete, isTrue);
    });
  });
}
