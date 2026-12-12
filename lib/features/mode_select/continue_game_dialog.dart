/// ContinueGameDialog — the OP-3(a) popup surface of
/// contract SAVE-1 (§2.3): shown at mode select when the
/// confirmed grid has a saved in-progress board; it
/// carries the puzzle's title and progress percent
/// (§2.6) and offers Continue (restore the save) and
/// New game (delete the save, deal a fresh board).
///
/// SAVE-1 test-branch stub: the widget and its inputs
/// exist so the §5.1 golden test links; the build is
/// feat work, so it throws until the feat lands.
library;

import 'package:flutter/material.dart';

class ContinueGameDialog extends StatelessWidget {
  /// The puzzle's display title, shown on the popup
  /// (contract SAVE-1 §4, SAV1-T1-10).
  final String puzzleTitle;

  /// The puzzle artwork shown on the popup.
  final ImageProvider image;

  /// Progress percent of the save, per §2.6.
  final int percent;

  /// Continue: enter the restored board at the save's
  /// grid (contract §2.3).
  final VoidCallback onContinue;

  /// New game: delete the save and deal a fresh board
  /// (contract §2.3/§2.4).
  final VoidCallback onNewGame;

  const ContinueGameDialog({
    super.key,
    required this.puzzleTitle,
    required this.image,
    required this.percent,
    required this.onContinue,
    required this.onNewGame,
  });

  @override
  Widget build(BuildContext context) {
    throw UnimplementedError('SAVE-1 stub: ContinueGameDialog is feat work');
  }
}
