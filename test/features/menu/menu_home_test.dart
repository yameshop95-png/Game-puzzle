// Contract MENU-1 §4.2 — Home + hamburger
// (MENU-T1-01..06). The standalone cases pump the
// Shelf with the new onMenuSelected surface; the
// shell cases drive the real MyApp. Written and
// hash-locked BEFORE the feat exists (stacked-PR
// process): on the test branch the stub Shelf
// draws the hamburger beside the three old
// buttons and the shell wires nothing, so the
// cases pinning the old buttons' absence, the
// missing back button and the shell navigation
// are RED by design; the surface cases (T1-01,
// T1-06) already hold and guard the feat. The
// Generator must not edit, skip, or loosen these
// tests.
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
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';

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
    'MENU-T1-01 portrait home carries exactly one hamburger disc at position A',
    (tester) async {
      await tester.pumpWidget(
        _themed(
          ThemeSelectScreen(
            provider: _FakeThemeProvider(),
            onThemeSelected: (_) {},
            onMenuSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Menu'), findsOneWidget);
      expect(find.byIcon(Icons.menu), findsOneWidget);
      // Position A: the disc stands right of the
      // "PaperFox" wordmark, in the masthead band.
      final disc = tester.getRect(
        find.byKey(const ValueKey('menu-hamburger-disc')),
      );
      final wordmark = tester.getRect(find.text('PaperFox'));
      expect(disc.center.dx, greaterThan(wordmark.center.dx));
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
      await tester.pumpWidget(
        _themed(
          ThemeSelectScreen(
            provider: _FakeThemeProvider(),
            onThemeSelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final alone = tester.getSize(find.text('PaperFox')).height;
      await tester.pumpWidget(
        _themed(
          ThemeSelectScreen(
            provider: _FakeThemeProvider(),
            onThemeSelected: (_) {},
            onMenuSelected: () {},
          ),
        ),
      );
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
    'MENU-T1-03 home has no back button in any form, even with a drawer open',
    (tester) async {
      await tester.pumpWidget(
        _themed(
          ThemeSelectScreen(
            provider: _FakeThemeProvider(),
            onThemeSelected: (_) {},
            onMenuSelected: () {},
            openThemeId: 'animals',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsNothing);
      expect(find.bySemanticsLabel('Back'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
    },
  );

  testWidgets(
    'MENU-T1-04 the hamburger opens the Menu page once; its back disc returns home with the drawer kept',
    (tester) async {
      await pumpShell(tester);
      await tester.tap(find.text('Animals'));
      await _pumpReal(tester);
      expect(
        find.byKey(const ValueKey('puzzle-card-a1p1')),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Menu'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Back'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsNothing);
      expect(find.byType(ThemeSelectScreen), findsOneWidget);
      // The drawer the player left open is still
      // open (§2.2.4).
      expect(
        find.byKey(const ValueKey('puzzle-card-a1p1')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'MENU-T1-05 landscape two-column: the hamburger ends the left masthead column and opens the Menu',
    (tester) async {
      tester.view.physicalSize = const Size(856, 384);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpShell(tester);

      final hamburger = find.bySemanticsLabel('Menu');
      expect(hamburger, findsOneWidget);
      // The masthead lives in the left column
      // (~38% of 856 dp): the disc's centre stays
      // in the left half of the screen.
      expect(tester.getCenter(hamburger).dx, lessThan(856 * 0.5));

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
              child: ThemeSelectScreen(
                provider: _FakeThemeProvider(),
                onThemeSelected: (_) {},
                onMenuSelected: () {},
              ),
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
