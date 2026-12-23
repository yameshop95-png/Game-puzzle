// P0 widget tests of the vintage play screen: the
// silent assembly clock and the save points.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), from the P0 test list on
// issue #2 (comment 7964381066): cases CLS-03 to
// CLS-07. The Generator must not edit, skip or loosen
// these tests.
//
// The clock is a fake one (`clockSource`): a test moves
// time forward by hand and reads what the screen
// counted from the save it writes or from the time it
// reports when the last piece lands.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';

import 'vintage_test_harness.dart';

/// The top bar's Restart button, which opens the small
/// box ("Start this puzzle again?", "Keep playing",
/// "Restart", "Settings").
const _menuButton = ValueKey<String>('vintage-restart-button');

void main() {
  setUpAll(loadTestPicture);

  tearDown(() {
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
  });

  group('CLS-03 the clock runs from the board appearing to the last piece', () {
    testWidgets('CLS-03 it starts with the first picture frame, not when '
        'the screen opens', (tester) async {
      final image = TestImage.pending();
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        image: image,
        save: almostSolved(3),
        clock: () => now,
        onSolved: solved.add,
      );
      // The screen is open, the picture is not there
      // yet: none of this is assembly time.
      now += const Duration(seconds: 30);
      await tester.pump(const Duration(milliseconds: 100));
      // The picture arrives.
      image.deliver(testPicture());
      await tester.pump();
      now += const Duration(seconds: 5);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 5)]);
    });

    testWidgets('CLS-03 a picture that cannot be loaded starts it too: the '
        'board is still a game', (tester) async {
      final image = TestImage.pending();
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsPortrait,
        image: image,
        save: almostSolved(3),
        clock: () => now,
        onSolved: solved.add,
      );
      now += const Duration(seconds: 40);
      await tester.pump(const Duration(milliseconds: 100));
      image.fail();
      await tester.pump();
      expect(tester.takeException(), isNull);
      now += const Duration(seconds: 8);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 8)]);
    });

    testWidgets('CLS-03 it stops for good at the last piece: reading, the '
        'background and turning the phone add nothing', (tester) async {
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3),
        clock: () => now,
        onSolved: solved.add,
      );
      now += const Duration(seconds: 12);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 12)]);
      // Reading for a long time.
      now += const Duration(seconds: 500);
      await settleFinish(tester);
      // Out and back in.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      now += const Duration(seconds: 500);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      // Turning the phone.
      useDevice(tester, barsLandscape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      now += const Duration(seconds: 500);
      expect(tester.takeException(), isNull);
      await skipToButtons(tester);
      expect(find.bySemanticsLabel('Time played 0:12'), findsOneWidget);
      expect(solved, hasLength(1), reason: 'reported once');
    });
  });

  group('CLS-04 away from the foreground is not assembly time', () {
    testWidgets('CLS-04 inactive, hidden, paused and detached all hold the '
        'clock; resumed lets it run; paused writes one save with the time '
        'so far', (tester) async {
      final dao = FakeDao();
      var now = Duration.zero;
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: saveWith(3, const <int>[0], elapsedMs: 60000),
        dao: dao,
        clock: () => now,
      );
      now += const Duration(seconds: 7);
      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      now += const Duration(seconds: 100);
      await flushSaves(tester);
      expect(dao.saves, isEmpty, reason: 'inactive is not a save point');
      binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      now += const Duration(seconds: 100);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      now += const Duration(seconds: 100);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
      now += const Duration(seconds: 100);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await flushSaves(tester);
      expect(dao.saves, hasLength(1), reason: 'the pause point');
      expect(dao.saves.single.elapsedMs, 67000);
      expect(placedOf(dao.saves.single), <int, CellPos>{
        0: const CellPos(0, 0),
      });
      // Running again.
      now += const Duration(seconds: 3);
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.saves, hasLength(2));
      expect(dao.saves.last.elapsedMs, 70000);
    });

    testWidgets('CLS-04 each state on its own holds, and resumed releases', (
      tester,
    ) async {
      for (final state in const <AppLifecycleState>[
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.detached,
      ]) {
        final dao = FakeDao();
        var now = Duration.zero;
        await pumpVintage(
          tester,
          device: barsPortrait,
          save: saveWith(3, const <int>[0]),
          dao: dao,
          clock: () => now,
        );
        now += const Duration(seconds: 2);
        tester.binding.handleAppLifecycleStateChanged(state);
        now += const Duration(seconds: 1000);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        now += const Duration(seconds: 4);
        await leaveScreen(tester);
        await flushSaves(tester);
        expect(dao.saves.last.elapsedMs, 6000, reason: '$state');
      }
    });

    testWidgets('CLS-04 a screen opened while the app is not in the '
        'foreground is held from the start', (tester) async {
      final dao = FakeDao();
      var now = Duration.zero;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: saveWith(3, const <int>[0]),
        dao: dao,
        clock: () => now,
      );
      now += const Duration(seconds: 50);
      await tester.pump(const Duration(milliseconds: 100));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      now += const Duration(seconds: 4);
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.saves.last.elapsedMs, 4000);
    });
  });

  group('CLS-05 the menu holds the clock', () {
    testWidgets('CLS-05 open: held. Every way of closing lets it run again', (
      tester,
    ) async {
      var now = Duration.zero;
      final solved = <Duration>[];
      final sheet = ValueNotifier<bool>(false);
      addTearDown(sheet.dispose);
      var soundAsked = 0;
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        clock: () => now,
        onSolved: solved.add,
        soundOverlayOpen: sheet,
        onSoundAction: () {
          soundAsked++;
          sheet.value = true;
        },
      );

      Future<void> open() async {
        // One second of play before each visit.
        now += const Duration(seconds: 1);
        await tester.tap(find.byKey(_menuButton));
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byKey(const ValueKey('vintage-menu-restart-yes')),
          findsOneWidget,
        );
        // A long look at the sheet.
        now += const Duration(seconds: 100);
      }

      void expectClosed() {
        expect(
          find.byKey(const ValueKey('vintage-menu-restart-yes')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('vintage-menu-settings')),
          findsNothing,
        );
      }

      // 1. A touch outside the sheet.
      await open();
      await tester.tapAt(cellCentre(liveLayout(tester), const CellPos(2, 2)));
      await tester.pump(const Duration(milliseconds: 300));
      expectClosed();
      expect(
        boardPainter(tester).selectedPieceId,
        isNull,
        reason: 'only closes',
      );

      // 2. The Restart button again.
      await open();
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump(const Duration(milliseconds: 300));
      expectClosed();

      // 3. The system back button closes the sheet and
      // stays on the screen.
      await open();
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 300));
      expectClosed();
      expect(find.byKey(_menuButton), findsOneWidget, reason: 'still here');

      // 4. A touch on Back while the sheet is open only
      // closes the sheet: Back lies under it.
      await open();
      await tester.tapAt(liveLayout(tester).backRect.center);
      await tester.pump(const Duration(milliseconds: 300));
      expectClosed();
      expect(find.byKey(_menuButton), findsOneWidget, reason: 'still here');
      expect(
        boardOf(tester).correctlyPlacedCount,
        8,
        reason: 'nothing restarted',
      );

      // 5. "Settings", then its "Sound" row: the box
      // closes, the Sound sheet opens, and the clock
      // stays held all along: while the box shows its
      // Settings (round 11) and for as long as the Sound
      // sheet is up.
      await open();
      await tester.tap(find.byKey(const ValueKey('vintage-menu-settings')));
      await tester.pump(const Duration(milliseconds: 300));
      now += const Duration(seconds: 100);
      await tester.tap(find.byKey(const ValueKey('vintage-settings-sound')));
      await tester.pump(const Duration(milliseconds: 300));
      expectClosed();
      expect(soundAsked, 1);
      expect(sheet.value, isTrue);
      now += const Duration(seconds: 100);
      sheet.value = false;
      await tester.pump();

      // 6. "Settings", then "Done": held while it is up.
      await open();
      await tester.tap(find.byKey(const ValueKey('vintage-menu-settings')));
      await tester.pump(const Duration(milliseconds: 300));
      now += const Duration(seconds: 100);
      await tester.tap(find.byKey(const ValueKey('vintage-settings-done')));
      await tester.pump(const Duration(milliseconds: 300));
      expectClosed();

      // Six seconds of play in all, then one more.
      now += const Duration(seconds: 1);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 7)]);
    });

    testWidgets('CLS-05 the menu and the background together: the clock '
        'runs only when neither holds it', (tester) async {
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3),
        clock: () => now,
        onSolved: solved.add,
      );
      now += const Duration(seconds: 2);
      await tester.tap(find.byKey(_menuButton));
      await tester.pump(const Duration(milliseconds: 300));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      now += const Duration(seconds: 100);
      // Back in the foreground, the sheet still open.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      now += const Duration(seconds: 100);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump(const Duration(milliseconds: 300));
      now += const Duration(seconds: 3);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 5)]);
    });
  });

  group('CLS-06 a saved game comes back as it was', () {
    testWidgets('CLS-06 board, tray order, count and time; opening writes '
        'nothing; the next move saves the old pieces and the new', (
      tester,
    ) async {
      final dao = FakeDao();
      var now = Duration.zero;
      const order = <int>[8, 7, 6, 5, 4, 3, 2, 1, 0];
      await pumpVintage(
        tester,
        device: barsLandscape,
        // Piece 0 at home; piece 5 on the home of 1.
        save: saveWith(
          3,
          const <int>[0],
          others: const <int, CellPos>{5: CellPos(0, 1)},
          trayOrder: order,
          elapsedMs: 90000,
        ),
        dao: dao,
        clock: () => now,
      );
      final board = boardOf(tester);
      expect(board.positionOf(0), const CellPos(0, 0));
      expect(board.positionOf(5), const CellPos(0, 1));
      expect(board.placedCount, 2);
      expect(trayOf(tester), <int>[8, 7, 6, 4, 3, 2, 1]);
      expect(badge(tester).shown, 1, reason: 'one piece is home');
      expect(badge(tester).total, 9);
      // Opening is not a save point.
      await tester.pump(const Duration(seconds: 2));
      await flushSaves(tester);
      expect(dao.log, isEmpty);

      now += const Duration(seconds: 4);
      await tapPlace(tester, 0, board.homeOf(8));
      await flushSaves(tester);
      expect(dao.saves, hasLength(1));
      final saved = dao.saves.single;
      expect(saved.imageId, testAsset.id);
      expect(saved.gridSize, 3);
      expect(placedOf(saved), <int, CellPos>{
        0: const CellPos(0, 0),
        5: const CellPos(0, 1),
        8: const CellPos(2, 2),
      });
      expect(saved.trayOrder, order, reason: 'the order never changes');
      expect(saved.elapsedMs, 94000, reason: 'carried plus this session');
    });

    testWidgets('CLS-06 solving a continued game reports all the time, '
        'this session and before', (tester) async {
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3, elapsedMs: 600000),
        clock: () => now,
        onSolved: solved.add,
      );
      now += const Duration(seconds: 15);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 615)]);
    });

    testWidgets('CLS-06 a save that cannot be used is deleted and a fresh '
        'board is dealt', (tester) async {
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsPortrait,
        // A save of another grid size.
        save: saveWith(4, const <int>[0, 1]),
        dao: dao,
      );
      await flushSaves(tester);
      expect(boardOf(tester).placedCount, 0);
      expect(trayOf(tester), hasLength(9));
      expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
      expect(dao.saves, isEmpty);
    });
  });

  group('CLS-07 every change of the board is a save point', () {
    testWidgets('CLS-07 right cell, wrong cell, swap, back to the tray; an '
        'empty board deletes the save', (tester) async {
      final dao = FakeDao();
      var now = Duration.zero;
      await pumpVintage(
        tester,
        device: barsLandscape,
        dao: dao,
        clock: () => now,
      );
      final board = boardOf(tester);
      final order = trayOf(tester).toList();
      expect(order, hasLength(9));

      // 1. The first piece on its home cell.
      now += const Duration(seconds: 3);
      final first = order[0];
      await tapPlace(tester, 0, board.homeOf(first));
      await flushSaves(tester);
      expect(dao.log, <String>['save']);
      expect(placedOf(dao.saves.last), <int, CellPos>{
        first: board.homeOf(first),
      });
      expect(dao.saves.last.trayOrder, order);
      expect(dao.saves.last.elapsedMs, 3000);

      // 2. The next piece on a wrong, free cell.
      final second = trayOf(tester).first;
      final wrong = wrongFreeCell(board, second);
      await tapPlace(tester, 0, wrong);
      await flushSaves(tester);
      expect(dao.log, <String>['save', 'save']);
      expect(placedOf(dao.saves.last), <int, CellPos>{
        first: board.homeOf(first),
        second: wrong,
      });

      // 3. A third piece dropped on the wrong one: they
      // swap, and the wrong one is back in the tray.
      final third = trayOf(tester).first;
      await dragFromTray(tester, 0, cellCentre(liveLayout(tester), wrong));
      await flushSaves(tester);
      expect(dao.log, <String>['save', 'save', 'save']);
      expect(placedOf(dao.saves.last), <int, CellPos>{
        first: board.homeOf(first),
        third: wrong,
      });

      // 4. That piece dragged back to the tray.
      await dragFromBoard(tester, wrong, liveLayout(tester).trayRect.center);
      await flushSaves(tester);
      expect(dao.log, <String>['save', 'save', 'save', 'save']);
      expect(placedOf(dao.saves.last), <int, CellPos>{
        first: board.homeOf(first),
      });

      // 5. The last piece on the board goes back too:
      // an empty board has no save.
      await dragFromBoard(
        tester,
        board.homeOf(first),
        liveLayout(tester).trayRect.center,
      );
      await flushSaves(tester);
      expect(board.placedCount, 0);
      expect(dao.log, <String>['save', 'save', 'save', 'save', 'delete']);
      expect(dao.deletes.last, (testAsset.id, 3));
      expect(trayOf(tester), order, reason: 'every piece back in its place');
    });

    testWidgets('CLS-07 the pause and leaving the screen save the time', (
      tester,
    ) async {
      final dao = FakeDao();
      var now = Duration.zero;
      await pumpVintage(
        tester,
        device: barsPortrait,
        dao: dao,
        clock: () => now,
      );
      await placeFirstHome(tester);
      await flushSaves(tester);
      expect(dao.saves, hasLength(1));
      now += const Duration(seconds: 5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await flushSaves(tester);
      expect(dao.saves, hasLength(2));
      expect(dao.saves.last.elapsedMs, 5000);
      now += const Duration(seconds: 2);
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.saves, hasLength(3));
      expect(dao.saves.last.elapsedMs, 7000);
      expect(placedOf(dao.saves.last), hasLength(1));
    });

    testWidgets('CLS-07 a board with nothing on it is never saved: the '
        'pause and leaving delete instead', (tester) async {
      final dao = FakeDao();
      await pumpVintage(tester, device: barsPortrait, dao: dao);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.saves, isEmpty);
      expect(dao.log.toSet(), <String>{'delete'});
    });

    testWidgets('CLS-07 after the last piece the screen writes nothing '
        'more', (tester) async {
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3),
        dao: dao,
      );
      await placeFirstHome(tester);
      await flushSaves(tester);
      expect(boardOf(tester).isComplete, isTrue);
      expect(dao.log, isEmpty, reason: 'the finishing move is not a save');
      await settleFinish(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.log, isEmpty);
    });
  });
}
