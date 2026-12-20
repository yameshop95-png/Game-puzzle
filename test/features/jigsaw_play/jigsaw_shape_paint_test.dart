// Contract S3-08 §8 — WID-JP-42..44 widget tests for the
// shaped-piece painter window. This file is separate from
// jigsaw_play_test.dart on purpose (contract S3-08 §7: the
// locked widget tests are not modified by this step).
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/tray_order.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_shape.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import '../../helpers/play1_widget_helper.dart';

const PuzzleAsset _asset = PuzzleAsset(
  id: 'animals_1_01',
  theme: 'animals',
  level: 1,
  title: 'Red Fox',
  textEn: 'A red fox sits in the grass.',
  playPath: 'packs/animals/1/animals_1_01/play.webp',
  thumbPath: 'packs/animals/1/animals_1_01/thumb.webp',
  creator: 'John James Audubon',
  institution: 'Smithsonian Institution',
);

void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// A deterministic 3x3 image generated in memory, exactly
/// like jigsaw_play_test.dart (contract S1-04 §2).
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

/// A valid 1x1 PNG (PLAY-1 section 2.13(A)(2)): it
/// decodes, but no 3x3 body rect holds a pixel centre,
/// so a fresh deal takes the seeded shuffled fallback
/// (sections 2.7, 2.13(A)(5)).
Future<MemoryImage> _onePixelImage() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()..color = Colors.teal,
  );
  final image = await recorder.endRecording().toImage(1, 1);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<void> _pumpPlayGrid(
  WidgetTester tester, {
  int gridSize = 3,
}) async {
  final image = await tester.runAsync(_testImage);
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _asset,
        image: image!,
        rng: Random(42),
        gridSize: gridSize,
      ),
    ),
  );
  await tester.runAsync(() async {
    await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
  });
  await tester.pump();
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

void main() {
  group('WID-JP shaped painter window (S3-08)', () {
    testWidgets('WID-JP-42 painter exposes the derived shape map',
        (tester) async {
      _useEmulatorSurface(tester);
      await _pumpPlayGrid(tester);
      final painter = _painter(tester);
      final expected = PieceShapeMap.forPuzzle(_asset.id, 3);
      expect(painter.pieceShapes, expected);
      expect(painter.shapeSeed, expected.seed);
      for (var i = 0; i < 9; i++) {
        expect(painter.pieceShapes.shapeFor(i), expected.shapeFor(i),
            reason: 'piece $i');
      }
    });

    testWidgets(
        'WID-JP-43 two independent screens at grid 3 and 6 '
        'expose their own maps', (tester) async {
      _useEmulatorSurface(tester);
      await _pumpPlayGrid(tester, gridSize: 3);
      final mapAt3 = _painter(tester).pieceShapes;
      expect(mapAt3, PieceShapeMap.forPuzzle(_asset.id, 3));

      // Unmount fully so the second screen gets a fresh
      // State — two independent screens, not one updated
      // in place (the screen builds its board and shape
      // map once, in initState).
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump();

      await _pumpPlayGrid(tester, gridSize: 6);
      final mapAt6 = _painter(tester).pieceShapes;
      expect(mapAt6, PieceShapeMap.forPuzzle(_asset.id, 6));
      expect(mapAt6, isNot(mapAt3));
    });

    testWidgets(
        'WID-JP-44 shape derivation leaves the tray order '
        'exactly as the seeded rng alone produces it',
        (tester) async {
      // PLAY-1 sections 2.7 and 2.13(A)(4)-(5): a
      // decoded painting is dealt by colour and reads
      // no rng, so the S3-08 section 3.1 proof runs on
      // the one path that still reads widget.rng -- the
      // seeded shuffled fallback. A valid 1x1 image
      // decodes, but no 3x3 body holds a pixel centre,
      // so the fresh deal takes that fallback.
      _useEmulatorSurface(tester);
      final image = await tester.runAsync(_onePixelImage);
      await tester.pumpWidget(
        MaterialApp(
          home: JigsawPlayScreen(
            asset: _asset,
            image: image!,
            rng: Random(42),
          ),
        ),
      );
      await tester.runAsync(() async {
        await precacheImage(
            image, tester.element(find.byType(JigsawPlayScreen)));
      });
      await tester.pump();
      await waitPlay1Dealt(tester, pieceCount: 9);
      final painter = _painter(tester);
      final expectedOrder =
          TrayOrder.shuffled(pieceCount: 9, rng: Random(42)).order;
      expect(painter.trayOrder.order, expectedOrder);
    });
  });
}
