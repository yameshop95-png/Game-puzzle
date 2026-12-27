// Round 22 (the user's choice in the chat, 26 Dec 2026,
// "block the hints now"; not section 0): the hints used
// go with the saved game, as PLAY-1 §2.12 asks. A hint
// is written down as it is counted; the save point
// writes the count with the save, in one transaction;
// coming back to a saved game gives no hint back; a
// fresh deal, Restart and Play again start from three;
// a game saved before the count was kept has used none;
// a stored count out of 0 to 3 is clamped, and the game
// is never thrown away for it.
//
// Written and locked by the same session as the code
// (not independent; needs a code owner's review). The
// app-level cases (leaving a game and coming back, a
// closed app) are in vintage_shell_test.dart, WF-05.
//
// Round 23 (review 8089070763, point 1; the same choice
// in the chat): the hints used stay with a game that has
// nothing placed too. Such a game has no save, so the
// count alone carries it: leaving, the app sent away or
// every piece taken back keep it; Restart, Play again
// and a save that fails its checks end it here, and the
// shell ends it with the save (the last piece, "New
// game", a save it cannot read). The
// app-level cases are in vintage_shell_test.dart, WF-06.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_hint_count.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';

import 'vintage_test_harness.dart';

const _hint = ValueKey<String>('vintage-hint-button');

String _key(int grid) => vintageHintsKey(testAsset.id, grid);

/// Presses Hint and lets its light run out, so the next
/// press counts again.
Future<void> _useHint(WidgetTester tester) async {
  await tester.tap(find.byKey(_hint));
  await tester.pump();
  await frames(tester, 1800);
}

class _BrokenReadDao extends FakeDao {
  @override
  Future<String?> getSetting(String key) async => throw StateError('disk gone');
}

void main() {
  setUpAll(loadTestPicture);

  group('VHS-01 the stored count, read back', () {
    test('VHS-01 nothing stored, or not a whole number: none used; out of '
        '0 to 3: clamped', () {
      int read(String? stored) => vintageHintsUsedFrom(stored, perGame: 3);
      expect(read(null), 0);
      expect(read(''), 0);
      expect(read('abc'), 0);
      expect(read('1.5'), 0);
      expect(read('0'), 0);
      expect(read('2'), 2);
      expect(read(' 3 '), 3);
      expect(read('7'), 3);
      expect(read('-2'), 0);
      expect(vintageHintsKey('a1p1', 4), 'vintage_hints_used/a1p1/4');
      expect(VintagePlayScreen.hintsPerGame, 3);
    });

    test('VHS-01 read from the settings: the stored count, and a read that '
        'fails counts as none used', () async {
      final dao = FakeDao()..settingValues[vintageHintsKey('a1p1', 3)] = '2';
      expect(await readVintageHintsUsed(dao, 'a1p1', 3, perGame: 3), 2);
      expect(await readVintageHintsUsed(dao, 'a1p1', 4, perGame: 3), 0);
      dao.settingValues[vintageHintsKey('a1p1', 3)] = '11';
      expect(await readVintageHintsUsed(dao, 'a1p1', 3, perGame: 3), 3);
      expect(
        await readVintageHintsUsed(_BrokenReadDao(), 'a1p1', 3, perGame: 3),
        0,
      );
    });
  });

  group('VHS-02 a hint is written down as it is counted', () {
    testWidgets('VHS-02 with nothing placed: the count is written at once, '
        'no save yet; the first save carries it, in one transaction', (
      tester,
    ) async {
      final dao = FakeDao();
      await pumpVintage(tester, device: barsPortrait, dao: dao);
      await _useHint(tester);
      await flushSaves(tester);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      expect(dao.settingValues[_key(3)], '1');
      expect(dao.saves, isEmpty, reason: 'nothing placed: no save');
      await _useHint(tester);
      await flushSaves(tester);
      expect(dao.settingValues[_key(3)], '2');

      final before = dao.transactions;
      await placeFirstHome(tester);
      await flushSaves(tester);
      expect(dao.saves, hasLength(1));
      expect(dao.transactions, before + 1, reason: 'save and count together');
      expect(dao.settingWrites.last, '${_key(3)}=2');
      expect(dao.log, <String>['save']);
    });

    testWidgets('VHS-02 leaving the screen: the save point writes the save '
        'and the count together', (tester) async {
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsPortrait,
        dao: dao,
        save: saveWith(3, const [0, 1, 2], imageId: testAsset.id),
      );
      await _useHint(tester);
      await flushSaves(tester);
      expect(dao.settingValues[_key(3)], '1');
      dao.settingWrites.clear();
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.saves, isNotEmpty);
      expect(dao.settingWrites, <String>['${_key(3)}=1']);
    });
  });

  group('VHS-03 a saved game keeps its hints used', () {
    for (final (used, left) in const <(int, int)>[(0, 3), (1, 2), (2, 1)]) {
      testWidgets('VHS-03 $used used before: $left left', (tester) async {
        final dao = FakeDao();
        await pumpVintage(
          tester,
          device: barsPortrait,
          dao: dao,
          save: saveWith(3, const [0, 1, 2], imageId: testAsset.id),
          hintsUsed: used,
        );
        expect(find.bySemanticsLabel('Hint, $left left'), findsOneWidget);
        await _useHint(tester);
        await flushSaves(tester);
        expect(find.bySemanticsLabel('Hint, ${left - 1} left'), findsOneWidget);
        expect(dao.settingValues[_key(3)], '${used + 1}');
      });
    }

    testWidgets('VHS-03 three used before: none left, and a press counts '
        'nothing and writes nothing', (tester) async {
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsPortrait,
        dao: dao,
        save: saveWith(3, const [0, 1, 2], imageId: testAsset.id),
        hintsUsed: 3,
      );
      expect(find.bySemanticsLabel('Hint, 0 left'), findsOneWidget);
      await tester.tap(find.byKey(_hint));
      await tester.pump();
      await flushSaves(tester);
      expect(find.bySemanticsLabel('Hint, 0 left'), findsOneWidget);
      expect(dao.settingWrites, isEmpty);
    });

    testWidgets('VHS-03 a game with nothing placed has no save, and keeps '
        'the hints passed in (round 23: the shell passes none for a new '
        'game)', (tester) async {
      await pumpVintage(
        tester,
        device: barsPortrait,
        dao: FakeDao(),
        hintsUsed: 2,
      );
      expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
    });
  });

  group('VHS-04 a count out of 0 to 3 is clamped; the game stays', () {
    for (final (used, left) in const <(int, int)>[(9, 0), (-4, 3)]) {
      testWidgets('VHS-04 $used passed in: $left left, the saved board as it '
          'was', (tester) async {
        final dao = FakeDao();
        await pumpVintage(
          tester,
          device: barsPortrait,
          dao: dao,
          save: saveWith(3, const [0, 1, 2], imageId: testAsset.id),
          hintsUsed: used,
        );
        expect(find.bySemanticsLabel('Hint, $left left'), findsOneWidget);
        expect(boardOf(tester).placedCount, 3);
        expect(dao.deletes, isEmpty, reason: 'the game is not thrown away');
      });
    }
  });

  group('VHS-05 a new game starts from three, and so does its count', () {
    testWidgets('VHS-05 Restart: three hints, and the count goes back to '
        'none with the save, in one transaction', (tester) async {
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsPortrait,
        dao: dao,
        save: saveWith(3, const [0, 1, 2], imageId: testAsset.id),
        hintsUsed: 2,
      );
      expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
      final before = dao.transactions;
      await restartFromMenu(tester);
      await flushSaves(tester);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
      expect(dao.settingValues[_key(3)], '0');
      expect(dao.transactions, before + 1);
    });

    testWidgets('VHS-05 a save that fails its checks is deleted with its '
        'count, and a fresh game has three', (tester) async {
      final dao = FakeDao()..settingValues[_key(3)] = '3';
      final broken = saveWith(
        3,
        const [0, 1],
        imageId: testAsset.id,
        others: const {2: CellPos(0, 0)},
      );
      await pumpVintage(
        tester,
        device: barsPortrait,
        dao: dao,
        save: broken,
        hintsUsed: 3,
      );
      await flushSaves(tester);
      expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
      expect(dao.settingValues[_key(3)], '0');
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    });

    testWidgets('VHS-05 every piece taken back off the board: the save goes, '
        'and the count stays (round 23)', (tester) async {
      final dao = FakeDao();
      await pumpVintage(tester, device: barsPortrait, dao: dao);
      await _useHint(tester);
      final piece = await placeFirstHome(tester);
      await flushSaves(tester);
      expect(dao.saves, hasLength(1));
      // Back to the tray: nothing placed, no save.
      await dragFromBoard(
        tester,
        boardOf(tester).positionOf(piece)!,
        slotNow(tester, 0).center,
      );
      await settleMotion(tester);
      await flushSaves(tester);
      expect(boardOf(tester).placedCount, 0);
      expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
      expect(dao.settingValues[_key(3)], '1');
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    });
  });

  group('VHS-06 a game with nothing placed keeps its count (round 23)', () {
    testWidgets('VHS-06 left after a hint, nothing placed: no save, and the '
        'count written at leaving is the count used', (tester) async {
      final dao = FakeDao();
      await pumpVintage(tester, device: barsPortrait, dao: dao);
      await _useHint(tester);
      await flushSaves(tester);
      expect(dao.settingValues[_key(3)], '1');
      dao.settingWrites.clear();
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.saves, isEmpty);
      expect(dao.settingWrites, <String>['${_key(3)}=1']);
      expect(dao.settingValues[_key(3)], '1');
    });

    testWidgets('VHS-06 the app sent away after two hints, nothing placed: '
        'the pause point keeps the count', (tester) async {
      final dao = FakeDao();
      await pumpVintage(tester, device: barsPortrait, dao: dao);
      await _useHint(tester);
      await _useHint(tester);
      await flushSaves(tester);
      dao.settingWrites.clear();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await flushSaves(tester);
      expect(dao.saves, isEmpty);
      expect(dao.settingWrites, <String>['${_key(3)}=2']);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    });
  });
}
