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
import 'dart:math';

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

class _FakeHomeProvider implements HomeProgressProvider {
  _FakeHomeProvider(this.data);

  final HomeData data;

  @override
  Future<HomeData> loadHome() async => data;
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
  /// The best smallest-painting any row count can
  /// give [aspects] in [area], computed by brute
  /// force with the layout's own chunking rule
  /// (rows in order, counts as even as the order
  /// allows): the independent yardstick for the
  /// selection rule of review item 1 — the layout
  /// must ACHIEVE this optimum, not merely fit.
  double bruteOptimumMinShort(List<double> aspects, Size area) {
    List<List<int>> chunk(int count, int rows) {
      final grouped = <List<int>>[];
      var start = 0;
      for (var r = 0; r < rows; r++) {
        final remaining = count - start;
        final slots = rows - r;
        final take = (remaining / slots).ceil();
        grouped.add([for (var i = start; i < start + take; i++) i]);
        start += take;
      }
      return grouped;
    }

    var best = -1.0;
    for (var rows = 1; rows <= aspects.length; rows++) {
      final grouped = chunk(aspects.length, rows);
      var total = 0.0;
      var minShort = double.infinity;
      for (final row in grouped) {
        final sumAspect = row.fold<double>(0, (sum, i) => sum + aspects[i]);
        final height = (area.width - (row.length - 1) * 10) / sumAspect;
        total += height;
        for (final i in row) {
          final short = height * (aspects[i] < 1 ? aspects[i] : 1.0);
          if (short < minShort) minShort = short;
        }
      }
      total += (grouped.length - 1) * 12;
      if (total <= area.height && minShort > best) best = minShort;
    }
    return best;
  }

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

    test('the row count hangs the paintings as LARGE as they fit, '
        'not in one tiny row (review item 1)', () {
      // The review's fixture: 25 aspects summing
      // 26.9 in 360x600. One row "fits" at a height
      // of (360 - 24*10) / 26.9 = 4.5dp — the first
      // draft stopped there. The layout must pick a
      // row count whose smallest painting is far
      // larger, and still fit.
      final aspects = [for (var i = 0; i < 25; i++) 26.9 / 25];
      final tiles = layoutWallTiles(
        aspects: aspects,
        area: const Size(360, 600),
      );
      expect(tiles, hasLength(25));
      var minShort = double.infinity;
      for (final tile in tiles) {
        expect(tile.rect.bottom, lessThanOrEqualTo(600.001));
        expect(tile.rect.right, lessThanOrEqualTo(360.001));
        final short = tile.rect.shortestSide;
        if (short < minShort) minShort = short;
      }
      expect(minShort, greaterThan(40));
    });

    test('the real themes\' aspect sets fit the phone wall with a '
        'usable smallest painting (review item 1)', () {
      // Aspect sets measured from the shipped
      // content thumbs (content/packs/<theme>/1/
      // <id>/thumb.webp, Level 1, manifest order).
      const realAspects = <String, List<double>>{
        'animals': [
          1.2346, 2.0761, 1.2448, 1.3216, 1.4218, 1.2146, 1.2793,
          1.1494, 1.1788, 1.4925, 1.3245, 1.3363, 1.4815, 1.2552,
          1.4963, 1.3453, 0.7833, 1.2876, 0.7683, 1.4888, 1.083,
          1.2422, 1.5831, 1.3304, 1.4634,
        ],
        'landscapes': [
          1.4742, 1.3158, 1.3889, 1.5, 1.6129, 1.2987, 1.3953,
          1.8182, 1.4286, 1.4742, 1.227, 1.4218, 1.4634, 1.6667,
          1.6484, 0.8, 1.217, 0.74, 0.835, 1.217, 1.2712, 1.2121,
          1.2931, 1.6713, 1.5831,
        ],
        'space': [
          1.1742, 0.6017, 1.1765, 1.1834, 1.1905, 1.1742, 1.1788,
          1.1811, 1.1881, 1.1742, 0.7733, 1.1788, 1.1765, 1.1905,
          1.1742, 0.7533, 1.1765, 1.165, 1.1881, 1.1858, 1.1905,
          1.1881, 1.1719, 1.1834, 1.1788,
        ],
        'maps': [
          1.1811, 1.3761, 1.2146, 1.1029, 1.373, 1.0309, 1.1788,
          1.4052, 1.1673, 1.2121, 1.0471, 1.3483, 1.0435, 1.2048,
          1.3043, 1.1628, 1.1788, 1.3986, 1.2931, 1.2072, 1.3043,
          1.2422, 1.217, 1.1858, 1.2987,
        ],
        'landmarks': [
          1.4118, 1.3514, 1.4388, 1.3333, 1.3986, 1.5464, 1.3889,
          2.4194, 1.3699, 1.3699, 1.4599, 1.2, 0.7817, 1.2605,
          1.4815, 1.4706, 1.4085, 1.4925, 1.4218, 1.9169, 0.8283,
          0.7617, 1.5666, 2.1583, 1.3953,
        ],
      };
      // The wall area of a 390x844 phone once the
      // header, heading, banner and theme bar are
      // paid for (the §4 portrait set's tightest
      // realistic area), and of the 360x740 phone.
      for (final area in const [Size(358, 590), Size(328, 500)]) {
        for (final entry in realAspects.entries) {
          final tiles = layoutWallTiles(aspects: entry.value, area: area);
          expect(tiles, hasLength(25), reason: entry.key);
          var minShort = double.infinity;
          for (final tile in tiles) {
            expect(tile.rect.left, greaterThanOrEqualTo(-0.001),
                reason: entry.key);
            expect(tile.rect.right, lessThanOrEqualTo(area.width + 0.001),
                reason: entry.key);
            expect(tile.rect.bottom, lessThanOrEqualTo(area.height + 0.001),
                reason: '${entry.key} at $area');
            final aspect = tile.rect.width / tile.rect.height;
            expect(aspect, closeTo(entry.value[tile.index], 0.02),
                reason: entry.key);
            if (tile.rect.shortestSide < minShort) {
              minShort = tile.rect.shortestSide;
            }
          }
          // The layout achieves the brute-force
          // optimum: no row count gives a larger
          // smallest painting (review item 1's
          // rule). The proposed 48dp floor of
          // ALB-T1-14 is NOT met by the real sets
          // at these areas (measured smallest:
          // 40-46dp across the themes) — the floor
          // is Paul's to settle at step 1b with
          // these numbers in front of him; the
          // case records the fact instead of
          // asserting the unsettled floor.
          final optimum = bruteOptimumMinShort(entry.value, area);
          expect(minShort, closeTo(optimum, 0.75),
              reason: '${entry.key} at $area: layout $minShort, '
                  'optimum $optimum');
          expect(minShort, greaterThan(25),
              reason: '${entry.key} at $area: smallest $minShort');
        }
      }
    });

    test('the scaled fallback scales the gaps too: the placed '
        'total is the scaled total (review item 2)', () {
      // 360x40: even one justified row of four 1.5
      // paintings stands 55dp tall, so the fallback
      // scales by 40/55. The placed height must be
      // exactly the area height — an unscaled gap
      // would push the total past it.
      final tiles = layoutWallTiles(
        aspects: const [1.5, 1.5, 1.5, 1.5],
        area: const Size(360, 40),
      );
      expect(tiles, hasLength(4));
      var bottom = 0.0;
      for (final tile in tiles) {
        expect(tile.rect.bottom, lessThanOrEqualTo(40.001));
        expect(tile.rect.right, lessThanOrEqualTo(360.001));
        if (tile.rect.bottom > bottom) bottom = tile.rect.bottom;
      }
      expect(bottom, closeTo(40, 0.01));
      // A sweep of squat areas and mixed aspects:
      // nothing ever leaves the area.
      final sets = <List<double>>[
        [for (var i = 0; i < 25; i++) [1.5, 0.75, 1.0, 1.33, 0.8][i % 5]],
        [for (var i = 0; i < 25; i++) 0.62],
        [for (var i = 0; i < 25; i++) 1.9],
      ];
      for (final aspects in sets) {
        for (final area in const [
          Size(360, 30),
          Size(360, 90),
          Size(200, 55),
          Size(740, 120),
        ]) {
          final laid = layoutWallTiles(aspects: aspects, area: area);
          for (final tile in laid) {
            expect(tile.rect.bottom, lessThanOrEqualTo(area.height + 0.001),
                reason: '$area ${tile.index}');
            expect(tile.rect.right, lessThanOrEqualTo(area.width + 0.001),
                reason: '$area ${tile.index}');
            expect(tile.rect.left, greaterThanOrEqualTo(-0.001));
            expect(tile.rect.top, greaterThanOrEqualTo(-0.001));
          }
        }
      }
    });

    test('ALB-T1-04 unit: the disc side is .36 clamped to 18-34', () {
      expect(wallLockDiscSide(40), 18); // 14.4 -> floor
      expect(wallLockDiscSide(75), closeTo(27, 0.001)); // inside
      expect(wallLockDiscSide(100), 34); // 36 -> cap
      expect(wallLockDiscSide(50), 18); // exactly the floor
    });
  });

  group('light turn (controller level)', () {
    testWidgets('ALB-T1-02/11 the cycle runs 2.5 / 1.8 / 2.6 / 1.1 / 1.3 and never repeats', (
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

    testWidgets('ALB-T1-09 one candidate lights once and stays lit', (tester) async {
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

    testWidgets('ALB-T1-09 no candidates: nothing ever lights', (tester) async {
      final controller = WallGlowController(candidates: const []);
      addTearDown(controller.dispose);
      controller.start();
      await tester.pump(const Duration(seconds: 30));
      expect(controller.phase, WallGlowPhase.idle);
      expect(controller.currentIndex, isNull);
    });

    testWidgets('ALB-T1-09 Reduce Motion: one pick at once, settled', (tester) async {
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

    testWidgets('ALB-T1-11 pause makes no new pick; resume continues', (tester) async {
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
      // Text a tile may carry is the "?" cell. The
      // walk covers RichText too, and names of the
      // "Busy Two" / "Shut Four" kind — a name the
      // first draft's handful of probe strings did
      // not include (ALB-T1-06, review item 10).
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
        final rich = tester.widgetList<RichText>(
          find.descendant(of: tile(id), matching: find.byType(RichText)),
        );
        for (final text in rich) {
          final plain = text.text.toPlainText();
          for (final banned in [
            'Open One',
            'Busy Two',
            'Done Three',
            'Shut Four',
            'Shut Five',
            'Shut Ten',
            'Hidden Gem',
            '%',
            'Masterpiece',
          ]) {
            expect(plain, isNot(contains(banned)),
                reason: 'tile $id RichText carries "$banned"');
          }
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

    testWidgets('ALB-T1-12 the locked unplayed painting IS picked: '
        'with one open and one locked candidate the turns alternate, '
        'and the disc stands only in the locked turn', (tester) async {
      final animals = <PuzzleCardViewModel>[
        _card('animals', 1, title: 'Open One'), // T1, candidate
        _card('animals', 2, title: 'Shut Two', locked: true), // T4, candidate
        _card('animals', 3, title: 'Done Three', solved: true),
        _card('animals', 4, title: 'Busy Four', inProgressPercent: 40),
        _card('animals', 24, title: 'Hidden Gem', masterpiece: true),
        for (var pos = 5; pos <= 25; pos++)
          if (pos != 24) _card('animals', pos, solved: true),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));
      int discs() => find.byType(ShelfLockDisc).evaluate().length;
      // At rest: no disc anywhere (the solved, the
      // in-progress and the Masterpiece tiles never
      // carry one, and no turn has started).
      expect(discs(), 0);
      // First turn (pick at 2.5s, sampled in its
      // fade-in): the disc stands iff the locked
      // candidate was picked.
      await tester.pump(const Duration(milliseconds: 2600));
      final first = discs();
      expect(first, anyOf(0, 1));
      // Second turn (fade-out starts at 6.9s, the
      // next pick 1.3s later): the chooser never
      // repeats, so with two candidates the turns
      // alternate — the OTHER candidate lights.
      await tester.pump(const Duration(milliseconds: 5700));
      final second = discs();
      expect(second, anyOf(0, 1));
      // Exactly one of the two turns was the locked
      // painting's: it IS picked (this case), and
      // the disc never stands in the open turn.
      expect(first + second, 1);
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

    testWidgets('ALB-T1-08 the REAL longest title (landscapes_1_10, '
        '146 chars) stands whole at a visible 17 or more', (tester) async {
      // The title exactly as the shipped manifest
      // carries it — not a shortened stand-in (the
      // first draft's case used a shorter invented
      // title; review item 10).
      final body = File('content/manifest.json').readAsStringSync();
      final records = jsonDecode(body) as List<dynamic>;
      String? realTitle;
      for (final raw in records) {
        final record = raw as Map<String, dynamic>;
        if (record['image_id'] == 'landscapes_1_10') {
          realTitle = record['title'] as String;
        }
      }
      expect(realTitle, isNotNull);
      expect(realTitle!.length, greaterThanOrEqualTo(145));
      await tester.pumpWidget(
        _themed(
          ModeSelectScreen(
            asset: _asset(
              'landscapes_1_10',
              'landscapes',
              10,
              title: realTitle,
            ),
            image: MemoryImage(onePixel),
            gridSizes: const [3, 4, 6],
            catalogueNumber: 10,
            onJigsawSelected: (_) {},
            onWordsSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('No. 10'), findsOneWidget);
      expect(find.text(realTitle), findsOneWidget);
      final titleWidget = tester.widget<Text>(find.text(realTitle));
      expect(titleWidget.overflow, isNot(TextOverflow.ellipsis));
      expect(titleWidget.softWrap, isNot(false));
      // The VISIBLE size: the style size as the
      // text scaler renders it.
      final scaler = tester.view.devicePixelRatio == 0
          ? const TextScaler.linear(1)
          : MediaQuery.of(
              tester.element(find.text(realTitle)),
            ).textScaler;
      final visible = scaler.scale(titleWidget.style?.fontSize ?? 0);
      expect(visible, greaterThanOrEqualTo(17),
          reason: 'the shrunken title still reads at 17 or more');
      // Nothing is clipped: the paragraph's height
      // is the full text's height at the same
      // width — a truncated or ellipsised render
      // stands shorter.
      final box = tester.getSize(find.text(realTitle));
      final painter = TextPainter(
        text: TextSpan(text: realTitle, style: titleWidget.style),
        textScaler: scaler,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: box.width);
      addTearDown(painter.dispose);
      expect(box.height, closeTo(painter.height, 1.5),
          reason: 'the whole title is painted, line for line');
      expect(painter.computeLineMetrics().length, greaterThan(1),
          reason: 'the long title wraps rather than shrinking away');
    });

    testWidgets('ALB-T1-08 a solved Masterpiece shows its real name '
        'and No. 24 on its mode select', (tester) async {
      await tester.pumpWidget(
        _themed(
          ModeSelectScreen(
            asset: _asset(
              'landscapes_1_24',
              'landscapes',
              24,
              masterpiece: true,
              title: 'The Rocky Mountains',
            ),
            image: MemoryImage(onePixel),
            gridSizes: const [3, 4, 6],
            isMasterpiece: true,
            catalogueNumber: 24,
            onJigsawSelected: (_) {},
            onWordsSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('The Rocky Mountains'), findsOneWidget);
      expect(find.text('No. 24'), findsOneWidget);
      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('ALB-T1-08 an unsolved Masterpiece keeps the current '
        'mode-select behaviour: real name and thumb, no number', (
      tester,
    ) async {
      // The shell passes no catalogue number for an
      // unsolved Masterpiece (contract §2.5: the
      // solved one shows name + No.; X8(iv) is
      // Paul's to settle, code unchanged).
      await tester.pumpWidget(
        _themed(
          ModeSelectScreen(
            asset: _asset(
              'landscapes_1_24',
              'landscapes',
              24,
              masterpiece: true,
              title: 'The Rocky Mountains',
            ),
            image: MemoryImage(onePixel),
            gridSizes: const [3, 4, 6],
            isMasterpiece: true,
            onJigsawSelected: (_) {},
            onWordsSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('The Rocky Mountains'), findsOneWidget);
      expect(find.text('No. 24'), findsNothing);
      expect(find.byType(Image), findsWidgets);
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
      // The title stands on the Continue card; it
      // may ALSO stand on Home's rotating painting
      // (the same painting is the free pool's first
      // here) — that second standing is Paul's Home
      // rotation of 27/12/2026, not a duplicate
      // card. The card's own line pins the card.
      expect(find.text('Animals · 2 of 9 pieces'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('the wall remembers a room it entered by the '
        'in-progress rule — gallery_last_theme is written when the '
        'room is SEEN, not only on a tab tap (review item 6)', (
      tester,
    ) async {
      final dao = ProgressDao(openDb());
      Map<String, dynamic> record(
        String id,
        String theme,
        String title,
      ) => {
        'image_id': id,
        'theme': theme,
        'level': 1,
        'title': title,
        'creator': {'name': 'A Painter', 'anonymous': false},
        'creation_year': 1900,
        'source': {
          'institution': 'the_met',
          'object_url': 'https://example.org/x',
          'record_id': '1',
          'license_text': 'CC0',
          'license_evidence_url': 'https://example.org',
          'retrieved_on': '2026-11-28',
        },
        'rights': {
          'status': 'cc0',
          'contains_identifiable_person': false,
          'trademark_or_logo': false,
        },
        'image': {
          'file': 'images/$id.jpg',
          'sha256':
              'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
          'short_side_px': 3000,
          'phash': '4d1d169899908684',
        },
        'text': {'en': 'A story.', 'en_word': 'A word sentence.'},
        'reviewed_by': 'James',
        'reviewed_on': '2026-11-28',
      };
      String twoThemeManifest() => jsonEncode([
        record('a1p1', 'animals', 'Weaning the Calves'),
        record('landscapes_1_01', 'landscapes', 'River View'),
      ]);
      // A part-played LANDSCAPES game: the Continue
      // card's theme is the wall's first room.
      await dao.saveInProgress(
        InProgressSave(
          imageId: 'landscapes_1_01',
          gridSize: 3,
          placed: const {
            'gridSize': 3,
            'placed': {
              '0': [0, 0],
            },
          },
          trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
          elapsedMs: 1000,
          updatedAt: DateTime(2026, 12, 27, 10),
        ),
      );
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: AssetLoader(loadString: (_) async => twoThemeManifest()),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await pumpReal(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('COLLECTION ARCHIVE'),
        200,
      );
      await tester.tap(find.text('COLLECTION ARCHIVE'));
      await pumpReal(tester);
      // The in-progress rule lands the wall in
      // Landscapes — no tab was tapped.
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GalleryWallScreen),
          matching: find.text('Landscapes'),
        ),
        findsWidgets,
      );
      // The seen room is now the recorded one.
      final seen = await tester.runAsync(
        () => dao.getSetting('gallery_last_theme'),
      );
      expect(seen, 'landscapes');
      // Finish the game elsewhere (the save goes):
      // the wall must still open in Landscapes —
      // the room last SEEN — not back at Animals.
      await tester.runAsync(() => dao.deleteInProgress('landscapes_1_01', 3));
      // System back from the wall (the PopScope
      // road, as in the shell case above).
      await tester.binding.handlePopRoute();
      await pumpReal(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('COLLECTION ARCHIVE'),
        200,
      );
      await tester.tap(find.text('COLLECTION ARCHIVE'));
      await pumpReal(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GalleryWallScreen),
          matching: find.text('Landscapes'),
        ),
        findsWidgets,
      );
    });

    testWidgets('SHV-T1-13 (restored): the release shape keeps the '
        'album-1 contract — no filter API anywhere, no raw colour '
        'outside the tokens, the manifest and plist shape intact', (
      tester,
    ) async {
      // Restored verbatim in substance from main's
      // shelf_vis_test.dart (the file ALBUM-1
      // deleted); the SHELF-VIS-1 gate reads it
      // here now. The original was a plain
      // source-text test; it runs under testWidgets
      // only to sit in this file's groups.
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final appDart = File('lib/app.dart').readAsStringSync();
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(manifest, isNot(contains('android:usesCleartextTraffic')));
      expect(manifest, isNot(contains('INTERNET')));
      expect(plist, isNot(contains('NSAppTransportSecurity')));
      expect(appDart, isNot(contains('SystemChrome')));
    });
  });

  group('surfaces: the wall at the contract §4 set and large text '
      '(ALB-T1-14 / ALB-T1-19)', () {
    Future<void> pumpAt(
      WidgetTester tester,
      Size size, {
      double textScale = 1,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: _wall(_fullWall()),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
    }

    Finder tileAt(int position) => find.byKey(
      ValueKey('wall-tile-animals_1_${position.toString().padLeft(2, '0')}'),
    );

    void expectCleanLayout(WidgetTester tester, Size size) {
      expect(tester.takeException(), isNull);
      final bounds = Offset.zero & size;
      final grid = tester.getRect(
        find.byKey(const ValueKey('gallery-wall-grid')),
      );
      expect(bounds.contains(grid.topLeft), isTrue, reason: '$size');
      expect(
        grid.bottom <= size.height + 0.5 && grid.right <= size.width + 0.5,
        isTrue,
        reason: '$size grid $grid',
      );
      for (var position = 1; position <= 25; position++) {
        final rect = tester.getRect(tileAt(position));
        expect(grid.contains(rect.center), isTrue,
            reason: '$size tile $position $rect outside $grid');
      }
      // Header, heading block and theme bar never
      // overlap the grid.
      final header = tester.getRect(find.text('COLLECTION ARCHIVE'));
      final heading = tester.getRect(find.textContaining('of 25 solved'));
      final bar = tester.getRect(find.bySemanticsLabel('Landmarks'));
      expect(header.overlaps(grid), isFalse, reason: '$size');
      expect(heading.overlaps(grid), isFalse, reason: '$size');
      expect(bar.overlaps(grid), isFalse, reason: '$size');
      expect(bar.bottom <= size.height + 0.5, isTrue, reason: '$size');
    }

    testWidgets('ALB-T1-14 the §4 surfaces lay out clean', (tester) async {
      for (final size in const [
        Size(360, 740),
        Size(375, 667),
        Size(390, 844),
        Size(384, 856),
        Size(856, 384),
        Size(740, 360),
        Size(768, 1024),
        Size(800, 1280),
        Size(1024, 768),
        Size(1180, 820),
        Size(1280, 800),
      ]) {
        await pumpAt(tester, size);
        expectCleanLayout(tester, size);
      }
    });

    testWidgets('ALB-T1-14 the wall achieves the layout optimum at '
        'every §4 surface', (tester) async {
      // The proposed 48dp floor (ALB-T1-14) is
      // Paul's to settle at step 1b: at several §4
      // surfaces the geometry cannot reach it
      // (375x667 gives 40.4dp even at the optimum —
      // header, heading and bar leave a 343x324
      // wall). What the layout MUST do everywhere
      // is achieve the optimum: the measured
      // smallest tile equals the brute-force best
      // for the wall's own area. The measured
      // values go to Paul with the step-1b list.
      for (final size in const [
        Size(360, 740),
        Size(375, 667),
        Size(390, 844),
        Size(384, 856),
        Size(856, 384),
        Size(740, 360),
        Size(768, 1024),
        Size(800, 1280),
        Size(1024, 768),
        Size(1180, 820),
        Size(1280, 800),
      ]) {
        await pumpAt(tester, size);
        final grid = tester.getRect(
          find.byKey(const ValueKey('gallery-wall-grid')),
        );
        var minShort = double.infinity;
        for (var position = 1; position <= 25; position++) {
          final rect = tester.getRect(tileAt(position));
          if (rect.shortestSide < minShort) minShort = rect.shortestSide;
        }
        final optimum = bruteOptimumMinShort(
          [for (var i = 0; i < 25; i++) 1.0],
          grid.size,
        );
        expect(
          minShort,
          closeTo(optimum, 0.75),
          reason: '$size: measured $minShort, optimum $optimum',
        );
      }
    });

    testWidgets('ALB-T1-19 large text (200%) lays out clean on the '
        'phone and tablet surfaces', (tester) async {
      for (final size in const [
        Size(360, 740),
        Size(390, 844),
        Size(768, 1024),
        Size(800, 1280),
      ]) {
        await pumpAt(tester, size, textScale: 2);
        expectCleanLayout(tester, size);
      }
    });
  });

  group('the wall provider, real path', () {
    testWidgets('T10 through the real provider: a locked painting '
        'with a part-played save is locked AND in progress '
        '(review item 10)', (tester) async {
      final dir = await Directory.systemTemp.createTemp('album1_t10');
      addTearDown(() => dir.delete(recursive: true));
      final db = AppDatabase(NativeDatabase(File('${dir.path}/p.sqlite')));
      addTearDown(db.close);
      final dao = ProgressDao(db);
      // A part-played save for a1p1, and NO free
      // paintings (freeCount 0) and no pack: a1p1
      // stands locked with a game in progress — the
      // T10 cell, built by the real data path
      // (computePuzzleCards over a real database),
      // not a hand-made fixture.
      await tester.runAsync(
        () => dao.saveInProgress(
          InProgressSave(
            imageId: 'a1p1',
            gridSize: 3,
            placed: const {
              'gridSize': 3,
              'placed': {
                '0': [0, 0],
                '1': [0, 1],
                '2': [0, 2],
              },
            },
            trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
            elapsedMs: 1000,
            updatedAt: DateTime(2026, 12, 27, 10),
          ),
        ),
      );
      Map<String, dynamic> record(int position) => {
        'image_id': 'a1p$position',
        'theme': 'animals',
        'level': 1,
        'title': 'Painting $position',
        'creator': {'name': 'A Painter', 'anonymous': false},
        'creation_year': 1900,
        'source': {
          'institution': 'the_met',
          'object_url': 'https://example.org/x',
          'record_id': '$position',
          'license_text': 'CC0',
          'license_evidence_url': 'https://example.org',
          'retrieved_on': '2026-11-28',
        },
        'rights': {
          'status': 'cc0',
          'contains_identifiable_person': false,
          'trademark_or_logo': false,
        },
        'image': {
          'file': 'images/a1p$position.jpg',
          'sha256':
              'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
          'short_side_px': 3000,
          'phash': '4d1d169899908684',
        },
        'text': {'en': 'A story.', 'en_word': 'A word sentence.'},
        'reviewed_by': 'James',
        'reviewed_on': '2026-11-28',
        if (position == 24) 'masterpiece': true,
      };
      final provider = AssetGalleryWallProvider(
        assetLoader: AssetLoader(
          loadString: (_) async =>
              jsonEncode([for (var i = 1; i <= 25; i++) record(i)]),
        ),
        progressDao: dao,
        entitlementService: FakeEntitlementService(const {}),
        entitlementId: 'level1_pack',
        freeCount: 0,
        threshold: 19,
      );
      final data = await tester.runAsync(() => provider.loadWall());
      final animals = data!.themes.singleWhere((t) => t.info.id == 'animals');
      final card = animals.cards[0];
      expect(card.asset.id, 'a1p1');
      expect(card.locked, isTrue);
      expect(card.inProgressPercent, isNotNull);
      expect(card.inProgressPercent, greaterThan(0));
      // On the wall the cell reads locked, carries
      // the wooden marker, and speaks no percent.
      await tester.pumpWidget(_themed(_wall(data)));
      await tester.pump(const Duration(milliseconds: 120));
      final tile = find.byKey(const ValueKey('wall-tile-a1p1'));
      expect(tile, findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.byType(ShelfLockDisc)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tile, matching: find.byIcon(Icons.extension)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tile,
          matching: find.bySemanticsLabel(RegExp('Puzzle 1, .*, locked')),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('%'), findsNothing);
    });
  });

  group('the Home rotation (Paul, chat 27/12/2026)', () {
    PuzzleAsset homeAsset(String id, String theme, int level) => PuzzleAsset(
      id: id,
      theme: theme,
      level: level,
      title: 'Title $id',
      textEn: 'A sentence for $id.',
      textEnWord: 'A sentence for $id.',
      playPath: 'packs/$id/play.webp',
      thumbPath: 'packs/$id/thumb.webp',
      creator: 'A Creator',
      institution: 'A Museum',
    );

    Map<String, dynamic> record(PuzzleAsset asset) => {
      'image_id': asset.id,
      'theme': asset.theme,
      'level': asset.level,
      'title': asset.title,
      'creator': {'name': 'A Painter', 'anonymous': false},
      'creation_year': 1900,
      'source': {
        'institution': 'the_met',
        'object_url': 'https://example.org/x',
        'record_id': '1',
        'license_text': 'CC0',
        'license_evidence_url': 'https://example.org',
        'retrieved_on': '2026-11-28',
      },
      'rights': {
        'status': 'cc0',
        'contains_identifiable_person': false,
        'trademark_or_logo': false,
      },
      'image': {
        'file': 'images/${asset.id}.jpg',
        'sha256':
            'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
        'short_side_px': 3000,
        'phash': '4d1d169899908684',
      },
      'text': {'en': 'A story.', 'en_word': 'A word sentence.'},
      'reviewed_by': 'James',
      'reviewed_on': '2026-11-28',
    };

    Future<AssetHomeProgressProvider> homeProviderFor(
      List<PuzzleAsset> assets, {
      required Set<String> granted,
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return AssetHomeProgressProvider(
        assetLoader: AssetLoader(
          loadString: (_) async =>
              jsonEncode([for (final asset in assets) record(asset)]),
        ),
        progressDao: ProgressDao(db),
        entitlementService: FakeEntitlementService(granted),
        entitlementId: 'level1_pack',
        freeCount: 2,
        random: Random(7),
      );
    }

    test('the un-bought pool is the FREE paintings only: the first '
        'freeCount Level 1 paintings of each theme', () async {
      final assets = [
        for (final theme in ['animals', 'maps'])
          for (var level = 1; level <= 2; level++)
            for (var position = 1; position <= 3; position++)
              homeAsset('${theme}_l${level}_$position', theme, level),
      ];
      final provider = await homeProviderFor(assets, granted: const {});
      final data = await provider.loadHome();
      // Two themes x the 2 free paintings each.
      expect(data.paintings, hasLength(4));
      for (final view in data.paintings) {
        expect(view.asset.level, 1);
        // Numbered WITHIN the theme (Paul,
        // 27/12/2026): the painting's own position
        // in its theme and level — here 1 or 2, the
        // free window.
        expect(view.number, int.parse(view.asset.id.split('_').last));
        expect(view.number, lessThanOrEqualTo(2));
      }
    });

    test('the bought pool is ten paintings across the levels, two '
        'from each theme', () async {
      final many = <PuzzleAsset>[
        for (final theme in [
          'animals',
          'landscapes',
          'space',
          'maps',
          'landmarks',
        ])
          for (var level = 1; level <= 5; level++)
            for (var position = 1; position <= 4; position++)
              homeAsset('${theme}_l${level}_$position', theme, level),
      ];
      final provider = await homeProviderFor(
        many,
        granted: const {'level1_pack'},
      );
      final data = await provider.loadHome();
      expect(data.paintings, hasLength(10));
      final perTheme = <String, int>{};
      for (final view in data.paintings) {
        perTheme[view.asset.theme] = (perTheme[view.asset.theme] ?? 0) + 1;
        expect(view.number, int.parse(view.asset.id.split('_').last));
      }
      expect(perTheme.values, everyElement(2));
      // The pool reaches past Level 1 — it is drawn
      // from all five levels.
      expect(data.paintings.any((view) => view.asset.level > 1), isTrue);
    });

    testWidgets('Swap painting walks the rotation and tapping the '
        'painting opens it', (tester) async {
      final paintings = [
        for (var i = 1; i <= 3; i++)
          HomePaintingView(
            asset: homeAsset('a1p$i', 'animals', 1),
            themeName: 'Animals',
            number: i,
          ),
      ];
      PuzzleAsset? opened;
      await tester.pumpWidget(
        _themed(
          HomeScreen(
            homeProvider: _FakeHomeProvider(
              HomeData(
                restoredCount: 3,
                totalCount: 125,
                paintings: paintings,
              ),
            ),
            continueProvider: null,
            onContinueSelected: (_) {},
            onOpenWall: () {},
            onPaintingSelected: (asset) => opened = asset,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Title a1p1'), findsOneWidget);
      await tester.tap(find.text('Swap painting'));
      await tester.pumpAndSettle();
      expect(find.text('Title a1p2'), findsOneWidget);
      expect(find.text('Animals · No. 2'), findsOneWidget);
      await tester.tap(find.text('Title a1p2'));
      await tester.pump();
      expect(opened?.id, 'a1p2');
    });
  });
}
