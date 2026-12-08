/// CompletionScreen — the end-of-puzzle screen (contract
/// S1-05 §4, decision SA-S5-3; display and layout amended
/// by contract S4-05 §2/§3, which keeps the constructor
/// shape, the callbacks, the 'Completed' Semantics label
/// and the push timing of the original clause).
///
/// Shows the puzzle name, the measured time as
/// "Time: `m:ss`", and "Best: `m:ss`" when a best
/// time is known. "Play again" calls the shell-supplied
/// [onPlayAgain] (the shell pops this screen and pushes
/// a fresh play screen for the same asset); with no
/// callback it simply pops. "Back to themes" pops to
/// the first route. The whole scaffold carries the
/// Semantics label 'Completed'.
///
/// S4-05: when the shell supplies [image] and [story],
/// the screen also shows the finished artwork and the
/// puzzle's full story — the completion reward. The
/// body scrolls (artwork → name → Time → Best → story)
/// while the two buttons stay pinned at the bottom,
/// outside the scroll area, so they are always visible
/// and tappable. Both parameters are optional: without
/// them the screen renders exactly as S1-05 built it.
library;

import 'package:flutter/material.dart';

class CompletionScreen extends StatelessWidget {
  final String puzzleName;
  final Duration elapsed;
  final int? bestSeconds;

  /// Supplied by the app shell (SA-S5-3/SA-S5-5): pops
  /// this screen and pushes a new play screen for the
  /// same asset. Optional so the widget stands alone in
  /// tests; without it, Play again pops this screen.
  final VoidCallback? onPlayAgain;

  /// The finished artwork (contract S4-05 §2): the
  /// play image on the jigsaw path, the thumb on the
  /// word path (S4-05 §6). Optional; absent renders
  /// the S1-05 layout.
  final ImageProvider? image;

  /// The puzzle's full story text (`PuzzleAsset.textEn`,
  /// contract S4-05 §2). Optional; absent renders the
  /// S1-05 layout.
  final String? story;

  const CompletionScreen({
    super.key,
    required this.puzzleName,
    required this.elapsed,
    this.bestSeconds,
    this.onPlayAgain,
    this.image,
    this.story,
  });

  /// Formats a duration as `<m>:<ss>`: total minutes,
  /// then the remaining seconds zero-padded to two
  /// digits (125 seconds -> "2:05").
  static String formatClock(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds - minutes * 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final best = bestSeconds;
    final art = image;
    final tale = story;
    return Semantics(
      container: true,
      label: 'Completed',
      child: Scaffold(
        appBar: AppBar(),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    children: [
                      if (art != null) ...[
                        Image(
                          image: art,
                          height: 240,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                          // A missing image must never break
                          // the reward screen: hold the layout
                          // with a fixed-height box instead
                          // (contract S4-05 §2, the mode
                          // select's anti-breakage pattern).
                          errorBuilder: (_, _, _) =>
                              const SizedBox(height: 240),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // The plain texts are excluded from semantics
                      // (the theme card's SA-UI-7 pattern): otherwise
                      // they merge into the 'Completed' container
                      // label. The buttons keep their own nodes.
                      ExcludeSemantics(
                        child: Text(
                          puzzleName,
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ExcludeSemantics(
                        child: Text('Time: ${formatClock(elapsed)}'),
                      ),
                      if (best != null) ...[
                        const SizedBox(height: 8),
                        ExcludeSemantics(
                          child: Text(
                            'Best: ${formatClock(Duration(seconds: best))}',
                          ),
                        ),
                      ],
                      if (tale != null) ...[
                        const SizedBox(height: 24),
                        // The story is its own semantics
                        // container (contract S4-05 §3, C2):
                        // TalkBack reads it as one separate
                        // node, apart from 'Completed'.
                        Semantics(
                          container: true,
                          child: Text(tale, textAlign: TextAlign.left),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // The two buttons are pinned at the bottom,
            // OUTSIDE the scroll area (contract S4-05
            // §3, C1): always visible and tappable, at
            // every surface size and text scale. Labels,
            // order and callbacks are the S1-05 ones,
            // unchanged.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      final callback = onPlayAgain;
                      if (callback != null) {
                        callback();
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text('Play again'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                    child: const Text('Back to themes'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
