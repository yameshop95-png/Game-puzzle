// Contract S3-09 (S3-09b) — the shell navigation guard:
// one in-flight flag covers _openTheme and _openPuzzle,
// taps landing while a guard is awaiting are dropped
// (never queued), the flag is released on every exit
// path, and a guard whose puzzle-select route has been
// popped must not push a route or touch the route's
// refresh signal. Hang points are per guard call
// (contract S3-09 §4): the _openTheme guard is held at
// its manifest load (the shell's AssetLoader injection
// point); the _openPuzzle guard is held at
// hasEntitlement through a gated EntitlementService.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';
import 'package:game_puzzle/services/entitlement_service.dart';

/// One manifest record with the full key set the S1-01
/// parser requires; theme and id vary.
Map<String, dynamic> _record(String theme, String id) {
  return {
    'image_id': id,
    'theme': theme,
    'level': 1,
    'title': 'Title $id',
    'creator': {'name': 'A Creator'},
    'creation_year': 1900,
    'source': {'institution': 'A Museum'},
    'rights': {'status': 'cc0'},
    'image': {'file': '$theme/$id.jpg'},
    'text': {'en': 'A sentence for $id.'},
    'reviewed_by': 'James',
    'reviewed_on': '2026-12-02',
  };
}

/// A manifest source the test can hold shut: while
/// [closed] is true every load hangs on a Completer
/// until [release] completes all pending loads with
/// the body. [throwing] makes loads fail instead, to
/// drive the guard's error path (INT-NG-06).
class _Gate {
  _Gate(this.body);

  final String body;
  bool closed = false;
  bool throwing = false;
  final List<Completer<String>> _pending = [];

  Future<String> load(String _) {
    if (throwing) {
      return Future<String>.error(StateError('gate failure'));
    }
    if (!closed) return Future<String>.value(body);
    final completer = Completer<String>();
    _pending.add(completer);
    return completer.future;
  }

  void release() {
    closed = false;
    final pending = List<Completer<String>>.of(_pending);
    _pending.clear();
    for (final completer in pending) {
      completer.complete(body);
    }
  }
}

/// An [EntitlementService] the test can hold shut:
/// while [closed] is true every hasEntitlement call
/// hangs on its own Completer until [release] answers
/// all pending calls through the inner service. This
/// is the _openPuzzle hang point (contract S3-09 §4):
/// the guard awaits hasEntitlement after its manifest
/// load, so the loader gate stays open in those tests.
class _GatedEntitlement implements EntitlementService {
  _GatedEntitlement(this.inner);

  EntitlementService inner;
  bool closed = false;
  final List<(String, Completer<bool>)> _pending = [];

  @override
  Future<bool> hasEntitlement(String id) {
    if (!closed) return inner.hasEntitlement(id);
    final completer = Completer<bool>();
    _pending.add((id, completer));
    return completer.future;
  }

  Future<void> release() async {
    closed = false;
    final pending = List<(String, Completer<bool>)>.of(_pending);
    _pending.clear();
    for (final (id, completer) in pending) {
      completer.complete(await inner.hasEntitlement(id));
    }
  }
}

/// drift answers from a background isolate; give the
/// real event loop a turn so pending DB work lands,
/// then settle.
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[]; // closed in tearDown (SA-DB-5)

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('nav_guard_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  /// Pumps the app and returns the gated entitlement
  /// service it was wired with, so a test can hold the
  /// _openPuzzle guard at hasEntitlement.
  Future<_GatedEntitlement> pumpApp(WidgetTester tester, _Gate gate) async {
    final dao = ProgressDao(openDb());
    final fake = DebugFakeStore(
      dao: dao,
      entitlementId: 'level1',
      productId: 'level1_pack',
    );
    final entGate = _GatedEntitlement(fake);
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: AssetLoader(loadString: gate.load),
        entitlementService: entGate,
        storeService: fake,
      ),
    );
    await _pumpReal(tester);
    return entGate;
  }

  _Gate animalsGate() => _Gate(
    jsonEncode([
      _record('animals', 'animals_1_01'),
      _record('animals', 'animals_1_02'),
      _record('animals', 'animals_1_03'),
    ]),
  );

  // ALBUM-1 port: the road in is Home → the
  // Collection Archive line → the Gallery wall
  // (first room: Animals — no game in progress in
  // these fixtures, no room remembered).
  Future<void> openAnimals(WidgetTester tester) async {
    await tester.tap(find.textContaining('Collection Archive'));
    await _pumpReal(tester);
    expect(
      find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
      findsOneWidget,
    );
  }

  testWidgets(
    'INT-NG-01 two puzzle taps during one guard navigate exactly once, '
    'and the dropped tap never navigates later',
    (tester) async {
      final gate = animalsGate();
      final entGate = await pumpApp(tester, gate);
      await openAnimals(tester);

      entGate.closed = true;
      await tester.tap(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
      );
      await tester.pump();
      await tester.tap(
        find.bySemanticsLabel('Puzzle 2, Title animals_1_02'),
      );
      await tester.pump();
      await entGate.release();
      await _pumpReal(tester);

      expect(
        find.byType(ModeSelectScreen, skipOffstage: false),
        findsOneWidget,
      );
      await tester.pageBack();
      await _pumpReal(tester);

      // Back on the puzzle list: the dropped Puzzle 2
      // tap was not queued — nothing opens on its own.
      // UI-5 §4.3: assert điều hướng → bề mặt ngăn
      expect(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
        findsOneWidget,
      );
      expect(find.byType(ModeSelectScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'INT-NG-02 double-tapping one theme card pushes one select route',
    (tester) async {
      final gate = animalsGate();
      await pumpApp(tester, gate);

      // ALBUM-1 port: the double-tapped entry is
      // Home's Collection Archive line; the gated
      // load is the first-room resolution behind it.
      // Two taps land on ONE wall — no duplicate
      // navigation, no exception.
      gate.closed = true;
      await tester.tap(find.textContaining('Collection Archive'));
      await tester.pump();
      await tester.tap(find.textContaining('Collection Archive'));
      await tester.pump();
      gate.release();
      await _pumpReal(tester);

      expect(
        find.bySemanticsLabel(
          'Puzzle 1, Title animals_1_01',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'INT-NG-03 back during the puzzle guard: no push on either branch, '
    'no error, and the flag is released',
    (tester) async {
      final gate = animalsGate();
      final entGate = await pumpApp(tester, gate);
      await openAnimals(tester);

      // Branch 1 — an accessible (free) puzzle: the
      // dead guard must not push the mode select.
      entGate.closed = true;
      await tester.tap(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
      );
      await tester.pump();
      await tester.binding.handlePopRoute();
      // Let the pop finish (the session dies) before
      // releasing the guard.
      await tester.pump(const Duration(milliseconds: 400));
      await entGate.release();
      await _pumpReal(tester);

      expect(find.byType(ModeSelectScreen), findsNothing);
      // ALBUM-1: back from the wall lands on Home —
      // the tile is gone with the wall.
      expect(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);

      // The dead-session branch still released the
      // flag: entering the wall again opens its list.
      await openAnimals(tester);

      // Branch 2 — a locked puzzle (past the free
      // band, not owned): the dead guard must not
      // push the store or any paywall view. (The
      // wall fits its room on one screen — no
      // scrolling to the third tile any more.)
      entGate.closed = true;
      await tester.tap(
        find.bySemanticsLabel('Puzzle 3, Title animals_1_03, locked'),
      );
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 400));
      await entGate.release();
      await _pumpReal(tester);

      expect(find.byType(StoreScreen), findsNothing);
      expect(find.text('Level 1 Pack'), findsNothing);
      expect(find.byType(ModeSelectScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'INT-NG-04 after a completed navigation the next tap navigates again',
    (tester) async {
      final gate = animalsGate();
      await pumpApp(tester, gate);
      await openAnimals(tester);

      await tester.tap(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
      );
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await tester.pageBack();
      await _pumpReal(tester);

      await tester.tap(
        find.bySemanticsLabel('Puzzle 2, Title animals_1_02'),
      );
      await _pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'INT-NG-05 a second theme tap during a theme guard is dropped, not queued',
    (tester) async {
      final gate = _Gate(
        jsonEncode([
          _record('animals', 'animals_1_01'),
          _record('landscapes', 'landscapes_1_01'),
        ]),
      );
      await pumpApp(tester, gate);

      // ALBUM-1 port: the gated entry is the
      // Collection Archive line (its first-room
      // resolution reads the gated manifest). A
      // second tap during the gate is dropped, not
      // queued: the wall opens once, in the room
      // the rule names (Animals — no game in
      // progress, no room remembered), and the
      // Landscapes painting never appears.
      gate.closed = true;
      await tester.tap(find.textContaining('Collection Archive'));
      await tester.pump();
      await tester.tap(find.textContaining('Collection Archive'));
      await tester.pump();
      gate.release();
      await _pumpReal(tester);

      expect(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 1, Title landscapes_1_01'),
        findsNothing,
      );
      await tester.binding.handlePopRoute();
      await _pumpReal(tester);

      // And the flag is free again afterwards:
      // entering the wall and switching rooms works.
      await tester.tap(find.textContaining('Collection Archive'));
      await _pumpReal(tester);
      await tester.tap(find.bySemanticsLabel('Landscapes'));
      await _pumpReal(tester);
      expect(
        find.bySemanticsLabel('Puzzle 1, Title landscapes_1_01', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 1, Title landscapes_1_01'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'INT-NG-06 a failing guard still releases the flag',
    (tester) async {
      final gate = animalsGate();
      await pumpApp(tester, gate);

      // ALBUM-1 port: a failed load opens the wall
      // on its error state (the wall's form of the
      // old empty drawer), and Back still lands on
      // Home.
      gate.throwing = true;
      await tester.tap(find.textContaining('Collection Archive'));
      await _pumpReal(tester);
      expect(
        find.text('Something went wrong loading the wall.'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await _pumpReal(tester);

      gate.throwing = false;
      await tester.tap(find.textContaining('Collection Archive'));
      await _pumpReal(tester);
      expect(
        find.bySemanticsLabel('Puzzle 1, Title animals_1_01', skipOffstage: false),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
