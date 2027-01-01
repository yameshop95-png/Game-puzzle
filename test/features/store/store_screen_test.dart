// Contract S3-02 widget tests (WID-ST-01..12) for
// the store entry point and the store screen.
// Written and hash-locked BEFORE the implementation
// (stacked-PR process). Every service is a fake —
// no test touches the real RevenueCat SDK.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/menu/menu_store_screen.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/entitlement_service.dart';
import 'package:game_puzzle/services/store_service.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_store.dart';

const String _productId = 'level1_pack';
const String _entitlementId = 'level1';
const StoreItem _item = StoreItem(id: _productId, priceString: '\$6.49');

class _FakeThemeProvider implements ThemeProgressProvider {
  @override
  Future<List<ThemeViewModel>> loadThemes() async => const [
    ThemeViewModel(
      themeId: 'animals',
      displayName: 'Animals',
      puzzleCount: 1,
      solvedCount: 0,
      nextLevelLocked: true,
    ),
  ];
}

// ALBUM-1 port: the home surface under the entry
// cases is Home now, not the removed Shelf — the
// hamburger lives on Home's masthead unchanged.
class _FakeHomeProvider implements HomeProgressProvider {
  @override
  Future<HomeData> loadHome() async =>
      const HomeData(restoredCount: 0, totalCount: 125);
}

Widget _fakeHome({VoidCallback? onMenuSelected}) {
  return HomeScreen(
    continueProvider: null,
    homeProvider: _FakeHomeProvider(),
    onMenuSelected: onMenuSelected,
    onContinueSelected: (_) {},
    onOpenWall: () {},
  );
}

/// drift answers from a background isolate; give
/// the real event loop a turn so pending DB work
/// lands, then settle.
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpStore(
  WidgetTester tester, {
  required StoreService store,
  required EntitlementService entitlement,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: StoreScreen(
        storeService: store,
        entitlementService: entitlement,
        productId: _productId,
        entitlementId: _entitlementId,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // MENU-1 §4.3 item 6: the IDs stay; the bodies
  // pin the hamburger that replaces the Store
  // button (contract §2.6.1).
  group('store entry point (HomeScreen)', () {
    testWidgets(
      'WID-ST-01 without onMenuSelected there is no hamburger',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: _fakeHome(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Menu'), findsNothing);
        expect(
          find.byKey(const ValueKey('menu-hamburger-disc')),
          findsNothing,
        );
      },
    );

    testWidgets('WID-ST-02 with onMenuSelected the hamburger fires it', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: _fakeHome(onMenuSelected: () => taps++),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Menu'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Menu'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('app shell wiring', () {
    late Directory dir;
    late File dbFile;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('store_shell_test');
      dbFile = File('${dir.path}/game_puzzle.sqlite');
    });

    tearDown(() async {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });

    testWidgets(
      'WID-ST-03 the shell opens the Menu store through Menu → Store',
      (tester) async {
        final db = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db.close);
        await tester.pumpWidget(
          MyApp(
            themeProvider: _FakeThemeProvider(),
            dao: ProgressDao(db),
            entitlementService: FakeEntitlementService({}),
            storeService: FakeStoreService(item: _item),
          ),
        );
        await _pumpReal(tester);
        await tester.tap(find.bySemanticsLabel('Menu'));
        await _pumpReal(tester);
        expect(find.byType(MenuScreen), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('menu-row-store')));
        await _pumpReal(tester);
        expect(find.byType(MenuStoreScreen), findsOneWidget);
        expect(find.text('Level 1'), findsOneWidget);
        expect(find.text('Level 5'), findsOneWidget);
      },
    );

    testWidgets(
      'WID-ST-12 the shell never calls the store services before the store opens',
      (tester) async {
        final db = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db.close);
        final entitlement = CountingEntitlementService(false);
        final store = FakeStoreService(item: _item);
        await tester.pumpWidget(
          MyApp(
            themeProvider: _FakeThemeProvider(),
            dao: ProgressDao(db),
            entitlementService: entitlement,
            storeService: store,
          ),
        );
        await tester.pumpAndSettle();
        expect(entitlement.calls, 0);
        expect(store.loadCalls, 0);
        expect(store.purchaseCalls, 0);
        expect(store.restoreCalls, 0);
      },
    );
  });

  group('StoreScreen', () {
    testWidgets(
      'WID-ST-04 not owned with a product shows the pinned copy and verbatim price',
      (tester) async {
        await _pumpStore(
          tester,
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({}),
        );
        expect(find.text('Level 1 Pack'), findsOneWidget);
        expect(
          find.text('Unlock every Level 1 puzzle in all themes.'),
          findsOneWidget,
        );
        expect(find.text('Buy for \$6.49'), findsOneWidget);
      },
    );

    testWidgets('WID-ST-05 owned shows Owned and no buy button', (
      tester,
    ) async {
      await _pumpStore(
        tester,
        store: FakeStoreService(item: _item),
        entitlement: FakeEntitlementService({_entitlementId}),
      );
      expect(find.text('Owned'), findsOneWidget);
      expect(find.text('Buy for \$6.49'), findsNothing);
    });

    testWidgets(
      'WID-ST-06 no matching product shows the unavailable message and Retry recovers',
      (tester) async {
        final store = FakeStoreService();
        await _pumpStore(
          tester,
          store: store,
          entitlement: FakeEntitlementService({}),
        );
        expect(find.text('Store is unavailable right now.'), findsOneWidget);
        expect(find.text('Buy for \$6.49'), findsNothing);
        store.item = _item;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('Buy for \$6.49'), findsOneWidget);
      },
    );

    testWidgets(
      'WID-ST-07 a purchased outcome stays on the store screen, turns the card Owned, and confirms',
      (tester) async {
        await _pumpStore(
          tester,
          store: FakeStoreService(
            item: _item,
            purchaseOutcome: PurchaseOutcome.purchased,
          ),
          entitlement: FakeEntitlementService({}),
        );
        await tester.tap(find.text('Buy for \$6.49'));
        await tester.pumpAndSettle();
        expect(find.byType(StoreScreen), findsOneWidget);
        expect(find.text('Owned'), findsOneWidget);
        expect(find.text('Purchase complete.'), findsOneWidget);
      },
    );

    testWidgets('WID-ST-08 a cancelled outcome is silent', (tester) async {
      await _pumpStore(
        tester,
        store: FakeStoreService(
          item: _item,
          purchaseOutcome: PurchaseOutcome.cancelled,
        ),
        entitlement: FakeEntitlementService({}),
      );
      await tester.tap(find.text('Buy for \$6.49'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Purchase complete.'), findsNothing);
      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Buy for \$6.49'),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('WID-ST-09 a failed outcome shows the failure message', (
      tester,
    ) async {
      await _pumpStore(
        tester,
        store: FakeStoreService(
          item: _item,
          purchaseOutcome: PurchaseOutcome.failed,
        ),
        entitlement: FakeEntitlementService({}),
      );
      await tester.tap(find.text('Buy for \$6.49'));
      await tester.pumpAndSettle();
      expect(
        find.text('Purchase failed. Check your connection and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('WID-ST-10 a pending outcome shows the pending message', (
      tester,
    ) async {
      await _pumpStore(
        tester,
        store: FakeStoreService(
          item: _item,
          purchaseOutcome: PurchaseOutcome.pending,
        ),
        entitlement: FakeEntitlementService({}),
      );
      await tester.tap(find.text('Buy for \$6.49'));
      await tester.pumpAndSettle();
      expect(
        find.text('Payment pending. The pack unlocks when payment completes.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'WID-ST-11 while a purchase is in flight the buy button is locked',
      (tester) async {
        final store = FakeStoreService(item: _item);
        store.purchaseGate = Completer<PurchaseOutcome>();
        await _pumpStore(
          tester,
          store: store,
          entitlement: FakeEntitlementService({}),
        );
        await tester.tap(find.text('Buy for \$6.49'));
        await tester.pump();
        final button = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Buy for \$6.49'),
        );
        expect(button.onPressed, isNull);
        await tester.tap(find.text('Buy for \$6.49'));
        await tester.pump();
        expect(store.purchaseCalls, 1);
        store.purchaseGate!.complete(PurchaseOutcome.cancelled);
        await tester.pumpAndSettle();
      },
    );
  });

  group('accessibility guidelines and 200% text (verdict 7293024766)', () {
    Future<void> expectGuidelines(WidgetTester tester) async {
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    }

    Future<void> pumpThemeSelectWithStore(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(home: _fakeHome(onMenuSelected: () {})),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'WID-ST-13 StoreScreen in all three states and HomeScreen with the Menu entry meet the accessibility guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpStore(
          tester,
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({}),
        );
        await expectGuidelines(tester);
        await _pumpStore(
          tester,
          store: FakeStoreService(item: _item),
          entitlement: FakeEntitlementService({_entitlementId}),
        );
        await expectGuidelines(tester);
        await _pumpStore(
          tester,
          store: FakeStoreService(),
          entitlement: FakeEntitlementService({}),
        );
        await expectGuidelines(tester);
        await pumpThemeSelectWithStore(tester);
        await expectGuidelines(tester);
        handle.dispose();
      },
    );

    testWidgets(
      'WID-ST-14 at 200% text on a 320x568 surface the store and theme select screens throw no layout exception',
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

        await tester.pumpWidget(
          scaledApp(
            StoreScreen(
              storeService: FakeStoreService(item: _item),
              entitlementService: FakeEntitlementService({}),
              productId: _productId,
              entitlementId: _entitlementId,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          scaledApp(
            StoreScreen(
              storeService: FakeStoreService(),
              entitlementService: FakeEntitlementService({}),
              productId: _productId,
              entitlementId: _entitlementId,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          scaledApp(_fakeHome(onMenuSelected: () {})),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
