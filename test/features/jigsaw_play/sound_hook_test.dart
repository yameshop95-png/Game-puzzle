// PLAY-1 section 2.13(C) migration (review-approved
// list + plan 19/12/2026): per-file strip geometry,
// long-press grab and the seeded fresh deal are gone.
// Real semantics rects, the real M scroll buttons and
// inverse L48 come from the shared PLAY-1 helper; the
// fresh colour order is read from the live painter.
// Every sound/haptic/position/completion assertion is
// unchanged. Scroll buttons are silent by contract
// (SOUND-1: exactly one playPlace call site, at the
// placement hook; section 2.12 gives the buttons no
// sound or haptic), so button reveals cannot pollute
// the counts. RED by design on the pre-PLAY-1 screen
// where a case needs the M buttons or the new grab.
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
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import '../../services/fake_sound_service.dart';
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

Map<(int, int), Rect> _cells = {};

SemanticsHandle? _semantics;

/// Disposed inside the test body: the framework
/// verifies handles before tearDowns run.
void _endSemantics() {
  _semantics?.dispose();
  _semantics = null;
}

Rect _cellRect(int row, int col) => _cells[(row, col)]!;

Offset _centre(int row, int col) => _cellRect(row, col).center;

List<int> _order(WidgetTester tester) => _painter(tester).trayOrder.order;

/// Semantics on, fresh deal waited out, real cell rects
/// captured on the empty board (it does not move).
Future<void> _afterDeal(WidgetTester tester) async {
  _semantics ??= tester.ensureSemantics();
  await tester.pump();
  await waitPlay1Dealt(tester);
  _cells = captureCellRects(tester, 3);
}

Future<void> _dragFromTray(WidgetTester tester, int pieceId, Offset to) =>
    dragTrayPieceToCentre(tester, pieceId, to);

Future<void> _dragOnBoard(
  WidgetTester tester,
  int pieceId,
  Rect cellRect,
  Offset to,
) => dragBoardPieceToCentre(tester, pieceId, cellRect, to);

/// A miss under PLAY-1: every point on the board (plus
/// its 12 dp snap expansion, section 2.12) snaps into
/// a cell, so "outside tolerance" only means outside
/// board+12 -- here, derived from the real top-row
/// rect, 40 dp above the board.
///
/// PR-test pin: 40 dp (> the 12 dp expansion, with
/// room for any board frame). If the feat's real
/// layout fails the precondition below, the case is
/// stopped and a ruling requested -- the offset is
/// never tuned and the point never moved into the
/// board-tray gap.
Offset _missPoint(WidgetTester tester) {
  final r = _cellRect(0, 1);
  final above = Offset(r.center.dx, r.top - 40);
  expect(
    above.dy,
    greaterThan(play1BodyRect(tester).top),
    reason: 'miss point inside the body, above board+12',
  );
  return above;
}

/// Real rect of a tray piece still in the strip, the
/// anchor for an unplace drop.
Future<Rect> _trayAnchor(WidgetTester tester, int except) => revealTrayPiece(
  tester,
  _order(
    tester,
  ).firstWhere((id) => id != except && !_painter(tester).board.isPlaced(id)),
);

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
  final image = await tester.runAsync(_testImage);
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _asset,
        image: image!,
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
  await _afterDeal(tester);
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

/// Drags tray piece [pieceId] onto its home cell.
Future<void> _placeHome(WidgetTester tester, int pieceId) async {
  final home = _painter(tester).board.homeOf(pieceId);
  await _dragFromTray(tester, pieceId, _centre(home.row, home.col));
}

void main() {
  testWidgets('SOUND-T1-01 a drag-drop home lands exactly one P1', (
    tester,
  ) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _order(tester);
    final piece = order.first;

    await _placeHome(tester, piece);

    expect(_painter(tester).board.isHome(piece), isTrue);
    expect(sound.playPlaceCount, 1);
    expect(sound.playCompletionCalls, isEmpty);
    _endSemantics();
  });

  testWidgets('SOUND-T1-02 a tap-place home lands exactly one P1', (
    tester,
  ) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _order(tester);
    final piece = order.first;
    final home = _painter(tester).board.homeOf(piece);

    // Select by tapping the tray slot, then tap
    // the home cell (the S2-02 tap path).
    await _tapAt(tester, (await revealTrayPiece(tester, piece)).center);
    await _tapAt(tester, _centre(home.row, home.col));

    expect(_painter(tester).board.isHome(piece), isTrue);
    expect(sound.playPlaceCount, 1);
    _endSemantics();
  });

  testWidgets('SOUND-T1-03 a drop on the wrong cell is silent', (tester) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _order(tester);
    final piece = order.first;
    final home = _painter(tester).board.homeOf(piece);
    final wrongRow = (home.row + 1) % 3;

    await _dragFromTray(tester, piece, _centre(wrongRow, home.col));

    final board = _painter(tester).board;
    expect(board.positionOf(piece), CellPos(wrongRow, home.col));
    expect(board.isHome(piece), isFalse);
    expect(sound.playPlaceCount, 0);
    expect(sound.totalCalls, 0);
    _endSemantics();
  });

  testWidgets('SOUND-T1-04 a missed drop and an unplace are both silent', (
    tester,
  ) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpPlay(tester, sound);
    final order = _order(tester);
    final piece = order.first;
    final home = _painter(tester).board.homeOf(piece);
    final wrongRow = (home.row + 1) % 3;

    // Miss: far outside the snap tolerance, the
    // piece returns to the tray.
    await _dragFromTray(tester, piece, _missPoint(tester));
    expect(_painter(tester).board.isPlaced(piece), isFalse);
    expect(sound.playPlaceCount, 0);

    // Place it on a wrong cell (still silent),
    // then drag it back onto the tray: the
    // UnplacePiece path is silent too.
    await _dragFromTray(tester, piece, _centre(wrongRow, home.col));
    expect(_painter(tester).board.isPlaced(piece), isTrue);
    final anchor = await _trayAnchor(tester, piece);
    await _dragOnBoard(
      tester,
      piece,
      _cellRect(wrongRow, home.col),
      anchor.center,
    );
    expect(_painter(tester).board.isPlaced(piece), isFalse);
    expect(sound.playPlaceCount, 0);
    expect(sound.totalCalls, 0);
    _endSemantics();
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
      await _dragFromTray(tester, occupant, _centre(2, 2));
      await _dragFromTray(
        tester,
        dropped,
        _centre(occupantHome.row, occupantHome.col),
      );
      expect(sound.playPlaceCount, 0);

      // The swap: drag the dropped piece from the
      // occupant's home onto the occupant's cell.
      // The dropped piece does NOT land home; the
      // displaced occupant lands on its own home.
      await _dragOnBoard(
        tester,
        dropped,
        _cellRect(occupantHome.row, occupantHome.col),
        _centre(2, 2),
      );

      final after = _painter(tester).board;
      expect(after.isHome(occupant), isTrue);
      expect(after.isHome(dropped), isFalse);
      expect(sound.playPlaceCount, 1);
      _endSemantics();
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
      await _dragFromTray(
        tester,
        occupant,
        _centre(droppedHome.row, droppedHome.col),
      );
      await _dragFromTray(
        tester,
        dropped,
        _centre(occupantHome.row, occupantHome.col),
      );
      expect(sound.playPlaceCount, 0);

      // The swap: the dropped piece goes home AND
      // the displaced occupant goes home — Paul's
      // Q7: still exactly one P1 for the drop.
      await _dragOnBoard(
        tester,
        dropped,
        _cellRect(occupantHome.row, occupantHome.col),
        _centre(droppedHome.row, droppedHome.col),
      );

      final after = _painter(tester).board;
      expect(after.isHome(occupant), isTrue);
      expect(after.isHome(dropped), isTrue);
      expect(sound.playPlaceCount, 1);
      _endSemantics();
    },
  );

  testWidgets(
    'SOUND-T1-07 the completing placement keeps the P1 rule and fires completion once, with no chime at the play layer',
    (tester) async {
      _useEmulatorSurface(tester);
      final sound = FakeSoundService();
      var completions = 0;
      await _pumpPlay(tester, sound, onCompleted: (_) => completions++);
      final order = _order(tester);

      for (final piece in order.take(8)) {
        await _placeHome(tester, piece);
      }
      expect(sound.playPlaceCount, 8);
      expect(completions, 0);

      await _placeHome(tester, order.last);
      expect(_painter(tester).board.placedCount, 9);
      expect(sound.playPlaceCount, 9);
      expect(completions, 1);
      // The chime belongs to the completion
      // screen (§2.3.2), never to the play screen.
      expect(sound.playCompletionCalls, isEmpty);
      _endSemantics();
    },
  );
}
