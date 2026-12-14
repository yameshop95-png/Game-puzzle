// Contract RAMP-1 §4 — the mode select widget
// cases: the masterpiece flag still wins over a
// shell-supplied default, an ordinary puzzle at a
// deep position opens at the top band size with
// every chip free, and reopening a puzzle never
// remembers the last session's chip (SA-J3-3).
// Written and hash-locked BEFORE the feat exists
// (stacked-PR process): on this branch the screen
// takes the new default parameter but does not
// read it yet (§4.1 stub), so the cases pinning
// the ramp default are red by design.
//
// Where the screen's default comes from in this
// file: the widget cases never hardcode the value
// the shell would pass — they compute it with the
// same pure band lookup the shell is pinned to
// use (§2.5), at the position the case states.
// That is what lets the §5 mutants aimed at the
// band lookup die on the widget cases too: break
// the lookup and the value handed to the screen
// changes, so the selected chip changes with it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';

PuzzleAsset _asset({bool masterpiece = false}) => PuzzleAsset(
  id: 'a1p1',
  theme: 'animals',
  level: 1,
  title: 'Weaning the Calves',
  textEn: 'A sample picture.',
  textEnWord: 'A word sentence.',
  masterpiece: masterpiece,
  playPath: 'packs/animals/1/a1p1/play.webp',
  thumbPath: 'packs/animals/1/a1p1/thumb.webp',
  creator: 'Rosa Bonheur',
  institution: 'the_met',
);

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

ChoiceChip _chip(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

Future<void> _pumpModeSelect(
  WidgetTester tester, {
  bool isMasterpiece = false,
  int? defaultGridSize,
  required void Function(int gridSize) onJigsaw,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: ModeSelectScreen(
        asset: _asset(masterpiece: isMasterpiece),
        image: MemoryImage(_onePixelPng),
        gridSizes: const [3, 4, 6],
        isMasterpiece: isMasterpiece,
        defaultGridSize: defaultGridSize,
        onJigsawSelected: onJigsaw,
        onWordsSelected: () {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'RAMP-T1-05 the masterpiece flag beats a ramp default of 3',
    (tester) async {
      await _pumpModeSelect(
        tester,
        isMasterpiece: true,
        // The value the shell computes for a flagged
        // asset sitting at position 2: the flag, not
        // the position, decides (SA-MP-4).
        defaultGridSize: 3,
        onJigsaw: (_) {},
      );

      expect(_chip(tester, '6×6').selected, isTrue);
      expect(_chip(tester, '3×3').selected, isFalse);
      expect(_chip(tester, '3×3').onSelected, isNull);
      expect(_chip(tester, '4×4').onSelected, isNull);
    },
  );

  testWidgets(
    'RAMP-T1-06 an ordinary puzzle at position 18 opens at 6 with every chip free',
    (tester) async {
      int? chosen;
      await _pumpModeSelect(
        tester,
        defaultGridSize: rampDefaultGridSize(
          level: 1,
          position: 18,
          gridSizes: const [3, 4, 6],
        ),
        onJigsaw: (size) => chosen = size,
      );

      expect(_chip(tester, '6×6').selected, isTrue);
      for (final label in ['3×3', '4×4', '6×6']) {
        expect(
          _chip(tester, label).onSelected,
          isNotNull,
          reason: 'chip $label stays enabled on an ordinary puzzle',
        );
      }

      await tester.tap(find.widgetWithText(ChoiceChip, '3×3'));
      await tester.pump();
      expect(_chip(tester, '3×3').selected, isTrue);

      await tester.tap(find.text('Jigsaw'));
      await tester.pump();
      expect(chosen, 3);
    },
  );

  testWidgets(
    'RAMP-T1-10 reopening the same puzzle starts from the ramp default again',
    (tester) async {
      // The shell computes the default fresh on
      // every open (§2.5); the screen must not
      // carry the previous session's pick across.
      int? shellDefault() => rampDefaultGridSize(
        level: 1,
        position: 10,
        gridSizes: const [3, 4, 6],
      );

      await _pumpModeSelect(
        tester,
        defaultGridSize: shellDefault(),
        onJigsaw: (_) {},
      );
      expect(_chip(tester, '4×4').selected, isTrue);

      await tester.tap(find.widgetWithText(ChoiceChip, '3×3'));
      await tester.pump();
      expect(_chip(tester, '3×3').selected, isTrue);

      // Close the screen outright, then open the
      // same puzzle again.
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpModeSelect(
        tester,
        defaultGridSize: shellDefault(),
        onJigsaw: (_) {},
      );
      expect(
        _chip(tester, '4×4').selected,
        isTrue,
        reason: 'SA-J3-3: the pick is never saved — the '
            'reopen starts at the position default 4',
      );
      expect(_chip(tester, '3×3').selected, isFalse);
    },
  );
}
