// Regression tests for the bugs the review of PR #205
// found in the vintage play screen (issue #2, comment
// 7964270312, read from the code at head 5a434668).
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"). One group per bug fixed,
// numbered as in the review: VBUG-01, 02, 03, 04, 05,
// 06, 08 and 10. The Generator must not edit, skip or
// loosen these tests.
//
// Bugs 7 and 9 of the review are choices about how the
// screen should feel (a tap that stops a gliding tray;
// how much of the tray the arrows may take). James
// chose on 23 Dec 2026 ("Ok e", to the question whether
// to do both the first way): a tap that catches the
// gliding tray only stops it, and the arrows take taps
// only, so that a drag that starts on an arrow band
// reaches the tray under it. Their tests are in
// vintage_arrows_glide_test.dart (VBUG-07, VBUG-09).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_story_panel.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';

import 'vintage_test_harness.dart';

const _hint = ValueKey<String>('vintage-hint-button');
const _preview = ValueKey<String>('vintage-preview-button');

/// The top bar's Restart button: it opens the small
/// box ("Start this puzzle again?", "Keep playing",
/// "Restart", "Settings") that took the
/// menu's place on 23/12.
const _menu = ValueKey<String>('vintage-restart-button');
const _skip = 'Skip \u203A';

Finder _timeLine() => find.bySemanticsLabel(RegExp(r'^Time played '));

void main() {
  setUpAll(loadTestPicture);

  group('VBUG-01 a hint that can show nothing uses nothing up', () {
    testWidgets('VBUG-01 while the last hint is still lit', (tester) async {
      await pumpVintage(tester, device: barsLandscape);
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      final lit = boardPainter(tester).hintCell;
      expect(lit, isNotNull);
      // Again and again while it is lit.
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.byKey(_hint));
        await tester.pump();
        expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
        expect(boardPainter(tester).hintCell, lit);
      }
      // Once it has gone out (1.6 s after it lit) the
      // next press counts.
      await tester.pump(const Duration(milliseconds: 800));
      expect(boardPainter(tester).hintCell, isNull);
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
    });

    testWidgets('VBUG-01 while a piece is in the air', (tester) async {
      await pumpVintage(tester, device: barsLandscape);
      final gesture = await liftFromTray(tester, 0);
      expect(trayPainter(tester).dragPieceId, isNotNull);
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(boardPainter(tester).hintCell, isNull);
      expect(trayPainter(tester).dragPieceId, isNotNull, reason: 'still held');
      await gesture.cancel();
      await tester.pump();
      // With the piece down again the hint works.
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
    });

    testWidgets('VBUG-01 while Preview is held', (tester) async {
      await pumpVintage(tester, device: barsPortrait);
      final hold = await tester.startGesture(
        tester.getCenter(find.byKey(_preview)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byKey(const ValueKey('vintage-preview-overlay')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(boardPainter(tester).hintCell, isNull);
      await hold.up();
      await tester.pump();
      expect(
        find.byKey(const ValueKey('vintage-preview-overlay')),
        findsNothing,
      );
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1700));
    });

    testWidgets('VBUG-01 three real hints are still three, and the fourth '
        'press does nothing', (tester) async {
      await pumpVintage(tester, device: barsPortrait, grid: 4);
      for (var left = 2; left >= 0; left--) {
        final first = trayOf(tester).first;
        await tester.tap(find.byKey(_hint));
        await tester.pump();
        expect(boardPainter(tester).hintCell, boardOf(tester).homeOf(first));
        expect(find.bySemanticsLabel('Hint, $left left'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1700));
        expect(boardPainter(tester).hintCell, isNull);
      }
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      expect(boardPainter(tester).hintCell, isNull);
      expect(find.bySemanticsLabel('Hint, 0 left'), findsOneWidget);
    });
  });

  group('VBUG-02 the display is kept awake for the game, not the story', () {
    testWidgets('VBUG-02 the shell is told when the game ends and when a '
        'new one starts', (tester) async {
      final playing = <bool>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        onPlayingChanged: playing.add,
      );
      expect(playing, isEmpty);
      await placeFirstHome(tester);
      expect(playing, <bool>[false], reason: 'the last piece');
      await settleFinish(tester);
      await skipToButtons(tester);
      expect(playing, <bool>[false], reason: 'reading changes nothing');
      await tester.tap(find.text('Play again'));
      await frames(tester, 500);
      expect(playing, <bool>[false, true]);
      // A restart in the middle of a game: the game
      // never stopped.
      await placeFirstHome(tester);
      await tester.tap(find.byKey(_menu));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-restart-yes')));
      await frames(tester, 500);
      expect(playing, <bool>[false, true]);
      await solveByTaps(tester);
      expect(playing, <bool>[false, true, false]);
    });
  });

  group('VBUG-03 nothing under the open menu answers', () {
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('VBUG-03 ${device.name}: a screen reader finds the menu '
          'and nothing of the game', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          save: saveWith(3, const <int>[0]),
          onSoundAction: () {},
        );
        bool ofTheGame(String label) =>
            label.startsWith('Piece ') ||
            label.startsWith('Empty cell') ||
            label.startsWith('Hint') ||
            label == 'Preview' ||
            label == 'Earlier pieces' ||
            label == 'More pieces';
        final before = spokenLabels(tester);
        expect(before.where((l) => l.startsWith('Piece ')), isNotEmpty);
        expect(before.where((l) => l.startsWith('Empty cell')), hasLength(8));
        expect(before, contains('Hint, 3 left'));
        expect(before, contains('Preview'));
        expect(before, contains('Back'));
        expect(before, contains('Restart'));

        await tester.tap(find.byKey(_menu));
        await tester.pump(const Duration(milliseconds: 300));
        final open = spokenLabels(tester);
        expect(open.where(ofTheGame), isEmpty);
        expect(open, contains('Close'));
        // The box: the question and its three rows; Back
        // lies under it with the rest of the game.
        expect(open, contains('Start this puzzle again?'));
        expect(open, contains('Keep playing'));
        expect(open.where((l) => l == 'Settings'), hasLength(1));
        expect(open, isNot(contains('Play again')));
        expect(open, isNot(contains('Back')));
        expect(open, isNot(contains('Back to themes')));
        expect(open.where((l) => l.startsWith('Sound')), isEmpty);

        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pump(const Duration(milliseconds: 300));
        final after = spokenLabels(tester);
        expect(after.where(ofTheGame).toSet(), before.where(ofTheGame).toSet());
      });
    }

    testWidgets('VBUG-03 an action that still arrives for a piece or a '
        'cell under the menu does nothing', (tester) async {
      final dao = FakeDao();
      await pumpVintage(tester, device: barsLandscape, dao: dao);
      // What a screen reader would call for the first
      // tray piece and for an empty cell.
      final pieceTap = tester
          .widget<Semantics>(
            find.bySemanticsLabel('Piece 1, in tray, not placed'),
          )
          .properties
          .onTap!;
      final cellTap = tester
          .widget<Semantics>(
            find.bySemanticsLabel('Empty cell, row 1 column 1'),
          )
          .properties
          .onTap!;
      await tester.tap(find.byKey(_menu));
      await tester.pump(const Duration(milliseconds: 300));
      pieceTap();
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, isNull);
      cellTap();
      await tester.pump();
      expect(boardOf(tester).placedCount, 0);
      // With the sheet closed the same two actions play.
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump(const Duration(milliseconds: 300));
      pieceTap();
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, trayOf(tester).first);
      cellTap();
      await tester.pump();
      expect(boardOf(tester).placedCount, 1);
    });

    testWidgets('VBUG-03 a touch on Hint, Preview, an arrow or a piece '
        'under the menu only closes the menu', (tester) async {
      await pumpVintage(tester, device: barsLandscape, grid: 6);
      final layout = liveLayout(tester);
      final spots = <String, Offset>{
        'hint': layout.hintCenter,
        'preview': layout.previewCenter,
        'forward arrow': layout.arrowTouchRect(layout.arrowForwardRect).center,
        'tray piece': layout.slotRect(0, 0).center,
        'board': cellCentre(layout, const CellPos(2, 2)),
      };
      for (final entry in spots.entries) {
        await tester.tap(find.byKey(_menu));
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byKey(const ValueKey('vintage-menu-restart-yes')),
          findsOneWidget,
        );
        final touch = await tester.startGesture(entry.value);
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byKey(const ValueKey('vintage-preview-overlay')),
          findsNothing,
          reason: entry.key,
        );
        await touch.up();
        await frames(tester, 400);
        expect(
          find.byKey(const ValueKey('vintage-menu-restart-yes')),
          findsNothing,
          reason: '${entry.key}: the menu closes',
        );
        expect(
          find.bySemanticsLabel('Hint, 3 left'),
          findsOneWidget,
          reason: entry.key,
        );
        expect(boardPainter(tester).hintCell, isNull, reason: entry.key);
        expect(boardPainter(tester).selectedPieceId, isNull, reason: entry.key);
        expect(trayPainter(tester).trayScroll, 0, reason: entry.key);
        expect(boardOf(tester).placedCount, 0, reason: entry.key);
      }
    });
  });

  group('VBUG-04 a gesture the system takes away places nothing', () {
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('VBUG-04 ${device.name}: a tray piece cancelled over its '
          'home cell is back in the tray', (tester) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        await pumpVintage(tester, device: device, dao: dao, sound: sound);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final before = trayOf(tester).toList();
        final piece = before.first;
        final gesture = await liftFromTray(tester, 0);
        await gesture.moveTo(
          fingerFor(layout, cellCentre(layout, board.homeOf(piece))),
        );
        await tester.pump();
        expect(motionPainter(tester).dragTarget, board.homeOf(piece));
        await gesture.cancel();
        await frames(tester, 400);
        await flushSaves(tester);
        expect(board.placedCount, 0);
        expect(trayOf(tester), before);
        expect(trayPainter(tester).dragPieceId, isNull);
        expect(motionPainter(tester).dragTarget, isNull);
        expect(boardPainter(tester).selectedPieceId, isNull);
        expect(badge(tester).shown, 0);
        expect(sound.places, 0);
        expect(said, isEmpty);
        expect(dao.log, isEmpty);
        // The next gesture is a normal one.
        await dragFromTray(tester, 0, cellCentre(layout, board.homeOf(piece)));
        expect(board.isHome(piece), isTrue);
      });
    }

    testWidgets('VBUG-04 a board piece cancelled over another cell or over '
        'the tray stays in its cell', (tester) async {
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[4]),
        dao: dao,
      );
      final layout = liveLayout(tester);
      for (final over in <Offset>[
        cellCentre(layout, const CellPos(0, 0)),
        layout.trayRect.center,
      ]) {
        final gesture = await tester.startGesture(
          cellCentre(layout, const CellPos(1, 1)),
        );
        await gesture.moveBy(const Offset(0, -20));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, 4);
        await gesture.moveTo(fingerFor(layout, over));
        await tester.pump();
        await gesture.cancel();
        await tester.pump();
        expect(boardOf(tester).positionOf(4), const CellPos(1, 1));
        expect(boardOf(tester).placedCount, 1);
      }
      await flushSaves(tester);
      expect(dao.log, isEmpty);
    });

    testWidgets('VBUG-04 a cancelled touch is not a tap, and a cancelled '
        'scroll does not glide on', (tester) async {
      await pumpVintage(tester, device: barsPortrait, grid: 6);
      final layout = liveLayout(tester);
      final touch = await tester.startGesture(layout.slotRect(0, 0).center);
      await tester.pump(const Duration(milliseconds: 50));
      await touch.cancel();
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, isNull);
      // A quick scroll, cancelled.
      final scroll = await tester.startGesture(layout.slotRect(1, 0).center);
      for (var i = 1; i <= 5; i++) {
        await scroll.moveBy(
          const Offset(-30, 0),
          timeStamp: Duration(milliseconds: 10 * i),
        );
      }
      await tester.pump();
      final at = trayPainter(tester).trayScroll;
      expect(at, closeTo(150, 0.01));
      await scroll.cancel(timeStamp: const Duration(milliseconds: 60));
      await frames(tester, 600);
      expect(trayPainter(tester).trayScroll, at, reason: 'no glide');
      // The same scroll, let go: it does glide on.
      final again = await tester.startGesture(layout.slotRect(1, 0).center);
      for (var i = 1; i <= 5; i++) {
        await again.moveBy(
          const Offset(-30, 0),
          timeStamp: Duration(milliseconds: 10 * i),
        );
      }
      await tester.pump();
      await again.up(timeStamp: const Duration(milliseconds: 60));
      await frames(tester, 600);
      expect(trayPainter(tester).trayScroll, greaterThan(at + 150));
    });
  });

  group('VBUG-05 the three buttons do not answer before they are in', () {
    testWidgets('VBUG-05 taps that keep coming where Skip was never start '
        'a new game', (tester) async {
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        onSolved: solved.add,
      );
      await placeFirstHome(tester);
      await settleFinish(tester);
      final at = tester.getCenter(find.text(_skip));
      for (var i = 0; i < 11; i++) {
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(boardOf(tester).isComplete, isTrue);
      expect(find.text('9 pieces \u00B7 finished'), findsOneWidget);
      expect(solved, hasLength(1));
    });

    for (final reduceMotion in const <bool>[false, true]) {
      testWidgets('VBUG-05 ${reduceMotion ? 'reduce motion' : 'usual motion'}: '
          '"Play again" pressed while it is still coming in does nothing; '
          'once it is in, it starts the new game', (tester) async {
        var nexts = 0;
        var backs = 0;
        await pumpVintage(
          tester,
          device: barsPortrait,
          save: almostSolved(3),
          reduceMotion: reduceMotion,
          onNext: () => nexts++,
          onBack: () => backs++,
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        // The story read to its end (after Skip the
        // buttons answer at once: FS100-02).
        await tester.drag(
          find.byKey(const ValueKey('vintage-story-scroll')),
          const Offset(0, -3000),
        );
        // Until the buttons are on screen.
        for (
          var i = 0;
          i < 20 && find.text('Play again').evaluate().isEmpty;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pump(const Duration(milliseconds: 100));
        final foot = find.byKey(const ValueKey('vintage-story-foot'));
        expect(tester.widget<IgnorePointer>(foot).ignoring, isTrue);
        await tester.tapAt(tester.getCenter(find.text('Play again')));
        await tester.tapAt(tester.getCenter(find.text('Next painting')));
        await tester.tapAt(tester.getCenter(find.text('Back to themes')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(boardOf(tester).isComplete, isTrue, reason: 'too early');
        expect(nexts, 0);
        expect(backs, 0);
        // In: now they answer, 0.8 s after the reveal,
        // with or without the rise.
        await tester.pump(VintageStoryPanel.footDelay);
        await tester.pump();
        expect(tester.widget<IgnorePointer>(foot).ignoring, isFalse);
        await tester.tap(find.text('Next painting'));
        await tester.pump();
        expect(nexts, 1);
        await tester.tap(find.text('Play again'));
        await frames(tester, 500);
        expect(boardOf(tester).placedCount, 0);
        expect(trayOf(tester), hasLength(9));
      });
    }

    testWidgets('VBUG-05 with a screen reader the buttons are there from '
        'the start, and a second tap of the last move cannot press them', (
      tester,
    ) async {
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        accessibleNavigation: true,
      );
      await placeFirstHome(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Play again'), findsOneWidget);
      await tester.tapAt(tester.getCenter(find.text('Play again')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(boardOf(tester).isComplete, isTrue);
      await frames(tester, 1200);
      await tester.tap(find.text('Play again'));
      await frames(tester, 500);
      expect(boardOf(tester).placedCount, 0);
    });

    test('VBUG-05 the wait is the time the buttons take to come in', () {
      expect(VintageStoryPanel.footDelay, const Duration(milliseconds: 800));
    });
  });

  group('VBUG-06 a short move on the tray is one thing, not two', () {
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('VBUG-06 ${device.name}: 14 along the tray is a scroll and '
          'selects nothing; 14 across it, let go, is a tap and scrolls '
          'nothing; 11 any way is a tap', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        Offset along(double d) =>
            layout.landscape ? Offset(0, -d) : Offset(-d, 0);
        Offset across(double d) =>
            layout.landscape ? Offset(-d, 0) : Offset(0, -d);
        final pieces = trayOf(tester).toList();

        // 14 along: a scroll of 14, no selection.
        var gesture = await tester.startGesture(layout.slotRect(1, 0).center);
        await gesture.moveBy(along(14));
        await tester.pump();
        await gesture.up(timeStamp: const Duration(seconds: 1));
        await frames(tester, 300);
        expect(trayPainter(tester).trayScroll, closeTo(14, 0.01));
        expect(boardPainter(tester).selectedPieceId, isNull);

        // Back to the start.
        gesture = await tester.startGesture(slotNow(tester, 1).center);
        await gesture.moveBy(along(-14));
        await tester.pump();
        await gesture.up(timeStamp: const Duration(seconds: 2));
        await frames(tester, 300);
        expect(trayPainter(tester).trayScroll, 0);
        expect(boardPainter(tester).selectedPieceId, isNull);

        // 14 across, let go before 18: a tap on the piece.
        gesture = await tester.startGesture(layout.slotRect(1, 0).center);
        await gesture.moveBy(across(14));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, isNull);
        await gesture.up();
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, pieces[1]);
        expect(trayPainter(tester).trayScroll, 0);

        // 11 along: not yet decided, so a tap (it lets
        // go of the selection).
        gesture = await tester.startGesture(layout.slotRect(1, 0).center);
        await gesture.moveBy(along(11));
        await tester.pump();
        await gesture.up();
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, isNull);
        expect(trayPainter(tester).trayScroll, 0);
      });
    }
  });

  group('VBUG-08 turning the phone while reading the story', () {
    testWidgets('VBUG-08 when the room for the story grows so that the '
        'reader is at its end, the time and the buttons come', (tester) async {
      final height = ValueNotifier<double>(260);
      addTearDown(height.dispose);
      var agains = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: ValueListenableBuilder<double>(
                valueListenable: height,
                builder: (context, value, _) => SizedBox(
                  width: 360,
                  height: value,
                  child: VintageStoryPanel(
                    palette: VintagePalette.of(isDark: false),
                    kicker: '9 pieces \u00B7 finished',
                    title: testAsset.title,
                    credit: 'Frederic Edwin Church \u00B7 1857',
                    story: testAsset.textEn,
                    timePlayed: '1:19',
                    portrait: true,
                    onNextPainting: () {},
                    onBackToThemes: () {},
                    onPlayAgain: () => agains++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1000));
      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byKey(const ValueKey('vintage-story-scroll')),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      final max = position.maxScrollExtent;
      expect(max, greaterThan(300));
      // Part of the way down: not read yet.
      position.jumpTo(max - 150);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_timeLine(), findsNothing);
      // The panel grows by 300: what is left to scroll
      // is now less than where the reader already is.
      height.value = 560;
      await tester.pump();
      expect(position.maxScrollExtent, lessThan(max - 150));
      expect(position.pixels, position.maxScrollExtent, reason: 'at the end');
      await frames(tester, 400);
      expect(_timeLine(), findsOneWidget);
      await frames(tester, 1200);
      expect(find.text('Play again'), findsOneWidget);
      await tester.tap(find.text('Play again'));
      expect(agains, 1);
    });

    testWidgets('VBUG-08 a panel that grows while the reader is still far '
        'from the end shows nothing early', (tester) async {
      final height = ValueNotifier<double>(200);
      addTearDown(height.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: ValueListenableBuilder<double>(
                valueListenable: height,
                builder: (context, value, _) => SizedBox(
                  width: 300,
                  height: value,
                  child: VintageStoryPanel(
                    palette: VintagePalette.of(isDark: false),
                    kicker: '9 pieces \u00B7 finished',
                    title: testAsset.title,
                    credit: '',
                    story: testAsset.textEn,
                    timePlayed: '0:10',
                    portrait: false,
                    onNextPainting: () {},
                    onBackToThemes: () {},
                    onPlayAgain: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1000));
      height.value = 260;
      await frames(tester, 600);
      expect(_timeLine(), findsNothing);
      expect(find.text(_skip), findsOneWidget);
    });
  });

  group('VBUG-10 two fingers: Preview held while the last piece lands', () {
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('VBUG-10 ${device.name}: letting go of Preview after the '
          'button has left the screen is harmless', (tester) async {
        final solved = <Duration>[];
        await pumpVintage(
          tester,
          device: device,
          save: almostSolved(3),
          onSolved: solved.add,
        );
        final layout = liveLayout(tester);
        final hold = await tester.startGesture(
          tester.getCenter(find.byKey(_preview)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byKey(const ValueKey('vintage-preview-overlay')),
          findsOneWidget,
        );
        // The other hand finishes the puzzle.
        await tester.tapAt(layout.slotRect(0, 0).center);
        await tester.pump();
        await tester.tapAt(cellCentre(layout, const CellPos(1, 1)));
        await tester.pump();
        expect(solved, hasLength(1));
        expect(
          find.byKey(const ValueKey('vintage-preview-overlay')),
          findsNothing,
        );
        // The controls fade away and are gone.
        await frames(tester, 1500);
        expect(find.byKey(_preview), findsNothing);
        expect(tester.takeException(), isNull);
        // Only now does the first finger let go.
        await hold.up();
        await frames(tester, 300);
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('vintage-preview-overlay')),
          findsNothing,
        );
        expect(find.text('9 pieces \u00B7 finished'), findsOneWidget);
      });
    }
  });
}
