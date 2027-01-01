// Contract ALBUM-1 — the Gallery wall, Home and
// the light turn. Cases written for the feat PR
// (the order of 27/12/2026: code first, API
// review after); the IDs follow the
// contract's ALB-T1 list, and each case names
// what it does NOT cover — the pixel cases
// (ALB-T1-01/03/05-pixel/07) belong to the
// harness-fixture step and are not claimed here.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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
import 'package:game_puzzle/services/entitlement_service.dart';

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
    final cards = (info.id == 'animals' && animals != null)
        ? animals
        : [
            for (var pos = 1; pos <= 25; pos++)
              _card(
                info.id,
                pos,
                masterpiece: pos == 24,
                solved: (solvedByTheme[info.id] ?? const {}).contains(pos),
              ),
          ];
    restored += cards.where((c) => c.solved).length;
    themes.add(
      GalleryThemeData(info: info, cards: cards, nextLevelLocked: false),
    );
  }
  return GalleryWallData(
    themes: themes,
    restoredCount: restored,
    totalCount: 125,
  );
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

/// An entitlement service whose answers stand
/// until the case releases them (verdict
/// 8222260268, blocker 1): every ask is answered
/// at once until [holdNext] arms the gate; the
/// next ask then waits on [release].
class _GatedEntitlement implements EntitlementService {
  int calls = 0;
  bool _hold = false;
  Completer<bool>? _pending;

  void holdNext() => _hold = true;

  bool get waiting => _pending != null;

  void release(bool value) {
    final pending = _pending;
    _pending = null;
    pending?.complete(value);
  }

  @override
  Future<bool> hasEntitlement(String id) {
    calls++;
    if (_hold) {
      _hold = false;
      _pending = Completer<bool>();
      return _pending!.future;
    }
    return Future<bool>.value(false);
  }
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
  /// The best smallest-painting ANY partition into
  /// consecutive rows can give [aspects] in [area],
  /// computed by a Pareto-frontier search: for each
  /// suffix of the painting list it keeps the
  /// nondominated (smallest short side, total
  /// height) pairs over EVERY way of breaking that
  /// suffix into rows, and prunes the dominated
  /// ones. This is deliberately a different
  /// algorithm from the layout's own binary-search
  /// DP (review round 2, item 1: the first
  /// yardstick copied the layout's even-chunking
  /// rule, so it could only catch a wrong row
  /// COUNT, never a wrong partition). The layout
  /// must ACHIEVE this optimum, not merely fit.
  double paretoOptimumMinShort(List<double> aspects, Size area) {
    final n = aspects.length;
    final frontiers = <int, List<(double, double)>>{
      n: [(double.infinity, 0.0)],
    };
    for (var i = n - 1; i >= 0; i--) {
      final candidates = <(double, double)>[];
      for (var j = i + 1; j <= n; j++) {
        final fullWidth = area.width - (j - i - 1) * 10;
        if (fullWidth <= 0) continue;
        var sumAspect = 0.0;
        var minAspect = double.infinity;
        for (var k = i; k < j; k++) {
          sumAspect += aspects[k];
          if (aspects[k] < minAspect) minAspect = aspects[k];
        }
        final height = fullWidth / sumAspect;
        final rowMinShort = height * (minAspect < 1 ? minAspect : 1.0);
        for (final (suffixMinShort, suffixTotal) in frontiers[j]!) {
          candidates.add((
            rowMinShort < suffixMinShort ? rowMinShort : suffixMinShort,
            height + (j < n ? 12 : 0) + suffixTotal,
          ));
        }
      }
      candidates.sort((a, b) => a.$2.compareTo(b.$2));
      final pruned = <(double, double)>[];
      var bestMinShort = -1.0;
      for (final candidate in candidates) {
        if (candidate.$1 > bestMinShort) {
          pruned.add(candidate);
          bestMinShort = candidate.$1;
        }
      }
      frontiers[i] = pruned;
    }
    var best = -1.0;
    for (final (minShort, total) in frontiers[0]!) {
      if (total <= area.height + 1e-9 && minShort > best) best = minShort;
    }
    return best;
  }

  /// The same optimum by EXHAUSTIVE enumeration of
  /// every composition (every subset of row
  /// breaks) — feasible for small lists, and the
  /// most independent yardstick of all: it shares
  /// no code shape with either DP.
  double exhaustiveOptimumMinShort(List<double> aspects, Size area) {
    final n = aspects.length;
    var best = -1.0;
    for (var mask = 0; mask < (1 << (n - 1)); mask++) {
      final rows = <List<int>>[];
      var start = 0;
      for (var i = 0; i < n - 1; i++) {
        if (mask & (1 << i) != 0) {
          rows.add([for (var k = start; k <= i; k++) k]);
          start = i + 1;
        }
      }
      rows.add([for (var k = start; k < n; k++) k]);
      var total = 0.0;
      var minShort = double.infinity;
      var valid = true;
      for (final row in rows) {
        final fullWidth = area.width - (row.length - 1) * 10;
        if (fullWidth <= 0) {
          valid = false;
          break;
        }
        final sumAspect = row.fold<double>(0, (sum, i) => sum + aspects[i]);
        final height = fullWidth / sumAspect;
        total += height;
        for (final i in row) {
          final short = height * (aspects[i] < 1 ? aspects[i] : 1.0);
          if (short < minShort) minShort = short;
        }
      }
      total += (rows.length - 1) * 12;
      if (valid && total <= area.height + 1e-9 && minShort > best) {
        best = minShort;
      }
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

    test('the partition is the TRUE optimum over every row break, '
        'not the best even chunking (review round 2, item 1)', () {
      // Space is the binding theme: a tall portrait
      // (0.6017) sits second in the list, so even
      // chunkings strand it in a wide row. Measured
      // (and cross-checked by an independent
      // Pareto search in this file and a second
      // implementation outside the repo): the even
      // chunking 5-4-4-4-4-4 gives Space a smallest
      // painting of 35.9dp at 358x590; the uneven
      // 4-5-4-4-4-4 gives 47.7dp; the true optimum
      // over all breaks gives 53.8dp. The layout
      // must reach the optimum.
      const space = [
        1.1742,
        0.6017,
        1.1765,
        1.1834,
        1.1905,
        1.1742,
        1.1788,
        1.1811,
        1.1881,
        1.1742,
        0.7733,
        1.1788,
        1.1765,
        1.1905,
        1.1742,
        0.7533,
        1.1765,
        1.165,
        1.1881,
        1.1858,
        1.1905,
        1.1881,
        1.1719,
        1.1834,
        1.1788,
      ];
      for (final (area, pinned) in const [
        (Size(358, 590), 53.83),
        (Size(343, 324), 34.23),
        (Size(328, 500), 48.75),
      ]) {
        final tiles = layoutWallTiles(aspects: space, area: area);
        expect(tiles, hasLength(25), reason: '$area');
        var minShort = double.infinity;
        for (final tile in tiles) {
          expect(
            tile.rect.bottom,
            lessThanOrEqualTo(area.height + 0.001),
            reason: '$area',
          );
          if (tile.rect.shortestSide < minShort) {
            minShort = tile.rect.shortestSide;
          }
        }
        expect(
          minShort,
          closeTo(pinned, 0.75),
          reason: '$area: the layout reaches the measured optimum',
        );
        expect(
          minShort,
          closeTo(paretoOptimumMinShort(space, area), 0.75),
          reason: '$area: the layout matches the independent search',
        );
      }
      // Small lists: the layout matches the
      // EXHAUSTIVE optimum over every composition.
      final rng = Random(20261228);
      for (var trial = 0; trial < 24; trial++) {
        final n = 1 + rng.nextInt(9);
        final aspects = [
          for (var i = 0; i < n; i++) 0.55 + rng.nextDouble() * 1.6,
        ];
        final area = Size(
          280 + rng.nextDouble() * 160,
          240 + rng.nextDouble() * 420,
        );
        final optimum = exhaustiveOptimumMinShort(aspects, area);
        final tiles = layoutWallTiles(aspects: aspects, area: area);
        expect(tiles, hasLength(n), reason: '$aspects at $area');
        for (final tile in tiles) {
          expect(
            tile.rect.bottom,
            lessThanOrEqualTo(area.height + 0.001),
            reason: '$aspects at $area',
          );
          expect(
            tile.rect.right,
            lessThanOrEqualTo(area.width + 0.001),
            reason: '$aspects at $area',
          );
        }
        if (optimum > 0) {
          var minShort = double.infinity;
          for (final tile in tiles) {
            if (tile.rect.shortestSide < minShort) {
              minShort = tile.rect.shortestSide;
            }
          }
          expect(
            minShort,
            closeTo(optimum, 0.75),
            reason:
                '$aspects at $area: layout $minShort, '
                'exhaustive optimum $optimum',
          );
        }
      }
    });

    test('the real themes\' aspect sets fit the phone wall with a '
        'usable smallest painting (review item 1)', () {
      // Aspect sets measured from the shipped
      // content thumbs (content/packs/<theme>/1/
      // <id>/thumb.webp, Level 1, manifest order).
      const realAspects = <String, List<double>>{
        'animals': [
          1.2346,
          2.0761,
          1.2448,
          1.3216,
          1.4218,
          1.2146,
          1.2793,
          1.1494,
          1.1788,
          1.4925,
          1.3245,
          1.3363,
          1.4815,
          1.2552,
          1.4963,
          1.3453,
          0.7833,
          1.2876,
          0.7683,
          1.4888,
          1.083,
          1.2422,
          1.5831,
          1.3304,
          1.4634,
        ],
        'landscapes': [
          1.4742,
          1.3158,
          1.3889,
          1.5,
          1.6129,
          1.2987,
          1.3953,
          1.8182,
          1.4286,
          1.4742,
          1.227,
          1.4218,
          1.4634,
          1.6667,
          1.6484,
          0.8,
          1.217,
          0.74,
          0.835,
          1.217,
          1.2712,
          1.2121,
          1.2931,
          1.6713,
          1.5831,
        ],
        'space': [
          1.1742,
          0.6017,
          1.1765,
          1.1834,
          1.1905,
          1.1742,
          1.1788,
          1.1811,
          1.1881,
          1.1742,
          0.7733,
          1.1788,
          1.1765,
          1.1905,
          1.1742,
          0.7533,
          1.1765,
          1.165,
          1.1881,
          1.1858,
          1.1905,
          1.1881,
          1.1719,
          1.1834,
          1.1788,
        ],
        'maps': [
          1.1811,
          1.3761,
          1.2146,
          1.1029,
          1.373,
          1.0309,
          1.1788,
          1.4052,
          1.1673,
          1.2121,
          1.0471,
          1.3483,
          1.0435,
          1.2048,
          1.3043,
          1.1628,
          1.1788,
          1.3986,
          1.2931,
          1.2072,
          1.3043,
          1.2422,
          1.217,
          1.1858,
          1.2987,
        ],
        'landmarks': [
          1.4118,
          1.3514,
          1.4388,
          1.3333,
          1.3986,
          1.5464,
          1.3889,
          2.4194,
          1.3699,
          1.3699,
          1.4599,
          1.2,
          0.7817,
          1.2605,
          1.4815,
          1.4706,
          1.4085,
          1.4925,
          1.4218,
          1.9169,
          0.8283,
          0.7617,
          1.5666,
          2.1583,
          1.3953,
        ],
      };
      // Three wall areas as pure layout inputs:
      // the areas the old chrome math left on a
      // 390x844 phone once the header, heading,
      // banner and theme bar were paid for
      // (358x590) and on a 360x740 phone (328x500),
      // plus a wide-short stress area (343x324).
      // These are layout-function fixtures, NOT
      // the measured wall areas: the standing
      // measured table is contract ALBUM-1
      // ALB-T1-14's round-4 table, where the real
      // grid area at 375x667 is 343x420 (an earlier
      // wording here called 343x324 that phone's
      // wall and the tightest of all — struck on
      // verdict 8222260268, blocker 6).
      for (final area in const [
        Size(358, 590),
        Size(328, 500),
        Size(343, 324),
      ]) {
        for (final entry in realAspects.entries) {
          final tiles = layoutWallTiles(aspects: entry.value, area: area);
          expect(tiles, hasLength(25), reason: entry.key);
          var minShort = double.infinity;
          for (final tile in tiles) {
            expect(
              tile.rect.left,
              greaterThanOrEqualTo(-0.001),
              reason: entry.key,
            );
            expect(
              tile.rect.right,
              lessThanOrEqualTo(area.width + 0.001),
              reason: entry.key,
            );
            expect(
              tile.rect.bottom,
              lessThanOrEqualTo(area.height + 0.001),
              reason: '${entry.key} at $area',
            );
            final aspect = tile.rect.width / tile.rect.height;
            expect(
              aspect,
              closeTo(entry.value[tile.index], 0.02),
              reason: entry.key,
            );
            if (tile.rect.shortestSide < minShort) {
              minShort = tile.rect.shortestSide;
            }
          }
          // The layout achieves the TRUE optimum
          // over every row break (the independent
          // Pareto search): no partition hangs the
          // smallest painting larger (review item
          // 1, rounds 1-2). The proposed 48dp floor
          // of ALB-T1-14 is NOT met everywhere even
          // at the optimum — but the standing
          // numbers for that judgement are the
          // MEASURED ones of contract ALBUM-1
          // ALB-T1-14's round-4 table (measured on
          // the app at commit b6e59be, BEFORE task
          // 7 of 8166379728 enlarged the theme
          // bar): at 360x740 the tightest room is
          // Landscapes at 41.05dp and Space stands
          // at 48.75dp; at 375x667 the grid area is
          // 343x420 and Space measures 41.34dp
          // there. (An earlier wording here quoted
          // this fixture's own layout optima —
          // 53.8/48.8dp and 34.2dp at 343x324 —
          // as the measurement, named Space the
          // binding theme and pointed at a round-3
          // summary; struck on verdict 8222260268,
          // blocker 6 — round 3's table was
          // superseded by round 4's.) The floor
          // question is SETTLED: item 11 of the 1b
          // answer set sets NO numeric floor —
          // contract ALBUM-1 ALB-T1-14 keeps the
          // round-4 table as a pre-task-7
          // magnitude reference only, and the case
          // asserts NO settled floor (the 48dp
          // question is closed, not re-opened by
          // the >25 sanity bound below — that
          // bound only keeps a degenerate layout
          // from passing as an optimum; corrected
          // on verdict 8278284704, which caught
          // this comment claiming no floor was
          // asserted at all while the >25 check
          // stood in the same case).
          // (Wording history:
          // corrected on verdict 8228899771, nit 4
          // to say the settlement reads the standing
          // round-4 table — the opposite of the
          // contract's basis; corrected again on
          // verdict 8233699609, blocker 8, here and
          // in the WID-TS-06 row of the
          // classification table.)
          final optimum = paretoOptimumMinShort(entry.value, area);
          expect(
            minShort,
            closeTo(optimum, 0.75),
            reason:
                '${entry.key} at $area: layout $minShort, '
                'optimum $optimum',
          );
          expect(
            minShort,
            greaterThan(25),
            reason: '${entry.key} at $area: smallest $minShort',
          );
        }
      }
    });

    test('the scaled fallback scales the gaps too: the placed '
        'total is the scaled total (review item 2)', () {
      // The fallback is the SINGLE tightest row:
      // the least-total partition is always one
      // row (every break adds a gap and a second
      // helping of width, so a multi-row fallback
      // never occurs — review round 2, item 2,
      // correcting the first draft's description,
      // whose 360x40 fixture indeed held one row
      // and so had no gapY to scale). 360x40: one
      // justified row of four 1.5 paintings stands
      // 55dp tall, so the fallback scales by 40/55.
      // The placed total must be exactly the scaled
      // total — an unscaled gapX would push the
      // row's width past the area.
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
        [
          for (var i = 0; i < 25; i++) [1.5, 0.75, 1.0, 1.33, 0.8][i % 5],
        ],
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
            expect(
              tile.rect.bottom,
              lessThanOrEqualTo(area.height + 0.001),
              reason: '$area ${tile.index}',
            );
            expect(
              tile.rect.right,
              lessThanOrEqualTo(area.width + 0.001),
              reason: '$area ${tile.index}',
            );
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
    testWidgets(
      'ALB-T1-11 the cycle runs 2.5 / 1.8 / 2.6 / 1.1 / 1.3 and never repeats',
      (tester) async {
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
      },
    );

    testWidgets('ALB-T1-02 the light turn at the REAL wall: of '
        'an open unplayed painting (T1), a locked unplayed one '
        '(T4), a locked in-progress one (T10) and an unsolved '
        'Masterpiece, the turn deals only the two unplayed '
        'paintings — both of them, alternating, never a repeat, '
        'one lit at a time — and a T10 is never dealt', (tester) async {
      // The independent ALB-T1-02 case (contract
      // §4; until verdict 8278284704 the ID stood
      // only in the combined ALB-T1-02/11 name).
      // Two halves. (1) The dealing discipline at
      // the wall itself (verdict 8282560287,
      // finding 1): the case as it stood fed
      // WallGlowController a chooser of its own,
      // so it pinned the test's own choosing
      // function — the screen builds its
      // controller with NO chooser, and removing
      // the production anti-repeat rule in
      // wall_glow.dart left that case green. This
      // half builds the REAL wall, whose only
      // candidates by the screen's own rule
      // (unplayed, not in progress, not a
      // Masterpiece) are the T1 at index 0 and
      // the T4 at index 3, and reads the lit
      // painting off the wall across many turns:
      // the picks are counted from the screen's
      // own pick reports (onGlowPickChanged),
      // never inferred from the settled state,
      // and the standing tiles are sampled as
      // the turns run. With two candidates the
      // anti-repeat rule forces strict
      // alternation, so a dealt repeat — the
      // signature of the rule removed — cannot
      // hide. (2) The named T10 rule at the wall
      // itself, below.
      {
        final reports = <int?>[];
        final animals = <PuzzleCardViewModel>[
          for (var pos = 1; pos <= 25; pos++)
            if (pos == 1)
              _card('animals', 1, title: 'Open One') // T1
            else if (pos == 2)
              _card(
                'animals',
                2,
                title: 'Shut Busy',
                locked: true,
                inProgressPercent: 30,
              ) // T10
            else if (pos == 4)
              _card('animals', 4, title: 'Shut Four', locked: true) // T4
            else if (pos == 24)
              _card('animals', 24, title: 'Hidden Gem', masterpiece: true)
            else
              _card('animals', pos, solved: true),
        ];
        final data = _fullWall(animals: animals);
        await _pumpWall(
          tester,
          GalleryWallScreen(
            provider: _FakeWallProvider(data),
            initialThemeId: 'animals',
            onPuzzleSelected: (_) {},
            onBack: () {},
            onMenuSelected: () {},
            onGlowPickChanged: (_, pick) => reports.add(pick),
          ),
        );
        bool litAt(int cardIndex) {
          final id = 'animals_1_${(cardIndex + 1).toString().padLeft(2, '0')}';
          final widget = tester.widget(find.byKey(ValueKey('wall-tile-$id')));
          return (widget as dynamic).lit as bool;
        }

        int discCount() => find.byType(ShelfLockDisc).evaluate().length;
        // Every tile seen lit, gathered over all
        // the samples (verdict 8289648751,
        // finding 1): the per-sample check inside
        // the loop only speaks when a sample HAS
        // a lit tile, so a wall whose tiles never
        // lit would pass it vacuously — the
        // gathered set, asserted after the loop,
        // is what pins the lit readings.
        final seenLit = <int>{};
        // 120 seconds of turns sampled every 250ms:
        // a pick every 5.7s, so about twenty-one
        // deals — enough that a cycle dealing at
        // random over two candidates could not
        // alternate throughout by luck.
        for (var t = 0; t < 480; t++) {
          await tester.pump(const Duration(milliseconds: 250));
          final lit = [
            for (var i = 0; i < 25; i++)
              if (litAt(i)) i,
          ];
          seenLit.addAll(lit);
          expect(
            lit.length,
            lessThanOrEqualTo(1),
            reason:
                'at most one painting lit at a time '
                '(sample ${(t + 1) * 250}ms)',
          );
          if (lit.isNotEmpty) {
            expect(
              lit.single,
              isIn([0, 3]),
              reason:
                  'only an unplayed painting lights — never '
                  'the T10 (index 1) or the Masterpiece '
                  '(index 23) (sample ${(t + 1) * 250}ms)',
            );
          }
          // The lock disc stands exactly while the
          // locked candidate (index 3) is the
          // standing pick: the screen reports each
          // pick as it is dealt and clears the
          // report as its fade-out ends, and the
          // disc lives on the same span.
          expect(
            discCount(),
            reports.isNotEmpty && reports.last == 3 ? 1 : 0,
            reason:
                'the disc stands on the locked painting '
                'exactly during its turn '
                '(sample ${(t + 1) * 250}ms)',
          );
        }
        expect(
          seenLit,
          {0, 3},
          reason:
              'the tiles seen lit across all 480 samples are '
              'exactly the two unplayed paintings — and the '
              'set is not empty, so at least one light turn '
              'stood on the wall (a wall that never lights a '
              'tile fails here, verdict 8289648751 finding 1)',
        );
        final picks = reports.whereType<int>().toList();
        expect(
          picks.length,
          greaterThanOrEqualTo(16),
          reason:
              'the turn dealt many times over 120s (a 5.7s '
              'cycle deals about twenty-one)',
        );
        expect(
          picks.toSet(),
          {0, 3},
          reason:
              'both unplayed paintings were dealt — the open '
              'one and the locked one — and nothing else',
        );
        for (var i = 1; i < picks.length; i++) {
          expect(
            picks[i],
            isNot(picks[i - 1]),
            reason:
                'a deal never repeats the painting before '
                'it (deal ${i + 1} of ${picks.length})',
          );
        }
      }

      // (2) The T10 half, at the wall: position 1
      // is locked AND in progress (T10 — in
      // progress is NOT of the unplayed set,
      // contract section 4, case ALB-T1-02);
      // position 24 is the unsolved Masterpiece;
      // every other tile is solved. Neither
      // painting is a candidate, so over
      // thirty seconds no light turn starts: the
      // lock disc — which stands on any locked
      // painting in its turn — never stands.
      final animals = <PuzzleCardViewModel>[
        _card(
          'animals',
          1,
          title: 'Busy One',
          locked: true,
          inProgressPercent: 30,
        ), // T10
        _card('animals', 24, title: 'Hidden Gem', masterpiece: true),
        for (var pos = 2; pos <= 25; pos++)
          if (pos != 24) _card('animals', pos, solved: true),
      ];
      final data = _fullWall(animals: animals);
      // Unmount first: half (1) left a wall
      // standing, and a second pumpWidget of the
      // same tree shape would keep its State —
      // this half would go on reading the FIRST
      // wall's turn (the trap the pixel file's
      // pumpWall names).
      await tester.pumpWidget(const SizedBox());
      await _pumpWall(tester, _wall(data));
      int discs() => find.byType(ShelfLockDisc).evaluate().length;
      expect(discs(), 0);
      for (var t = 0; t < 60; t++) {
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          discs(),
          0,
          reason:
              'no turn ever starts over a T10 or a '
              'Masterpiece (sample ${(t + 1) * 500}ms)',
        );
      }
    });

    testWidgets('ALB-T1-09 one candidate lights once and stays lit', (
      tester,
    ) async {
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

    testWidgets('ALB-T1-09 Reduce Motion: one pick at once, settled', (
      tester,
    ) async {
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

    testWidgets('ALB-T1-09 Reduce Motion: a pause and resume keeps '
        'the SAME pick — the turn never changes (review round 3, '
        'item 4)', (tester) async {
      var picks = 0;
      final controller = WallGlowController(
        candidates: const [1, 2],
        reduceMotion: true,
        chooser: (candidates, last) {
          picks++;
          return candidates.firstWhere(
            (c) => c != last,
            orElse: () => candidates.first,
          );
        },
      );
      addTearDown(controller.dispose);
      controller.start();
      expect(controller.phase, WallGlowPhase.settled);
      expect(controller.currentIndex, 1);
      expect(picks, 1);
      // The wall is covered and uncovered again:
      // the settled pick must stand unchanged —
      // the round-3 code re-picked on every
      // start(), so the second start() dealt the
      // OTHER candidate here.
      controller.pause();
      controller.start();
      expect(controller.phase, WallGlowPhase.settled);
      expect(
        controller.currentIndex,
        1,
        reason: 'a resume under Reduce Motion never re-picks',
      );
      expect(picks, 1);
    });

    testWidgets('ALB-T1-09 a carried pick settles under Reduce '
        'Motion and stands lit under normal motion (review round '
        '4, item 7)', (tester) async {
      // The rebuild paths (the shell's reload, a
      // Reduce Motion flip) hand the new controller
      // the pick the old one left lit: it must not
      // deal a new one.
      final settled = WallGlowController(
        candidates: const [0, 1, 2],
        reduceMotion: true,
        initialPick: 2,
        chooser: (candidates, last) => candidates.first,
      );
      addTearDown(settled.dispose);
      settled.start();
      expect(settled.phase, WallGlowPhase.settled);
      expect(
        settled.currentIndex,
        2,
        reason: 'the carried pick settles, the chooser never runs',
      );

      final carried = WallGlowController(
        candidates: const [0, 1, 2],
        initialPick: 1,
        chooser: (candidates, last) => candidates.firstWhere(
          (c) => c != last,
          orElse: () => candidates.first,
        ),
      );
      addTearDown(carried.dispose);
      carried.start();
      expect(
        carried.currentIndex,
        1,
        reason: 'the carried pick stands lit from the first frame',
      );
      expect(carried.phase, WallGlowPhase.holding);
      // The cycle then moves on as ever: hold,
      // fade out, and the next pick is a different
      // painting.
      await tester.pump(const Duration(milliseconds: 2600));
      expect(carried.phase, WallGlowPhase.fadingOut);
      await tester.pump(const Duration(milliseconds: 1300));
      expect(carried.currentIndex, 0);
      expect(carried.phase, WallGlowPhase.fadingIn);
    });

    testWidgets('ALB-T1-09 a stale carried pick is ignored', (tester) async {
      final controller = WallGlowController(
        candidates: const [0, 1],
        reduceMotion: true,
        initialPick: 7,
        chooser: (candidates, last) => candidates.last,
      );
      addTearDown(controller.dispose);
      controller.start();
      expect(controller.phase, WallGlowPhase.settled);
      expect(
        controller.currentIndex,
        1,
        reason: 'a pick outside the candidates deals fresh',
      );
    });

    testWidgets('ALB-T1-11 pause makes no new pick; resume continues', (
      tester,
    ) async {
      final controller = WallGlowController(
        candidates: const [0, 1],
        chooser: (candidates, last) => candidates.firstWhere(
          (c) => c != last,
          orElse: () => candidates.first,
        ),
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

  group('reload and Reduce Motion flips (review round 4, item 7)', () {
    /// Pumps the wall under a MediaQuery whose
    /// Reduce Motion flag the case controls, the
    /// ambient values (size above all) kept from
    /// the real one.
    Future<void> pumpMotion(
      WidgetTester tester,
      GalleryWallData data, {
      required bool reduceMotion,
      Key? key,
      int? initialGlowPick,
      void Function(String themeId, int? pick)? onGlowPickChanged,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: Builder(
            builder: (context) {
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(disableAnimations: reduceMotion),
                child: GalleryWallScreen(
                  key: key,
                  provider: _FakeWallProvider(data),
                  initialThemeId: 'animals',
                  onPuzzleSelected: (_) {},
                  onBack: () {},
                  onMenuSelected: () {},
                  initialGlowPick: initialGlowPick,
                  onGlowPickChanged: onGlowPickChanged,
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
    }

    bool tileLit(WidgetTester tester, int cardIndex) {
      final id = 'animals_1_${(cardIndex + 1).toString().padLeft(2, '0')}';
      final widget = tester.widget(find.byKey(ValueKey('wall-tile-$id')));
      return (widget as dynamic).lit as bool;
    }

    testWidgets('ALB-T1-09 the pick survives a shell reload: the wall the '
        'shell rebuilds stands the SAME painting lit (Menu/Store '
        'return)', (tester) async {
      final data = _fullWall();
      final reports = <int?>[];
      await pumpMotion(
        tester,
        data,
        reduceMotion: true,
        key: const ValueKey('wall-first'),
        onGlowPickChanged: (_, pick) => reports.add(pick),
      );
      // Under Reduce Motion the first wall settles
      // on one pick and reports it to the shell.
      final dealt = reports.whereType<int>().toList();
      expect(dealt, hasLength(1), reason: 'one settled pick is reported');
      final pick = dealt.single;
      expect(tileLit(tester, pick), isTrue);

      // The shell reloads the root (the Menu/Store
      // return): a brand-new wall State, seeded
      // with the remembered pick.
      final candidates = [
        for (var i = 0; i < 25; i++)
          if (i != 23) i, // position 24 is the Masterpiece
      ];
      final other =
          candidates[(candidates.indexOf(pick) + 1) % candidates.length];
      final reports2 = <int?>[];
      await tester.pumpWidget(const SizedBox());
      await pumpMotion(
        tester,
        data,
        reduceMotion: true,
        key: const ValueKey('wall-reloaded'),
        initialGlowPick: pick,
        onGlowPickChanged: (_, pick2) => reports2.add(pick2),
      );
      expect(
        tileLit(tester, pick),
        isTrue,
        reason: 'the reloaded wall stands the same painting lit',
      );
      expect(
        reports2.whereType<int>(),
        isNot(contains(other)),
        reason: 'no new pick was dealt on the reload',
      );
      // And the seed is what decides, not chance:
      // a wall seeded with the NEXT candidate
      // stands that one instead.
      await tester.pumpWidget(const SizedBox());
      await pumpMotion(
        tester,
        data,
        reduceMotion: true,
        key: const ValueKey('wall-other-seed'),
        initialGlowPick: other,
      );
      expect(tileLit(tester, other), isTrue);
      expect(tileLit(tester, pick), isFalse);
    });

    testWidgets('ALB-T1-09 Reduce Motion switched ON while the wall stands '
        'takes effect at once: the lit painting settles and the '
        'turn stops', (tester) async {
      // Two candidates only (positions 1 and 2);
      // every other painting is solved or the
      // Masterpiece, so the turn can only ever
      // stand on these two.
      final animals = <PuzzleCardViewModel>[
        _card('animals', 1),
        _card('animals', 2),
        for (var pos = 3; pos <= 25; pos++)
          _card('animals', pos, solved: true, masterpiece: pos == 24),
      ];
      final data = _fullWall(animals: animals);
      await pumpMotion(tester, data, reduceMotion: false);
      // The first pick lands after the 2.5s wait.
      await tester.pump(const Duration(milliseconds: 2600));
      final firstLit = tileLit(tester, 0) ? 0 : 1;
      expect(
        tileLit(tester, firstLit),
        isTrue,
        reason: 'a first pick is lighting',
      );
      expect(tileLit(tester, 1 - firstLit), isFalse);

      // The player flips Reduce Motion on in the
      // system settings while the wall stands:
      // the SAME tree rebuilds with the flag set.
      await pumpMotion(tester, data, reduceMotion: true);
      expect(
        tileLit(tester, firstLit),
        isTrue,
        reason: 'the lit painting stays lit across the flip',
      );
      // The turn must now be stopped: half a
      // minute on, the other candidate has never
      // lit and the first still stands. (The old
      // code kept the cycling controller, so the
      // turn moved to the other painting within
      // seconds.)
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
        expect(
          tileLit(tester, 1 - firstLit),
          isFalse,
          reason: 'the turn moved on after the flip',
        );
        expect(tileLit(tester, firstLit), isTrue);
      }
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
      expect(find.byKey(const ValueKey('gallery-wall-grid')), findsOneWidget);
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

    testWidgets(
      'ALB-T1-17 the lock banner shows only with locked paintings and opens the Store road',
      (tester) async {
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
      },
    );

    testWidgets('ALB-T1-06/13 tile marks and semantics per state', (
      tester,
    ) async {
      final animals = <PuzzleCardViewModel>[
        _card('animals', 1, title: 'Open One'), // T1
        _card('animals', 2, title: 'Busy Two', inProgressPercent: 40), // T2
        _card('animals', 3, title: 'Done Three', solved: true), // T3
        _card('animals', 4, title: 'Shut Four', locked: true), // T4
        _card(
          'animals',
          5,
          title: 'Shut Five',
          solved: true,
          locked: true,
        ), // T5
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
      expect(find.bySemanticsLabel('Puzzle 24, masterpiece'), findsOneWidget);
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
            expect(
              plain,
              isNot(contains(banned)),
              reason: 'tile $id RichText carries "$banned"',
            );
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
      // rides EVERY solved tile — the locked
      // solved tile and the open solved tile
      // (T3) alike: the 1b answer set, item 5,
      // gives every solved painting the seal
      // and closes X8(iii), which had held T3
      // seal-less (earlier rounds asserted the
      // open tile false; the assert now stands
      // true on the merged contract's words).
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
      expect(hasFoxSeal(tile('animals_1_03')), isTrue);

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

    testWidgets('ALB-T1-13 the wall speaks per state: tile labels, the '
        'header lines, the theme bar and the banner read exactly as '
        'contract §1/§3 write them', (tester) async {
      // The independent ALB-T1-13 case (contract
      // §8 step 2): the combined ALB-T1-06/13 case
      // above pins the tile MARKS with the labels;
      // this case pins the SPEECH on its own —
      // every state's label, the header lines, the
      // I–V bar, the banner, and the lock disc
      // making no semantics or gesture node of its
      // own (verdict 8275534629 blocker 3 named the
      // independent case as still missing).
      final animals = <PuzzleCardViewModel>[
        _card('animals', 1, title: 'Shut One', locked: true), // T4 shape
        _card('animals', 2, title: 'Busy Two', inProgressPercent: 40),
        _card('animals', 3, title: 'Done Three', solved: true),
        _card('animals', 4, title: 'Shut Four', locked: true),
        _card(
          'animals',
          5,
          title: 'Shut Five',
          solved: true,
          locked: true,
        ), // T5
        _card(
          'animals',
          10,
          title: 'Shut Ten',
          locked: true,
          inProgressPercent: 30,
        ), // T10
        _card(
          'animals',
          24,
          title: 'Named Gem',
          masterpiece: true,
          solved: true,
        ), // T8: a SOLVED Masterpiece keeps its name
        for (var pos = 6; pos <= 23; pos++)
          if (pos != 10) _card('animals', pos, solved: true),
        _card('animals', 25, solved: true),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));

      // One label per state (§3): the real name
      // plus the state word; locked is spoken
      // first where states combine (T5, T10); a
      // solved Masterpiece (T8) keeps its real
      // name with the masterpiece word.
      expect(
        find.bySemanticsLabel('Puzzle 1, Shut One, locked'),
        findsOneWidget,
      );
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
        find.bySemanticsLabel('Puzzle 24, Named Gem, masterpiece, solved'),
        findsOneWidget,
      );

      // The header lines, exactly as §1 writes
      // them: the restored line over the wall,
      // the room's solved line under its name.
      expect(find.text('21 of 125 Prints Restored'), findsOneWidget);
      expect(
        find.text('21 of 25 solved · Includes 1 Masterpiece'),
        findsOneWidget,
      );

      // The theme bar (§1): the five rooms under
      // their roman numerals I–V, each cell
      // speaking its room's name. The header
      // repeats the standing room's name and
      // numeral, so 'Animals' and 'I' stand
      // twice (header and bar) and the rest once.
      expect(
        find.bySemanticsLabel('Animals'),
        findsNWidgets(2),
        reason: 'Animals: the header name and the bar cell',
      );
      for (final name in ['Landmarks', 'Landscapes', 'Maps', 'Space']) {
        expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
      }
      expect(find.text('I'), findsNWidgets(2));
      for (final numeral in ['II', 'III', 'IV', 'V']) {
        expect(find.text(numeral), findsOneWidget, reason: numeral);
      }

      // The banner (§1) stands because the room
      // holds locked tiles, speaking its one line.
      expect(
        find.bySemanticsLabel('The Level 1 Pack unlocks all remaining prints'),
        findsOneWidget,
      );

      // The lock disc makes no node of its own:
      // while a locked tile's light turn stands,
      // the disc rides inside that tile — the
      // tile still speaks as ONE node carrying
      // only its own label, and the tile subtree
      // still holds exactly one GestureDetector
      // (the tile's). The only glow candidates
      // in this fixture are the two locked,
      // unplayed tiles (positions 1 and 4).
      var discTileId = '';
      var discLabel = '';
      for (var i = 0; i < 100 && discTileId.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        for (final (id, label) in [
          ('animals_1_01', 'Puzzle 1, Shut One, locked'),
          ('animals_1_04', 'Puzzle 4, Shut Four, locked'),
        ]) {
          if (find
              .descendant(of: tile(id), matching: find.byType(ShelfLockDisc))
              .evaluate()
              .isNotEmpty) {
            discTileId = id;
            discLabel = label;
            break;
          }
        }
      }
      expect(
        discTileId,
        isNotEmpty,
        reason: 'a locked tile takes its light turn and shows the disc',
      );
      final labels = <String>[];
      void collect(SemanticsNode node) {
        if (node.label.isNotEmpty) labels.add(node.label);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(
        tester.getSemantics(
          find.descendant(
            of: tile(discTileId),
            matching: find.bySemanticsLabel(discLabel),
          ),
        ),
      );
      expect(labels, [
        discLabel,
      ], reason: 'the disc adds no semantics node inside its tile');
      expect(
        find.descendant(
          of: tile(discTileId),
          matching: find.byType(GestureDetector),
        ),
        findsOneWidget,
        reason: 'the disc adds no gesture of its own inside its tile',
      );

      // The unsolved Masterpiece (T6) hides its
      // real name: across in the Landmarks room
      // the default card at 24 stands unsolved,
      // and its label is the masterpiece word
      // alone — its painted name is spoken
      // nowhere.
      await tester.tap(find.bySemanticsLabel('Landmarks'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Puzzle 24, masterpiece'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Painting 24 of landmarks')),
        findsNothing,
      );

      // The three §3 rows the first fixture
      // cannot hold at once (verdict 8278284704
      // read this case as missing T1, T7 and
      // T9): a theme has ONE Masterpiece cell,
      // so the solved-open Masterpiece (T8)
      // above and the two locked Masterpiece
      // states take separate walls, and the
      // plain open unplayed tile (T1) rides
      // with the locked unsolved one. Each
      // re-pump tears the tree down first (the
      // ALB-T1-28 lesson: the wall's state
      // loads its data once, so a same-shape
      // re-pump would keep the first fixture).
      await tester.pumpWidget(const SizedBox());
      await _pumpWall(
        tester,
        _wall(
          _fullWall(
            animals: [
              _card('animals', 1, title: 'Open One'), // T1
              _card(
                'animals',
                24,
                title: 'Hidden Gem',
                masterpiece: true,
                locked: true,
              ), // T7
              for (var pos = 2; pos <= 25; pos++)
                if (pos != 24) _card('animals', pos, solved: true),
            ],
          ),
        ),
      );
      // T1 speaks its real name and nothing
      // else — no state word at all.
      expect(find.bySemanticsLabel('Puzzle 1, Open One'), findsOneWidget);
      // T7 speaks the masterpiece word and
      // locked; its real name is spoken
      // nowhere and printed nowhere.
      expect(
        find.bySemanticsLabel('Puzzle 24, masterpiece, locked'),
        findsOneWidget,
      );
      expect(find.text('Hidden Gem'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Hidden Gem')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _pumpWall(
        tester,
        _wall(
          _fullWall(
            animals: [
              _card(
                'animals',
                24,
                title: 'Named Gem',
                masterpiece: true,
                solved: true,
                locked: true,
              ), // T9
              for (var pos = 1; pos <= 25; pos++)
                if (pos != 24) _card('animals', pos, solved: true),
            ],
          ),
        ),
      );
      // T9: the solved Masterpiece's name is
      // back, with the masterpiece word, and
      // locked is the state word (locked is
      // spoken first where states combine, as
      // on T5 above).
      expect(
        find.bySemanticsLabel('Puzzle 24, Named Gem, masterpiece, locked'),
        findsOneWidget,
      );
    });

    testWidgets('ALB-T1-06 a solved painting whose save remains '
        'carries no wooden piece (the solved state wins)', (tester) async {
      final animals = <PuzzleCardViewModel>[
        _card(
          'animals',
          2,
          title: 'Done But Saved',
          solved: true,
          inProgressPercent: 40,
        ),
        for (var pos = 1; pos <= 25; pos++)
          if (pos != 2)
            _card('animals', pos, solved: true, masterpiece: pos == 24),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));
      // The card model still reports the save's
      // percent for a solved painting (the newest
      // save stands in the model), but the wall's
      // marker law reads solved first: no piece
      // rides the tile, and the label speaks
      // solved, not in progress. (The marker
      // condition's !card.solved half is what this
      // case pins — dropping it turns this red.
      // Added on verdict 8213672357: no wall case
      // held a solved painting with a save.)
      expect(
        find.descendant(
          of: tile('animals_1_02'),
          matching: find.byIcon(Icons.extension),
        ),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel('Puzzle 2, Done But Saved, solved'),
        findsOneWidget,
      );
      // The tile follows its solved row (T3)
      // whole, not only the marker half: the fox
      // seal stands at its corner too — the
      // contract's solved-with-save fixture puts
      // a solved ordinary open painting with a
      // standing save on the T3 row ("có dấu
      // cáo"), and the 1b answer set, item 5,
      // gives every solved painting the seal.
      var foxSeal = false;
      for (final image in tester.widgetList<Image>(
        find.descendant(of: tile('animals_1_02'), matching: find.byType(Image)),
      )) {
        final provider = image.image;
        if (provider is AssetImage &&
            provider.assetName == 'assets/splash/card_fox.png') {
          foxSeal = true;
        }
      }
      expect(foxSeal, isTrue);
    });

    testWidgets('ALB-T1-06 an in-progress Masterpiece (T6) carries '
        'the wooden piece on its cell', (tester) async {
      final animals = <PuzzleCardViewModel>[
        _card(
          'animals',
          24,
          title: 'Hidden Gem',
          masterpiece: true,
          inProgressPercent: 30,
        ),
        for (var pos = 1; pos <= 25; pos++)
          if (pos != 24) _card('animals', pos, solved: true),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));
      // T6 is neither locked nor solved and its
      // save stands, so the marker law draws the
      // wooden piece on the masterpiece cell too
      // (contract §3, the T6 row — the marker half
      // the matrix case above never held, added
      // on verdict 8213672357). The cell still
      // hides the painting: the '?' stands, no
      // thumb inside, the name stays hidden.
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byIcon(Icons.extension),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tile('animals_1_24'), matching: find.text('?')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(AdaptiveThumbImage),
        ),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel('Puzzle 24, masterpiece, in progress'),
        findsOneWidget,
      );
    });

    testWidgets('ALB-T1-06 a solved Masterpiece whose save remains '
        '(T8) carries the fox seal and the gold frame, no wooden piece', (
      tester,
    ) async {
      final animals = <PuzzleCardViewModel>[
        _card(
          'animals',
          24,
          title: 'Hidden Gem',
          masterpiece: true,
          solved: true,
          inProgressPercent: 40,
        ),
        for (var pos = 1; pos <= 25; pos++)
          if (pos != 24) _card('animals', pos, solved: true),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));
      // Contract ALB-T1-06, the solved-with-save
      // fixtures: the solved state wins over the
      // standing save on the T8 row too — no
      // wooden piece — while the row's own marks
      // stand: the fox seal at the corner and the
      // gold frame, and the label speaks the real
      // name with "masterpiece, solved" (the T8
      // half of SHV-T1-09's old matrix). Added on
      // verdict 8222260268, nit 11: the contract
      // named T8, T5 and T9 beside the T3 case
      // above, and only T3 stood.
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byIcon(Icons.extension),
        ),
        findsNothing,
      );
      var foxSeal = false;
      for (final image in tester.widgetList<Image>(
        find.descendant(of: tile('animals_1_24'), matching: find.byType(Image)),
      )) {
        final provider = image.image;
        if (provider is AssetImage &&
            provider.assetName == 'assets/splash/card_fox.png') {
          foxSeal = true;
        }
      }
      expect(foxSeal, isTrue);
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
      expect(
        find.bySemanticsLabel('Puzzle 24, Hidden Gem, masterpiece, solved'),
        findsOneWidget,
      );
    });

    testWidgets('ALB-T1-06 a locked solved painting whose save remains '
        '(T5) carries the fox seal, no wooden piece', (tester) async {
      final animals = <PuzzleCardViewModel>[
        _card(
          'animals',
          5,
          title: 'Shut Five',
          solved: true,
          locked: true,
          inProgressPercent: 40,
        ),
        for (var pos = 1; pos <= 25; pos++)
          if (pos != 5)
            _card('animals', pos, solved: true, masterpiece: pos == 24),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));
      // The T5 row with a save standing (verdict
      // 8222260268, nit 11): locked beats the save
      // as it beats in-progress — the fox seal
      // stands, no wooden piece rides, and the
      // label speaks "locked" (the matrix's own
      // order: locked is read before solved).
      expect(
        find.descendant(
          of: tile('animals_1_05'),
          matching: find.byIcon(Icons.extension),
        ),
        findsNothing,
      );
      var foxSeal = false;
      for (final image in tester.widgetList<Image>(
        find.descendant(of: tile('animals_1_05'), matching: find.byType(Image)),
      )) {
        final provider = image.image;
        if (provider is AssetImage &&
            provider.assetName == 'assets/splash/card_fox.png') {
          foxSeal = true;
        }
      }
      expect(foxSeal, isTrue);
      expect(
        find.bySemanticsLabel('Puzzle 5, Shut Five, locked'),
        findsOneWidget,
      );
    });

    testWidgets('ALB-T1-06 a locked solved Masterpiece whose save '
        'remains (T9) carries the fox seal and the gold frame, no '
        'wooden piece', (tester) async {
      final animals = <PuzzleCardViewModel>[
        _card(
          'animals',
          24,
          title: 'Hidden Gem',
          masterpiece: true,
          solved: true,
          locked: true,
          inProgressPercent: 40,
        ),
        for (var pos = 1; pos <= 25; pos++)
          if (pos != 24) _card('animals', pos, solved: true),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));
      // The T9 row with a save standing (verdict
      // 8222260268, nit 11): fox seal + gold frame,
      // no disc at rest, no wooden piece, and the
      // label keeps the real name — a SOLVED
      // Masterpiece is never hidden — with
      // "masterpiece, locked".
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byIcon(Icons.extension),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(ShelfLockDisc),
        ),
        findsNothing,
      );
      var foxSeal = false;
      for (final image in tester.widgetList<Image>(
        find.descendant(of: tile('animals_1_24'), matching: find.byType(Image)),
      )) {
        final provider = image.image;
        if (provider is AssetImage &&
            provider.assetName == 'assets/splash/card_fox.png') {
          foxSeal = true;
        }
      }
      expect(foxSeal, isTrue);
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
      expect(
        find.bySemanticsLabel('Puzzle 24, Hidden Gem, masterpiece, locked'),
        findsOneWidget,
      );
    });

    testWidgets('ALB-T1-06 a locked unsolved Masterpiece whose save '
        'remains (T7) keeps the black cell, the question mark and the '
        'gold frame, and carries no marker at all', (tester) async {
      final animals = <PuzzleCardViewModel>[
        _card(
          'animals',
          24,
          title: 'Hidden Gem',
          masterpiece: true,
          locked: true,
          inProgressPercent: 40,
        ),
        for (var pos = 1; pos <= 25; pos++)
          if (pos != 24) _card('animals', pos, solved: true),
      ];
      final data = _fullWall(animals: animals);
      await _pumpWall(tester, _wall(data));

      Finder tile(String id) => find.byKey(ValueKey('wall-tile-$id'));
      // The T7 row — the matrix's last cell to gain
      // a case (verdict 8228899771, blocker 1: the
      // row stood in the matrix with no case at
      // all). Locked AND unsolved AND a save
      // standing: the cell is the black cell with
      // the '?' standing, no thumb inside, the real
      // name hidden, and the gold frame — and the
      // save buys NO marker here: no wooden piece
      // rides a locked cell (the marker law reads
      // locked first), no fox seal (unsolved), and
      // no lock disc at rest. The label speaks
      // 'masterpiece, locked' and never the name.
      expect(
        find.descendant(of: tile('animals_1_24'), matching: find.text('?')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(AdaptiveThumbImage),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byIcon(Icons.extension),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(ShelfLockDisc),
        ),
        findsNothing,
      );
      var foxSeal = false;
      for (final image in tester.widgetList<Image>(
        find.descendant(of: tile('animals_1_24'), matching: find.byType(Image)),
      )) {
        final provider = image.image;
        if (provider is AssetImage &&
            provider.assetName == 'assets/splash/card_fox.png') {
          foxSeal = true;
        }
      }
      expect(foxSeal, isFalse);
      var goldFrame = false;
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(DecoratedBox),
        ),
      )) {
        final decoration = box.decoration;
        if (decoration is BoxDecoration) {
          final border = decoration.border;
          if (border is Border &&
              border.top.color == PaperFoxTokens.light.masterpieceGold) {
            goldFrame = true;
          }
        }
      }
      expect(goldFrame, isTrue);
      // The black cell itself is the ColoredBox the
      // masterpiece cell paints in the veil colour
      // (#050505, PaperFoxTokens.masterpieceVeilColor).
      var blackCell = false;
      for (final box in tester.widgetList<ColoredBox>(
        find.descendant(
          of: tile('animals_1_24'),
          matching: find.byType(ColoredBox),
        ),
      )) {
        if (box.color == PaperFoxTokens.masterpieceVeilColor) {
          blackCell = true;
        }
      }
      expect(blackCell, isTrue);
      expect(
        find.bySemanticsLabel('Puzzle 24, masterpiece, locked'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('Hidden Gem')), findsNothing);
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
      await tester.tap(
        find.bySemanticsLabel('Puzzle 1, Painting 1 of animals'),
      );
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
            asset: _asset(
              'landscapes_1_10',
              'landscapes',
              10,
              title: longTitle,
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
          : MediaQuery.of(tester.element(find.text(realTitle))).textScaler;
      final visible = scaler.scale(titleWidget.style?.fontSize ?? 0);
      expect(
        visible,
        greaterThanOrEqualTo(17),
        reason: 'the shrunken title still reads at 17 or more',
      );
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
      expect(
        box.height,
        closeTo(painter.height, 1.5),
        reason: 'the whole title is painted, line for line',
      );
      expect(
        painter.computeLineMetrics().length,
        greaterThan(1),
        reason: 'the long title wraps rather than shrinking away',
      );
    });

    testWidgets('ALB-T1-08 a Masterpiece shows its real name '
        'and No. 24 on its mode select, solved or unsolved', (tester) async {
      // Wired the way the SHELL wires it (review
      // round 2, item 10: the first draft passed
      // no number by hand and asserted the screen
      // without one — a configuration production
      // never builds; the shell passes the position
      // for every painting, Masterpiece included).
      // Contract §2.5/ALB-T1-08: the number does
      // not change with the painting's state, and
      // an unsolved Masterpiece opened from the
      // wall keeps the current mode-select
      // behaviour — real name and thumb (§2.5, the
      // T6 row). The screen takes no solved flag,
      // so one body pins both states: the two
      // bodies that stood here were identical
      // until verdict 8213672357 merged them. The
      // unsolved ROAD to this screen stands apart
      // in the shell group below (through the
      // shell, off the wall's T6 cell).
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
          'object_url':
              'https://www.metmuseum.org/art/collection/search/435703',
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
        'reviewed_by': 'reviewer',
        'reviewed_on': '2026-11-28',
      },
      {
        // Item 1 of 8166379728: Home's unowned
        // rotation is the FIXED pair
        // (landmarks_1_02, landscapes_1_02) — a
        // fixture without one of them stands no
        // rotation painting at all, so this entry
        // gives the shell cases a painting Home
        // may stand. It carries the same title on
        // purpose: the cases below name the
        // standing painting by it.
        'image_id': 'landmarks_1_02',
        'theme': 'landmarks',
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
          'object_url':
              'https://www.metmuseum.org/art/collection/search/435703',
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
          'file': 'images/landmarks_1_02.jpg',
          'sha256':
              'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
          'short_side_px': 3085,
          'phash': '4d1d169899908684',
        },
        'text': {
          'en': 'A sample picture.',
          'en_word': 'Every calf in the picture has its own pose and mood.',
        },
        'reviewed_by': 'reviewer',
        'reviewed_on': '2026-11-28',
      },
    ]);

    Future<void> pumpReal(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'the app opens on Home; the Archive line opens the wall; Back returns',
      (tester) async {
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
        // The foot line (the Home rework,
        // 2026-12-28): name and count on ONE line.
        expect(
          find.text('Collection Archive · 0 of 2 Prints Restored'),
          findsOneWidget,
        );
        expect(find.text('Continue'), findsNothing);

        await tester.tap(find.textContaining('Collection Archive'));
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
      },
    );

    testWidgets('ALB-T1-18 a slow entitlement answer still opens the '
        'tapped painting when the wall reports the same room again '
        'mid-guard (verdict 8222260268, blocker 1)', (tester) async {
      final dao = ProgressDao(openDb());
      final gate = _GatedEntitlement();
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: AssetLoader(loadString: (_) async => manifest()),
          entitlementService: gate,
        ),
      );
      await pumpReal(tester);
      await tester.tap(find.textContaining('Collection Archive'));
      await pumpReal(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);

      // The tap's guard asks the entitlement at tap
      // time; hold that answer back.
      gate.holdNext();
      await tester.tap(find.byKey(const ValueKey('wall-tile-a1p1')));
      await tester.pump();
      await tester.pump();
      expect(
        gate.waiting,
        isTrue,
        reason: 'the guard is standing on the held answer',
      );
      expect(find.byType(ModeSelectScreen), findsNothing);

      // While the answer is out, the wall reports
      // the room it already stands in — the report
      // a REMOUNTED wall makes once per screen life
      // (its data lands and the build reports the
      // standing room), which is what reaches the
      // shell on the "Next painting" road: the game
      // folds, the wall is rebuilt behind it, and
      // its report lands while the next painting's
      // guard still waits on a slow answer. The
      // report is delivered through the wall's own
      // callback, exactly as the wall delivers it.
      // Before the fix the shell rotated the
      // session on EVERY report, the guard's
      // session died here, and the answer below
      // opened nothing.
      final wall = tester.widget<GalleryWallScreen>(
        find.byType(GalleryWallScreen),
      );
      wall.onThemeChanged!('animals');
      await tester.pump();

      gate.release(false);
      await pumpReal(tester);
      expect(
        find.byType(ModeSelectScreen),
        findsOneWidget,
        reason: 'the tapped painting opens once the answer lands',
      );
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
      // The panel (the Home rework,
      // 2026-12-28): the hero IS the in-progress
      // painting (guardrail: no rotation stands
      // beside it), and the panel under it carries
      // the theme line with the "No. N" and the
      // TRUE count on its own line — those two
      // lines pin the standing game.
      expect(find.text('ANIMALS · NO. 1'), findsOneWidget);
      expect(find.text('2 of 9 pieces'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('tapping the Home painting goes through the real '
        'shell to the mode select, and back returns to Home '
        '(review round 2, item 21)', (tester) async {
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
      // The free pool's only painting here is
      // a1p1, so Home's rotation card stands it.
      expect(find.text('Weaning the Calves'), findsOneWidget);
      await tester.tap(find.text('Weaning the Calves'));
      await pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      // Back from the mode select lands on Home
      // again (the painting's return address).
      await tester.binding.handlePopRoute();
      await pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('ALB-T1-08 through the shell: an unsolved '
        'Masterpiece opened from the wall shows its real name and '
        'No. 1 on the mode select (review round 2, item 10)', (tester) async {
      final dao = ProgressDao(openDb());
      final masterpieceManifest = jsonEncode([
        {
          'image_id': 'a1p1',
          'theme': 'animals',
          'level': 1,
          'title': 'The Hidden Herd',
          'masterpiece': true,
          'creator': {
            'name': 'Rosa Bonheur',
            'anonymous': false,
            'death_year': 1899,
          },
          'creation_year': 1879,
          'source': {
            'institution': 'the_met',
            'object_url':
                'https://www.metmuseum.org/art/collection/search/435703',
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
          'reviewed_by': 'reviewer',
          'reviewed_on': '2026-11-28',
        },
      ]);
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: AssetLoader(
            loadString: (_) async => masterpieceManifest,
          ),
          entitlementService: FakeEntitlementService(const {'level1_pack'}),
        ),
      );
      await pumpReal(tester);
      await tester.tap(find.textContaining('Collection Archive'));
      await pumpReal(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      // On the wall the unsolved Masterpiece hides
      // its name (the T6 cell); the tap goes
      // through the shell's guard to mode select.
      expect(find.bySemanticsLabel('Puzzle 1, masterpiece'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Puzzle 1, masterpiece'));
      await pumpReal(tester);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      expect(find.text('The Hidden Herd'), findsOneWidget);
      expect(find.text('No. 1'), findsOneWidget);
    });

    testWidgets('the wall remembers a room it entered by the '
        'in-progress rule — gallery_last_theme is written when the '
        'room is SEEN, not only on a tab tap (review item 6)', (tester) async {
      final dao = ProgressDao(openDb());
      Map<String, dynamic> record(String id, String theme, String title) => {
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
        'reviewed_by': 'reviewer',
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
      await tester.tap(find.textContaining('Collection Archive'));
      await pumpReal(tester);
      // The in-progress rule lands the wall in
      // Landscapes — no tab was tapped. Assert on
      // the ROOM'S OWN TILES, not on the word
      // "Landscapes": the theme bar carries every
      // theme's name on every room, so a text
      // assert is green on the wrong room too
      // (review round 2, items 5-6).
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('wall-tile-landscapes_1_01')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('wall-tile-a1p1')), findsNothing);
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
      await tester.tap(find.textContaining('Collection Archive'));
      await pumpReal(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('wall-tile-landscapes_1_01')),
        findsOneWidget,
        reason: 'the wall reopens in the room last SEEN',
      );
      expect(find.byKey(const ValueKey('wall-tile-a1p1')), findsNothing);
    });

    testWidgets('ALB-T1-18 fixture (ii): the only save is a locked '
        'in-progress painting (T10) — no Continue card stands, and '
        "the wall opens on the default room, not the T10 painting's "
        'room', (tester) async {
      // Contract ALBUM-1, ALB-T1-18 fixture
      // (ii): a save on a LOCKED painting is
      // outside computeContinueCard's set, so
      // the app reads as "no painting is
      // Continue-selected": Home carries no
      // Continue card (the Home half is also
      // pinned at unit level by the ALB-T1-27
      // T10 case in home_hero_test.dart), and
      // the wall's first room follows the
      // no-selection branch — the most recent
      // room, then the default. This fixture
      // records no last room, so the default
      // (I, Animals) must stand — NOT
      // Landscapes, the room of the painting
      // the save belongs to. (Until verdict
      // 8278284704 the wall half of fixture
      // (ii) had no case: the T10 fixtures
      // measured the tile and the Home hero,
      // never the wall's first room.)
      final dao = ProgressDao(openDb());
      Map<String, dynamic> record(String id, String theme, String title) => {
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
        'reviewed_by': 'reviewer',
        'reviewed_on': '2026-11-28',
      };
      // Three Landscapes prints in manifest
      // order: the free set is the first two
      // of the room, so the third stands
      // locked while no pack is owned.
      final manifest = jsonEncode([
        record('a1p1', 'animals', 'Weaning the Calves'),
        record('landscapes_1_01', 'landscapes', 'River View'),
        record('landscapes_1_02', 'landscapes', 'Second View'),
        record('landscapes_1_03', 'landscapes', 'Third View'),
      ]);
      // The only save in the fixture: a
      // part-played game on the locked third
      // print — the T10 cell, through the real
      // data path.
      await dao.saveInProgress(
        InProgressSave(
          imageId: 'landscapes_1_03',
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
          assetLoader: AssetLoader(loadString: (_) async => manifest),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await pumpReal(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      // No Continue card: the locked save
      // captures nothing.
      expect(find.text('Continue'), findsNothing);
      await tester.tap(find.textContaining('Collection Archive'));
      await pumpReal(tester);
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      // The default room stands — asserted on
      // the rooms' own tiles, as in the case
      // above: the theme bar carries every
      // room's name in every room.
      expect(find.byKey(const ValueKey('wall-tile-a1p1')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('wall-tile-landscapes_1_03')),
        findsNothing,
      );
    });

    test('SHV-T1-13 app label PaperFox in exactly the three '
        'running files', () {
      // Restored with its ORIGINAL body from main's
      // shelf_vis_test.dart (the file ALBUM-1
      // deleted) — review round 2, item 14: the
      // first restoration carried the ID and a new
      // name promising filter/colour checks, but
      // none of the original's asserts; the case
      // the contract §3 names is THIS one, the app
      // label standing in exactly the three running
      // files. (The no-filter / no-raw-colour rules
      // are pinned by the UI-5 and ALBUM-1 gates'
      // greps, not by this case.)
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final app = File('lib/app.dart').readAsStringSync();
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect('android:label="PaperFox"'.allMatches(manifest).length, 1);
      expect(
        'android:label='.allMatches(manifest).length,
        1,
        reason: 'no second android:label',
      );
      expect(app.contains("title: 'PaperFox'"), isTrue);
      expect(
        RegExp(
          r'CFBundleDisplayName</key>\s*<string>PaperFox</string>',
        ).hasMatch(plist),
        isTrue,
      );
      for (final s in [manifest, app, plist]) {
        expect(s.contains('Game Puzzle'), isFalse);
      }
      expect(
        plist.contains('<string>game_puzzle</string>'),
        isTrue,
        reason: 'CFBundleName untouched',
      );
      expect(
        manifest.contains('com.paperfox.game_puzzle') ||
            File('android/app/build.gradle.kts').existsSync(),
        isTrue,
      );
      final gradle = Directory('android/app')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('build.gradle'))
          .map((f) => f.readAsStringSync())
          .join();
      expect(
        gradle.contains('com.paperfox.game_puzzle'),
        isTrue,
        reason: 'package untouched',
      );
      expect(
        Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .any((f) => f.readAsStringSync().contains('game_puzzle.sqlite')),
        isTrue,
        reason: 'data file name untouched',
      );
    });

    test('UI5-T1-28 the decode-width formula (shelfDecodeWidth) '
        'survives on the tile helper', () {
      // UI5-T1-28's surviving half (classification,
      // review round 2 item 12): the Shelf's layout
      // file is gone, but the decode rule lives in
      // puzzle_tile.dart and the wall's thumbnails
      // decode through it — pinned here, in the
      // file the UI-5 gate now names. Formula
      // (UI-5 §2.6): ceil(max(cellWidth,
      // cellHeight x imageAspect) x dpr), floored
      // at 1, clamped to the 600px source width.
      expect(
        shelfDecodeWidth(
          cellWidth: 100,
          cellHeight: 50,
          imageAspect: 1.5,
          devicePixelRatio: 2,
        ),
        200, // max(100, 75) x 2
      );
      expect(
        shelfDecodeWidth(
          cellWidth: 40,
          cellHeight: 50,
          imageAspect: 1.5,
          devicePixelRatio: 2,
        ),
        150, // max(40, 75) x 2: the height side binds
      );
      expect(
        shelfDecodeWidth(
          cellWidth: 1000,
          cellHeight: 10,
          imageAspect: 1,
          devicePixelRatio: 1,
        ),
        600, // the source-width clamp
      );
      expect(
        shelfDecodeWidth(
          cellWidth: 0.2,
          cellHeight: 0.2,
          imageAspect: 1,
          devicePixelRatio: 1,
        ),
        1, // the floor
      );
    });
  });

  group('surfaces: the wall at the contract §4 set and large text '
      '(ALB-T1-14 / ALB-T1-19)', () {
    Future<void> pumpAt(
      WidgetTester tester,
      Size size, {
      double textScale = 1,
      GalleryWallData? data,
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
            child: _wall(data ?? _fullWall()),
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
        expect(
          grid.contains(rect.center),
          isTrue,
          reason: '$size tile $position $rect outside $grid',
        );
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
      // The lock banner, when it stands, stands
      // between the grid and the theme bar,
      // overlapping neither (ALB-T1-19 — checked
      // at every text scale this group runs,
      // review round 3, item 9).
      final bannerFinder = find.text(
        'The Level 1 Pack unlocks all remaining prints',
      );
      if (bannerFinder.evaluate().isNotEmpty) {
        final banner = tester.getRect(bannerFinder);
        expect(
          banner.top >= grid.bottom - 0.5,
          isTrue,
          reason: '$size: the banner starts below the grid',
        );
        expect(
          banner.bottom <= bar.top + 0.5,
          isTrue,
          reason: '$size: the banner ends above the theme bar',
        );
        expect(banner.overlaps(grid), isFalse, reason: '$size');
        expect(banner.overlaps(bar), isFalse, reason: '$size');
      }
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

    testWidgets('ALB-T1-14 with locked paintings the lock banner '
        'stands between the grid and the theme bar, overlapping '
        'neither (review round 2, item 10)', (tester) async {
      final locked = _fullWall(
        animals: [
          for (var pos = 1; pos <= 25; pos++)
            _card('animals', pos, masterpiece: pos == 24, locked: pos > 2),
        ],
      );
      for (final size in const [Size(390, 844), Size(375, 667)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildPaperFoxTheme(PaperFoxTokens.light),
            home: _wall(locked),
          ),
        );
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull, reason: '$size');
        final banner = tester.getRect(
          find.text('The Level 1 Pack unlocks all remaining prints'),
        );
        final grid = tester.getRect(
          find.byKey(const ValueKey('gallery-wall-grid')),
        );
        final bar = tester.getRect(find.bySemanticsLabel('Landmarks'));
        expect(
          banner.top,
          greaterThanOrEqualTo(grid.bottom - 0.5),
          reason: '$size: the banner starts below the grid',
        );
        expect(
          banner.bottom,
          lessThanOrEqualTo(bar.top + 0.5),
          reason: '$size: the banner ends above the theme bar',
        );
        expect(banner.overlaps(grid), isFalse, reason: '$size');
        expect(banner.overlaps(bar), isFalse, reason: '$size');
      }
    });

    testWidgets('ALB-T1-14 the wall achieves the layout optimum at '
        'every §4 surface', (tester) async {
      // The proposed 48dp floor (ALB-T1-14) is
      // SETTLED as no floor: item 11 of the 1b
      // answer set sets no numeric floor, so the
      // case asserts no floor — at several §4
      // surfaces the geometry cannot reach 48dp
      // anyway (at 375x667 the chrome leaves the
      // grid 343x420 measured on the real wall —
      // the round-3 summary's "343x324" was a
      // stale figure, corrected at review round
      // 3, item 17; the full measured table
      // stands in
      // gallery_wall_real_render_test.dart).
      // What the layout MUST do everywhere is
      // achieve the optimum: the measured
      // smallest tile equals the independent
      // Pareto search's best for the wall's own
      // area. The measured values are recorded
      // with the round's report.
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
        final optimum = paretoOptimumMinShort([
          for (var i = 0; i < 25; i++) 1.0,
        ], grid.size);
        expect(
          minShort,
          closeTo(optimum, 0.75),
          reason: '$size: measured $minShort, optimum $optimum',
        );
      }
    });

    testWidgets('ALB-T1-19 large text (200%) lays out clean on '
        'every §4 surface, WITH the lock banner standing', (tester) async {
      // All eleven §4 surfaces (review round 2,
      // item 10: the first draft ran four), and
      // WITH the banner (review round 3, item 9:
      // the round-3 draft ran 200% on the
      // no-locked wall, so the banner never stood
      // beside the large text — and at 740x360
      // the chrome in fact ate the whole height
      // and no tile stood at all; the wall now
      // caps its own text growth, see
      // wallTextScaleCap). The real-aspect half of
      // this case — the same surfaces hung with
      // the shipped paintings' true shapes, at
      // 200% with the banner — stands in
      // gallery_wall_real_render_test.dart.
      final locked = _fullWall(
        animals: [
          for (var pos = 1; pos <= 25; pos++)
            _card('animals', pos, masterpiece: pos == 24, locked: pos > 2),
        ],
      );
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
        await pumpAt(tester, size, textScale: 2, data: locked);
        expectCleanLayout(tester, size);
      }
    });
  });

  group('the wall provider, real path', () {
    testWidgets('T10 through the real provider: a locked painting '
        'with a part-played save is locked AND in progress; on the '
        'wall it carries NO disc and NO piece marker at rest '
        '(review items 9-10)', (tester) async {
      // All real-async work (temp dir, database)
      // runs inside runAsync: inside the fake-async
      // zone these calls deadlock — the first
      // draft of this case hung past two minutes on
      // Linux without ever reaching its asserts
      // (review round 2, item 9: its reported green
      // could not have come from a completed run).
      final dir = await tester.runAsync(
        () => Directory.systemTemp.createTemp('album1_t10'),
      );
      addTearDown(() => dir!.delete(recursive: true));
      final db = AppDatabase(NativeDatabase(File('${dir!.path}/p.sqlite')));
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
        'reviewed_by': 'reviewer',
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
        // The 19/25 gate as the ratio the config
        // carries (gateThreshold 0.75). The first
        // draft passed 19 — a count where a ratio
        // belongs; the gate throws on it, one more
        // sign that draft never ran to its asserts.
        threshold: 0.75,
      );
      final data = await tester.runAsync(() => provider.loadWall());
      final animals = data!.themes.singleWhere((t) => t.info.id == 'animals');
      final card = animals.cards[0];
      expect(card.asset.id, 'a1p1');
      expect(card.locked, isTrue);
      expect(card.inProgressPercent, isNotNull);
      expect(card.inProgressPercent, greaterThan(0));
      // On the wall the T10 cell reads locked and
      // speaks no percent — and at rest it carries
      // NEITHER the lock disc NOR the wooden piece
      // marker: the disc lives only inside a light
      // turn (§2.3) and the marker only on an OPEN
      // in-progress painting (§3, T10 row). The
      // first draft of this case demanded one of
      // each — the opposite of the contract, on a
      // case that in fact hung before asserting
      // anything (review round 2, item 9).
      await tester.pumpWidget(_themed(_wall(data)));
      await tester.pump(const Duration(milliseconds: 120));
      final tile = find.byKey(const ValueKey('wall-tile-a1p1'));
      expect(tile, findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.byType(ShelfLockDisc)),
        findsNothing,
      );
      expect(
        find.descendant(of: tile, matching: find.byIcon(Icons.extension)),
        findsNothing,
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

  group('the Home rotation (chat 27/12/2026)', () {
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
      'reviewed_by': 'reviewer',
      'reviewed_on': '2026-11-28',
    };

    Future<({AssetHomeProgressProvider provider, ProgressDao dao})>
    homeProviderFor(
      List<PuzzleAsset> assets, {
      required Set<String> granted,
      Random? random,
      Set<String> masterpieceIds = const {},
      bool Function()? rotationAdvance,
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final dao = ProgressDao(db);
      return (
        provider: AssetHomeProgressProvider(
          assetLoader: AssetLoader(
            loadString: (_) async => jsonEncode([
              for (final asset in assets)
                {
                  ...record(asset),
                  if (masterpieceIds.contains(asset.id)) 'masterpiece': true,
                },
            ]),
          ),
          progressDao: dao,
          entitlementService: FakeEntitlementService(granted),
          entitlementId: 'level1_pack',
          freeCount: 2,
          random: random ?? Random(7),
          rotationAdvance: rotationAdvance,
        ),
        dao: dao,
      );
    }

    // The rotation's law CHANGED on 29/12/2026
    // (issue #2 comment 8166379728, item 1): the
    // pools are two FIXED lists now — no sampling,
    // no free window, no solved-Masterpiece branch.
    // The three cases below pin the new law where
    // the old ones pinned the pools of 27/12/2026;
    // the classification doc carries the change.
    test('ALB-T1-20 the un-bought rotation is the fixed list of two, in '
        'the list\'s order: landmarks_1_02, landscapes_1_02', () async {
      final assets = [
        homeAsset('landmarks_1_01', 'landmarks', 1),
        homeAsset('landmarks_1_02', 'landmarks', 1),
        homeAsset('landscapes_1_01', 'landscapes', 1),
        homeAsset('landscapes_1_02', 'landscapes', 1),
        // Decoys the old law would have dealt:
        // free paintings of other themes, a later
        // level, a Masterpiece. None may stand.
        homeAsset('a1p1', 'animals', 1),
        homeAsset('a1p2', 'animals', 1),
        homeAsset('landmarks_2_01', 'landmarks', 2),
      ];
      final (:provider, dao: _) = await homeProviderFor(
        assets,
        granted: const {},
        random: _FixedRandom(),
        masterpieceIds: const {'landmarks_2_01'},
      );
      final data = await provider.loadHome();
      expect(data.paintings.map((view) => view.asset.id).toList(), [
        'landmarks_1_02',
        'landscapes_1_02',
      ]);
      // Numbered WITHIN the theme (the ruling,
      // 27/12/2026): each is its theme's No. 2.
      expect(data.paintings.map((view) => view.number).toList(), [2, 2]);
    });

    test('ALB-T1-20 the bought rotation is the fixed list of ten, in the '
        'list\'s order, numbered within their themes', () async {
      // The catalog the lists name: every theme's
      // Level 1 filled to position 23, animals
      // under their a1p ids.
      String idFor(String theme, int position) => theme == 'animals'
          ? 'a1p$position'
          : '${theme}_1_${position.toString().padLeft(2, '0')}';
      final assets = [
        for (final theme in [
          'animals',
          'landscapes',
          'space',
          'maps',
          'landmarks',
        ])
          for (var position = 1; position <= 23; position++)
            homeAsset(idFor(theme, position), theme, 1),
      ];
      final (:provider, dao: _) = await homeProviderFor(
        assets,
        granted: const {'level1_pack'},
        random: _FixedRandom(),
      );
      final data = await provider.loadHome();
      expect(data.paintings.map((view) => view.asset.id).toList(), [
        'landscapes_1_19',
        'a1p5',
        'landmarks_1_19',
        'maps_1_21',
        'space_1_12',
        'landscapes_1_21',
        'a1p13',
        'landmarks_1_02',
        'maps_1_16',
        'space_1_23',
      ]);
      expect(data.paintings.map((view) => view.number).toList(), [
        19,
        5,
        19,
        21,
        12,
        21,
        13,
        2,
        16,
        23,
      ]);
    });

    test('no Masterpiece ever stands on Home — solved or not, '
        'the fixed lists hold none (item 1: the old '
        'solved-Masterpiece branch is gone)', () async {
      String idFor(String theme, int position) => theme == 'animals'
          ? 'a1p$position'
          : '${theme}_1_${position.toString().padLeft(2, '0')}';
      final assets = [
        for (final theme in [
          'animals',
          'landscapes',
          'space',
          'maps',
          'landmarks',
        ])
          for (var position = 1; position <= 24; position++)
            homeAsset(idFor(theme, position), theme, 1),
      ];
      final (:provider, :dao) = await homeProviderFor(
        assets,
        granted: const {'level1_pack'},
        random: _FixedRandom(),
        masterpieceIds: const {
          'a1p24',
          'landscapes_1_24',
          'space_1_24',
          'maps_1_24',
          'landmarks_1_24',
        },
      );
      // Solve every Masterpiece: under the old law
      // a solved one could be dealt onto Home; the
      // fixed lists cannot deal one at all.
      for (final id in [
        'a1p24',
        'landscapes_1_24',
        'space_1_24',
        'maps_1_24',
        'landmarks_1_24',
      ]) {
        await dao.markSolved(
          id,
          ProgressModes.jigsaw,
          solvedAt: DateTime(2026, 12, 29, 9),
        );
      }
      final data = await provider.loadHome();
      expect(data.paintings, hasLength(10));
      for (final view in data.paintings) {
        expect(view.asset.masterpiece, isFalse, reason: view.asset.id);
      }
    });

    test('each open stands the NEXT painting of the fixed list: '
        'the rotation remembers the last one SHOWN (review round '
        '2, item 19; the write path corrected by verdict '
        '8151160070; the list itself fixed by 8166379728 item 1)', () async {
      // The un-bought list has two paintings; with
      // the fixed Random the first open ever deals
      // the list's head, and every later open must
      // stand the painting AFTER the remembered
      // one, wrapping at the list's end.
      final assets = [
        homeAsset('landmarks_1_01', 'landmarks', 1),
        homeAsset('landmarks_1_02', 'landmarks', 1),
        homeAsset('landscapes_1_01', 'landscapes', 1),
        homeAsset('landscapes_1_02', 'landscapes', 1),
      ];
      final (:provider, :dao) = await homeProviderFor(
        assets,
        granted: const {},
        random: _FixedRandom(),
      );
      final first = await provider.loadHome();
      expect(first.paintings.map((view) => view.asset.id).toList(), [
        'landmarks_1_02',
        'landscapes_1_02',
      ]);
      final firstId = first.paintings.first.asset.id;
      // The load ALONE remembers nothing: loadHome
      // also runs on opens where a game in
      // progress stands and the rotation is never
      // seen, and the pool builder used to write
      // the memory on every load — an unseen
      // painting could then push the last SEEN one
      // back to the front (verdict 8151160070).
      expect(
        await dao.getSetting(
          AssetHomeProgressProvider.lastRotationPaintingSettingKey,
        ),
        isNull,
        reason: 'a load that shows nothing remembers nothing',
      );
      // The shell notes the painting that actually
      // STANDS (HomeScreen reports it through
      // onRotationPaintingShown) — that note is
      // the write.
      await provider.noteRotationPaintingShown(firstId);
      expect(
        await dao.getSetting(
          AssetHomeProgressProvider.lastRotationPaintingSettingKey,
        ),
        firstId,
        reason: 'the open is remembered',
      );
      final second = await provider.loadHome();
      expect(
        second.paintings.map((view) => view.asset.id).toList(),
        ['landscapes_1_02', 'landmarks_1_02'],
        reason:
            'the next open stands the NEXT painting first, '
            'and the remembered one stays in the rotation behind it',
      );
      // And the cycle wraps: after the list's last
      // painting, the head stands again.
      await provider.noteRotationPaintingShown('landscapes_1_02');
      final third = await provider.loadHome();
      expect(third.paintings.first.asset.id, 'landmarks_1_02');
    });

    test('F8 (verdict 8175943450): a load that is NOT a fresh open '
        'stands the remembered painting again — the rotation '
        'advances per APP OPEN (the contract), not per return to '
        'Home', () async {
      final assets = [
        homeAsset('landmarks_1_01', 'landmarks', 1),
        homeAsset('landmarks_1_02', 'landmarks', 1),
        homeAsset('landscapes_1_01', 'landscapes', 1),
        homeAsset('landscapes_1_02', 'landscapes', 1),
      ];
      var advance = true;
      final (:provider, :dao) = await homeProviderFor(
        assets,
        granted: const {},
        random: _FixedRandom(),
        rotationAdvance: () => advance,
      );
      // The first open stands the list's head and
      // is noted as shown.
      final first = await provider.loadHome();
      expect(first.paintings.first.asset.id, 'landmarks_1_02');
      await provider.noteRotationPaintingShown('landmarks_1_02');
      // A return to Home within the same open:
      // the shell reports no advance, and the
      // SAME painting stands.
      advance = false;
      final back = await provider.loadHome();
      expect(
        back.paintings.first.asset.id,
        'landmarks_1_02',
        reason:
            'coming back to Home inside one app open must not '
            'deal the next painting — the advance belongs to '
            'the open alone',
      );
      // A fresh open advances again.
      advance = true;
      final reopened = await provider.loadHome();
      expect(reopened.paintings.first.asset.id, 'landscapes_1_02');
    });

    testWidgets('Swap painting walks the rotation, wraps back to '
        'the first painting, and tapping the painting opens it '
        '(review round 2, item 21)', (tester) async {
      final paintings = [
        for (var i = 1; i <= 3; i++)
          HomePaintingView(
            asset: homeAsset('a1p$i', 'animals', 1),
            themeName: 'Animals',
            number: i,
          ),
      ];
      PuzzleAsset? opened;
      final notedShown = <String>[];
      final provider = _FakeHomeProvider(
        HomeData(restoredCount: 3, totalCount: 125, paintings: paintings),
      );
      await tester.pumpWidget(
        _themed(
          HomeScreen(
            homeProvider: provider,
            continueProvider: null,
            onContinueSelected: (_) {},
            onOpenWall: () {},
            onPaintingSelected: (asset) => opened = asset,
            onRotationPaintingShown: notedShown.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Title a1p1'), findsOneWidget);
      // The painting standing at the open is noted
      // as seen in its own right (verdict
      // 8151160070: the memory is written for a
      // painting that STANDS, reported by the
      // screen — the pool builder no longer writes
      // it unseen).
      expect(notedShown, ['a1p1']);
      await tester.tap(find.text('Swap painting'));
      await tester.pumpAndSettle();
      expect(find.text('Title a1p2'), findsOneWidget);
      expect(find.text('ANIMALS · NO. 2'), findsOneWidget);
      // The painting Swapped TO is noted as the
      // last one seen (review round 3, item 5):
      // the next open must not stand it first.
      expect(notedShown, ['a1p1', 'a1p2']);
      await tester.tap(find.text('Title a1p2'));
      // Item 5 of 8166379728: the tap flies the
      // last piece home first (0.94s of travel,
      // the game opens 0.3s after the fit) — the
      // open lands after the flight's 1.24s, not
      // on the tap itself.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();
      expect(opened?.id, 'a1p2');
      expect(notedShown.last, 'a1p2');
      // F3 completed (verdict 8182449134): the
      // landed piece stands in the hole until
      // the opened game has covered Home, and
      // the Swap chip waits a flight out — so
      // the walk waits the step-away out too.
      // Verdict 8187709150: the step-away now
      // OBSERVES the cover instead of counting
      // 300ms from the open, and this harness
      // pushes no route, so here the piece steps
      // away on the cover-wait's fallback (5s
      // from the open). The walk waits that out.
      // Declared here as this round's downstream
      // timing adaptation, like item 5's
      // adaptations before it.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      // Two more swaps walk past the third painting
      // and wrap back to the first (item 21: the
      // cycle closes).
      await tester.tap(find.text('Swap painting'));
      await tester.pumpAndSettle();
      expect(find.text('Title a1p3'), findsOneWidget);
      await tester.tap(find.text('Swap painting'));
      await tester.pumpAndSettle();
      expect(find.text('Title a1p1'), findsOneWidget);
    });
  });
}

/// A Random whose every draw is the same, so two
/// shuffles of the same list land identically —
/// the deterministic stage for the rotation-memory
/// case (item 19): any repeat across two opens is
/// then the code's doing, never chance.
class _FixedRandom implements Random {
  @override
  int nextInt(int max) => 0;

  @override
  double nextDouble() => 0.5;

  @override
  bool nextBool() => true;
}
