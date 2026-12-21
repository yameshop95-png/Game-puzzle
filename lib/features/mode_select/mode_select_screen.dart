/// ModeSelectScreen — the mode picker shown after a
/// puzzle card tap (contract S2-01 §2, SA-WP-1).
///
/// Shows the asset's thumb + title, the grid-size
/// chip row (contract S2-03 §2, SA-J3-1: one chip
/// per size under a "Grid size" label) and two
/// large buttons, Jigsaw and Words. The sizes come
/// from the caller (contract S3-04, SA-PS-7): the
/// shell passes the `gridSizes` of
/// config/game_config.json, read by the GameConfig
/// loader. The selected size starts at the FIRST
/// entry of that list — with the shipped config
/// that is the 3×3 of SA-J3-1 — unless the caller
/// passes a [ModeSelectScreen.defaultGridSize]
/// (contract RAMP-1: the shell's position ramp),
/// which then opens the picker instead. An empty
/// list (a fail-closed config) shows no chips and
/// disables Jigsaw. The grid size applies to
/// Jigsaw only — Words ignores it. Words is
/// disabled when the asset has no word sentence
/// (`PuzzleAsset.textEnWord == null`, SA-WP-2): an
/// asset without an edited word sentence simply
/// does not offer word mode. The chosen size is
/// NOT persisted (SA-J3-3): every open starts
/// from the default again. Navigation itself
/// lives in the app shell — this screen only
/// reports the choice through its callbacks.
///
/// Masterpiece (contract S3-04a, SA-MP-4): when
/// [ModeSelectScreen.isMasterpiece] is set, the
/// picker locks to the LARGEST size of the list —
/// it opens selected and every other chip is
/// disabled, so Jigsaw can only report that size.
/// Words keeps its own rule above, untouched.
///
/// Story hook (contract S4-05 §4): under the title,
/// the first sentence of the asset's story is shown
/// as a one-sentence hook (the engine's `storyHook`
/// rule, S4-05 §5) in `bodyLarge`. When the rule
/// hides the hook — the first sentence is the word
/// sentence itself — nothing is rendered in its
/// place.
library;

import 'package:flutter/material.dart';

import '../../engine/content_mode/story_hook.dart';
import '../../services/asset_loader.dart';

class ModeSelectScreen extends StatefulWidget {
  final PuzzleAsset asset;
  final ImageProvider image;

  /// The grid sizes the picker offers, in display
  /// order (contract S3-04, SA-PS-7).
  final List<int> gridSizes;

  /// Masterpiece lock (contract S3-04a, SA-MP-4):
  /// when true, the Jigsaw size is locked to the
  /// largest entry of [gridSizes]. Defaults to
  /// false — the SA-PS-7 behaviour.
  final bool isMasterpiece;

  /// The default grid size the shell computed
  /// for this puzzle (contract RAMP-1 §2.5):
  /// the ordinary opening selection when it is
  /// one of the offered [gridSizes]. Null —
  /// every direct caller — keeps the SA-PS-7
  /// behaviour. The masterpiece lock ignores
  /// this value (SA-MP-4 wins, §2.2).
  final int? defaultGridSize;
  final void Function(int gridSize) onJigsawSelected;
  final VoidCallback onWordsSelected;

  const ModeSelectScreen({
    super.key,
    required this.asset,
    required this.image,
    required this.gridSizes,
    this.isMasterpiece = false,
    this.defaultGridSize,
    required this.onJigsawSelected,
    required this.onWordsSelected,
  });

  @override
  State<ModeSelectScreen> createState() => _ModeSelectScreenState();
}

class _ModeSelectScreenState extends State<ModeSelectScreen> {
  /// The selected grid size; starts at the
  /// caller's default (contract RAMP-1 §2.5) or
  /// the first entry of the caller's list
  /// (SA-PS-7), or null when the list is empty.
  /// A masterpiece starts at the largest entry
  /// instead (SA-MP-4).
  int? _gridSize;

  /// The largest offered size, or null when the
  /// list is empty: the masterpiece lock target.
  int? get _largestSize => widget.gridSizes.isEmpty
      ? null
      : widget.gridSizes.reduce((a, b) => a > b ? a : b);

  @override
  void initState() {
    super.initState();
    if (widget.isMasterpiece) {
      // SA-MP-4 first (contract RAMP-1 §2.2): the
      // lock beats any shell-supplied default.
      _gridSize = _largestSize;
    } else if (widget.gridSizes.isEmpty) {
      _gridSize = null;
    } else {
      // Contract RAMP-1 §2.5: the shell's default
      // opens the picker when it is actually
      // offered; anything else keeps SA-PS-7.
      final requested = widget.defaultGridSize;
      _gridSize = requested != null && widget.gridSizes.contains(requested)
          ? requested
          : widget.gridSizes.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      // INSET-1: one SafeArea outside the scroll view
      // (contract §2.1, the Menu pattern), defaults on
      // all four sides, no other argument — the last
      // button ends the scroll inside the safe area.
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image(
                  image: widget.image,
                  height: 160,
                  fit: BoxFit.contain,
                  // A missing thumb must never break the
                  // picker: render an empty box instead of
                  // surfacing the load error.
                  errorBuilder: (_, _, _) => const SizedBox(height: 160),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.asset.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                // The story hook (contract S4-05 §4): the
                // first sentence of the asset's story,
                // under the title. A null hook (the first
                // sentence IS the word sentence, or the
                // story is empty) renders nothing at all —
                // no widget, no placeholder gap.
                if (storyHook(widget.asset.textEn, widget.asset.textEnWord)
                    case final hook?) ...[
                  const SizedBox(height: 12),
                  Text(
                    hook,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'Grid size',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                // A Wrap, not a Row (contract S2-03 §2):
                // the chips sit on one row when there is
                // room and wrap instead of overflowing
                // at 200% text on a narrow screen.
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final size in widget.gridSizes)
                      ChoiceChip(
                        label: Text('$size×$size'),
                        selected: _gridSize == size,
                        // SA-MP-4: under the masterpiece
                        // lock only the largest chip stays
                        // tappable; the rest are disabled.
                        onSelected: widget.isMasterpiece && size != _largestSize
                            ? null
                            : (_) => setState(() => _gridSize = size),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _gridSize == null
                      ? null
                      : () => widget.onJigsawSelected(_gridSize!),
                  child: const Text('Jigsaw'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: widget.asset.textEnWord == null
                      ? null
                      : widget.onWordsSelected,
                  child: const Text('Words'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
