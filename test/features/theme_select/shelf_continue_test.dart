// UI4-T1-01..12 — contract harness/contracts/UI-4.md
// §4 (the Shelf Continue card, the D4 progress step,
// the brightening route on puzzle select, the §5.1
// Continue goldens). UI4-T1-13 lives in
// test/data/solved_at_dao_test.dart.
//
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process). On the test branch
// every case is RED through missing behaviour, never
// through a compile error — the stub surfaces pinned
// by the contract are already in place:
// `computeContinueCard` / `ContinueProgressProvider`
// / `ContinueCardViewModel` (theme_progress.dart),
// the screen's optional continue parameters
// (theme_select_screen.dart), the MyApp
// `continueProvider` override (app.dart, by the
// themeProvider precedent), the two optional
// view-model fields + optional computePuzzleCards
// inputs (puzzle_progress.dart), `formatSolvedDate`
// (puzzle_progress.dart) and `ProgressDao.solvedAts`
// all exist with stub bodies that throw
// UnimplementedError or are not read yet. Known
// green-by-mechanism halves on this branch are
// named per case below (a stub that renders nothing
// cannot fail an absence assert); every case still
// fails overall on this branch. The Generator must
// not edit, skip, or loosen these tests.
//
// Lessons of the SAVE-1 stack, applied throughout:
//  (a) semantics COUNTS use the widget finder
//      `find.bySemanticsLabel` (it sees nodes the
//      assembled tree clips off-frame); the
//      assembled-tree finder is never used for a
//      count.
//  (b) a node is activated only when it lies in the
//      frame (the Continue card is the first Shelf
//      item; scrollUntilVisible precedes tile taps
//      that may start below the fold).
//  (c) app pumps wrap MyApp in a KeyedSubtree with
//      a UniqueKey, so each pump is a cold start —
//      the navigator stack of a previous part never
//      leaks into the next (the SAV1-T1-10 fix).
//  (d) databases are real files under the setUp
//      temp directory (S1-02 pattern); contract
//      §4's "in-memory" wording for UI4-T1-04 is
//      read through this house rule, as in the
//      SAVE-1 restore suite this file follows.
//  (e) every view/text-scale change registers its
//      reset with addTearDown.
//
// Contract §1.4 homework, run at main 34368dfc and
// recorded here as the contract requires:
//  * grep `saveInProgress|InProgressSave|initialSave`
//    over every file in harness/tests.lock matches
//    exactly two files — test/data/
//    in_progress_dao_test.dart and test/features/
//    jigsaw_play/jigsaw_restore_test.dart — and
//    NEITHER builds puzzle select, so the new
//    ", in progress, <percent> percent" label suffix
//    (§2.3) breaks no locked fixture.
//  * grep `implements` over the locked tests shows
//    PuzzleProgressProvider fakes in
//    puzzle_select_test.dart and
//    masterpiece_card_test.dart; the pinned design
//    adds NO method to that interface (tile data
//    arrives via optional computePuzzleCards inputs
//    and optional view-model fields), so those
//    fakes compile unchanged.
//  * §4 UI4-T1-06 originally said "the Key pinned
//    in §2", but §2 pinned no Key for the D4
//    fill/track. The PR #131 review closed the gap
//    in §4 itself: track is
//    ValueKey('theme-progress-track-<themeId>'),
//    fill is ValueKey('theme-progress-fill-<themeId>').
//    The case locates fill and track by those Keys
//    and does not constrain the widget type.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/play1_widget_helper.dart';

/// Whole-second fixture moments (drift stores
/// DateTime as epoch seconds, S1-02 §3), strictly
/// increasing: _t1 < _t2 < _t3.
final _t1 = DateTime.fromMillisecondsSinceEpoch(1764316800000);
final _t2 = DateTime.fromMillisecondsSinceEpoch(1764320400000);
final _t3 = DateTime.fromMillisecondsSinceEpoch(1764324000000);

PuzzleAsset _asset(String id, String theme, String title) => PuzzleAsset(
  id: id,
  theme: theme,
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/x/play.webp',
  thumbPath: 'packs/$id/thumb.webp',
  creator: 'A Painter',
  institution: 'the_met',
);

/// Builds a Board.toMap()-shaped placed map without
/// going through the engine (the in_progress_dao_test
/// precedent): {pieceId: [row, col]} stated literally.
Map<String, Object?> _placedMap(int gridSize, Map<int, List<int>> placed) => {
  'gridSize': gridSize,
  'placed': {for (final e in placed.entries) '${e.key}': e.value},
};

InProgressSave _save(
  String imageId,
  int gridSize,
  Map<int, List<int>> placed,
  DateTime updatedAt,
) => InProgressSave(
  imageId: imageId,
  gridSize: gridSize,
  placed: _placedMap(gridSize, placed),
  trayOrder: [for (var i = 0; i < gridSize * gridSize; i++) i],
  elapsedMs: 60000,
  updatedAt: updatedAt,
);

/// A manifest record with the full key set the
/// S1-01 parser requires (the puzzle_view_model_test
/// precedent); id/theme/level vary.
Map<String, dynamic> _record(String id, String theme, {int level = 1}) {
  return {
    'image_id': id,
    'theme': theme,
    'level': level,
    'title': 'Title $id',
    'creator': {'name': 'A Creator'},
    'creation_year': 1900,
    'source': {'institution': 'A Museum'},
    'rights': {'status': 'cc0'},
    'image': {'file': '$theme/$id.jpg'},
    'text': {'en': 'A sentence for $id.'},
    'reviewed_by': 'James',
    'reviewed_on': '2026-12-02',
  };
}

AssetLoader _loaderFor(List<Map<String, dynamic>> records) =>
    AssetLoader(loadString: (_) async => jsonEncode(records));

/// Reads one record of the shipped manifest by id
/// (the theme_invariance precedent): the fixture
/// states real titles, never manifest order.
PuzzleAsset _realAsset(String imageId) {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == imageId) {
      final text = record['text'] as Map<String, dynamic>;
      return PuzzleAsset(
        id: imageId,
        theme: record['theme'] as String,
        level: record['level'] as int,
        title: record['title'] as String,
        textEn: text['en'] as String,
        textEnWord: text['en_word'] as String?,
        playPath: 'packs/x/play.webp',
        thumbPath: 'packs/x/thumb.webp',
        creator: 'A Painter',
        institution: 'the_met',
      );
    }
  }
  throw StateError('$imageId not found in the manifest');
}

/// The two-puzzle manifest of the SAVE-1 restore
/// suite (a1p1 + a1p2 of the shipped content).
String _twoPuzzleManifest() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
  final picked = [
    for (final id in ['a1p1', 'a1p2'])
      records.firstWhere((r) => r['image_id'] == id),
  ];
  return jsonEncode(picked);
}

class _FakeThemeProvider implements ThemeProgressProvider {
  _FakeThemeProvider(this.themes);

  final List<ThemeViewModel> themes;

  @override
  Future<List<ThemeViewModel>> loadThemes() async => themes;
}

class _FakeContinueProvider implements ContinueProgressProvider {
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;
  int calls = 0;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async {
    calls++;
    return card;
  }
}

class _FakePuzzleProvider implements PuzzleProgressProvider {
  _FakePuzzleProvider(this.cards);

  final List<PuzzleCardViewModel> cards;

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => cards;
}

ThemeViewModel _theme(
  String id,
  String name, {
  int solved = 0,
  int puzzles = 25,
  bool locked = false,
}) => ThemeViewModel(
  themeId: id,
  displayName: name,
  puzzleCount: puzzles,
  solvedCount: solved,
  nextLevelLocked: locked,
);

List<ThemeViewModel> _catalog({int animalsSolved = 0}) => [
  _theme('animals', 'Animals', solved: animalsSolved),
  _theme('landscapes', 'Landscapes'),
  _theme('space', 'Space'),
  _theme('maps', 'Maps'),
  _theme('landmarks', 'Landmarks'),
];

ContinueCardViewModel _card({
  String imageId = 'animals_1_01',
  String title = 'Red Fox',
  String themeId = 'animals',
  String themeName = 'Animals',
  int gridSize = 3,
  int percent = 11,
}) => ContinueCardViewModel(
  imageId: imageId,
  title: title,
  themeId: themeId,
  themeName: themeName,
  gridSize: gridSize,
  percent: percent,
  thumbPath: 'packs/$imageId/thumb.webp',
);

/// Pumps the Shelf standalone with a fake Continue
/// provider (the production wiring shape: provider
/// always present, its answer decides the card).
/// A fresh UniqueKey on the screen forces a cold
/// state per pump (lesson (c)).
Future<void> _pumpShelf(
  WidgetTester tester, {
  ContinueCardViewModel? card,
  List<ThemeViewModel>? themes,
  void Function(String themeId)? onTheme,
  ValueChanged<ContinueCardViewModel>? onContinue,
  bool dark = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: ThemeSelectScreen(
        key: UniqueKey(),
        provider: _FakeThemeProvider(themes ?? _catalog()),
        onThemeSelected: onTheme ?? (_) {},
        continueProvider: _FakeContinueProvider(card),
        onContinueSelected: onContinue ?? (_) {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpPuzzles(
  WidgetTester tester,
  List<PuzzleCardViewModel> cards, {
  void Function(PuzzleAsset asset)? onSelected,
}) async {
  // UI-5 §1.5 group B (this pump is the §1.5-listed
  // :317 surface; §4.3 clause 3 allows editing this
  // file within that ceiling): the tiles now live
  // in the Animals drawer of the Shelf, opened over
  // the same tile grid. The theme fake mirrors the
  // card fixture's counts and leaves the folio's
  // optional masterpiece fields at their defaults.
  // The Shelf has no imageFor: tile images arrive
  // through the production path.
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: ThemeSelectScreen(
        provider: _FakeThemeProvider([
          _theme(
            'animals',
            'Animals',
            solved: cards.where((c) => c.solved).length,
            puzzles: cards.length,
          ),
        ]),
        onThemeSelected: (_) {},
        puzzleProvider: _FakePuzzleProvider(cards),
        onPuzzleSelected: onSelected ?? (_) {},
        openThemeId: 'animals',
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// drift answers from a background isolate; give the
/// real event loop a turn so pending DB work lands,
/// then settle (the SAVE-1 restore pattern).
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _useNarrowSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _loadFonts() async {
  Future<void> loadFamily(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final path in files) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }

  await loadFamily('Fraunces', const [
    'assets/fonts/Fraunces-400.ttf',
    'assets/fonts/Fraunces-600.ttf',
    'assets/fonts/Fraunces-900.ttf',
  ]);
  await loadFamily('Atkinson Hyperlegible', const [
    'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
    'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
  ]);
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
    dir = await Directory.systemTemp.createTemp('shelf_continue_test');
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

  setUpAll(_loadFonts);

  test('UI4-T1-01 continue target: the newest valid save wins; ties '
      'break on (imageId, gridSize) ascending', () {
    final a = _asset('animals_1_01', 'animals', 'Alpha');
    final b = _asset('animals_1_02', 'animals', 'Beta');
    final c = _asset('space_1_01', 'space', 'Gamma');
    final assets = [a, b, c];
    const accessible = {'animals_1_01', 'animals_1_02', 'space_1_01'};

    // The newest save (A, _t3) sits in the MIDDLE of
    // the list: allInProgress returns rows in no
    // promised order, so a first-wins or last-wins
    // pick both land on a different save and fail.
    // A's fixture carries a wrong-cell piece: piece 6
    // sits at (2,2) but its home is (1,2) — a percent
    // that counts placed pieces (3/16 = 18) instead
    // of home pieces (2/16 = 12) fails the percent
    // assert.
    final card = computeContinueCard(
      assets: assets,
      saves: [
        _save('animals_1_02', 3, {
          0: [0, 0],
          1: [1, 0],
        }, _t2),
        _save('animals_1_01', 4, {
          0: [0, 0],
          5: [1, 1],
          6: [2, 2],
        }, _t3),
        _save('space_1_01', 3, {
          0: [0, 0],
        }, _t1),
      ],
      accessibleIds: accessible,
    );
    expect(card, isNotNull);
    expect(card!.imageId, 'animals_1_01');
    expect(card.gridSize, 4);
    expect(card.percent, 12, reason: 'home pieces only, floor (SAVE-1 §2.6)');
    expect(card.title, 'Alpha');
    expect(card.themeId, 'animals');
    expect(card.themeName, 'Animals');
    expect(card.thumbPath, a.thumbPath);

    // Tie on updatedAt: (imageId, gridSize)
    // ascending decides — imageId first. Every tie
    // runs in BOTH list orders, so neither a
    // first-wins nor a last-wins pick (no real
    // tie-break) can pass. The imageId tie puts the
    // winner on the LARGER grid, so a key order
    // inverted to (gridSize, imageId) fails too.
    final imageTieSaves = [
      _save('animals_1_02', 3, {
        0: [0, 0],
      }, _t2),
      _save('animals_1_01', 4, {
        0: [0, 0],
      }, _t2),
    ];
    for (final saves in [imageTieSaves, imageTieSaves.reversed.toList()]) {
      final tieImage = computeContinueCard(
        assets: assets,
        saves: saves,
        accessibleIds: accessible,
      );
      expect(
        tieImage!.imageId,
        'animals_1_01',
        reason: 'imageId ascending decides before gridSize, any list order',
      );
      expect(tieImage.gridSize, 4);
    }

    // Same image, same moment, two grids: the
    // smaller grid wins the tie, in both list
    // orders.
    final gridTieSaves = [
      _save('animals_1_01', 4, {
        0: [0, 0],
      }, _t2),
      _save('animals_1_01', 3, {
        0: [0, 0],
      }, _t2),
    ];
    for (final saves in [gridTieSaves, gridTieSaves.reversed.toList()]) {
      final tieGrid = computeContinueCard(
        assets: assets,
        saves: saves,
        accessibleIds: accessible,
      );
      expect(
        tieGrid!.gridSize,
        3,
        reason: 'gridSize ascending, any list order',
      );
    }
  });

  test('UI4-T1-02 access filter: a newer save outside the accessible '
      'set never captures the card', () {
    final a = _asset('animals_1_01', 'animals', 'Alpha');
    final b = _asset('animals_1_02', 'animals', 'Beta');
    final c = _asset('space_1_01', 'space', 'Gamma');
    final assets = [a, b, c];

    // The newest save (C, _t3) is outside the
    // accessible set: the target falls back to the
    // newest save inside it (A, _t1). Dropping the
    // filter picks C and fails.
    final card = computeContinueCard(
      assets: assets,
      saves: [
        _save('space_1_01', 3, {
          0: [0, 0],
        }, _t3),
        _save('animals_1_01', 3, {
          0: [0, 0],
        }, _t1),
      ],
      accessibleIds: const {'animals_1_01', 'animals_1_02'},
    );
    expect(card!.imageId, 'animals_1_01');

    // A save for a puzzle that left the manifest is
    // skipped the same way (§2.1 filter (2)): the
    // ghost is the newest AND in the accessible set,
    // but has no asset.
    final ghost = computeContinueCard(
      assets: assets,
      saves: [
        _save('ghost_1_01', 3, {
          0: [0, 0],
        }, _t3),
        _save('animals_1_01', 3, {
          0: [0, 0],
        }, _t1),
      ],
      accessibleIds: const {'ghost_1_01', 'animals_1_01'},
    );
    expect(ghost!.imageId, 'animals_1_01');

    // Every save outside the set → no card (OP-3
    // (a) read through the filter).
    final none = computeContinueCard(
      assets: assets,
      saves: [
        _save('space_1_01', 3, {
          0: [0, 0],
        }, _t3),
      ],
      accessibleIds: const {'animals_1_01', 'animals_1_02'},
    );
    expect(none, isNull);
  });

  testWidgets('UI4-T1-03 both edges: no valid save → no card; one '
      'valid save → the card shows', (tester) async {
    // (a) Unit half: an empty save list yields null.
    expect(
      computeContinueCard(
        assets: [_asset('animals_1_01', 'animals', 'Alpha')],
        saves: const [],
        accessibleIds: const {'animals_1_01'},
      ),
      isNull,
    );

    // (a) Widget half: the provider answers null →
    // the Shelf is the five theme cards only.
    await _pumpShelf(tester, card: null);
    expect(
      find.bySemanticsLabel(RegExp(r'^Continue\b')),
      findsNothing,
      reason: 'no Continue card (nor a placeholder) without a target',
    );
    for (final name in [
      'Animals',
      'Landscapes',
      'Space',
      'Maps',
      'Landmarks',
    ]) {
      expect(find.bySemanticsLabel('$name theme'), findsOneWidget);
    }

    // (b) The reverse guard: exactly one valid,
    // accessible save → the card appears (an
    // over-eager hide fails here).
    await _pumpShelf(tester, card: _card());
    expect(
      find.bySemanticsLabel('Continue, Red Fox, 11 percent'),
      findsOneWidget,
    );
  });

  testWidgets('UI4-T1-04 one tap from the app root reaches the '
      'restored board — no mode select, no popup', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    // The save the tap must restore: piece 0 home,
    // piece 1 wrong at (1,0) (row != column), the
    // tray the full reverse permutation — its
    // visible sequence differs from a fresh deal, so
    // a "fresh board instead of restore" mutant is
    // observable (the SAV1-T1-02 fixture).
    final save = InProgressSave(
      imageId: 'a1p1',
      gridSize: 3,
      placed: _placedMap(3, {
        0: [0, 0],
        1: [1, 0],
      }),
      trayOrder: const [8, 7, 6, 5, 4, 3, 2, 1, 0],
      elapsedMs: 61000,
      updatedAt: _t1,
    );
    await dao.saveInProgress(save);
    final asset = _realAsset('a1p1');
    final card = ContinueCardViewModel(
      imageId: 'a1p1',
      title: asset.title,
      themeId: 'animals',
      themeName: 'Animals',
      gridSize: 3,
      percent: inProgressPercent(save.placed),
      thumbPath: asset.thumbPath,
    );
    // Cold start (lesson (c)): a fresh subtree key
    // unmounts any previous app, navigator included.
    await tester.pumpWidget(
      KeyedSubtree(
        key: UniqueKey(),
        child: MyApp(
          dao: dao,
          assetLoader: AssetLoader(
            loadString: (_) async => _twoPuzzleManifest(),
          ),
          entitlementService: FakeEntitlementService(const {}),
          continueProvider: _FakeContinueProvider(card),
        ),
      ),
    );
    await _pumpReal(tester);

    final label = 'Continue, ${asset.title}, 11 percent';
    expect(find.bySemanticsLabel(label), findsOneWidget);
    // The card is the FIRST item of the Shelf,
    // above every theme card (§2.1).
    expect(
      tester.getRect(find.bySemanticsLabel(label)).top,
      lessThan(
        tester.getRect(find.bySemanticsLabel('Animals theme, locked')).top,
      ),
      reason: 'the Continue card heads the Shelf list',
    );

    await tester.tap(find.bySemanticsLabel(label));
    await _pumpReal(tester);

    expect(
      find.byType(JigsawPlayScreen),
      findsOneWidget,
      reason: 'one tap opened the play screen directly',
    );
    expect(
      find.byType(ModeSelectScreen),
      findsNothing,
      reason: 'no mode select stop (rhythm 1, I4)',
    );
    expect(
      find.byType(ContinueGameDialog),
      findsNothing,
      reason: 'no second confirmation popup (I4)',
    );
    final paint = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('jigsaw-board-painter')),
    );
    final painter = paint.painter! as JigsawBoardPainter;
    expect(painter.board.placedCount, 2);
    expect(painter.board.isHome(0), isTrue);
    expect(painter.board.isPlaced(1), isTrue);
    expect(painter.board.isHome(1), isFalse);
    // The saved tray is the full reverse
    // permutation: a restore keeps it verbatim, a
    // re-deal does not (the fixture's promise, now
    // asserted).
    expect(painter.trayOrder.order, const [
      8,
      7,
      6,
      5,
      4,
      3,
      2,
      1,
      0,
    ], reason: 'tray order restored from the save, not re-dealt');
    final n0 = painter.trayOrder.indexOf(0) + 1;
    final n1 = painter.trayOrder.indexOf(1) + 1;
    expect(n0, 9);
    expect(n1, 8);
    expect(
      find.bySemanticsLabel('Piece $n0, row 1 column 1, placed correctly'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Piece $n1, row 2 column 1, placed'),
      findsOneWidget,
    );
    // The tray holds the other seven pieces under
    // their saved numbers. PLAY-1 section 2.12 (M):
    // only pieces in the strip's frame carry a node,
    // so each one is reached through the real
    // "Scroll pieces right/left" controls (shared
    // PLAY-1 helper), never counted in one frame.
    final trayIds = [
      for (final id in painter.trayOrder.order)
        if (!painter.board.isPlaced(id)) id,
    ];
    expect(trayIds, const [8, 7, 6, 5, 4, 3, 2]);
    for (final id in trayIds) {
      await revealTrayPiece(tester, id);
      expect(find.bySemanticsLabel(trayLabelFor(tester, id)), findsOneWidget);
    }
    for (final n in [n0, n1]) {
      expect(
        find.bySemanticsLabel('Piece $n, in tray, not placed'),
        findsNothing,
      );
    }
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('UI4-T1-05 the Continue card carries exactly one '
      'semantics node with the pinned TalkBack label', (tester) async {
    final handle = tester.ensureSemantics();
    ContinueCardViewModel? tapped;
    await _pumpShelf(tester, card: _card(), onContinue: (vm) => tapped = vm);
    const label = 'Continue, Red Fox, 11 percent';
    expect(find.bySemanticsLabel(label), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^Continue,')).evaluate().length,
      1,
      reason: 'exactly one Continue node on the Shelf',
    );
    // No second node repeats the card's content
    // beside the merged one (a child Text left in
    // the tree would add a "Red Fox" node).
    var titleNodes = 0;
    void walk(SemanticsNode node) {
      // Count only nodes exposed to TalkBack: a child
      // merged into the card node is part of that one
      // logical node, not a second one.
      if (!node.isMergedIntoParent &&
          node.getSemanticsData().label.contains('Red Fox')) {
        titleNodes++;
      }
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!);
    expect(titleNodes, 1, reason: 'one node carries the card content');
    // The node is the first Shelf item, hence in
    // frame; a TalkBack tap on it selects the card
    // (lesson (b): in-frame before activation).
    tester.semantics.tap(find.semantics.byLabel(label));
    await tester.pump();
    expect(tapped, isNotNull);
    expect(tapped!.imageId, 'animals_1_01');
    expect(tapped!.gridSize, 3);
    handle.dispose();
  });

  test('UI4-T1-06 (unit half) the D4 inputs: solvedCount counts '
      'every record of the theme, the owned level-1 count does not '
      'leak into it', () async {
    // Fixture pinned by the contract: puzzleCount
    // 25, solvedCount 19, solved level-1-owned 12.
    // 13 level-1 + 12 level-2 records of one theme;
    // 12 of the level-1 and 7 of the level-2 are
    // solved (either mode) — 19 solved of 25
    // records, but only 12 inside the owned
    // level-1 set the gate reads.
    final records = [
      for (var i = 1; i <= 13; i++)
        _record('animals_1_${i.toString().padLeft(2, '0')}', 'animals'),
      for (var i = 1; i <= 12; i++)
        _record(
          'animals_2_${i.toString().padLeft(2, '0')}',
          'animals',
          level: 2,
        ),
    ];
    final dao = ProgressDao(openDb());
    for (var i = 1; i <= 12; i++) {
      await dao.markSolved(
        'animals_1_${i.toString().padLeft(2, '0')}',
        ProgressModes.jigsaw,
        solvedAt: DateTime.utc(2025, 1, 1),
      );
    }
    for (var i = 1; i <= 7; i++) {
      await dao.markSolved(
        'animals_2_${i.toString().padLeft(2, '0')}',
        ProgressModes.word,
        solvedAt: DateTime.utc(2025, 1, 1),
      );
    }
    final vm = await computeThemeViewModel(
      'animals',
      assetLoader: _loaderFor(records),
      progressDao: dao,
      ownsBasePack: true,
      threshold: 0.75,
    );
    expect(vm.puzzleCount, 25);
    expect(
      vm.solvedCount,
      19,
      reason: 'the D4 numerator is the either-mode count over all records',
    );
  });

  testWidgets('UI4-T1-06 D4 step on the theme card: "19 of 25" '
      'outside the fill, fill ratio 19/25', (tester) async {
    await _pumpShelf(
      tester,
      themes: [
        _theme('animals', 'Animals', solved: 19, puzzles: 25),
        _theme('landscapes', 'Landscapes'),
        _theme('space', 'Space'),
        _theme('maps', 'Maps'),
        _theme('landmarks', 'Landmarks'),
      ],
    );
    final cardFinder = find.bySemanticsLabel('Animals theme, 19 solved');
    expect(cardFinder, findsOneWidget);
    final number = find.descendant(
      of: cardFinder,
      matching: find.text('19 of 25'),
    );
    expect(number, findsOneWidget);

    // Fill and track are located by the Keys pinned
    // in contract §4 UI4-T1-06 (filling the §2 gap);
    // no constraint on the widget type.
    final track = find.descendant(
      of: cardFinder,
      matching: find.byKey(const ValueKey('theme-progress-track-animals')),
    );
    final fill = find.descendant(
      of: cardFinder,
      matching: find.byKey(const ValueKey('theme-progress-fill-animals')),
    );
    expect(track, findsOneWidget, reason: 'the D4 track exists');
    expect(fill, findsOneWidget, reason: 'the D4 fill exists');
    final trackRect = tester.getRect(track);
    final fillRect = tester.getRect(fill);
    final numberRect = tester.getRect(number);
    expect(
      numberRect.overlaps(fillRect),
      isFalse,
      reason: 'the number sits OUTSIDE the fill (UI-1 D4)',
    );
    expect(
      (fillRect.width - trackRect.width * 19 / 25).abs(),
      lessThanOrEqualTo(1.0),
      reason: 'fill width = 19/25 of the track (±1 dp)',
    );
  });

  testWidgets('UI4-T1-07 the Shelf (with the Continue card) is '
      'theme-invariant: same semantics tree, same geometry', (tester) async {
    Future<(List<String>, Map<String, Rect>)> snapshot(bool dark) async {
      await _pumpShelf(tester, card: _card(), dark: dark);
      final handle = tester.ensureSemantics();
      final labels = <String>[];
      void walk(SemanticsNode node) {
        final data = node.getSemanticsData();
        if (data.label.isNotEmpty) labels.add(data.label);
        node.visitChildren((child) {
          walk(child);
          return true;
        });
      }

      final root =
          tester.binding.pipelineOwner.semanticsOwner?.rootSemanticsNode;
      if (root != null) walk(root);
      handle.dispose();
      final rects = <String, Rect>{};
      for (final label in labels) {
        rects[label] = tester.getRect(find.bySemanticsLabel(label).first);
      }
      return (labels, rects);
    }

    final (lightLabels, lightRects) = await snapshot(false);
    // Unmount before the dark pump (a same-type
    // repump would keep the first screen's state).
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final (darkLabels, darkRects) = await snapshot(true);

    expect(
      lightLabels,
      contains('Continue, Red Fox, 11 percent'),
      reason: 'the card is part of the compared tree',
    );
    expect(darkLabels, lightLabels, reason: 'same labels, same order');
    expect(darkRects.keys, lightRects.keys);
    for (final label in lightRects.keys) {
      expect(
        darkRects[label],
        lightRects[label],
        reason: 'geometry of "$label" is theme-invariant',
      );
    }
  });

  testWidgets('UI4-T1-08 (a) Shelf + Continue at 320dp, 200% text: '
      'no overflow, cards stay tappable', (tester) async {
    _useNarrowSurface(tester);
    // The longest title in the shipped manifest
    // (read, not guessed).
    final body = File('content/manifest.json').readAsStringSync();
    final records = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
    var longest = records.first;
    for (final r in records) {
      if ((r['title'] as String).length > (longest['title'] as String).length) {
        longest = r;
      }
    }
    final themeName = {
      for (final info in themeCatalog) info.id: info.displayName,
    }[longest['theme'] as String]!;
    ContinueCardViewModel? continued;
    String? selectedTheme;
    await _pumpShelf(
      tester,
      card: _card(
        imageId: longest['image_id'] as String,
        title: longest['title'] as String,
        themeId: longest['theme'] as String,
        themeName: themeName,
        percent: 33,
      ),
      onContinue: (vm) => continued = vm,
      onTheme: (id) => selectedTheme = id,
    );
    expect(tester.takeException(), isNull, reason: 'no overflow at 200%');
    final label = 'Continue, ${longest['title']}, 33 percent';
    expect(find.bySemanticsLabel(label), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pump();
    expect(continued?.imageId, longest['image_id']);

    // The last theme card is far below the fold at
    // this size: scroll it into view, then tap it.
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('Landmarks theme'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Landmarks theme'));
    await tester.pump();
    expect(selectedTheme, 'landmarks');
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI4-T1-08 (b) puzzle select with a sealed tile, a '
      'badge tile and a plain tile at 320dp, 200% text', (tester) async {
    _useNarrowSurface(tester);
    final picked = <String>[];
    await _pumpPuzzles(tester, [
      PuzzleCardViewModel(
        asset: _asset('animals_1_01', 'animals', 'First'),
        position: 1,
        solved: true,
        locked: false,
        solvedAt: DateTime.utc(2025, 3, 5),
      ),
      PuzzleCardViewModel(
        asset: _asset('animals_1_02', 'animals', 'Second'),
        position: 2,
        solved: false,
        locked: false,
        inProgressPercent: 40,
      ),
      PuzzleCardViewModel(
        asset: _asset('animals_1_03', 'animals', 'Third'),
        position: 3,
        solved: false,
        locked: false,
      ),
    ], onSelected: (a) => picked.add(a.id));
    expect(tester.takeException(), isNull, reason: 'no overflow at 200%');
    expect(find.bySemanticsLabel('Puzzle 1, First, solved'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Puzzle 2, Second, in progress, 40 percent'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Puzzle 3, Third'), findsOneWidget);
    // Every tile stays tappable; tiles below the
    // fold are scrolled into view first (lesson
    // (b)).
    for (final label in [
      'Puzzle 1, First, solved',
      'Puzzle 2, Second, in progress, 40 percent',
      'Puzzle 3, Third',
    ]) {
      await tester.scrollUntilVisible(
        find.bySemanticsLabel(label),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      tester.semantics.tap(find.semantics.byLabel(label));
      await tester.pump();
    }
    expect(picked, ['animals_1_01', 'animals_1_02', 'animals_1_03']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI4-T1-09 the brightening route: a solved tile '
      'carries the seal, an unsolved tile the frame — never colour '
      'alone', (tester) async {
    await _pumpPuzzles(tester, [
      PuzzleCardViewModel(
        asset: _asset('animals_1_01', 'animals', 'First'),
        position: 1,
        solved: true,
        locked: false,
        solvedAt: DateTime.utc(2025, 3, 5),
      ),
      PuzzleCardViewModel(
        asset: _asset('animals_1_02', 'animals', 'Second'),
        position: 2,
        solved: false,
        locked: false,
      ),
    ]);
    final solvedCard = find.byKey(const ValueKey('puzzle-card-animals_1_01'));
    final plainCard = find.byKey(const ValueKey('puzzle-card-animals_1_02'));
    expect(solvedCard, findsOneWidget);
    expect(plainCard, findsOneWidget);
    expect(find.bySemanticsLabel('Puzzle 1, First, solved'), findsOneWidget);
    expect(find.bySemanticsLabel('Puzzle 2, Second'), findsOneWidget);

    // The seal reuses the UI-3 §2.4 language: a
    // paper disc (token `disc`) ringed in
    // `tertiaryFox` with the PF monogram — asserted
    // structurally, not by pixel colour.
    bool isSealDisc(Element e) {
      final w = e.widget;
      final Decoration? d;
      if (w is Container) {
        d = w.decoration;
      } else if (w is DecoratedBox) {
        d = w.decoration;
      } else {
        return false;
      }
      return d is BoxDecoration &&
          d.shape == BoxShape.circle &&
          d.color == PaperFoxTokens.light.disc &&
          d.border != null &&
          d.border!.top.color == PaperFoxTokens.light.tertiaryFox;
    }

    expect(
      find.descendant(
        of: solvedCard,
        matching: find.byElementPredicate(isSealDisc),
      ),
      findsOneWidget,
      reason: 'the solved tile carries the seal disc',
    );
    expect(
      find.descendant(of: solvedCard, matching: find.text('PF')),
      findsOneWidget,
      reason: 'the seal monogram',
    );
    expect(
      find.byIcon(Icons.check_circle),
      findsNothing,
      reason: 'the seal REPLACES the check badge — one solved signal',
    );

    // The unsolved tile reads as an unfilled album
    // slot: a frame (Card shape with a visible
    // border side in token `edge`) around it.
    final plainShape = tester
        .widget<Card>(
          find.descendant(
            of: plainCard,
            matching: find.byType(Card),
            matchRoot: true,
          ),
        )
        .shape;
    expect(plainShape, isNotNull, reason: 'the unsolved tile is framed');
    expect(plainShape, isA<RoundedRectangleBorder>());
    final side = (plainShape! as RoundedRectangleBorder).side;
    expect(side.width, greaterThan(0));
    expect(side.color, PaperFoxTokens.light.edge);
    expect(
      find.descendant(
        of: plainCard,
        matching: find.byElementPredicate(isSealDisc),
      ),
      findsNothing,
      reason: 'no seal on an unsolved tile',
    );
  });

  test('UI4-T1-10 (unit half) the badge percent is the newest save '
      'of that puzzle, by inProgressPercent', () async {
    final dao = ProgressDao(openDb());
    final cards = await computePuzzleCards(
      'animals',
      assetLoader: _loaderFor([
        _record('animals_1_01', 'animals'),
        _record('animals_1_02', 'animals'),
        _record('animals_1_03', 'animals'),
      ]),
      progressDao: dao,
      ownsBasePack: true,
      freeCount: 2,
      saves: [
        // animals_1_01, NEWER save (grid 3), listed
        // FIRST: piece 1 wrong at (1,0) — home pieces
        // only → 1/9 = 11. It is newer by updatedAt
        // only: it is neither the last list entry
        // nor the larger grid.
        _save('animals_1_01', 3, {
          0: [0, 0],
          1: [1, 0],
        }, _t2),
        // animals_1_01, older save (grid 4), listed
        // LAST: four home pieces → 4/16 = 25.
        // Picking the older save, the last list
        // entry or the larger grid (25), or counting
        // placed pieces (2/9 = 22), all fail the
        // assert below.
        _save('animals_1_01', 4, {
          0: [0, 0],
          1: [0, 1],
          2: [0, 2],
          3: [0, 3],
        }, _t1),
        _save('animals_1_03', 3, {
          0: [0, 0],
          1: [0, 1],
          2: [0, 2],
        }, _t1),
      ],
    );
    expect(
      cards[0].inProgressPercent,
      11,
      reason:
          'the newest save of the puzzle (by updatedAt, not list '
          'order, not grid size)',
    );
    expect(cards[1].inProgressPercent, isNull, reason: 'no save → no badge');
    expect(cards[2].inProgressPercent, 33);
    expect(cards[0].solvedAt, isNull, reason: 'no solvedAts input → no date');
  });

  testWidgets('UI4-T1-10 badge % on tiles: newest save only, never '
      'on locked or solved tiles', (tester) async {
    await _pumpPuzzles(tester, [
      PuzzleCardViewModel(
        asset: _asset('animals_1_01', 'animals', 'First'),
        position: 1,
        solved: false,
        locked: false,
        inProgressPercent: 22,
      ),
      PuzzleCardViewModel(
        asset: _asset('animals_1_02', 'animals', 'Second'),
        position: 2,
        solved: false,
        locked: false,
      ),
      PuzzleCardViewModel(
        asset: _asset('animals_1_03', 'animals', 'Third'),
        position: 3,
        solved: false,
        locked: true,
        inProgressPercent: 35,
      ),
      PuzzleCardViewModel(
        asset: _asset('animals_1_04', 'animals', 'Fourth'),
        position: 4,
        solved: true,
        locked: false,
        inProgressPercent: 47,
        solvedAt: DateTime.utc(2025, 3, 5),
      ),
    ]);
    // (i) the in-progress tile: badge + label suffix.
    expect(find.text('22%'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Puzzle 1, First, in progress, 22 percent'),
      findsOneWidget,
    );
    // (ii) no save → no badge, no suffix.
    expect(find.bySemanticsLabel('Puzzle 2, Second'), findsOneWidget);
    // (iii) locked → no badge even with a save; the
    // locked form wins the label (I5).
    expect(find.text('35%'), findsNothing);
    expect(find.bySemanticsLabel('Puzzle 3, Third, locked'), findsOneWidget);
    // (iv) solved in word mode with a jigsaw save
    // left: no badge — the tile carries the seal
    // instead (§2.3, missing-source point 8).
    expect(find.text('47%'), findsNothing);
    expect(find.bySemanticsLabel('Puzzle 4, Fourth, solved'), findsOneWidget);
  });

  testWidgets('UI4-T1-11 the tile date is the earliest solve across '
      'modes, formatted by formatSolvedDate', (tester) async {
    // The formatter itself (contract §2.4): fixed
    // constants, no leading zero on the day.
    expect(formatSolvedDate(DateTime(2026, 12, 12)), '12 Dec 2026');
    expect(formatSolvedDate(DateTime(2026, 1, 3)), '3 Jan 2026');
    expect(formatSolvedDate(DateTime(2025, 6, 30)), '30 Jun 2025');

    // The date on the tile comes through the REAL
    // DAO (no fake provider returns a canned date):
    // jigsaw solved at X, word solved later at Y —
    // the tile shows X. X and Y are fixed 2025
    // constants, never the run date.
    // Local noon, not UTC midnight: drift reads the
    // epoch back as a local DateTime, so a UTC
    // midnight would show the previous day on any
    // machine west of UTC. Local noon keeps the
    // calendar day stable for every offset
    // (UTC-12..UTC+14), so the tile date is the
    // same on every CI/dev machine.
    final x = DateTime(2025, 3, 5, 12);
    final y = DateTime(2025, 9, 20, 12);
    final dao = ProgressDao(openDb());
    final card = await tester.runAsync(() async {
      await dao.markSolved('animals_1_01', ProgressModes.jigsaw, solvedAt: x);
      await dao.markSolved('animals_1_01', ProgressModes.word, solvedAt: y);
      final ats = await dao.solvedAts();
      final cards = await computePuzzleCards(
        'animals',
        assetLoader: _loaderFor([
          _record('animals_1_01', 'animals'),
          _record('animals_1_02', 'animals'),
        ]),
        progressDao: dao,
        ownsBasePack: true,
        freeCount: 2,
        solvedAts: ats,
      );
      return cards.first;
    });
    expect(
      card!.solvedAt?.millisecondsSinceEpoch,
      x.millisecondsSinceEpoch,
      reason: 'the earliest solve across modes',
    );
    await _pumpPuzzles(tester, [card]);
    expect(
      find.text('5 Mar 2025'),
      findsOneWidget,
      reason: 'the formatted first-completion date on the tile',
    );
  });

  testWidgets('UI4-T1-12 golden: the Shelf with a Continue card, '
      'light and dark', (tester) async {
    Future<void> shot({required bool dark}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final asset = _realAsset('a1p1');
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(
            dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
          ),
          home: ThemeSelectScreen(
            key: UniqueKey(),
            provider: _FakeThemeProvider(_catalog(animalsSolved: 3)),
            onThemeSelected: (_) {},
            continueProvider: _FakeContinueProvider(
              ContinueCardViewModel(
                imageId: 'a1p1',
                title: asset.title,
                themeId: 'animals',
                themeName: 'Animals',
                gridSize: 3,
                percent: 22,
                thumbPath: asset.thumbPath,
              ),
            ),
            onContinueSelected: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
      // Advance the fake clock past MaterialApp's
      // AnimatedTheme (kThemeAnimationDuration,
      // 200 ms) so the dark shot is fully dark.
      await tester.pump(const Duration(milliseconds: 300));
    }

    // §5.1 fixture: one valid in-progress save —
    // a1p1 at 22% — stated on the card the provider
    // returns. The comparison mechanism is exactly
    // theme_select_test.dart:308's: goldens are
    // only compared on Linux.
    await shot(dark: false);
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/theme_select_continue.png'),
      );
    }
    await shot(dark: true);
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/theme_select_continue_dark.png'),
      );
    }
  });
}
