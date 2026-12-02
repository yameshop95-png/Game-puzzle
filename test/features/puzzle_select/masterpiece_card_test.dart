// Contract S3-04a (SA-MP-3) — the masterpiece card on
// PuzzleSelect: the "Masterpiece" pill, the pinned
// semantics suffix order (P2) and the GLD-MP-01 golden.
// The image is precached before the golden capture so
// the thumbnail is decoded (the stack-review backlog
// note on GLD-PS: undecoded images golden as blank).
// Written and hash-locked BEFORE the card exists
// (stacked-PR process).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

PuzzleAsset _asset(String id, String title, {bool masterpiece = false}) =>
    PuzzleAsset(
      id: id,
      theme: 'animals',
      level: 1,
      title: title,
      textEn: 'A sentence for $id.',
      textEnWord: 'A sentence for $id.',
      masterpiece: masterpiece,
      playPath: 'packs/animals/1/$id/play.webp',
      thumbPath: 'packs/animals/1/$id/thumb.webp',
      creator: 'A Creator',
      institution: 'A Museum',
    );

PuzzleCardViewModel _card(
  String id,
  String title,
  int position, {
  bool solved = false,
  bool locked = false,
  bool masterpiece = false,
}) {
  return PuzzleCardViewModel(
    asset: _asset(id, title, masterpiece: masterpiece),
    position: position,
    solved: solved,
    locked: locked,
  );
}

/// Four cards: a masterpiece in each state, plus one
/// ordinary card (verdict D7 shape, reused).
List<PuzzleCardViewModel> _mixedCards() => [
  _card('animals_1_01', 'Alpha', 1, masterpiece: true),
  _card('animals_1_02', 'Beta', 2, locked: true, masterpiece: true),
  _card('animals_1_03', 'Gamma', 3, solved: true, masterpiece: true),
  _card('animals_1_04', 'Delta', 4),
];

class _FakeProvider implements PuzzleProgressProvider {
  _FakeProvider(this.cards);

  final List<PuzzleCardViewModel> cards;

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => cards;
}

Future<MemoryImage> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const colors = <Color>[
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.brown,
  ];
  for (var i = 0; i < 9; i++) {
    canvas.drawRect(
      Rect.fromLTWH((i % 3) * 100.0, (i ~/ 3) * 100.0, 100, 100),
      Paint()..color = colors[i],
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(300, 300);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<MemoryImage> _pumpScreen(
  WidgetTester tester,
  List<PuzzleCardViewModel> cards,
) async {
  tester.view.physicalSize = const Size(800, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final testImage = (await tester.runAsync(_testImage))!;
  await tester.pumpWidget(
    MaterialApp(
      home: PuzzleSelectScreen(
        themeId: 'animals',
        displayName: 'Animals',
        provider: _FakeProvider(cards),
        onPuzzleSelected: (_) {},
        imageFor: (_) => testImage,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return testImage;
}

void main() {
  testWidgets(
    'WID-MP-01 masterpiece cards show the pill and the pinned semantics labels',
    (tester) async {
      await _pumpScreen(tester, _mixedCards());

      // One pill per masterpiece card; the ordinary
      // card has none.
      expect(find.text('Masterpiece'), findsNWidgets(3));
      expect(
        find.bySemanticsLabel('Puzzle 1, Alpha, masterpiece'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 2, Beta, masterpiece, locked'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 3, Gamma, masterpiece, solved'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Puzzle 4, Delta'), findsOneWidget);
    },
  );

  testWidgets('WID-MP-02 ordinary cards render no pill and no suffix', (
    tester,
  ) async {
    await _pumpScreen(tester, [
      _card('animals_1_01', 'Alpha', 1),
      _card('animals_1_02', 'Beta', 2, locked: true),
    ]);

    expect(find.text('Masterpiece'), findsNothing);
    expect(find.bySemanticsLabel('Puzzle 1, Alpha'), findsOneWidget);
    expect(find.bySemanticsLabel('Puzzle 2, Beta, locked'), findsOneWidget);
  });

  testWidgets('GLD-MP-01 golden: puzzle select with a masterpiece card', (
    tester,
  ) async {
    final image = await _pumpScreen(tester, _mixedCards());
    // Precache so the thumbnails are decoded before
    // the capture; an undecoded image goldens blank.
    await tester.runAsync(
      () =>
          precacheImage(image, tester.element(find.byType(PuzzleSelectScreen))),
    );
    await tester.pumpAndSettle();
    if (Platform.isLinux) {
      await expectLater(
        find.byType(PuzzleSelectScreen),
        matchesGoldenFile('../../goldens/puzzle_select_masterpiece.png'),
      );
    }
  });
}
