// Contract SOUND-1 §4.2 Nhóm 1 tests — the P1
// hook at _resolvePlacement (§2.3.1): exactly one
// playPlace per player drop that lands any piece
// home (Paul's Q7), silence for every other drop.
// The screen is driven exactly like the locked
// S1-04 suite drives it (same geometry helpers,
// same seeded tray), with a FakeSoundService
// recording at the app surface.
// Written and hash-locked BEFORE the feat exists
// (stacked-PR process): on the test branch the
// screen ignores the service, so the cases that
// pin a P1 command are RED by design; the silence
// cases (T1-03/T1-04) already hold and guard the
// feat. The Generator must not edit, skip, or
// loosen these tests.
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/engine/jigsaw/tray_order.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import '../../services/fake_sound_service.dart';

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

double _boardSide(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio - 32;

double _cell(WidgetTester tester) => _boardSide(tester) / 3;

Offset _cellCenter(WidgetTester tester, int row, int col) {
  final cell = _cell(tester);
  return Offset(16 + cell * (col + 0.5), 56 + cell * (row + 0.5));
}

double _trayScroll = 0;

double _trayCenterY(WidgetTester tester) => 56 + _boardSide(tester) + 8 + 56;

Offset _slotCenter(WidgetTester tester, int slot) {
  final cell = _cell(tester);
  return Offset(16 + cell * (slot + 0.5) - _trayScroll, _trayCenterY(tester));
}

Future<void> _scrollTrayTo(WidgetTester tester, int slot) async {
  final cell = _cell(tester);
  final contentCenter = 16 + cell * (slot + 0.5);
  final maxScroll = cell * 9 - _boardSide(tester);
  final desired = contentCenter - (16 + _boardSide(tester) / 2);
  final target = desired.clamp(0.0, maxScroll);
  final delta = target - _trayScroll;
  if (delta == 0) return;
  final gesture = await tester.startGesture(
    Offset(16 + _boardSide(tester) / 2, _trayCenterY(tester)),
  );
  await gesture.moveBy(Offset(-delta, 0));
  await tester.pump();
  await gesture.up();
  await tester.pump();
  _trayScroll = target;
}

/// Long-press drag out of the tray (the S1-04 §9
/// gesture), exactly as the locked suite does it.
Future<void> _dragFromTray(WidgetTester tester, int slot, Offset to) async {
  await _scrollTrayTo(tester, slot);
  final gesture = await tester.startGesture(_slotCenter(tester, slot));
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

/// Direct drag of a piece already on the board.
Future<void> _dragOnBoard(WidgetTester tester, Offset from, Offset to) async {
  final gesture = await tester.startGesture(from);
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

/// A pure tap: down + up at the same point (the
/// S2-02 tap path — select, then place).
Future<void> _tapAt(WidgetTester tester, Offset pos) async {
  await tester.tapAt(pos);
  await tester.pump();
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

Future<void> _pumpPlay(
  WidgetTester tester,
  FakeSoundService sound, {
  void Function(Duration)? onCompleted,
}) async {
  _trayScroll = 0;
  final image = await tester.runAsync(_testImage);
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _asset,
        image: image!,
        rng: Random(42),
        gridSize: 3,
        onCompleted: onCompleted,
        soundService: sound,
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

List<int> _seededOrder() =>
    TrayOrder.shuffled(pieceCount: 9, rng: Random(42)).order;

/// Drags tray piece [pieceId] onto its home cell.
Future<void> _placeHome(
  WidgetTester tester,
  int pieceId,
  List<int> order,
) async {
  final home = _painter(tester).board.homeOf(pieceId);
  await _dragFromTray(
    tester,
    order.indexOf(pieceId),
    _cellCenter(tester, home.row, home.col),
  );
}

void main() {
  testWidgets('SOUND-T1-01 a drag-drop home lands exactly one P1', (
    tester,
  ) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _seededOrder();
    final piece = order.first;

    await _placeHome(tester, piece, order);

    expect(_painter(tester).board.isHome(piece), isTrue);
    expect(sound.playPlaceCount, 1);
    expect(sound.playCompletionCalls, isEmpty);
  });

  testWidgets('SOUND-T1-02 a tap-place home lands exactly one P1', (
    tester,
  ) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _seededOrder();
    final piece = order.first;
    final home = _painter(tester).board.homeOf(piece);

    // Select by tapping the tray slot, then tap
    // the home cell (the S2-02 tap path).
    final slot = order.indexOf(piece);
    await _scrollTrayTo(tester, slot);
    await _tapAt(tester, _slotCenter(tester, slot));
    await _tapAt(tester, _cellCenter(tester, home.row, home.col));

    expect(_painter(tester).board.isHome(piece), isTrue);
    expect(sound.playPlaceCount, 1);
  });

  testWidgets('SOUND-T1-03 a drop on the wrong cell is silent', (tester) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _seededOrder();
    final piece = order.first;
    final home = _painter(tester).board.homeOf(piece);
    final wrongRow = (home.row + 1) % 3;

    await _dragFromTray(
      tester,
      order.indexOf(piece),
      _cellCenter(tester, wrongRow, home.col),
    );

    final board = _painter(tester).board;
    expect(board.positionOf(piece), CellPos(wrongRow, home.col));
    expect(board.isHome(piece), isFalse);
    expect(sound.playPlaceCount, 0);
    expect(sound.totalCalls, 0);
  });

  testWidgets('SOUND-T1-04 a missed drop and an unplace are both silent', (
    tester,
  ) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _seededOrder();
    final piece = order.first;
    final home = _painter(tester).board.homeOf(piece);
    final wrongRow = (home.row + 1) % 3;

    // Miss: far outside the snap tolerance, the
    // piece returns to the tray.
    await _dragFromTray(tester, order.indexOf(piece), const Offset(17, 57));
    expect(_painter(tester).board.isPlaced(piece), isFalse);
    expect(sound.playPlaceCount, 0);

    // Place it on a wrong cell (still silent),
    // then drag it back onto the tray: the
    // UnplacePiece path is silent too.
    await _dragFromTray(
      tester,
      order.indexOf(piece),
      _cellCenter(tester, wrongRow, home.col),
    );
    expect(_painter(tester).board.isPlaced(piece), isTrue);
    await _dragOnBoard(
      tester,
      _cellCenter(tester, wrongRow, home.col),
      Offset(16 + _boardSide(tester) / 2, _trayCenterY(tester)),
    );
    expect(_painter(tester).board.isPlaced(piece), isFalse);
    expect(sound.playPlaceCount, 0);
    expect(sound.totalCalls, 0);
  });

  testWidgets(
    'SOUND-T1-05 a swap that lands only the displaced piece home lands one P1',
    (tester) async {
      _useEmulatorSurface(tester);
      final sound = FakeSoundService();
      await _pumpPlay(tester, sound);
      final board = _painter(tester).board;
      // Piece 0's home is (0,0); piece 1's home is
      // (0,1) — homes follow the piece id.
      const occupant = 0;
      const dropped = 1;
      final occupantHome = board.homeOf(occupant);
      final droppedHome = board.homeOf(dropped);
      expect(occupantHome, const CellPos(0, 0));
      expect(droppedHome, const CellPos(0, 1));

      // Setup, both placements wrong (hence
      // silent): the occupant sits on (2,2); the
      // dropped piece sits on the occupant's home.
      final order = _seededOrder();
      await _dragFromTray(
        tester,
        order.indexOf(occupant),
        _cellCenter(tester, 2, 2),
      );
      await _dragFromTray(
        tester,
        order.indexOf(dropped),
        _cellCenter(tester, occupantHome.row, occupantHome.col),
      );
      expect(sound.playPlaceCount, 0);

      // The swap: drag the dropped piece from the
      // occupant's home onto the occupant's cell.
      // The dropped piece does NOT land home; the
      // displaced occupant lands on its own home.
      await _dragOnBoard(
        tester,
        _cellCenter(tester, occupantHome.row, occupantHome.col),
        _cellCenter(tester, 2, 2),
      );

      final after = _painter(tester).board;
      expect(after.isHome(occupant), isTrue);
      expect(after.isHome(dropped), isFalse);
      expect(sound.playPlaceCount, 1);
    },
  );

  testWidgets(
    'SOUND-T1-06 a swap landing both pieces home still lands exactly one P1',
    (tester) async {
      _useEmulatorSurface(tester);
      final sound = FakeSoundService();
      await _pumpPlay(tester, sound);
      final board = _painter(tester).board;
      const occupant = 0;
      const dropped = 1;
      final occupantHome = board.homeOf(occupant);
      final droppedHome = board.homeOf(dropped);

      // Setup, both wrong (silent): the occupant
      // sits on the dropped piece's home; the
      // dropped piece sits on the occupant's home.
      final order = _seededOrder();
      await _dragFromTray(
        tester,
        order.indexOf(occupant),
        _cellCenter(tester, droppedHome.row, droppedHome.col),
      );
      await _dragFromTray(
        tester,
        order.indexOf(dropped),
        _cellCenter(tester, occupantHome.row, occupantHome.col),
      );
      expect(sound.playPlaceCount, 0);

      // The swap: the dropped piece goes home AND
      // the displaced occupant goes home — Paul's
      // Q7: still exactly one P1 for the drop.
      await _dragOnBoard(
        tester,
        _cellCenter(tester, occupantHome.row, occupantHome.col),
        _cellCenter(tester, droppedHome.row, droppedHome.col),
      );

      final after = _painter(tester).board;
      expect(after.isHome(occupant), isTrue);
      expect(after.isHome(dropped), isTrue);
      expect(sound.playPlaceCount, 1);
    },
  );

  testWidgets(
    'SOUND-T1-07 the completing placement keeps the P1 rule and fires completion once, with no chime at the play layer',
    (tester) async {
      _useEmulatorSurface(tester);
      final sound = FakeSoundService();
      var completions = 0;
      await _pumpPlay(tester, sound, onCompleted: (_) => completions++);
      final order = _seededOrder();

      for (final piece in order.take(8)) {
        await _placeHome(tester, piece, order);
      }
      expect(sound.playPlaceCount, 8);
      expect(completions, 0);

      await _placeHome(tester, order.last, order);
      expect(_painter(tester).board.placedCount, 9);
      expect(sound.playPlaceCount, 9);
      expect(completions, 1);
      // The chime belongs to the completion
      // screen (§2.3.2), never to the play screen.
      expect(sound.playCompletionCalls, isEmpty);
    },
  );
}
