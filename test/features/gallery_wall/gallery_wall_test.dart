// Contract ALBUM-1 — the Gallery wall, Home and
// the light turn. Cases written for the feat PR
// (Paul's order of 27/12/2026: code first, API
// Opus review after); the IDs follow the
// contract's ALB-T1 list, and each case names
// what it does NOT cover — the pixel cases
// (ALB-T1-01/03/05-pixel/07) belong to the
// harness-fixture step and are not claimed here.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
import 'package:game_puzzle/features/gallery_wall/wall_glow.dart';
import 'package:game_puzzle/features/gallery_wall/wall_layout.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_tile.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';

PuzzleAsset _asset(
  String id,
  String theme,
  int position, {
  bool masterpiece = false,
  String? title,
}) {
  return PuzzleAsset(
    id: id,
    theme: theme,
    level: 1,
    title: title ?? 'Painting $position of $theme',
    textEn: 'A sentence for $id.',
    textEnWord: 'A sentence for $id.',
    masterpiece: masterpiece,
    playPath: 'packs/$theme/1/$id/play.webp',
    thumbPath: 'packs/$theme/1/$id/thumb.webp',
    creator: 'A Creator',
    institution: 'A Museum',
  );
}

PuzzleCardViewModel _card(
  String theme,
  int position, {
  bool solved = false,
  bool locked = false,
  bool masterpiece = false,
  int? inProgressPercent,
  String? title,
}) {
  return PuzzleCardViewModel(
    asset: _asset(
      '${theme}_1_${position.toString().padLeft(2, '0')}',
      theme,
      position,
      masterpiece: masterpiece,
      title: title,
    ),
    position: position,
    solved: solved,
    locked: locked,
    inProgressPercent: inProgressPercent,
  );
}

/// A full five-theme wall: 25 cards per theme,
/// generated. [animals] overrides the Animals
/// room; [solvedByTheme] marks extra solved
/// positions per theme.
GalleryWallData _fullWall({
  List<PuzzleCardViewModel>? animals,
  Map<String, Set<int>> solvedByTheme = const {},
}) {
  var restored = 0;
  final themes = <GalleryThemeData>[];
  for (final info in themeCatalog) {
    final cards =
        (info.id == 'animals' && animals != null)
            ? animals
            : [
                for (var pos = 1; pos <= 25; pos++)
                  _card(
                    info.id,
                    pos,
                    masterpiece: pos == 24,
                    solved: (solvedByTheme[info.id] ?? const {}).contains(
                      pos,
                    ),
                  ),
              ];
    restored += cards.where((c) => c.solved).length;
    themes.add(
      GalleryThemeData(info: info, cards: cards, nextLevelLocked: false),
    );
  }
  return GalleryWallData(themes: themes, restoredCount: restored, totalCount: 125);
}

class _FakeWallProvider implements GalleryWallProvider {
  _FakeWallProvider(this.data);

  final GalleryWallData data;

  @override
  Future<GalleryWallData> loadWall() async => data;
}

Widget _themed(Widget home, {bool dark = false}) {
  return MaterialApp(
    theme: buildPaperFoxTheme(
      dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
    ),
    home: home,
  );
}

Widget _wall(
  GalleryWallData data, {
  Key? key,
  String initialThemeId = 'animals',
  ValueChanged<PuzzleAsset>? onPuzzleSelected,
  VoidCallback? onLockedBannerSelected,
  ValueChanged<String>? onThemeChanged,
}) {
  return GalleryWallScreen(
    key: key,
    provider: _FakeWallProvider(data),
    initialThemeId: initialThemeId,
    onPuzzleSelected: onPuzzleSelected ?? (_) {},
    onBack: () {},
    onMenuSelected: () {},
    onThemeChanged: onThemeChanged,
    onLockedBannerSelected: onLockedBannerSelected,
  );
}

/// Pumps the wall without pumpAndSettle: the
/// light turn's timers would keep the fake clock
/// busy forever, so the surface cases advance in
/// small steps and stay ahead of the first pick
/// (2.5s) unless the case is about the turn.
Future<void> _pumpWall(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(_themed(widget));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
}

void main() {
  group('wall layout (ALB-T1-14, geometry half)', () {
    test('25 paintings fit one screen, true aspects, no overlap', () {
      final aspects = [
        for (var i = 0; i < 25; i++) [1.5, 0.75, 1.0, 1.33, 0.8][i % 5],
      ];
      final tiles = layoutWallTiles(
        aspects: aspects,
        area: const Size(360, 600),
      );
      expect(tiles, hasLength(25));
      for (final tile in tiles) {
        expect(tile.rect.left, greaterThanOrEqualTo(0));
        expect(tile.rect.top, greaterThanOrEqualTo(0));
        expect(tile.rect.right, lessThanOrEqualTo(360.001));
        expect(tile.rect.bottom, lessThanOrEqualTo(600.001));
        final aspect = tile.rect.width / tile.rect.height;
        expect(aspect, closeTo(aspects[tile.index], 0.02));
      }
      for (var i = 0; i < tiles.length; i++) {
        for (var j = i + 1; j < tiles.length; j++) {
          expect(
            tiles[i].rect.overlaps(tiles[j].rect),
            isFalse,
            reason: 'tiles $i and $j overlap',
          );
        }
      }
    });

    test('a very short area still fits by scaling down', () {
      final tiles = layoutWallTiles(
        aspects: const [1.5, 1.5, 1.5, 1.5],
        area: const Size(360, 60),
      );
      expect(tiles, hasLength(4));
      for (final tile in tiles) {
        expect(tile.rect.bottom, lessThanOrEqualTo(60.001));
      }
    });

    test('ALB-T1-04 unit: the disc side is .36 clamped to 18-34', () {
      expect(wallLockDiscSide(40), 18); // 14.4 -> floor
      expect(wallLockDiscSide(75), closeTo(27, 0.001)); // inside
      expect(wallLockDiscSide(100), 34); // 36 -> cap
      expect(wallLockDiscSide(50), 18); // exactly the floor
    });
  });

  group('light turn (ALB-T1-02/09/11, controller level)', () {
    testWidgets('the cycle runs 2.5 / 1.8 / 2.6 / 1.1 / 1.3 and never repeats', (
      tester,
    ) async {
      final picks = <int>[];
      final controller = WallGlowController(
        candidates: const [0, 1, 2],
        chooser: (candidates, last) {
          final next = candidates.firstWhere(
            (c) => c != last,
            orElse: () => candidates.first,
          );
          picks.add(next);
          return next;
        },
      );
      addTearDown(controller.dispose);
      controller.start();
      expect(controller.phase, WallGlowPhase.waiting);
      await tester.pump(const Duration(milliseconds: 2499));
      expect(controller.phase, WallGlowPhase.waiting);
      await tester.pump(const Duration(milliseconds: 1));
      expect(controller.phase, WallGlowPhase.fadingIn);
      expect(controller.currentIndex, 0);
      await tester.pump(const Duration(milliseconds: 1800));
      expect(controller.phase, WallGlowPhase.holding);
      await tester.pump(const Duration(milliseconds: 2600));
      expect(controller.phase, WallGlowPhase.fadingOut);
      // The next pick starts 1.3s after the fade-out
      // STARTS; the disc clears at its end (1.1s).
      await tester.pump(const Duration(milliseconds: 1100));
      expect(controller.phase, WallGlowPhase.idle);
      expect(controller.currentIndex, isNull);
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.phase, WallGlowPhase.fadingIn);
      expect(controller.currentIndex, 1);
      expect(picks, [0, 1]);
    });

    testWidgets('one candidate lights once and stays lit', (tester) async {
      final controller = WallGlowController(candidates: const [3]);
      addTearDown(controller.dispose);
      controller.start();
      await tester.pump(const Duration(milliseconds: 2500));
      expect(controller.phase, WallGlowPhase.fadingIn);
      await tester.pump(const Duration(milliseconds: 1800));
      expect(controller.phase, WallGlowPhase.holding);
      await tester.pump(const Duration(seconds: 30));
      expect(controller.phase, WallGlowPhase.holding);
      expect(controller.currentIndex, 3);
    });

    testWidgets('no candidates: nothing ever lights', (tester) async {
      final controller = WallGlowController(candidates: const []);
      addTearDown(controller.dispose);
      controller.start();
      await tester.pump(const Duration(seconds: 30));
      expect(controller.phase, WallGlowPhase.idle);
      expect(controller.currentIndex, isNull);
    });

    testWidgets('Reduce Motion: one pick at once, settled', (tester) async {
      final controller = WallGlowController(
        candidates: const [1, 2],
        reduceMotion: true,
        chooser: (candidates, last) => candidates.last,
      );
      addTearDown(controller.dispose);
      controller.start();
      expect(controller.phase, WallGlowPhase.settled);
      expect(controller.currentIndex, 2);
      await tester.pump(const Duration(seconds: 30));
      expect(controller.phase, WallGlowPhase.settled);
      expect(controller.currentIndex, 2);
    });

    testWidgets('pause makes no new pick; resume continues', (tester) async {
      final controller = WallGlowController(
        candidates: const [0, 1],
        chooser: (candidates, last) =>
            candidates.firstWhere((c) => c != last, orElse: () => candidates.first),
      );
      addTearDown(controller.dispose);
      controller.start();
      controller.pause();
      await tester.pump(const Duration(seconds: 10));
      expect(controller.currentIndex, isNull);
      controller.start();
      await tester.pump(const Duration(milliseconds: 2500));
      expect(controller.phase, WallGlowPhase.fadingIn);
    });
  });

  group('wall surface', () {
    testWidgets('ALB-T1-15 header and heading counts come from the data', (
      tester,
    ) async {
      final data = _fullWall(
        solvedByTheme: const {
          'animals': {1, 2, 24},
          'landscapes': {5},
        },
      );
      await _pumpWall(tester, _wall(data));
      expect(find.text('COLLECTION ARCHIVE'), findsOneWidget);
      expect(find.text('4 of 125 Prints Restored'), findsOneWidget);
      expect(find.text('Animals'), findsWidgets);
      expect(
        find.text('3 of 25 solved · Includes 1 Masterpiece'),
        findsOneWidget,
      );
      // 25 tiles on the wall (sanity against an
      // empty-wall green, ALB-T1-06's rule).
      expect(
        find.byKey(const ValueKey('gallery-wall-grid')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Puzzle \d+, ')),
        findsNWidgets(25),
      );
    });

    testWidgets('ALB-T1-16 the I-V bar switches rooms and headings', (
      tester,
    ) async {
      String? changedTo;
      final data = _fullWall();
      await _pumpWall(
        tester,
        _wall(data, onThemeChanged: (id) => changedTo = id),
      );
      await tester.tap(find.bySemanticsLabel('Landscapes'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(changedTo, 'landscapes');
      expect(
        find.text('0 of 25 solved · Includes 1 Masterpiece'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('wall-tile-landscapes_1_01')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('wall-tile-animals_1_01')),
        findsNothing,
      );
    });

    testWidgets('ALB-T1-17 the lock banner shows only with locked paintings and opens the Store road', (
      tester,
    ) async {
      var bannerTaps = 0;
      final locked = _fullWall(
        animals: [
          for (var pos = 1; pos <= 25; pos++)
            _card('animals', pos, masterpiece: pos == 24, locked: pos > 2),
        ],
      );
      await _pumpWall(
        tester,
        _wall(locked, onLockedBannerSelected: () => bannerTaps++),
      );
      expect(
        find.text('The Level 1 Pack unlocks all remaining prints'),
        findsOneWidget,
      );
      await tester.tap(
        find.text('The Level 1 Pack unlocks all remaining prints'),
      );
      await tester.pump();
      expect(bannerTaps, 1);

      final open = _fullWall();
      await _pumpWall(tester, _wall(open, key: UniqueKey()));
      expect(
        find.text('The Level 1 Pack unlocks all remaining prints'),
        findsNothing,
      );
    });

    testWidgets('ALB-T1-06/13 tile marks and semantics per state', (
      tester,
    ) async {
      final animals = <PuzzleCardViewModel>[
        _card('animals', 1, title: 'Open One'), // T1
        _card('animals', 2, title: 'Busy Two', inProgressPercent: 40), // T2
        _card('animals', 3, title: 'Done Three', solved: true), // T3
        _card('animals', 4, title: 'Shut Four', locked: true), // T4
        _card('animals', 5, title: 'Shut Five', solved: true, locked: true), // T5
        _card(
          'animals',
          10,
          title: 'Shut Ten',
          locked: true,
          inProgressPercent: 30,
        ), // T10
        _card('animals', 24, title: 'Hidden Gem', masterpiece: true), // T6
        for (var pos = 6; pos <= 23; pos++)
          if (pos != 10) _card('animals', pos, solved: true),
        _card('animals', 25, solved: true),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));

      // Semantics per the §3 matrix (no percent on
      // the wall; the masterpiece hides its name).
      expect(find.bySemanticsLabel('Puzzle 1, Open One'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Puzzle 2, Busy Two, in progress'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 3, Done Three, solved'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 4, Shut Four, locked'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 5, Shut Five, locked'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 10, Shut Ten, locked'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Puzzle 24, masterpiece'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('Hidden Gem')), findsNothing);

      // No text on any tile: no title, no percent,
      // no date, no "Masterpiece" word — the only
      // Text a tile may carry is the "?" cell.
      for (final id in [
        'animals_1_01',
        'animals_1_02',
        'animals_1_03',
        'animals_1_04',
        'animals_1_05',
        'animals_1_10',
        'animals_1_24',
      ]) {
        final texts = tester.widgetList<Text>(
          find.descendant(of: tile(id), matching: find.byType(Text)),
        );
        for (final text in texts) {
          expect(text.data, isNot(contains('Painting')));
          expect(text.data, isNot(contains('%')));
          expect(text.data, isNot(contains('Masterpiece')));
          expect(text.data, isNot(contains('Open One')));
        }
      }
      expect(
        find.descendant(of: tile('animals_1_24'), matching: find.text('?')),
        findsOneWidget,
      );
      // No thumb inside the unsolved masterpiece
      // cell (ALB-T1-05's tree half).
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(AdaptiveThumbImage),
        ),
        findsNothing,
      );

      // At rest there is no lock disc anywhere
      // (ALB-T1-04's resting half).
      expect(find.byType(ShelfLockDisc), findsNothing);

      // The wooden piece rides the in-progress
      // open tile only — never the locked T10.
      expect(
        find.descendant(
          of: tile('animals_1_02'),
          matching: find.byIcon(Icons.extension),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tile('animals_1_10'),
          matching: find.byIcon(Icons.extension),
        ),
        findsNothing,
      );

      // The fox seal (the official fox asset)
      // rides the locked solved tile; the open
      // solved tile carries none (X8(iii) as the
      // contract currently stands).
      bool hasFoxSeal(Finder scope) {
        for (final image in tester.widgetList<Image>(
          find.descendant(of: scope, matching: find.byType(Image)),
        )) {
          final provider = image.image;
          if (provider is AssetImage &&
              provider.assetName == 'assets/splash/card_fox.png') {
            return true;
          }
        }
        return false;
      }

      expect(hasFoxSeal(tile('animals_1_05')), isTrue);
      expect(hasFoxSeal(tile('animals_1_03')), isFalse);

      // The masterpiece frame is gold.
      var goldFrame = false;
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(DecoratedBox),
        ),
      )) {
        final border = box.decoration is BoxDecoration
            ? (box.decoration as BoxDecoration).border
            : null;
        if (border is Border &&
            border.top.color == PaperFoxTokens.light.masterpieceGold) {
          goldFrame = true;
        }
      }
      expect(goldFrame, isTrue);
    });

    testWidgets('ALB-T1-04 the disc lives only inside a locked pick\'s turn', (
      tester,
    ) async {
      final animals = <PuzzleCardViewModel>[
        _card('animals', 1, locked: true, title: 'Shut One'),
        for (var pos = 2; pos <= 25; pos++)
          _card('animals', pos, solved: true, masterpiece: pos == 24),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));
      expect(find.byType(ShelfLockDisc), findsNothing);
      // The single candidate lights at 2.5s and,
      // alone, stays lit — disc showing throughout.
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ShelfLockDisc), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      expect(find.byType(ShelfLockDisc), findsOneWidget);
    });

    testWidgets('ALB-T1-10 a tile tap reports its asset to the shell guard', (
      tester,
    ) async {
      PuzzleAsset? tapped;
      final data = _fullWall();
      await _pumpWall(
        tester,
        _wall(data, onPuzzleSelected: (asset) => tapped = asset),
      );
      await tester.tap(find.bySemanticsLabel('Puzzle 1, Painting 1 of animals'));
      await tester.pump();
      expect(tapped?.id, 'animals_1_01');
    });
  });

  group('mode select (ALB-T1-08, string half)', () {
    final onePixel = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );

    testWidgets('the catalogue number prints and the long title stays whole', (
      tester,
    ) async {
      const longTitle =
          'The Rocky Mountains, Lander\'s Peak, with a camp of Native '
          'Americans in the foreground and a very long subtitle besides';
      await tester.pumpWidget(
        _themed(
          ModeSelectScreen(
            asset: _asset('landscapes_1_10', 'landscapes', 10, title: longTitle),
            image: MemoryImage(onePixel),
            gridSizes: const [3, 4, 6],
            catalogueNumber: 10,
            onJigsawSelected: (_) {},
            onWordsSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No. 10'), findsOneWidget);
      expect(find.text(longTitle), findsOneWidget);
      final titleWidget = tester.widget<Text>(find.text(longTitle));
      expect(titleWidget.style?.fontSize, greaterThanOrEqualTo(17));
      expect(titleWidget.overflow, isNot(TextOverflow.ellipsis));
    });

    testWidgets('without a catalogue number the screen is the old screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themed(
          ModeSelectScreen(
            asset: _asset('a1p1', 'animals', 1, title: 'Weaning the Calves'),
            image: MemoryImage(onePixel),
            gridSizes: const [3, 4, 6],
            onJigsawSelected: (_) {},
            onWordsSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('No. '), findsNothing);
    });
  });

  group('shell (ALB-T1-18)', () {
    late Directory dir;
    late File dbFile;
    final opened = <AppDatabase>[];

    AppDatabase openDb() {
      final db = AppDatabase(NativeDatabase(dbFile));
      opened.add(db);
      return db;
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('album1_shell_test');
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

    String manifest() => jsonEncode([
      {
        'image_id': 'a1p1',
        'theme': 'animals',
        'level': 1,
        'title': 'Weaning the Calves',
        'creator': {
          'name': 'Rosa Bonheur',
          'anonymous': false,
          'death_year': 1899,
        },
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

    Future<void> pumpReal(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the app opens on Home; the Archive line opens the wall; Back returns', (
      tester,
    ) async {
      final dao = ProgressDao(openDb());
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: AssetLoader(loadString: (_) async => manifest()),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await pumpReal(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(GalleryWallScreen), findsNothing);
      expect(find.text('COLLECTION ARCHIVE'), findsOneWidget);
      expect(find.text('0 of 1 Prints Restored'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);

      await tester.tap(find.text('COLLECTION ARCHIVE'));
      await pumpReal(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(
        find.bySemanticsLabel('Puzzle 1, Weaning the Calves'),
        findsOneWidget,
      );

      // System back from the wall lands on Home.
      await tester.binding.handlePopRoute();
      await pumpReal(tester);
      expect(find.byType(GalleryWallScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('a game in progress puts its Continue card on Home', (
      tester,
    ) async {
      final dao = ProgressDao(openDb());
      await dao.saveInProgress(
        InProgressSave(
          imageId: 'a1p1',
          gridSize: 3,
          placed: const {
            'gridSize': 3,
            'placed': {
              '0': [0, 0],
              '1': [0, 1],
            },
          },
          // SAVE-1 §2.5 (iii): the tray order is the
          // FULL permutation of the board's pieces.
          trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
          elapsedMs: 1000,
          updatedAt: DateTime(2026, 12, 27, 10),
        ),
      );
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: AssetLoader(loadString: (_) async => manifest()),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await pumpReal(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Weaning the Calves'), findsOneWidget);
      expect(find.text('Animals · 2 of 9 pieces'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });
  });
}
