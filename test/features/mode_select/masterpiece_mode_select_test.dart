// Contract S3-04a (SA-MP-4) — the ModeSelect grid
// lock for a masterpiece: the largest size is chosen
// and cannot be changed, Jigsaw only; Words keeps its
// own rule; the default (no isMasterpiece) keeps the
// SA-PS-7 behaviour. Written and hash-locked BEFORE
// the lock exists (stacked-PR process).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

PuzzleAsset _asset({String? textEnWord = 'A word sentence.'}) => PuzzleAsset(
  id: 'a1p1',
  theme: 'animals',
  level: 1,
  title: 'Weaning the Calves',
  textEn: 'A sample picture.',
  textEnWord: textEnWord,
  playPath: 'packs/animals/1/a1p1/play.webp',
  thumbPath: 'packs/animals/1/a1p1/thumb.webp',
  creator: 'Rosa Bonheur',
  institution: 'the_met',
);

Future<void> _pumpModeSelect(
  WidgetTester tester, {
  bool? isMasterpiece,
  required void Function(int gridSize) onJigsaw,
  required VoidCallback onWords,
}) async {
  // A null flag omits the constructor argument
  // entirely, so WID-MP-05 exercises the parameter's
  // own default (SA-MP-4).
  final screen = isMasterpiece == null
      ? ModeSelectScreen(
          asset: _asset(),
          image: MemoryImage(_onePixelPng),
          gridSizes: const [3, 4, 6],
          onJigsawSelected: onJigsaw,
          onWordsSelected: onWords,
        )
      : ModeSelectScreen(
          asset: _asset(),
          image: MemoryImage(_onePixelPng),
          gridSizes: const [3, 4, 6],
          isMasterpiece: isMasterpiece,
          onJigsawSelected: onJigsaw,
          onWordsSelected: onWords,
        );
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

ChoiceChip _chip(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

void main() {
  testWidgets(
    'WID-MP-03 a masterpiece locks the picker to the largest grid size',
    (tester) async {
      int? chosen;
      await _pumpModeSelect(
        tester,
        isMasterpiece: true,
        onJigsaw: (size) => chosen = size,
        onWords: () {},
      );

      expect(_chip(tester, '6×6').selected, isTrue);
      expect(_chip(tester, '3×3').selected, isFalse);
      expect(_chip(tester, '3×3').onSelected, isNull);
      expect(_chip(tester, '4×4').onSelected, isNull);

      await tester.tap(find.text('Jigsaw'));
      await tester.pump();
      expect(chosen, 6);
    },
  );

  testWidgets('WID-MP-04 a masterpiece still offers Words by its own rule', (
    tester,
  ) async {
    var words = false;
    await _pumpModeSelect(
      tester,
      isMasterpiece: true,
      onJigsaw: (_) {},
      onWords: () => words = true,
    );

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Words'),
    );
    expect(button.onPressed, isNotNull);
    await tester.tap(find.text('Words'));
    await tester.pump();
    expect(words, isTrue);
  });

  testWidgets(
    'WID-MP-05 without the flag the picker keeps the SA-PS-7 behaviour',
    (tester) async {
      int? chosen;
      await _pumpModeSelect(
        tester,
        onJigsaw: (size) => chosen = size,
        onWords: () {},
      );

      expect(_chip(tester, '3×3').selected, isTrue);
      expect(_chip(tester, '4×4').onSelected, isNotNull);
      await tester.tap(find.widgetWithText(ChoiceChip, '4×4'));
      await tester.pump();
      expect(_chip(tester, '4×4').selected, isTrue);

      await tester.tap(find.text('Jigsaw'));
      await tester.pump();
      expect(chosen, 4);
    },
  );
}
