// Contract MENU-1 §4.2 — Home + hamburger
// (MENU-T1-01..06). The standalone cases pump the
// home surface with the Menu entry; the shell
// cases drive the real MyApp.
//
// ALBUM-1 port (sửa-khoá kê khai): the home
// surface is Home now, not the removed Shelf —
// the masthead, the wordmark and the hamburger
// disc moved over unchanged, so T1-01/02/03/05/06
// keep their assertions on the new surface.
// T1-04's drawer-kept clause died with the
// drawer: the case now pins the Menu round trip
// back to Home itself. The wall-side return
// (Menu over the wall keeps the room) is covered
// by the ALBUM-1 cases.
//
// ERRATUM (Paul's ruling, chat 28/12/2026 —
// "Menu sang góc phải như Duet"): the disc no
// longer stands at MENU-1 §2.2's position A
// (beside the wordmark, at the masthead's end).
// On Home it stands at the hero's top RIGHT
// corner, mirroring the plaque at the top-left,
// as the Duet draft draws it. T1-01 and T1-05
// are re-pinned to the new place under that
// ruling; every other surface keeps its disc
// where its own contract puts it.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';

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
    'text': {
      'en': 'A sample picture.',
      'en_word': 'Every calf in the picture has its own pose and mood.',
    },
    'reviewed_by': 'James',
    'reviewed_on': '2026-11-28',
  },
]);

AssetLoader _fakeLoader() =>
    AssetLoader(loadString: (_) async => _manifestA1p1());

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Widget _themed(Widget home) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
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
    dir = await Directory.systemTemp.createTemp('menu_home_test');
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

  Future<void> pumpShell(WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(
        dao: ProgressDao(openDb()),
        assetLoader: _fakeLoader(),
        entitlementService: FakeEntitlementService(const {}),
      ),
    );
    await _pumpReal(tester);
  }

  testWidgets(
    'MENU-T1-01 portrait home carries exactly one hamburger disc at the hero top right',
    (tester) async {
      await tester.pumpWidget(_themed(_fakeHome(onMenuSelected: () {})));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Menu'), findsOneWidget);
      expect(find.byIcon(Icons.menu), findsOneWidget);
      // Paul's ruling of 28/12/2026 (erratum to
      // MENU-1 §2.2 for Home): the disc stands at
      // the hero's top RIGHT corner — right of the
      // "PaperFox" wordmark, in its band, with its
      // touch target's right inset mirroring the
      // plaque's left inset (both 32 from the
      // screen edge: 12 of page padding + 20 of
      // hero inset, on the default 800dp surface;
      // the painted disc itself sits centred in
      // its 48dp target, 4dp in from its edge).
      final disc = tester.getRect(
        find.byKey(const ValueKey('menu-hamburger-disc')),
      );
      final target = tester.getRect(find.bySemanticsLabel('Menu'));
      final wordmark = tester.getRect(find.text('PaperFox'));
      // The plaque's own box (its key since item 6
      // of 8166379728 centred the wordmark on its
      // ink — the wordmark's left edge no longer
      // marks the sign's edge; the invariant is
      // the SIGN's inset, measured on the sign).
      final plaque = tester.getRect(
        find.byKey(const ValueKey('home-plaque')),
      );
      expect(disc.center.dx, greaterThan(wordmark.center.dx));
      expect(disc.center.dx, greaterThan(800 / 2));
      expect(800 - target.right, closeTo(plaque.left, 1.0));
      // Same masthead row as the wordmark (§2.2.2).
      expect(disc.top, lessThan(wordmark.bottom));
      expect(disc.bottom, greaterThan(wordmark.top));
      expect(disc.width, 40);
      expect(disc.height, 40);

      // At phone width the disc must not squeeze the
      // wordmark onto a second line (mock v4).
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_themed(_fakeHome()));
      await tester.pumpAndSettle();
      final alone = tester.getSize(find.text('PaperFox')).height;
      await tester.pumpWidget(_themed(_fakeHome(onMenuSelected: () {})));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.text('PaperFox')).height, alone);
    },
  );

  testWidgets(
    'MENU-T1-02 home no longer carries Store, Privacy Policy or the gear, portrait or landscape',
    (tester) async {
      await pumpShell(tester);
      expect(find.text('Store'), findsNothing);
      expect(find.text('Privacy Policy'), findsNothing);
      expect(find.byIcon(Icons.settings), findsNothing);

      tester.view.physicalSize = const Size(856, 384);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpShell(tester);
      expect(find.text('Store'), findsNothing);
      expect(find.text('Privacy Policy'), findsNothing);
      expect(find.byIcon(Icons.settings), findsNothing);
    },
  );

  testWidgets(
    'MENU-T1-03 home has no back button in any form',
    (tester) async {
      await tester.pumpWidget(_themed(_fakeHome(onMenuSelected: () {})));
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsNothing);
      expect(find.bySemanticsLabel('Back'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
    },
  );

  testWidgets(
    'MENU-T1-04 the hamburger opens the Menu page once; its back disc returns home',
    (tester) async {
      await pumpShell(tester);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Menu'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Back'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    },
  );

  testWidgets(
    'MENU-T1-05 landscape: the hamburger stands at the hero top right and opens the Menu',
    (tester) async {
      tester.view.physicalSize = const Size(856, 384);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpShell(tester);

      final hamburger = find.bySemanticsLabel('Menu');
      expect(hamburger, findsOneWidget);
      // Paul's ruling of 28/12/2026: at landscape
      // the disc stands at the hero's top right.
      // RE-PINNED by item 3 of 8166379728 (chat
      // 29/12/2026): the side layout turned
      // around — the painting stands on the LEFT
      // and the panel on the right — so the hero
      // no longer reaches the screen's right
      // edge, and the disc's place is measured
      // against the HERO: its centre in the
      // hero's right half, its touch target 20dp
      // inside the hero's right edge, as it
      // stands in portrait.
      // The hero's frame (its key): the board
      // painter only stands when a painting does,
      // and the shell may stand the empty mat.
      final hero = tester.getRect(
        find.byKey(const ValueKey('home-hero-frame')),
      );
      final disc = tester.getRect(
        find.byKey(const ValueKey('menu-hamburger-disc')),
      );
      final target = tester.getRect(find.bySemanticsLabel('Menu'));
      expect(disc.center.dx, greaterThan(hero.center.dx));
      expect(hero.right - target.right, closeTo(20, 1.0));
      // And the painting really stands on the
      // left: the hero's left edge is the page's
      // left inset, the panel's column right of
      // it (the button's right edge past the
      // hero's right edge).
      expect(hero.left, closeTo(12, 1.0));

      await tester.tap(hamburger);
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);
    },
  );

  testWidgets(
    'MENU-T1-06 the masthead with the hamburger fits 320dp at 200% text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: _fakeHome(onMenuSelected: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Menu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
