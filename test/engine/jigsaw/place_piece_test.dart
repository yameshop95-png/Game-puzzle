// Contract E3 tests — harness/contracts/E3.md (PlacePiece command).
// Written and hash-locked BEFORE the E3 engine code (stacked-PR
// process). The Generator must not edit, skip, or loosen these tests.
// Test names carry the gate ID (ENG-J-xx) followed by the Opus ID
// (E3-Pxx / E3-Cxx) — see the mapping table in E3.md section 5.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/engine/jigsaw/commands.dart';
import 'package:game_puzzle/features/jigsaw_play/play1_geometry.dart';

/// A 3x3 board completed by placing pieces directly (E1 API).
Board completedBoard() {
  final board = Board.square(3);
  for (var id = 0; id < board.totalPieces; id++) {
    board.place(id, board.homeOf(id));
  }
  return board;
}

void main() {
  group('PlacePiece E3', () {
    test('ENG-J-30 E3-P01 places a tray piece on an empty cell', () {
      final board = Board.square(3);
      final result = const PlacePiece(4, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.placed);
      expect(result.isCorrect, isTrue);
      expect(result.justCompleted, isFalse);
      expect(result.displacedId, isNull);
      expect(board.positionOf(4), const CellPos(1, 1));
      expect(board.placedCount, 1);
      // Placing on a wrong cell is still 'placed', just not correct.
      final wrong = const PlacePiece(0, CellPos(2, 2)).apply(board);
      expect(wrong.outcome, PlaceOutcome.placed);
      expect(wrong.isCorrect, isFalse);
      expect(board.positionOf(0), const CellPos(2, 2));
    });

    test('ENG-J-31 E3-P02 dropping on an occupied cell swaps: the '
        'occupant returns to the tray', () {
      final board = Board.square(3);
      board.place(4, const CellPos(1, 1));
      // Must return a result: a StateError escaping apply() fails here.
      final result = const PlacePiece(0, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.swapped);
      expect(result.displacedId, 4);
      expect(result.isCorrect, isFalse);
      expect(result.justCompleted, isFalse);
      expect(board.positionOf(0), const CellPos(1, 1));
      expect(board.positionOf(4), isNull);
      expect(board.placedCount, 1);
    });

    test('ENG-J-32 E3-P03 placed piece moves to an empty cell', () {
      final board = Board.square(3);
      board.place(0, const CellPos(2, 2));
      final result = const PlacePiece(0, CellPos(0, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.moved);
      expect(result.displacedId, isNull);
      expect(board.positionOf(0), const CellPos(0, 1));
      expect(board.pieceAt(const CellPos(2, 2)), isNull);
      expect(board.placedCount, 1);
    });

    test('ENG-J-33 E3-P04 dropping a placed piece on an occupied '
        'cell swaps the two pieces', () {
      final board = Board.square(3);
      board.place(0, const CellPos(2, 2));
      board.place(4, const CellPos(1, 1));
      final result = const PlacePiece(0, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.swapped);
      expect(result.displacedId, 4);
      // The two pieces exchange cells; neither is lost.
      expect(board.positionOf(0), const CellPos(1, 1));
      expect(board.positionOf(4), const CellPos(2, 2));
      expect(board.placedCount, 2);
    });

    test('ENG-J-34 E3-P05 dropping on its own cell is a noop', () {
      final board = Board.square(3);
      board.place(4, const CellPos(1, 1));
      final before = board.toMap();
      final result = const PlacePiece(4, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.noop);
      expect(result.displacedId, isNull);
      expect(result.isCorrect, isTrue);
      expect(result.justCompleted, isFalse);
      expect(board.toMap(), before);
    });

    test('ENG-J-35 E3-P06 invalid piece id or cell throws ArgumentError', () {
      final board = Board.square(3);
      board.place(4, const CellPos(1, 1));
      final before = board.toMap();
      expect(
        () => const PlacePiece(-1, CellPos(0, 0)).apply(board),
        throwsArgumentError,
      );
      expect(
        () => const PlacePiece(9, CellPos(0, 0)).apply(board),
        throwsArgumentError,
      );
      expect(
        () => const PlacePiece(0, CellPos(-1, 0)).apply(board),
        throwsArgumentError,
      );
      expect(
        () => const PlacePiece(0, CellPos(0, 3)).apply(board),
        throwsArgumentError,
      );
      expect(board.toMap(), before);
    });

    test('ENG-J-36 E3-P07 drag and tap paths produce the same result', () {
      // PLAY-1 section 2.13(C): the drag path is no longer
      // the old engine snap with a 0.2-cell tolerance (ENG-J-18..29
      // are deleted with that API). A drop lands on the cell
      // containing the piece's VISUAL CENTRE, the board expanded
      // by 12 dp (snapCellForCenter, locked in detail by the
      // PLAY-1 geometry tests); the tap path keeps its old law
      // (the empty cell containing the touch point) and builds
      // the command directly. Board 300x180 at (16, 0), grid 3:
      // cells are 100x60, so a centre 5 dp inside a cell corner
      // is far outside any 0.2-cell tolerance around the cell
      // centre — the old snap mutant returns null here.
      const boardRect = Rect.fromLTWH(16, 0, 300, 180);
      CellPos cellOf(int i) => CellPos(i ~/ 3, i % 3);
      final cases = <(Offset, int, int)>[
        // 5 dp inside the top-left corner of cell 4.
        (const Offset(121, 65), 4, 4),
        // 11 dp left of the board, row 0: inside the 12 dp
        // expansion, so cell 0.
        (const Offset(5, 30), 0, 0),
        // 11 dp below the board, column 2: cell 8.
        (const Offset(266, 191), 8, 8),
      ];
      for (final (centre, cell, piece) in cases) {
        final dragBoard = Board.square(3);
        final snapped = snapCellForCenter(boardRect, 3, centre);
        expect(snapped, cell, reason: 'centre $centre');
        final dragResult = PlacePiece(piece, cellOf(snapped!)).apply(dragBoard);
        final tapBoard = Board.square(3);
        final tapResult = PlacePiece(piece, cellOf(cell)).apply(tapBoard);
        expect(dragResult, tapResult, reason: 'centre $centre');
        expect(dragBoard.toMap(), tapBoard.toMap(), reason: 'centre $centre');
      }
      // 13 dp outside the expansion: no target, nothing placed.
      expect(snapCellForCenter(boardRect, 3, const Offset(3, 30)), isNull);
      expect(snapCellForCenter(boardRect, 3, const Offset(266, 193)), isNull);
      // A drag whose centre lands in an OCCUPIED cell swaps
      // (tap never places on an occupied cell, so this leg is
      // drag-only by contract).
      final busy = Board.square(3);
      busy.place(4, const CellPos(1, 1));
      final target = snapCellForCenter(boardRect, 3, const Offset(121, 65));
      expect(target, 4);
      final swapped = PlacePiece(0, cellOf(target!)).apply(busy);
      expect(swapped.outcome, PlaceOutcome.swapped);
      expect(swapped.displacedId, 4);
      expect(busy.positionOf(0), const CellPos(1, 1));
      expect(busy.positionOf(4), isNull);
    });
  });

  group('PlacePiece completion E3', () {
    test('ENG-J-37 E3-C01 the last correct piece completes the board '
        'exactly once', () {
      final board = Board.square(3);
      for (var id = 0; id < 8; id++) {
        final early = PlacePiece(id, board.homeOf(id)).apply(board);
        expect(early.justCompleted, isFalse, reason: 'piece $id');
      }
      final last = PlacePiece(8, board.homeOf(8)).apply(board);
      expect(last.outcome, PlaceOutcome.placed);
      expect(last.justCompleted, isTrue);
      expect(board.isComplete, isTrue);
    });

    test('ENG-J-38 E3-C02 no completion event after the board is '
        'complete', () {
      final board = Board.square(3);
      PlaceResult? last;
      for (var id = 0; id < 9; id++) {
        last = PlacePiece(id, board.homeOf(id)).apply(board);
      }
      expect(last!.justCompleted, isTrue);
      final after = const PlacePiece(4, CellPos(1, 1)).apply(board);
      expect(after.outcome, PlaceOutcome.noop);
      expect(after.justCompleted, isFalse);
    });

    test('ENG-J-39 E3-C03 a move is completion-checked but cannot be '
        'the completing step', () {
      // Deviation documented in E3.md section 6: with one piece per
      // cell, a move can never be the step that completes the board
      // (the moved piece's wrong cell is another piece's home, so at
      // least two pieces are not home). This pins the closest
      // reachable boundary: 'moved' still gets justCompleted computed.
      final board = Board.square(2);
      board.place(0, const CellPos(0, 0));
      board.place(1, const CellPos(0, 1));
      board.place(3, const CellPos(1, 0)); // wrong: piece 2's home
      final moved = const PlacePiece(3, CellPos(1, 1)).apply(board);
      expect(moved.outcome, PlaceOutcome.moved);
      expect(moved.isCorrect, isTrue);
      expect(moved.justCompleted, isFalse); // piece 2 still in tray
      final last = const PlacePiece(2, CellPos(1, 0)).apply(board);
      expect(last.outcome, PlaceOutcome.placed);
      expect(last.justCompleted, isTrue);
      expect(board.isComplete, isTrue);
    });

    test('ENG-J-40 E3-C04 a board restored complete from a map fires '
        'no event', () {
      final restored = Board.fromMap(completedBoard().toMap());
      expect(restored.isComplete, isTrue);
      final first = const PlacePiece(4, CellPos(1, 1)).apply(restored);
      expect(first.outcome, PlaceOutcome.noop);
      expect(first.justCompleted, isFalse);
    });

    test('ENG-J-41 E3-C05 unplacing and replacing fires completion a '
        'second time', () {
      final board = Board.square(3);
      PlaceResult? last;
      for (var id = 0; id < 9; id++) {
        last = PlacePiece(id, board.homeOf(id)).apply(board);
      }
      expect(last!.justCompleted, isTrue);
      board.unplace(8);
      expect(board.isComplete, isFalse);
      final again = PlacePiece(8, board.homeOf(8)).apply(board);
      expect(again.justCompleted, isTrue);
      expect(board.isComplete, isTrue);
    });

    test('ENG-J-42 E3-C06 smallest board boundary completes', () {
      // Deviation documented in E3.md section 6: a 1x1 board cannot
      // exist (E1 pins gridSize >= 2), so this also pins that fact
      // and tests the smallest reachable boundary instead: a 2x2
      // board with exactly one piece left to place.
      expect(() => Board.square(1), throwsArgumentError);
      final board = Board.square(2);
      for (var id = 0; id < 3; id++) {
        final early = PlacePiece(id, board.homeOf(id)).apply(board);
        expect(early.justCompleted, isFalse, reason: 'piece $id');
      }
      final last = PlacePiece(3, board.homeOf(3)).apply(board);
      expect(last.justCompleted, isTrue);
      expect(board.isComplete, isTrue);
    });

    test('ENG-J-43 E3-C07 a full board with a wrong piece does not '
        'complete', () {
      final board = Board.square(2);
      const PlacePiece(0, CellPos(0, 0)).apply(board);
      const PlacePiece(1, CellPos(0, 1)).apply(board);
      const PlacePiece(2, CellPos(1, 1)).apply(board); // wrong cell
      final last = const PlacePiece(3, CellPos(1, 0)).apply(board);
      expect(last.outcome, PlaceOutcome.placed);
      expect(last.isCorrect, isFalse);
      expect(last.justCompleted, isFalse);
      expect(board.placedCount, 4);
      expect(board.isComplete, isFalse);
    });

    test('ENG-J-53 risk a swap on a completed board un-completes '
        'it and does not fire completion', () {
      final board = completedBoard();
      final result = const PlacePiece(0, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.swapped);
      expect(result.displacedId, 4);
      expect(result.justCompleted, isFalse);
      // The swap really happened: the two pieces exchanged cells
      // and the board is no longer complete.
      expect(board.positionOf(0), const CellPos(1, 1));
      expect(board.positionOf(4), const CellPos(0, 0));
      expect(board.isComplete, isFalse);
    });
  });

  group('PlacePiece swap S3-07', () {
    test('ENG-J-55 swap from the tray sends the displaced piece '
        'back to the tray, placedCount unchanged', () {
      final board = Board.square(3);
      board.place(4, const CellPos(1, 1));
      expect(board.placedCount, 1);
      final result = const PlacePiece(0, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.swapped);
      expect(result.displacedId, 4);
      expect(board.positionOf(4), isNull);
      expect(board.isPlaced(4), isFalse);
      expect(board.positionOf(0), const CellPos(1, 1));
      expect(board.placedCount, 1);
    });

    test('ENG-J-56 swap from the board sends the displaced piece '
        'to the dragged piece origin cell', () {
      final board = Board.square(3);
      board.place(0, const CellPos(2, 0));
      board.place(4, const CellPos(1, 1));
      final result = const PlacePiece(0, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.swapped);
      expect(result.displacedId, 4);
      expect(board.positionOf(4), const CellPos(2, 0));
      expect(board.positionOf(0), const CellPos(1, 1));
    });

    test('ENG-J-57 swap that lands the dragged piece home reports '
        'isCorrect', () {
      final board = Board.square(3);
      // Piece 0 sits on piece 4's home cell; piece 4 is in the tray.
      board.place(0, const CellPos(1, 1));
      final result = const PlacePiece(4, CellPos(1, 1)).apply(board);
      expect(result.outcome, PlaceOutcome.swapped);
      expect(result.displacedId, 0);
      expect(result.isCorrect, isTrue);
      expect(board.isHome(4), isTrue);
      expect(board.positionOf(0), isNull);
    });

    test('ENG-J-58 swapping the last two exchanged pieces '
        'completes the board', () {
      final board = Board.square(3);
      for (var id = 0; id < 9; id++) {
        if (id == 0 || id == 4) continue;
        board.place(id, board.homeOf(id));
      }
      board.place(0, const CellPos(1, 1)); // piece 4's home
      board.place(4, const CellPos(0, 0)); // piece 0's home
      expect(board.isComplete, isFalse);
      final result = const PlacePiece(0, CellPos(0, 0)).apply(board);
      expect(result.outcome, PlaceOutcome.swapped);
      expect(result.displacedId, 4);
      expect(result.isCorrect, isTrue);
      expect(result.justCompleted, isTrue);
      expect(board.isComplete, isTrue);
    });

    test('ENG-J-59 swap keeps the board a bijection in both swap '
        'directions', () {
      void expectBijection(Board board, int placed) {
        expect(board.placedCount, placed);
        final seen = <int>{};
        for (var id = 0; id < board.totalPieces; id++) {
          final pos = board.positionOf(id);
          if (pos == null) continue;
          expect(board.pieceAt(pos), id, reason: 'piece $id');
          expect(seen.add(id), isTrue, reason: 'piece $id twice');
        }
        expect(seen.length, placed);
      }

      // Tray -> board swap.
      final a = Board.square(3);
      a.place(4, const CellPos(1, 1));
      a.place(8, const CellPos(2, 2));
      const PlacePiece(0, CellPos(1, 1)).apply(a);
      expectBijection(a, 2);
      // Board -> board swap on the result.
      const PlacePiece(8, CellPos(1, 1)).apply(a);
      expectBijection(a, 2);
      expect(a.positionOf(8), const CellPos(1, 1));
      expect(a.positionOf(0), const CellPos(2, 2));
    });
  });
}
