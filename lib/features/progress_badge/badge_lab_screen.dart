import 'package:flutter/material.dart';

import '../../theme/paper_fox_theme.dart';
import '../../theme/paper_fox_tokens.dart';
import 'progress_badge.dart';

/// BADGE-1 DRAFT — a debug-only sandbox that shows the
/// brass progress badge in design D's control row, in
/// light and dark side by side, with buttons to place
/// pieces and watch the finish (docs/proposals/BADGE-1.md).
///
/// The Hint and Look buttons here are stand-ins drawn
/// to design D so the row can be judged as a whole;
/// they do nothing.
class BadgeLabScreen extends StatefulWidget {
  const BadgeLabScreen({super.key});

  @override
  State<BadgeLabScreen> createState() => _BadgeLabScreenState();
}

class _BadgeLabScreenState extends State<BadgeLabScreen> {
  int _total = 36;
  int _placed = 6;
  // Bumped to rebuild the badges from scratch, so the
  // finish can be replayed without stepping back.
  int _generation = 0;

  void _set(int placed) =>
      setState(() => _placed = placed.clamp(0, _total).toInt());

  void _replayFinish() {
    setState(() {
      _placed = _total - 1;
      _generation++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _set(_total);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Badge lab (draft)')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  for (final tokens in const [
                    PaperFoxTokens.light,
                    PaperFoxTokens.dark,
                  ])
                    Expanded(
                      child: Theme(
                        data: buildPaperFoxTheme(tokens),
                        child: _Panel(
                          key: ValueKey('${tokens.isDark}-$_generation'),
                          placed: _placed,
                          total: _total,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final n in const [9, 16, 36])
                    ChoiceChip(
                      label: Text('$n'),
                      selected: _total == n,
                      onSelected: (_) => setState(() {
                        _total = n;
                        _placed = _placed.clamp(0, n).toInt();
                      }),
                    ),
                  OutlinedButton(
                    onPressed: () => _set(_placed - 1),
                    child: const Text('− piece'),
                  ),
                  OutlinedButton(
                    onPressed: () => _set(_placed + 1),
                    child: const Text('+ piece'),
                  ),
                  FilledButton(
                    onPressed: _replayFinish,
                    child: const Text('Play finish'),
                  ),
                  TextButton(
                    onPressed: () => _set(0),
                    child: const Text('Reset'),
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

class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.placed, required this.total});

  final int placed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final rim = ProgressBadge.defaultRimColor(tokens);
    final fill = ProgressBadge.defaultFillColor(tokens);
    return ColoredBox(
      color: tokens.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                child: _Pill(
                  icon: Icons.lightbulb_outline,
                  label: 'Hint · 3',
                  rim: rim,
                  fill: fill,
                  ink: tokens.ink,
                ),
              ),
              const SizedBox(width: 8),
              ProgressBadge(placed: placed, total: total),
              const SizedBox(width: 8),
              Flexible(
                child: _Pill(
                  icon: Icons.visibility_outlined,
                  label: 'Look',
                  rim: rim,
                  fill: fill,
                  ink: tokens.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.rim,
    required this.fill,
    required this.ink,
  });

  final IconData icon;
  final String label;
  final Color rim;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: rim, width: 1.5),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: ink, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
