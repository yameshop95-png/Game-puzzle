// UI5-T1-25..30 — contract harness/contracts/UI-5.md
// §4.2 (layout matrix, landscape two columns +
// max-width 640, catalog totals, one-dimension
// decode, lazy building, the three NEW shelf
// goldens of §5.1).
//
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process). On the test branch
// every case is RED through missing behaviour, never
// through a compile error — the stub surfaces pinned
// by the contract are already in place:
// `shelfDecodeWidth(...)` returns a flat 600 and
// `shelfTextScaleRatio(...)` returns 1.0
// (lib/features/theme_select/shelf_layout.dart),
// `shelfLockVeilAlpha` is the production 0.75, and
// ThemeSelectScreen accepts (but does not read) the
// drawer parameters `puzzleProvider`,
// `onPuzzleSelected`, `suggestedProvider`,
// `onSuggestedSelected`, `openThemeId` and
// `onOpenThemeChanged`. On this branch the shelf has
// no masthead, no triptych, no drawer, no landscape
// two-column form and no 640dp cap, so:
//  * the surface matrix finds no open drawer;
//  * the landscape case finds the Desk stacked
//    above the folios in one scrolling list, and
//    the tablet case finds uncapped full-width
//    content;
//  * the catalog-totals case finds no archive line;
//  * the decode unit half reads the flat-600 stub
//    against the pinned 495, and the widget half
//    finds only the old Continue image (flat 600,
//    no triptych / drawer images at all);
//  * the lazy case can never open the last drawer,
//    so its tiles never appear (the initial image
//    count half is green-by-mechanism on this
//    branch: the old ListView.separated is itself a
//    lazy builder and the old theme cards carry no
//    images — the case still fails overall on the
//    drawer half);
//  * the golden cases capture a shelf whose drawer
//    cannot open, AND their target PNGs do not
//    exist on this branch at all (the main room
//    generates them later from the proto-feat):
//    matchesGoldenFile against a missing file is
//    red too — both red forms are accepted for this
//    round and stated here, per the contract.
// The Generator must not edit, skip, or loosen
// these tests.
//
// Image fixture pattern (per the task brief): the
// current shelf surfaces decode
// `AssetImage('content/<thumbPath>')` (the
// _ContinueCard expression, and the extracted
// tile's `imageFor` default), and both carry an
// errorBuilder, so a thumb path can never explode
// the fixture. The fixtures below therefore state
// REAL assets rebuilt from the shipped manifest
// with their REAL thumb paths
// (`packs/<theme>/<level>/<id>/thumb.webp`, the
// asset_loader derivation — those files exist
// under content/packs/), exactly as the existing
// shelf goldens build their Continue fixture from
// a manifest record. Golden and decode cases wait
// for the re-decode the contract §0.5.8 pins:
// precacheImage inside tester.runAsync, then pump,
// before asserting or capturing.
//
// Hygiene (house rules): every view change
// (physicalSize / devicePixelRatio) registers its
// reset with addTearDown; text scale is applied
// per pump through a MediaQuery override (the
// ui1_overflow / text_scale precedent), never
// through global state.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/shelf_layout.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

/// A real asset rebuilt from the shipped manifest
/// (the shelf_continue precedent), with the REAL
/// thumb path the loader derives for it
/// (`packs/<theme>/<level>/<id>/thumb.webp`).
PuzzleAsset _realAsset(String imageId) {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == imageId) {
      final text = record['text'] as Map<String, dynamic>;
      final theme = record['theme'] as String;
      final level = record['level'] as int;
      final year = record['creation_year'];
      return PuzzleAsset(
        id: imageId,
        theme: theme,
        level: level,
        title: record['title'] as String,
        textEn: text['en'] as String,
        textEnWord: text['en_word'] as String?,
        playPath: 'packs/$theme/$level/$imageId/play.webp',
        thumbPath: 'packs/$theme/$level/$imageId/thumb.webp',
        creator: (record['creator'] as Map<String, dynamic>)['name'] as String,
        institution: 'the_met',
        masterpiece: record['masterpiece'] == true,
        creationYearText: year == null ? '' : '$year',
      );
    }
  }
  throw StateError('$imageId not found in the manifest');
}

/// The first level-1 records of each theme, in
/// manifest order (stated, never derived from
/// order assumptions in the assertions).
const _firstIds = <String, List<String>>{
  'animals': ['a1p1', 'a1p2', 'a1p3', 'a1p4', 'a1p5', 'a1p6'],
  'landscapes': [
    'landscapes_1_01',
    'landscapes_1_02',
    'landscapes_1_03',
    'landscapes_1_04',
    'landscapes_1_05',
    'landscapes_1_06',
  ],
  'space': [
    'space_1_01',
    'space_1_02',
    'space_1_03',
    'space_1_04',
    'space_1_05',
    'space_1_06',
  ],
  'maps': [
    'maps_1_01',
    'maps_1_02',
    'maps_1_03',
    'maps_1_04',
    'maps_1_05',
    'maps_1_06',
  ],
  'landmarks': [
    'landmarks_1_01',
    'landmarks_1_02',
    'landmarks_1_03',
    'landmarks_1_04',
    'landmarks_1_05',
    'landmarks_1_06',
  ],
};

class _FakeThemeProvider implements ThemeProgressProvider {
  _FakeThemeProvider(this.themes);

  final List<ThemeViewModel> themes;

  @override
  Future<List<ThemeViewModel>> loadThemes() async => themes;
}

class _FakeContinueProvider implements ContinueProgressProvider {
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

/// Drawer tiles for any theme: its first six
/// level-1 records, the first two free (the
/// fixture freeCount), the rest locked by the
/// purchase predicate.
class _FakePuzzleProvider implements PuzzleProgressProvider {
  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async {
    final ids = _firstIds[themeId] ?? const <String>[];
    return [
      for (var i = 0; i < ids.length; i++)
        PuzzleCardViewModel(
          asset: _realAsset(ids[i]),
          position: i + 1,
          solved: false,
          locked: i >= 2,
        ),
    ];
  }
}

ThemeViewModel _theme(
  String id,
  String name, {
  int solved = 0,
  int? puzzles,
  int coverCount = 3,
}) {
  final ids = _firstIds[id] ?? const <String>[];
  return ThemeViewModel(
    themeId: id,
    displayName: name,
    puzzleCount: puzzles ?? 25,
    solvedCount: solved,
    nextLevelLocked: true,
    coverPrints: [
      for (var i = 0; i < coverCount && i < ids.length; i++)
        ThemeCoverPrint(
          imageId: ids[i],
          thumbPath: _realAsset(ids[i]).thumbPath,
          locked: i == 2,
        ),
    ],
    masterpieceTitle: id == 'animals' ? _realAsset('a1p24').title : null,
  );
}

List<ThemeViewModel> _catalog({int animalsSolved = 0}) => [
  _theme('animals', 'Animals', solved: animalsSolved),
  _theme('landscapes', 'Landscapes'),
  _theme('space', 'Space'),
  _theme('maps', 'Maps'),
  _theme('landmarks', 'Landmarks'),
];

ContinueCardViewModel _continueCard() {
  final asset = _realAsset('a1p1');
  return ContinueCardViewModel(
    imageId: asset.id,
    title: asset.title,
    themeId: 'animals',
    themeName: 'Animals',
    gridSize: 3,
    percent: 22,
    thumbPath: asset.thumbPath,
    creatorName: asset.creator,
    creationYearText: asset.creationYearText,
  );
}

String get _deskLabel => 'Continue, ${_realAsset('a1p1').title}, 22 percent';

void _useSurface(WidgetTester tester, Size logical, {double dpr = 1.0}) {
  tester.view.physicalSize = Size(logical.width * dpr, logical.height * dpr);
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Pumps the full shelf: Desk present (a fake
/// Continue provider with a card), drawer wiring
/// present, optionally with [openThemeId]'s drawer
/// starting open (the §2.7 initialisation — it
/// fires no callback). A fresh UniqueKey forces a
/// cold state per pump (the shelf_continue
/// lesson (c)).
Future<void> _pumpShelf(
  WidgetTester tester, {
  List<ThemeViewModel>? themes,
  bool dark = false,
  double textScale = 1.0,
  String? openThemeId,
}) async {
  final screen = ThemeSelectScreen(
    key: UniqueKey(),
    provider: _FakeThemeProvider(themes ?? _catalog()),
    onThemeSelected: (_) {},
    continueProvider: _FakeContinueProvider(_continueCard()),
    onContinueSelected: (_) {},
    puzzleProvider: _FakePuzzleProvider(),
    onPuzzleSelected: (_) {},
    openThemeId: openThemeId,
    onOpenThemeChanged: (_) {},
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: screen,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Waits for the images' re-decode (contract
/// §0.5.8 (iii)): precache every built Image's
/// provider on the real event loop, then pump.
Future<void> _waitForImages(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pump();
  final context = tester.element(find.byType(ThemeSelectScreen));
  final providers = <ImageProvider>[
    for (final e in find.byType(Image).evaluate()) (e.widget as Image).image,
  ];
  await tester.runAsync(() async {
    for (final provider in providers) {
      await precacheImage(provider, context);
    }
  });
  await tester.pump();
  // Advance past MaterialApp's AnimatedTheme
  // (kThemeAnimationDuration, 200 ms) so a dark
  // shot is fully dark (the UI4-T1-12 pattern).
  await tester.pump(const Duration(milliseconds: 300));
}

bool? _expandedOf(WidgetTester tester, String label) {
  final node = tester.getSemantics(find.bySemanticsLabel(label));
  return node.getSemanticsData().flagsCollection.isExpanded.toBoolOrNull();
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

  testWidgets('UI5-T1-25 surface matrix: no overflow, tap targets hold, at '
      '384x856 / 856x384 / 800x1280 / 1280x800 x text {1.0, 2.0} x '
      '{light, dark}', (tester) async {
    // The full cross product on the two phone
    // surfaces; the tablet surfaces run light at
    // both scales and dark at 1.0 (contract §4.2).
    final combos = <(Size, double, bool)>[
      for (final size in [const Size(384, 856), const Size(856, 384)])
        for (final scale in [1.0, 2.0])
          for (final dark in [false, true]) (size, scale, dark),
      for (final size in [const Size(800, 1280), const Size(1280, 800)]) ...[
        (size, 1.0, false),
        (size, 2.0, false),
        (size, 1.0, true),
      ],
    ];
    for (final (size, scale, dark) in combos) {
      _useSurface(tester, size);
      await _pumpShelf(
        tester,
        dark: dark,
        textScale: scale,
        openThemeId: 'animals',
      );
      final handle = tester.ensureSemantics();
      final where =
          '${size.width}x${size.height} text $scale '
          '${dark ? 'dark' : 'light'}';
      expect(
        tester.takeException(),
        isNull,
        reason: 'no overflow / layout exception at $where',
      );
      // The fixture's promise: the Desk is present
      // and the Animals drawer is open.
      expect(
        find.bySemanticsLabel(_deskLabel),
        findsOneWidget,
        reason: 'the Desk is present at $where',
      );
      expect(
        _expandedOf(tester, 'Animals theme, locked'),
        isTrue,
        reason: 'the Animals drawer is open at $where',
      );
      // Every folio head + the Desk button meet
      // the Android tap-target guideline.
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
      // Unmount before the next combination (a
      // same-type repump would keep state).
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    }
  });

  testWidgets(
    'UI5-T1-26 landscape two columns + condition edge + max-width 640',
    (tester) async {
      // (i) 856x384 meets completionUsesTwoColumns
      // (width > height, height < 480): the Desk
      // sits in the fixed left column, the folios
      // in the independently scrolling right one.
      _useSurface(tester, const Size(856, 384));
      await _pumpShelf(tester);
      final desk = find.bySemanticsLabel(_deskLabel);
      final folio = find.bySemanticsLabel('Animals theme, locked');
      expect(desk, findsOneWidget);
      expect(folio, findsOneWidget);
      final deskRect = tester.getRect(desk);
      final folioRect = tester.getRect(folio);
      expect(
        deskRect.right,
        lessThanOrEqualTo(folioRect.left + 1),
        reason: 'the Desk is LEFT of the folio column, not above it',
      );
      // Dragging the right column scrolls it alone:
      // the Desk's rect does not move (±0.5 dp).
      // The right column's position is captured
      // first so the drag is proven to scroll —
      // otherwise the Desk check below is vacuous.
      final rightPosition = tester
          .state<ScrollableState>(
            find
                .ancestor(of: folio, matching: find.byType(Scrollable))
                .first,
          )
          .position;
      final pixelsBefore = rightPosition.pixels;
      await tester.drag(folio, const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(
        rightPosition.pixels,
        greaterThan(pixelsBefore + 50),
        reason: 'the right folio column really scrolled under the drag',
      );
      final deskAfter = tester.getRect(desk);
      expect((deskAfter.left - deskRect.left).abs(), lessThanOrEqualTo(0.5));
      expect((deskAfter.top - deskRect.top).abs(), lessThanOrEqualTo(0.5));
      expect((deskAfter.width - deskRect.width).abs(), lessThanOrEqualTo(0.5));
      expect(
        (deskAfter.height - deskRect.height).abs(),
        lessThanOrEqualTo(0.5),
      );

      // (ii) 800x480: height < 480 is FALSE at
      // exactly 480, so the shelf stays one column
      // (a `<= 480` mutant goes two-column here).
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      _useSurface(tester, const Size(800, 480));
      await _pumpShelf(tester);
      final desk2 = tester.getRect(find.bySemanticsLabel(_deskLabel));
      final folio2 = tester.getRect(
        find.bySemanticsLabel('Animals theme, locked'),
      );
      expect(
        desk2.bottom,
        lessThanOrEqualTo(folio2.top + 1),
        reason: 'one column at 800x480: the Desk stacks above the folios',
      );

      // (iii) 1180x834 (tablet landscape): one
      // column again, content capped at 640 dp and
      // centred (±1 dp).
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      _useSurface(tester, const Size(1180, 834));
      await _pumpShelf(tester);
      final folio3 = tester.getRect(
        find.bySemanticsLabel('Animals theme, locked'),
      );
      final desk3 = tester.getRect(find.bySemanticsLabel(_deskLabel));
      expect(
        desk3.bottom,
        lessThanOrEqualTo(folio3.top + 1),
        reason: 'one column at 1180x834: the Desk stacks above the folios',
      );
      expect(
        folio3.width,
        lessThanOrEqualTo(641),
        reason: 'content width is capped at 640 dp',
      );
      final leftMargin = folio3.left;
      final rightMargin = 1180 - folio3.right;
      expect(
        (leftMargin - rightMargin).abs(),
        lessThanOrEqualTo(1),
        reason: 'the capped content column is centred',
      );
    },
  );

  testWidgets('UI5-T1-27 totals come from the catalog: a 3 + 2 fixture reads '
      '5, and the 2-record theme shows a 2-cell triptych', (tester) async {
    _useSurface(tester, const Size(390, 844));
    await _pumpShelf(
      tester,
      themes: [
        _theme('animals', 'Animals', solved: 1, puzzles: 3),
        _theme(
          'landscapes',
          'Landscapes',
          solved: 1,
          puzzles: 2,
          coverCount: 2,
        ),
      ],
    );
    // Masthead archive line (display text C1 and
    // its semantics node §0.3.4): solved is the
    // fixture sum (1 + 1), total is 3 + 2 — a
    // hardcoded 125 / 25 anywhere fails here.
    expect(
      find.text('Collection Archive · 2 of 5 Prints Restored'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Collection archive, 2 of 5 prints restored'),
      findsOneWidget,
    );
    // The folios' D4 numbers read the fixture
    // counts, not the standard 25.
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);
    // The triptych is divided by the prints the
    // theme actually has: 3 cells for Animals,
    // only 2 for Landscapes.
    expect(
      find
          .descendant(
            of: find.bySemanticsLabel('Animals theme, 1 solved, locked'),
            matching: find.byType(Image),
          )
          .evaluate()
          .length,
      3,
      reason: 'the 3-record theme shows 3 cover prints',
    );
    expect(
      find
          .descendant(
            of: find.bySemanticsLabel('Landscapes theme, 1 solved, locked'),
            matching: find.byType(Image),
          )
          .evaluate()
          .length,
      2,
      reason: 'the 2-record theme shows only 2 cover prints',
    );
  });

  testWidgets('UI5-T1-28 one-dimension decode: shelfDecodeWidth formula and '
      'every shelf / drawer Image is a width-only ResizeImage at the '
      'formula width', (tester) async {
    // Unit half — the pinned check of §2.6: cell
    // 123x132, aspect 4/3, dpr 2.81 -> 495 (the
    // flat-600 stub fails exactly here).
    expect(
      shelfDecodeWidth(
        cellWidth: 123,
        cellHeight: 132,
        imageAspect: 4 / 3,
        devicePixelRatio: 2.81,
      ),
      495,
      reason: 'ceil(max(123, 132 * 4/3) * 2.81) = ceil(494.56) = 495',
    );
    // A large cell clamps to the 600 source cap.
    expect(
      shelfDecodeWidth(
        cellWidth: 1000,
        cellHeight: 1000,
        imageAspect: 1,
        devicePixelRatio: 2,
      ),
      600,
    );
    // Small cells follow the formula, floored
    // at 1.
    expect(
      shelfDecodeWidth(
        cellWidth: 50,
        cellHeight: 20,
        imageAspect: 2,
        devicePixelRatio: 1.5,
      ),
      75,
      reason: 'max(50, 20 * 2) * 1.5 = 75',
    );
    expect(
      shelfDecodeWidth(
        cellWidth: 0.2,
        cellHeight: 0.2,
        imageAspect: 0.5,
        devicePixelRatio: 1,
      ),
      1,
      reason: 'ceil(max(0.2, 0.1) * 1) = 1',
    );
    expect(
      shelfDecodeWidth(
        cellWidth: 0,
        cellHeight: 0,
        imageAspect: 0.5,
        devicePixelRatio: 1,
      ),
      1,
      reason: 'ceil(0) = 0 -> the floor is 1, never 0',
    );

    // Widget half — fixture with known aspects:
    // the aspects are read back from the decoded
    // images themselves (the §0.5.8 source), the
    // expected width is recomputed from the
    // contract formula HERE, not by calling the
    // function under test.
    _useSurface(tester, const Size(390, 844), dpr: 2.0);
    await _pumpShelf(tester, openThemeId: 'animals');
    await _waitForImages(tester);
    final images = find.byType(Image).evaluate().toList();
    expect(
      images.length,
      greaterThanOrEqualTo(6),
      reason:
          'the Desk image, the triptych prints and the open '
          'drawer tiles are all built',
    );
    const dpr = 2.0;
    for (final element in images) {
      final widget = element.widget as Image;
      final provider = widget.image;
      expect(
        provider,
        isA<ResizeImage>(),
        reason: 'every shelf image decodes through ResizeImage (Q7.1)',
      );
      final resize = provider as ResizeImage;
      expect(resize.width, isNotNull);
      expect(
        resize.height,
        isNull,
        reason: 'ONE decode dimension only — never width + height',
      );
      expect(resize.width, lessThanOrEqualTo(600));
      // The cell is the image's own rendered box;
      // its aspect comes from the decoded image.
      final size = tester.getSize(find.byWidget(widget));
      double? aspect;
      await tester.runAsync(() async {
        final completer = Completer<ImageInfo>();
        // The SOURCE aspect (§0.5.8): resolve the
        // un-resized provider the ResizeImage wraps —
        // the resized decode rounds its derived
        // height and could shift the width by 1.
        final stream = resize.imageProvider.resolve(ImageConfiguration.empty);
        late ImageStreamListener listener;
        listener = ImageStreamListener(
          (info, _) {
            if (!completer.isCompleted) completer.complete(info);
          },
          onError: (error, _) {
            if (!completer.isCompleted) completer.completeError(error);
          },
        );
        stream.addListener(listener);
        final info = await completer.future;
        stream.removeListener(listener);
        aspect = info.image.width / info.image.height;
      });
      final expected = (math.max(size.width, size.height * aspect!) * dpr)
          .ceil()
          .clamp(1, 600);
      expect(
        resize.width,
        expected,
        reason:
            'width = ceil(max(cellW, cellH * aspect) * dpr), '
            'capped at 600, for cell $size at aspect $aspect',
      );
    }
  });

  testWidgets('UI5-T1-29 lazy building: off-frame folios are not built; the '
      'last drawer tiles appear only after scrolling to it and '
      'opening it', (tester) async {
    _useSurface(tester, const Size(384, 856));
    await _pumpShelf(tester, themes: _catalog());
    // Total shelf images if everything were
    // built: 1 Desk + 5 folios x 3 cover prints
    // = 16. Lazily, only the in-frame (plus
    // cache-extent) surfaces exist.
    final built = find.byType(Image).evaluate().length;
    expect(
      built,
      lessThan(16),
      reason: 'off-frame folios are not built yet ($built of 16 images built)',
    );
    final lastTitle = _realAsset('landmarks_1_01').title;
    expect(
      find.bySemanticsLabel('Puzzle 1, $lastTitle'),
      findsNothing,
      reason: 'the last drawer tiles do not exist before the drawer opens',
    );
    // Scroll the last folio into view and open
    // it: only now do its tiles appear.
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('Landmarks theme, locked'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Landmarks theme, locked'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Puzzle 1, $lastTitle'),
      findsOneWidget,
      reason: 'the last drawer tiles are built once it opens',
    );
  });

  // One case, three golden comparisons (contract
  // §5.1: every PNG is compared by exactly one case;
  // the §7 gate counts each UI5 ID once, so the
  // three states live in this single declaration —
  // each state is a fresh cold pump).
  testWidgets('UI5-T1-30 golden: drawer light, drawer dark, landscape',
      (tester) async {
    // (1) Light, 390x844, Animals drawer open.
    _useSurface(tester, const Size(390, 844));
    await _pumpShelf(
      tester,
      themes: _catalog(animalsSolved: 3),
      openThemeId: 'animals',
    );
    await _waitForImages(tester);
    expect(find.bySemanticsLabel(_deskLabel), findsOneWidget);
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/theme_select_drawer.png'),
      );
    }

    // (2) Dark, same state (the dark pump crosses
    // the AnimatedTheme window inside _waitForImages'
    // settle, per the UI-3.1 golden lesson).
    await _pumpShelf(
      tester,
      themes: _catalog(animalsSolved: 3),
      dark: true,
      openThemeId: 'animals',
    );
    await _waitForImages(tester);
    expect(find.bySemanticsLabel(_deskLabel), findsOneWidget);
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/theme_select_drawer_dark.png'),
      );
    }

    // (3) Landscape two columns, 856x384, Desk present.
    _useSurface(tester, const Size(856, 384));
    await _pumpShelf(tester, themes: _catalog(animalsSolved: 3));
    await _waitForImages(tester);
    expect(find.bySemanticsLabel(_deskLabel), findsOneWidget);
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/theme_select_landscape.png'),
      );
    }
  });
}
