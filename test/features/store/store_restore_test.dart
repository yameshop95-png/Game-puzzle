// Contract S3-03 widget tests (WID-RS-01..13,
// GLD-RS-01/02) for the Restore button on the
// store screen. Written and hash-locked BEFORE
// the implementation (stacked-PR process).
// Every service is a fake — no test touches the
// real RevenueCat SDK. The restart case
// (WID-RS-11) uses the debug fake store on a
// real database file, the widget-level form of
// UNIT-DFS-05.
//
// Per contract S3-03 SA-SR-4, every state is
// pumped with its own UniqueKey and the state's
// own text is expected BEFORE any guideline or
// 200% check — the WID-ST-13/14 flaw (re-pumping
// without a key keeps the old State, so _load
// never runs again) must not be repeated here.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';
import 'package:game_puzzle/services/entitlement_service.dart';
import 'package:game_puzzle/services/store_service.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_store.dart';

const String _productId = 'level1_pack';
const String _entitlementId = 'level1';
const StoreItem _item = StoreItem(id: _productId, priceString: '\$6.49');

/// An entitlement service whose answer is held
/// open by a completer, so a test can look at
/// the loading state (WID-RS-06).
class _GatedEntitlementService implements EntitlementService {
  final Completer<bool> gate = Completer<bool>();

  @override
  Future<bool> hasEntitlement(String id) => gate.future;
}

Future<void> _pumpStore(
  WidgetTester tester, {
  required StoreService store,
  required EntitlementService entitlement,
  Key? key,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: StoreScreen(
        key: key,
        storeService: store,
        entitlementService: entitlement,
        productId: _productId,
        entitlementId: _entitlementId,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// drift answers from a background isolate; give
/// the real event loop a turn so pending DB work
/// lands, then settle (the completion-flow
/// pattern).
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Restore button and outcomes', () {
    testWidgets(
      'WID-RS-01 the Restore button sits below the card and a restored outcome turns the card Owned with the pinned confirmation',
      (tester) async {
        await _pumpStore(
          tester,
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({}),
        );
        final restore = find.widgetWithText(TextButton, 'Restore');
        expect(restore, findsOneWidget);
        final cardY = tester.getCenter(find.byType(Card)).dy;
        final restoreY = tester.getCenter(restore).dy;
        expect(restoreY, greaterThan(cardY));
        await tester.tap(restore);
        await tester.pumpAndSettle();
        expect(find.text('Owned'), findsOneWidget);
        expect(find.text('Purchase restored.'), findsOneWidget);
      },
    );

    testWidgets(
      'WID-RS-02 a nothingToRestore outcome shows its pinned message and leaves the card unchanged',
      (tester) async {
        await _pumpStore(
          tester,
          store: FakeStoreService(
            item: _item,
            restoreOutcome: RestoreOutcome.nothingToRestore,
          ),
          entitlement: FakeEntitlementService({}),
        );
        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(find.text('No purchases to restore.'), findsOneWidget);
        expect(find.text('Buy for \$6.49'), findsOneWidget);
        expect(find.text('Owned'), findsNothing);
      },
    );

    testWidgets(
      'WID-RS-03 a failed outcome shows its pinned message and leaves the card unchanged',
      (tester) async {
        await _pumpStore(
          tester,
          store: FakeStoreService(
            item: _item,
            restoreOutcome: RestoreOutcome.failed,
          ),
          entitlement: FakeEntitlementService({}),
        );
        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(
          find.text('Restore failed. Check your connection and try again.'),
          findsOneWidget,
        );
        expect(find.text('Buy for \$6.49'), findsOneWidget);
        expect(find.text('Owned'), findsNothing);
      },
    );

    testWidgets(
      'WID-RS-04 when already Owned the Restore button still shows and a restored outcome confirms as usual',
      (tester) async {
        await _pumpStore(
          tester,
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({_entitlementId}),
        );
        expect(find.text('Owned'), findsOneWidget);
        expect(find.text('Restore'), findsOneWidget);
        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(find.text('Purchase restored.'), findsOneWidget);
        expect(find.text('Owned'), findsOneWidget);
      },
    );

    testWidgets(
      'WID-RS-05 a failed then a nothingToRestore outcome never revokes Owned',
      (tester) async {
        final store = FakeStoreService(
          item: _item,
          restoreOutcome: RestoreOutcome.failed,
        );
        await _pumpStore(
          tester,
          store: store,
          entitlement: FakeEntitlementService({_entitlementId}),
        );
        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(
          find.text('Restore failed. Check your connection and try again.'),
          findsOneWidget,
        );
        expect(find.text('Owned'), findsOneWidget);
        // Dismiss the first SnackBar before the second
        // attempt: it overlays the Restore button and
        // would swallow the tap (test mechanics only —
        // the case still runs both outcomes in sequence).
        ScaffoldMessenger.of(
          tester.element(find.byType(StoreScreen)),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();
        store.restoreOutcome = RestoreOutcome.nothingToRestore;
        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(find.text('No purchases to restore.'), findsOneWidget);
        expect(find.text('Owned'), findsOneWidget);
      },
    );
  });

  group('Restore button presence and the shared busy flag', () {
    testWidgets(
      'WID-RS-06 while the screen is loading there is no Restore button yet',
      (tester) async {
        final entitlement = _GatedEntitlementService();
        await tester.pumpWidget(
          MaterialApp(
            home: StoreScreen(
              storeService: FakeStoreService(item: _item),
              entitlementService: entitlement,
              productId: _productId,
              entitlementId: _entitlementId,
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Restore'), findsNothing);
        entitlement.gate.complete(false);
        await tester.pumpAndSettle();
        expect(find.text('Restore'), findsOneWidget);
      },
    );

    testWidgets(
      'WID-RS-07 the Restore button is present in all three states after loading',
      (tester) async {
        await _pumpStore(
          tester,
          key: UniqueKey(),
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({}),
        );
        expect(find.text('Buy for \$6.49'), findsOneWidget);
        expect(find.text('Restore'), findsOneWidget);
        await _pumpStore(
          tester,
          key: UniqueKey(),
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({_entitlementId}),
        );
        expect(find.text('Owned'), findsOneWidget);
        expect(find.text('Restore'), findsOneWidget);
        await _pumpStore(
          tester,
          key: UniqueKey(),
          store: FakeStoreService(),
          entitlement: FakeEntitlementService({}),
        );
        expect(find.text('Store is unavailable right now.'), findsOneWidget);
        expect(find.text('Restore'), findsOneWidget);
      },
    );

    testWidgets(
      'WID-RS-08 while a restore is in flight the Restore and Buy buttons are locked and a second tap does not call restore again',
      (tester) async {
        final store = FakeStoreService(item: _item);
        store.restoreGate = Completer<RestoreOutcome>();
        await _pumpStore(
          tester,
          store: store,
          entitlement: FakeEntitlementService({}),
        );
        await tester.tap(find.text('Restore'));
        await tester.pump();
        expect(store.restoreCalls, 1);
        final restoreButton = tester.widget<TextButton>(
          find.widgetWithText(TextButton, 'Restore'),
        );
        expect(restoreButton.onPressed, isNull);
        final buyButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Buy for \$6.49'),
        );
        expect(buyButton.onPressed, isNull);
        await tester.tap(find.text('Restore'));
        await tester.pump();
        expect(store.restoreCalls, 1);
        store.restoreGate!.complete(RestoreOutcome.restored);
        await tester.pumpAndSettle();
        expect(find.text('Owned'), findsOneWidget);
      },
    );

    testWidgets(
      'WID-RS-09 in the unavailable state a restore in flight locks the Retry button too',
      (tester) async {
        final store = FakeStoreService();
        store.restoreGate = Completer<RestoreOutcome>();
        await _pumpStore(
          tester,
          store: store,
          entitlement: FakeEntitlementService({}),
        );
        expect(find.text('Store is unavailable right now.'), findsOneWidget);
        await tester.tap(find.text('Restore'));
        await tester.pump();
        expect(store.restoreCalls, 1);
        final retryButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Retry'),
        );
        expect(retryButton.onPressed, isNull);
        final restoreButton = tester.widget<TextButton>(
          find.widgetWithText(TextButton, 'Restore'),
        );
        expect(restoreButton.onPressed, isNull);
        store.restoreGate!.complete(RestoreOutcome.nothingToRestore);
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'WID-RS-10 after a restored outcome the product is not reloaded and the entitlement is not asked again',
      (tester) async {
        final entitlement = CountingEntitlementService(false);
        final store = FakeStoreService(item: _item);
        await _pumpStore(tester, store: store, entitlement: entitlement);
        expect(entitlement.calls, 1);
        expect(store.loadCalls, 1);
        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(find.text('Owned'), findsOneWidget);
        expect(store.restoreCalls, 1);
        expect(store.loadCalls, 1);
        expect(entitlement.calls, 1);
      },
    );
  });

  group('restart persistence (DebugFakeStore)', () {
    late Directory dir;
    late File dbFile;
    final opened = <AppDatabase>[];

    AppDatabase openDb() {
      final db = AppDatabase(NativeDatabase(dbFile));
      opened.add(db);
      return db;
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('store_restore_test');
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
      'WID-RS-11 a restore on the debug fake store survives closing and reopening the database',
      (tester) async {
        final db = openDb();
        final fake = DebugFakeStore(
          dao: ProgressDao(db),
          entitlementId: _entitlementId,
          productId: _productId,
          seedRestorable: true,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: StoreScreen(
              storeService: fake,
              entitlementService: fake,
              productId: _productId,
              entitlementId: _entitlementId,
            ),
          ),
        );
        await _pumpReal(tester);
        expect(find.text('Buy for FAKE STORE'), findsOneWidget);
        await tester.tap(find.text('Restore'));
        await _pumpReal(tester);
        expect(find.text('Purchase restored.'), findsOneWidget);
        expect(find.text('Owned'), findsOneWidget);

        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        await tester.runAsync(() => db.close());
        opened.remove(db);

        final reopened = openDb();
        final fakeAfter = DebugFakeStore(
          dao: ProgressDao(reopened),
          entitlementId: _entitlementId,
          productId: _productId,
          seedRestorable: false,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: StoreScreen(
              key: UniqueKey(),
              storeService: fakeAfter,
              entitlementService: fakeAfter,
              productId: _productId,
              entitlementId: _entitlementId,
            ),
          ),
        );
        await _pumpReal(tester);
        expect(find.text('Owned'), findsOneWidget);
      },
    );
  });

  group('accessibility guidelines and 200% text for all three states', () {
    Future<void> expectGuidelines(WidgetTester tester) async {
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    }

    testWidgets(
      'WID-RS-12 StoreScreen in all three states meets the accessibility guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpStore(
          tester,
          key: UniqueKey(),
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({}),
        );
        expect(find.text('Buy for \$6.49'), findsOneWidget);
        await expectGuidelines(tester);
        await _pumpStore(
          tester,
          key: UniqueKey(),
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({_entitlementId}),
        );
        expect(find.text('Owned'), findsOneWidget);
        await expectGuidelines(tester);
        await _pumpStore(
          tester,
          key: UniqueKey(),
          store: FakeStoreService(),
          entitlement: FakeEntitlementService({}),
        );
        expect(find.text('Store is unavailable right now.'), findsOneWidget);
        await expectGuidelines(tester);
        handle.dispose();
      },
    );

    testWidgets(
      'WID-RS-13 at 200% text on a 320x568 surface StoreScreen in all three states throws no layout exception',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Widget scaledApp(Widget home) {
          return MaterialApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: home,
              ),
            ),
          );
        }

        Future<void> pumpState({
          required StoreService store,
          required EntitlementService entitlement,
          required String stateText,
        }) async {
          await tester.pumpWidget(
            scaledApp(
              StoreScreen(
                key: UniqueKey(),
                storeService: store,
                entitlementService: entitlement,
                productId: _productId,
                entitlementId: _entitlementId,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(stateText), findsOneWidget);
          expect(tester.takeException(), isNull);
        }

        await pumpState(
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({}),
          stateText: 'Buy for \$6.49',
        );
        await pumpState(
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({_entitlementId}),
          stateText: 'Owned',
        );
        await pumpState(
          store: FakeStoreService(),
          entitlement: FakeEntitlementService({}),
          stateText: 'Store is unavailable right now.',
        );
      },
    );
  });

  group('goldens', () {
    testWidgets('GLD-RS-01 golden of the store screen in the buy state', (
      tester,
    ) async {
      await _pumpStore(
        tester,
        store: FakeStoreService(item: _item),
        entitlement: FakeEntitlementService({}),
      );
      expect(find.text('Buy for \$6.49'), findsOneWidget);
      expect(find.text('Restore'), findsOneWidget);
      // SA-UI-5: goldens are only compared on Linux.
      if (Platform.isLinux) {
        await expectLater(
          find.byType(StoreScreen),
          matchesGoldenFile('../../goldens/store.png'),
        );
      }
    });

    testWidgets('GLD-RS-02 golden of the store screen in the Owned state', (
      tester,
    ) async {
      await _pumpStore(
        tester,
        store: FakeStoreService(item: _item),
        entitlement: FakeEntitlementService({_entitlementId}),
      );
      expect(find.text('Owned'), findsOneWidget);
      expect(find.text('Restore'), findsOneWidget);
      // SA-UI-5: goldens are only compared on Linux.
      if (Platform.isLinux) {
        await expectLater(
          find.byType(StoreScreen),
          matchesGoldenFile('../../goldens/store_owned.png'),
        );
      }
    });
  });
}
