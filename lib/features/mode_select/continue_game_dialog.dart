/// ContinueGameDialog — the OP-3(a) popup surface of
/// contract SAVE-1 (§2.3): shown at mode select when the
/// confirmed grid has a saved in-progress board; it
/// carries the puzzle's title and progress percent
/// (§2.6) and offers Continue (restore the save) and
/// New game (delete the save, deal a fresh board).
///
/// The widget is only the surface: the shell owns the
/// query, the showing (a dismiss — back or tap outside —
/// deletes nothing and opens no board) and the two
/// outcomes, which arrive here as plain callbacks.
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
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(puzzleTitle, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image(
            image: image,
            width: 240,
            height: 160,
            fit: BoxFit.cover,
            // A missing artwork must never break the
            // popup: render an empty box instead of
            // surfacing the load error (the mode select
            // header precedent).
            errorBuilder: (_, _, _) => const SizedBox(width: 240, height: 160),
          ),
          const SizedBox(height: 16),
          // The §2.6 percent, computed by the data
          // layer's one definition — this surface only
          // presents it (invariant I5).
          Text('$percent%', style: textTheme.headlineMedium),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(88, 56)),
          onPressed: onNewGame,
          child: const Text('New game'),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(88, 56)),
          onPressed: onContinue,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
