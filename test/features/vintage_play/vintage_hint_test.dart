// Widget tests of what a hint shows on the vintage play
// screen: PLAY-1 §2.12, the part the player sees. The
// first piece of the tray's order that is not on the
// board lights up in the tray, its home cell lights up
// on the board, both for 1.6 s, and the tray brings
// the piece into view. (Rule 4 of the review's list on
// issue #2, comment 7964385732.)
//
// James chose this on 23 Dec 2026 ("Ok e", to the
// question whether to light both the piece and the
// cell for 1.6 s as PLAY-1 says). Not covered here,
// because it is not built here: PLAY-1 also wants the
// number of hints used to be saved with the game. That
// needs a new column in the save, which PR #196 adds;
// on this screen a game that is left and continued has
// three hints again. That is listed for Paul, not
// pinned by a test.
//
// The counting rules of a hint (three a game; a press
// that can show nothing uses nothing up) are in
// vintage_bugfix_test.dart, VBUG-01.
//
// Written for PR #205 by the session that wrote the
// screen. The Generator must not edit, skip or loosen
// these tests.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import 'vintage_test_harness.dart';

const _hint = ValueKey<String>('vintage-hint-button');
const _devices = <Device>[barsLandscape, barsPortrait];

/// Whether [colour] is drawn anywhere in [rect] right
/// now (every whole pixel is looked at).
Future<bool> _shows(WidgetTester tester, Rect rect, Color colour) async {
  final points = <Offset>[
    for (var y = rect.top.ceilToDouble(); y < rect.bottom; y++)
      for (var x = rect.left.ceilToDouble(); x < rect.right; x++) Offset(x, y),
  ];
  bool near(double a, double b) => (a - b).abs() * 255 <= 10;
  final seen = await coloursAt(tester, points);
  return seen.any(
    (c) => near(c.r, colour.r) && near(c.g, colour.g) && near(c.b, colour.b),
  );
}

/// Where the tray piece in slot [index] is drawn, tabs
/// and outline included, as far as the tray shows it.
Rect _pieceArea(WidgetTester tester, int index) {
  final layout = liveLayout(tester);
  return slotNow(
    tester,
    index,
  ).inflate(layout.pieceCore * 0.3).intersect(layout.wellRect);
}

Rect _cellArea(VintageLayout layout, CellPos cell) =>
    cellRect(layout, cell).inflate(layout.cell * 0.3);

void main() {
  setUpAll(loadTestPicture);

  group('VHT-01 a hint lights the piece and its home cell for 1.6 s', () {
    test('VHT-01 the time is 1.6 s', () {
      expect(VintagePlayScreen.hintLit, const Duration(milliseconds: 1600));
    });

    for (final device in _devices) {
      testWidgets('VHT-01 ${device.name}: both light at once, are counted at '
          'once, and go out together after 1.6 s', (tester) async {
        await pumpVintage(tester, device: device, grid: 4);
        expect(trayPainter(tester).hintPieceId, isNull);
        expect(boardPainter(tester).hintCell, isNull);
        final first = trayOf(tester).first;
        final home = boardOf(tester).homeOf(first);
        await tester.tap(find.byKey(_hint));
        await tester.pump();
        expect(trayPainter(tester).hintPieceId, first);
        expect(boardPainter(tester).hintCell, home);
        expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
        // Still lit just before 1.6 s.
        await tester.pump(const Duration(milliseconds: 1550));
        expect(trayPainter(tester).hintPieceId, first);
        expect(boardPainter(tester).hintCell, home);
        // Out just after.
        await tester.pump(const Duration(milliseconds: 100));
        expect(trayPainter(tester).hintPieceId, isNull);
        expect(boardPainter(tester).hintCell, isNull);
        // Nothing was moved or chosen by it.
        expect(boardOf(tester).placedCount, 0);
        expect(trayPainter(tester).selectedPieceId, isNull);
        expect(trayOf(tester).first, first);
      });

      testWidgets('VHT-01 ${device.name}: the hint colour really shows on the '
          'piece in the tray and on its cell, and only while lit', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, grid: 4);
        final layout = liveLayout(tester);
        final first = trayOf(tester).first;
        final home = boardOf(tester).homeOf(first);
        const yellow = PaperFoxTokens.hintInner;
        expect(await _shows(tester, _pieceArea(tester, 0), yellow), isFalse);
        expect(await _shows(tester, _cellArea(layout, home), yellow), isFalse);
        await tester.tap(find.byKey(_hint));
        await tester.pump();
        expect(await _shows(tester, _pieceArea(tester, 0), yellow), isTrue);
        expect(await _shows(tester, _cellArea(layout, home), yellow), isTrue);
        // The piece next to it is not lit.
        expect(await _shows(tester, slotNow(tester, 1), yellow), isFalse);
        await tester.pump(const Duration(milliseconds: 1700));
        expect(await _shows(tester, _pieceArea(tester, 0), yellow), isFalse);
        expect(await _shows(tester, _cellArea(layout, home), yellow), isFalse);
      });
    }
  });

  group('VHT-02 the tray brings the hinted piece into view', () {
    for (final device in _devices) {
      testWidgets('VHT-02 ${device.name}: from a tray scrolled away, the hint '
          'scrolls back to the piece', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final first = trayOf(tester).first;
        // Scroll well away, slowly, and let go at rest.
        final step = layout.landscape
            ? const Offset(0, -100)
            : const Offset(-100, 0);
        final scroll = await tester.startGesture(slotNow(tester, 1).center);
        await scroll.moveBy(step * 0.15);
        await scroll.moveBy(step * 1.85);
        await tester.pump(const Duration(milliseconds: 300));
        await scroll.up(timeStamp: const Duration(seconds: 2));
        await frames(tester, 300);
        expect(trayPainter(tester).trayScroll, closeTo(200, 0.01));
        expect(
          layout.wellRect.contains(slotNow(tester, 0).center),
          isFalse,
          reason: 'the first piece is out of sight',
        );
        await tester.tap(find.byKey(_hint));
        await frames(tester, 400);
        expect(trayPainter(tester).hintPieceId, first);
        expect(trayPainter(tester).trayScroll, 0);
        final slot = slotNow(tester, 0);
        expect(layout.wellRect.contains(slot.topLeft), isTrue);
        expect(layout.wellRect.contains(slot.bottomRight), isTrue);
        expect(
          await _shows(tester, _pieceArea(tester, 0), PaperFoxTokens.hintInner),
          isTrue,
        );
        await tester.pump(const Duration(milliseconds: 1700));
      });
    }

    testWidgets('VHT-02 with reduced motion the tray is there at once', (
      tester,
    ) async {
      await pumpVintage(
        tester,
        device: barsPortrait,
        grid: 6,
        reduceMotion: true,
      );
      final scroll = await tester.startGesture(slotNow(tester, 1).center);
      await scroll.moveBy(const Offset(-15, 0));
      await scroll.moveBy(const Offset(-185, 0));
      await scroll.up();
      await tester.pump();
      expect(trayPainter(tester).trayScroll, closeTo(200, 0.01));
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(trayPainter(tester).trayScroll, 0);
      expect(trayPainter(tester).hintPieceId, trayOf(tester).first);
      await tester.pump(const Duration(milliseconds: 1700));
    });
  });

  group('VHT-03 which piece a hint is for', () {
    testWidgets('VHT-03 the first piece of the tray that is not on the board, '
        'wherever the others were put', (tester) async {
      await pumpVintage(tester, device: barsLandscape, grid: 4);
      // The first piece goes to a wrong cell: it is on
      // the board, so the hint is for the next one.
      final wrongly = trayOf(tester).first;
      await tapPlace(tester, 0, wrongFreeCell(boardOf(tester), wrongly));
      expect(boardOf(tester).isPlaced(wrongly), isTrue);
      var next = trayOf(tester).first;
      expect(next, isNot(wrongly));
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(trayPainter(tester).hintPieceId, next);
      expect(boardPainter(tester).hintCell, boardOf(tester).homeOf(next));
      await tester.pump(const Duration(milliseconds: 1700));
      // That one goes home; the next hint moves on.
      await tapPlace(tester, 0, boardOf(tester).homeOf(next));
      next = trayOf(tester).first;
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(trayPainter(tester).hintPieceId, next);
      expect(boardPainter(tester).hintCell, boardOf(tester).homeOf(next));
      expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
    });

    testWidgets('VHT-03 the lit piece can be put down while it is lit; the '
        'light goes out on time and nothing is counted twice', (tester) async {
      await pumpVintage(tester, device: barsPortrait, grid: 4);
      final first = trayOf(tester).first;
      final home = boardOf(tester).homeOf(first);
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tapPlace(tester, 0, home);
      expect(boardOf(tester).positionOf(first), home);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      // It is no longer in the tray, so no tray piece is
      // drawn lit.
      expect(trayOf(tester), isNot(contains(first)));
      await tester.pump(const Duration(milliseconds: 1300));
      expect(trayPainter(tester).hintPieceId, isNull);
      expect(boardPainter(tester).hintCell, isNull);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    });

    testWidgets('VHT-03 finishing the puzzle puts the light out', (
      tester,
    ) async {
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        onSolved: solved.add,
      );
      final last = trayOf(tester).single;
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(trayPainter(tester).hintPieceId, last);
      await tapPlace(tester, 0, boardOf(tester).homeOf(last));
      expect(solved, hasLength(1));
      expect(boardPainter(tester).hintCell, isNull);
      expect(trayPainterOrNull(tester)?.hintPieceId, isNull);
      await settleFinish(tester);
    });

    testWidgets('VHT-03 a new game starts with no light and three hints', (
      tester,
    ) async {
      await pumpVintage(tester, device: barsLandscape);
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(trayPainter(tester).hintPieceId, isNotNull);
      await tester.tap(find.byKey(const ValueKey('vintage-restart-button')));
      await frames(tester, 400);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-play-again')));
      await frames(tester, 300);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-restart-yes')));
      await frames(tester, 600);
      expect(trayPainter(tester).hintPieceId, isNull);
      expect(boardPainter(tester).hintCell, isNull);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
      expect(trayPainter(tester).hintPieceId, isNull);
    });
  });
}
