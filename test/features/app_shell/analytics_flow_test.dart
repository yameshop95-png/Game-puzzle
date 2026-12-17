// Contract S4-01 app-shell analytics flow tests
// (WID-AN-01..09) — harness/contracts/S4-01.md §11
// (SA-AN-8: this file lives under
// test/features/app_shell/ so it runs in the local
// unit gate like every other flow test).
// Written and hash-locked BEFORE the wiring exists
// (stacked-PR process). The Generator must not edit,
// skip, or loosen these tests.
//
// Mirrors the INT-CS / INT-WP patterns: a fake
// manifest through the real AssetLoader, a real file
// database, drags that read board state through the
// painter. The analytics side is the real
// SinkAnalyticsService over the recording
// FakeAnalyticsSink, injected through the shell's
// analytics override — every case asserts the event
// sequence and the exact parameter sets (contract
// S4-01 §3).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/menu/menu_store_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/analytics_service.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/store_service.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_store.dart';

/// A [ProgressDao] that records every markSolved call and
/// then performs it for real (INT-CS pattern).
class _RecordingDao extends ProgressDao {
  _RecordingDao(super.db);

  final List<({String imageId, String mode, int? timeSeconds})> calls = [];

  @override
  Future<void> markSolved(
    String imageId,
    String mode, {
    required DateTime solvedAt,
    int? timeSeconds,
  }) {
    calls.add((imageId: imageId, mode: mode, timeSeconds: timeSeconds));
    return super.markSolved(
      imageId,
      mode,
      solvedAt: solvedAt,
      timeSeconds: timeSeconds,
    );
  }
}

/// The a1p1 en_word sentence of SA-WP-2: 11 tokens.
const String _enWord = 'Every calf in the picture has its own pose and mood.';

const StoreItem _item = StoreItem(id: 'level1_pack', priceString: '\$6.49');

/// One manifest record for the real puzzle, with the
/// full key set the S1-01 loader validates and
/// text.en_word added per SA-WP-2.
String _manifestA1p1() => jsonEncode([
  {
    'image_id': 'a1p1',
    'theme': 'animals',
    'level': 1,
    'title': 'Weaning the Calves',
    'creator': {'name': 'Rosa Bonheur', 'anonymous': false, 'death_year': 1899},
    'creation_year': 1879,
    'source': {
      'institution': 'the_met',
      'object_url': 'https://www.metmuseum.org/art/collection/search/435703',
      'record_id': '435703',
      'license_text': 'CC0 1.0 (The Met Open Access policy)',
      'license_evidence_url':
          'https://www.metmuseum.org/about-the-met/policies-and-documents/open-access',
      'retrieved_on': '2026-11-28',
    },
    'rights': {
      'status': 'cc0',
      'contains_identifiable_person': false,
      'trademark_or_logo': false,
    },
    'image': {
      'file': 'images/a1p1.jpg',
      'sha256':
          'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
      'short_side_px': 3085,
      'phash': '4d1d169899908684',
    },
    'text': {'en': 'A sample picture.', 'en_word': _enWord},
    'reviewed_by': 'James',
    'reviewed_on': '2026-11-28',
  },
]);

AssetLoader _fakeLoader() =>
    AssetLoader(loadString: (_) async => _manifestA1p1());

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

double _scrollForSlot(WidgetTester tester, int slot) {
  final contentCenter = 16 + _cell(tester) * (slot + 0.5);
  final maxScroll = _cell(tester) * 9 - _boardSide(tester);
  final desired = contentCenter - (16 + _boardSide(tester) / 2);
  return desired.clamp(0.0, maxScroll);
}

Future<void> _scrollTrayTo(WidgetTester tester, int slot) async {
  final target = _scrollForSlot(tester, slot);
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

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

Future<void> _dragFromTray(WidgetTester tester, int slot, Offset to) async {
  await _scrollTrayTo(tester, slot);
  final gesture = await tester.startGesture(_slotCenter(tester, slot));
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

/// Places one piece on its home cell, reading the tray slot
/// and the home cell from the live painter state.
Future<void> _placeHome(WidgetTester tester, int pieceId) async {
  final painter = _painter(tester);
  final home = painter.board.homeOf(pieceId);
  await _dragFromTray(
    tester,
    painter.trayOrder.indexOf(pieceId),
    _cellCenter(tester, home.row, home.col),
  );
}

/// drift answers from a background isolate; give the real
/// event loop a turn so pending DB work lands, then settle.
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// Unmounts the current app (INT-WP-03 pattern):
/// pumping a fresh MyApp over a live one would
/// REUSE the shell's State — its late-final
/// services and its route stack — so a re-pump
/// inside one case must unmount first to get a
/// genuinely fresh shell.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  await tester.pump();
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required ProgressDao dao,
  required AnalyticsService analytics,
  StoreService? storeService,
}) async {
  _trayScroll = 0;
  await tester.pumpWidget(
    MyApp(
      dao: dao,
      assetLoader: _fakeLoader(),
      analytics: analytics,
      entitlementService: FakeEntitlementService(const {}),
      storeService: storeService ?? FakeStoreService(item: _item),
    ),
  );
  await _pumpReal(tester);
}

/// Theme card -> mode select (the theme tap itself is
/// WID-AN-02's subject; this helper is the shared road
/// into a puzzle). Since S3-04 (SA-PS-9) the road goes
/// through the puzzle select screen — one extra
/// mechanical tap on the puzzle card; the card tap
/// fires no analytics event (SA-PS-2).
Future<void> _openModeSelect(WidgetTester tester) async {
  await tester.tap(find.text('Animals'));
  await _pumpReal(tester);
  // UI-5 §4.3: assert điều hướng → bề mặt ngăn
  expect(find.byKey(const ValueKey('puzzle-card-a1p1')), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('puzzle-card-a1p1')));
  await _pumpReal(tester);
  expect(find.byType(ModeSelectScreen), findsOneWidget);
}

/// MENU-1 §4.3 item 1: the store is reached
/// through the Menu now (Home → Menu → Store);
/// the destination is the Menu store screen. The
/// business assertions after this helper are
/// unchanged.
Future<void> _openStore(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Menu'));
  await _pumpReal(tester);
  expect(find.byType(MenuScreen), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('menu-row-store')));
  await _pumpReal(tester);
  expect(find.byType(MenuStoreScreen), findsOneWidget);
}

/// Solves the 3x3 jigsaw by dragging every piece home
/// (INT-CS pattern; the tray order comes from the app,
/// so the helper reads it from the painter).
Future<void> _solveJigsaw(WidgetTester tester) async {
  for (var piece = 0; piece < 9; piece++) {
    await _placeHome(tester, piece);
  }
  expect(_painter(tester).board.isComplete, isTrue);
  await _pumpReal(tester);
}

/// Solves the word puzzle by tapping the pool chips in
/// token-index order (INT-WP pattern).
Future<void> _solveWordPuzzle(WidgetTester tester) async {
  final count = _enWord.split(' ').length;
  for (var i = 0; i < count; i++) {
    final chip = find.byKey(ValueKey('pool_$i'));
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await tester.pump();
  }
  await _pumpReal(tester);
}

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('analytics_flow_test');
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

  testWidgets(
    'WID-AN-01 a cold start logs the open event exactly once, first, with no parameters',
    (tester) async {
      _useEmulatorSurface(tester);
      final sink = FakeAnalyticsSink();
      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: SinkAnalyticsService(sink),
      );

      expect(sink.names, ['app_open']);
      expect(sink.events.single.parameters, isNull);
    },
  );

  testWidgets(
    'WID-AN-02 selecting a theme logs theme_selected with its id after the open event',
    (tester) async {
      _useEmulatorSurface(tester);
      final sink = FakeAnalyticsSink();
      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: SinkAnalyticsService(sink),
      );

      await _openModeSelect(tester);

      expect(sink.names, ['app_open', 'theme_selected']);
      expect(sink.events.last.parameters, {'theme_id': 'animals'});
    },
  );

  testWidgets(
    'WID-AN-03 entering a jigsaw at grid 4 logs puzzle_start with the grid size',
    (tester) async {
      _useEmulatorSurface(tester);
      final sink = FakeAnalyticsSink();
      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: SinkAnalyticsService(sink),
      );

      await _openModeSelect(tester);
      await tester.tap(find.text('4×4'));
      await tester.pump();
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);

      expect(sink.names, ['app_open', 'theme_selected', 'puzzle_start']);
      expect(sink.events.last.parameters, {
        'image_id': 'a1p1',
        'theme_id': 'animals',
        'mode': 'jigsaw',
        'grid_size': 4,
      });
    },
  );

  testWidgets(
    'WID-AN-04 entering word mode logs puzzle_start without a grid_size key',
    (tester) async {
      _useEmulatorSurface(tester);
      final sink = FakeAnalyticsSink();
      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: SinkAnalyticsService(sink),
      );

      await _openModeSelect(tester);
      await tester.tap(find.text('Words'));
      await _pumpReal(tester);
      expect(find.byType(WordPlayScreen), findsOneWidget);

      expect(sink.names, ['app_open', 'theme_selected', 'puzzle_start']);
      final parameters = sink.events.last.parameters;
      expect(parameters, {
        'image_id': 'a1p1',
        'theme_id': 'animals',
        'mode': 'word',
      });
      expect(parameters!.containsKey('grid_size'), isFalse);
    },
  );

  testWidgets(
    'WID-AN-05 completing a jigsaw logs puzzle_complete with the DAO duration, and Play again logs a fresh start',
    (tester) async {
      _useEmulatorSurface(tester);
      final sink = FakeAnalyticsSink();
      final dao = _RecordingDao(openDb());
      await _pumpApp(tester, dao: dao, analytics: SinkAnalyticsService(sink));

      await _openModeSelect(tester);
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      await _solveJigsaw(tester);
      expect(find.byType(CompletionScreen), findsOneWidget);

      expect(dao.calls, hasLength(1));
      final completes = [
        for (final event in sink.events)
          if (event.name == 'puzzle_complete') event,
      ];
      expect(completes, hasLength(1));
      expect(completes.single.parameters, {
        'image_id': 'a1p1',
        'theme_id': 'animals',
        'mode': 'jigsaw',
        'grid_size': 3,
        'duration_seconds': dao.calls.single.timeSeconds,
      });

      await tester.tap(find.text('Play again'));
      await _pumpReal(tester);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);

      final starts = [
        for (final event in sink.events)
          if (event.name == 'puzzle_start') event,
      ];
      expect(starts, hasLength(2));
      expect(starts.last.parameters, {
        'image_id': 'a1p1',
        'theme_id': 'animals',
        'mode': 'jigsaw',
        'grid_size': 3,
      });
    },
  );

  testWidgets(
    'WID-AN-06 completing word mode logs puzzle_complete with the DAO duration and no grid size',
    (tester) async {
      _useEmulatorSurface(tester);
      final sink = FakeAnalyticsSink();
      final dao = _RecordingDao(openDb());
      await _pumpApp(tester, dao: dao, analytics: SinkAnalyticsService(sink));

      await _openModeSelect(tester);
      await tester.tap(find.text('Words'));
      await _pumpReal(tester);
      expect(find.byType(WordPlayScreen), findsOneWidget);
      await _solveWordPuzzle(tester);
      expect(find.byType(CompletionScreen), findsOneWidget);

      expect(dao.calls, hasLength(1));
      expect(dao.calls.single.mode, ProgressModes.word);
      final completes = [
        for (final event in sink.events)
          if (event.name == 'puzzle_complete') event,
      ];
      expect(completes, hasLength(1));
      final parameters = completes.single.parameters;
      expect(parameters, {
        'image_id': 'a1p1',
        'theme_id': 'animals',
        'mode': 'word',
        'duration_seconds': dao.calls.single.timeSeconds,
      });
      expect(parameters!.containsKey('grid_size'), isFalse);
    },
  );

  testWidgets(
    'WID-AN-07 opening the store logs paywall_view once and a successful purchase logs purchase with the product id',
    (tester) async {
      _useEmulatorSurface(tester);
      final sink = FakeAnalyticsSink();
      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: SinkAnalyticsService(sink),
        storeService: FakeStoreService(
          item: _item,
          purchaseOutcome: PurchaseOutcome.purchased,
        ),
      );

      await _openStore(tester);

      final views = [
        for (final event in sink.events)
          if (event.name == 'paywall_view') event,
      ];
      expect(views, hasLength(1));
      expect(views.single.parameters, isNull);

      await tester.tap(find.text('Buy for \$6.49'));
      await _pumpReal(tester);
      expect(find.text('Owned'), findsOneWidget);

      final purchases = [
        for (final event in sink.events)
          if (event.name == 'purchase') event,
      ];
      expect(purchases, hasLength(1));
      expect(purchases.single.parameters, {'product_id': 'level1_pack'});
    },
  );

  testWidgets(
    'WID-AN-08 only a purchased outcome logs purchase and only a restored outcome logs restore',
    (tester) async {
      _useEmulatorSurface(tester);

      for (final outcome in [
        PurchaseOutcome.cancelled,
        PurchaseOutcome.failed,
        PurchaseOutcome.pending,
      ]) {
        final sink = FakeAnalyticsSink();
        await _unmount(tester);
        await _pumpApp(
          tester,
          dao: _RecordingDao(openDb()),
          analytics: SinkAnalyticsService(sink),
          storeService: FakeStoreService(item: _item, purchaseOutcome: outcome),
        );
        await _openStore(tester);
        await tester.tap(find.text('Buy for \$6.49'));
        await _pumpReal(tester);
        expect(
          sink.names,
          isNot(contains('purchase')),
          reason: 'outcome $outcome must not log a purchase',
        );
      }

      for (final outcome in [
        RestoreOutcome.nothingToRestore,
        RestoreOutcome.failed,
      ]) {
        final sink = FakeAnalyticsSink();
        await _unmount(tester);
        await _pumpApp(
          tester,
          dao: _RecordingDao(openDb()),
          analytics: SinkAnalyticsService(sink),
          storeService: FakeStoreService(item: _item, restoreOutcome: outcome),
        );
        await _openStore(tester);
        await tester.tap(find.text('Restore'));
        await _pumpReal(tester);
        expect(
          sink.names,
          isNot(contains('restore')),
          reason: 'outcome $outcome must not log a restore',
        );
      }

      final sink = FakeAnalyticsSink();
      await _unmount(tester);
      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: SinkAnalyticsService(sink),
        storeService: FakeStoreService(
          item: _item,
          restoreOutcome: RestoreOutcome.restored,
        ),
      );
      await _openStore(tester);
      await tester.tap(find.text('Restore'));
      await _pumpReal(tester);
      final restores = [
        for (final event in sink.events)
          if (event.name == 'restore') event,
      ];
      expect(restores, hasLength(1));
      expect(restores.single.parameters, isNull);
    },
  );

  testWidgets(
    'WID-AN-09 a throwing sink leaves the play flow and the purchase flow working',
    (tester) async {
      _useEmulatorSurface(tester);
      final analytics = SinkAnalyticsService(
        FakeAnalyticsSink(error: StateError('sink unavailable')),
      );

      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: analytics,
      );
      await _openModeSelect(tester);
      await tester.tap(find.text('Jigsaw'));
      await _pumpReal(tester);
      await _solveJigsaw(tester);
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _unmount(tester);
      await _pumpApp(
        tester,
        dao: _RecordingDao(openDb()),
        analytics: analytics,
        storeService: FakeStoreService(
          item: _item,
          purchaseOutcome: PurchaseOutcome.purchased,
        ),
      );
      await _openStore(tester);
      await tester.tap(find.text('Buy for \$6.49'));
      await _pumpReal(tester);
      expect(find.text('Owned'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
