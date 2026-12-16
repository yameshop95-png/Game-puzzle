// Contract MENU-1 §4.2 — the Store in the Menu
// (MENU-T1-21..25). Written and hash-locked
// BEFORE the feat exists (stacked-PR process):
// the stub MenuStoreScreen loads and renders the
// pinned rows, so the display cases (T1-21, T1-22,
// T1-25) hold on this branch; Buy and Restore are
// inert in the stub, so the outcome case (T1-24)
// and the shell sync case (T1-23) are RED by
// design. Every service is a fake — no test talks
// to the real RevenueCat SDK. The Generator must
// not edit, skip, or loosen these tests.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/menu/menu_store_screen.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';
import 'package:game_puzzle/services/store_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_store.dart';

const String _productId = 'level1_pack';
const String _entitlementId = 'level1';
const StoreItem _item = StoreItem(id: _productId, priceString: '\$6.49');

String _manifestTwo() => jsonEncode([
  for (final id in ['a1p1', 'a1p2'])
    {
      'image_id': id,
      'theme': 'animals',
      'level': 1,
      'title': 'Title $id',
      'creator': {'name': 'A Creator'},
      'creation_year': 1900,
      'source': {'institution': 'A Museum'},
      'rights': {'status': 'cc0'},
      'image': {'file': 'animals/$id.jpg'},
      'text': {'en': 'A sentence for $id.', 'en_word': 'One two.'},
      'reviewed_by': 'James',
      'reviewed_on': '2026-12-02',
    },
]);

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Widget _themed(Widget home, {ThemeMode mode = ThemeMode.light}) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
    themeMode: mode,
    home: home,
  );
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFamily('Fraunces', const [
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', const [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('menu_store_test');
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
    'MENU-T1-21 five pack rows: Level 1 sells at the served priceString, Levels 2-5 are static Coming Soon cards with no price anywhere',
    (tester) async {
      await tester.pumpWidget(
        _themed(
          MenuStoreScreen(
            storeService: FakeStoreService(item: _item),
            entitlementService: FakeEntitlementService(const {}),
            productId: _productId,
            entitlementId: _entitlementId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (var level = 1; level <= 5; level++) {
        expect(find.text('Level $level'), findsOneWidget);
      }
      expect(find.text('125 prints · all 5 themes'), findsNWidgets(5));
      expect(find.text('Buy for \$6.49'), findsOneWidget);
      expect(find.text('Coming Soon'), findsNWidgets(4));
      // No Coming Soon row is a button, and the
      // only price-shaped text on the page is the
      // Level 1 buy button's.
      expect(
        find.ancestor(
          of: find.text('Coming Soon'),
          matching: find.byType(ElevatedButton),
        ),
        findsNothing,
      );
      final priced = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where((s) => s.contains('\$'))
          .toList();
      expect(priced, ['Buy for \$6.49']);
    },
  );

  testWidgets(
    'MENU-T1-22 owned: Level 1 reads Owned with no buy button and the Coming Soon rows do not change',
    (tester) async {
      await tester.pumpWidget(
        _themed(
          MenuStoreScreen(
            storeService: FakeStoreService(item: _item),
            entitlementService: FakeEntitlementService({_entitlementId}),
            productId: _productId,
            entitlementId: _entitlementId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Owned'), findsOneWidget);
      expect(find.textContaining('Buy for'), findsNothing);
      expect(find.text('Coming Soon'), findsNWidgets(4));
    },
  );

  testWidgets(
    'MENU-T1-23 a purchase on the Menu store syncs: the Menu summary flips to owned and the old store screen reads the same state',
    (tester) async {
      final dao = ProgressDao(openDb());
      final fake = DebugFakeStore(
        dao: dao,
        entitlementId: _entitlementId,
        productId: _productId,
      );
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: AssetLoader(loadString: (_) async => _manifestTwo()),
          entitlementService: fake,
          storeService: fake,
        ),
      );
      await _pumpReal(tester);
      await tester.tap(find.bySemanticsLabel('Menu'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('menu-row-store')));
      await _pumpReal(tester);
      expect(find.byType(MenuStoreScreen), findsOneWidget);

      await tester.tap(find.text('Buy for FAKE STORE'));
      await _pumpReal(tester);
      expect(find.text('Owned'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Back'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.text('Level packs · Level 1 owned'), findsOneWidget);

      // The old store screen, over the same
      // services, reads the same owned state
      // (§2.6.4 — one entitlement source).
      await tester.pumpWidget(
        _themed(
          StoreScreen(
            storeService: fake,
            entitlementService: fake,
            productId: _productId,
            entitlementId: _entitlementId,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Owned'), findsOneWidget);
    },
  );

  testWidgets(
    'MENU-T1-24 Restore on the Menu store speaks the SA-SR messages and locks Buy and Restore while it runs',
    (tester) async {
      Future<void> pumpWith(FakeStoreService store) async {
        await tester.pumpWidget(
          _themed(
            // A fresh key per pump, as in T1-25:
            // each outcome gets a fresh screen.
            MenuStoreScreen(
              key: UniqueKey(),
              storeService: store,
              entitlementService: FakeEntitlementService(const {}),
              productId: _productId,
              entitlementId: _entitlementId,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpWith(FakeStoreService(item: _item));
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(find.text('Purchase restored.'), findsOneWidget);
      expect(find.text('Owned'), findsOneWidget);

      await pumpWith(
        FakeStoreService(
          item: _item,
          restoreOutcome: RestoreOutcome.nothingToRestore,
        ),
      );
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(find.text('No purchases to restore.'), findsOneWidget);
      expect(find.text('Owned'), findsNothing);

      await pumpWith(
        FakeStoreService(
          item: _item,
          restoreOutcome: RestoreOutcome.failed,
        ),
      );
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(
        find.text('Restore failed. Check your connection and try again.'),
        findsOneWidget,
      );

      // While a restore is in flight, both
      // actions lock (the SA-SR-4 shared flag).
      final gated = FakeStoreService(item: _item);
      gated.restoreGate = Completer<RestoreOutcome>();
      await pumpWith(gated);
      await tester.tap(find.text('Restore'));
      await tester.pump();
      final buy = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('Buy for \$6.49'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(buy.onPressed, isNull);
      final restore = tester.widget<TextButton>(
        find.ancestor(
          of: find.text('Restore'),
          matching: find.byType(TextButton),
        ),
      );
      expect(restore.onPressed, isNull);
      gated.restoreGate!.complete(RestoreOutcome.restored);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'MENU-T1-25 the Level 1 price is the served priceString verbatim, never a hardcoded figure',
    (tester) async {
      Future<void> pumpWith(String price) async {
        await tester.pumpWidget(
          _themed(
            // A fresh key per pump: an unkeyed
            // screen keeps its State (and its
            // already-loaded product) when a test
            // pumps a second instance.
            MenuStoreScreen(
              key: UniqueKey(),
              storeService: FakeStoreService(
                item: StoreItem(id: _productId, priceString: price),
              ),
              entitlementService: FakeEntitlementService(const {}),
              productId: _productId,
              entitlementId: _entitlementId,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpWith('\$6.49');
      expect(find.text('Buy for \$6.49'), findsOneWidget);

      await pumpWith('\$7.99');
      expect(find.text('Buy for \$7.99'), findsOneWidget);
      expect(find.textContaining('6.49'), findsNothing);
    },
  );

  testWidgets('MENU-GLD the Menu store, light', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _themed(
        MenuStoreScreen(
          storeService: FakeStoreService(item: _item),
          entitlementService: FakeEntitlementService(const {}),
          productId: _productId,
          entitlementId: _entitlementId,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MenuStoreScreen),
      matchesGoldenFile('../../goldens/menu_store.png'),
    );
  });

  testWidgets('MENU-GLD the Menu store, dark', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _themed(
        MenuStoreScreen(
          storeService: FakeStoreService(item: _item),
          entitlementService: FakeEntitlementService(const {}),
          productId: _productId,
          entitlementId: _entitlementId,
        ),
        mode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MenuStoreScreen),
      matchesGoldenFile('../../goldens/menu_store_dark.png'),
    );
  });
}
