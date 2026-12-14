// UI5-T1-01..11 — contract harness/contracts/UI-5.md
// §4.2 (the Reading Desk: the in-progress state (a),
// the Suggested Print state (b), its pure selection
// law, the plate line, the masterpiece dress, and
// the landscape fallback when the Desk is absent).
//
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process). On this test branch
// EVERY case below is RED through missing behaviour,
// never through a compile error — the stub surfaces
// pinned by the contract are already in place:
// `computeSuggestedPrint` (theme_progress.dart,
// stub returns null), `SuggestedProgressProvider` +
// `AssetSuggestedProgressProvider` (stubs return
// null), the optional `creatorName`/`creationYearText`
// fields of `ContinueCardViewModel`, the optional
// `focalX`/`focalY`/`creationYearText` fields of
// `PuzzleAsset`, and the screen's optional
// suggested parameters (theme_select_screen.dart,
// accepted and not read yet). The Generator must not
// edit, skip, or loosen these tests.
//
// Green-by-mechanism halves on this branch, named
// per the house rule (a stub that renders no Desk
// cannot fail an absence assert, and a stub pure
// function returning null cannot fail a null
// expectation):
//  * UI5-T1-05 / UI5-T1-07: the pure half expects
//    null, which the stub also returns — those
//    halves are green by mechanism. Both cases are
//    still RED overall on this branch: their widget
//    halves assert the suggested provider is
//    actually consulted (the stub screen never
//    reads it, so its call count stays 0).
//  * UI5-T1-01: the `computeContinueCard` percent
//    half passes on the stub (the UI-4 function is
//    real); the case is RED on the plate-line data
//    the stub never fills and never renders.
//  * UI5-T1-11: the old Shelf list is also full
//    width, so the folio-width assert alone would
//    pass on the stub; the case is RED on the
//    never-consulted suggested provider.
//
// The plate line (§2.2: "{creator}, {creationYear}"
// when both are present, the single field when only
// one is, and NO plate line when both are empty) is
// locked in all four forms, verbatim, inside the
// Desk cases as the contract requires ("Test khóa
// đủ 4 ca bằng nguyên văn"):
//  * both fields — UI5-T1-01 (state (a)) and
//    UI5-T1-02 (state (b));
//  * creator only — UI5-T1-03;
//  * year only — UI5-T1-04;
//  * both empty (no plate line) — UI5-T1-06.
//
// UI5-T1-09 note (decision recorded for the PR
// description): the contract asks for the tap on
// Desk state (b) at the app root (MyApp), through
// the shell guard to ModeSelectScreen. MyApp has
// NO suggested override on this branch, and none
// is needed: the app-root half drives the
// PRODUCTION wiring through the MyApp parameters
// UI5-T1-08 already uses (real database with no
// save and no solve, the two-puzzle manifest, an
// unowned entitlement, a Continue provider that
// answers null), so the feat PR must build the
// shell's suggested provider from MyApp's own
// dao/assetLoader/entitlementService. On this
// branch that half is RED through missing
// behaviour (no Desk (b) node at the app root),
// never through a compile error, and lib/app.dart
// is not edited. The case has two halves: the
// standalone ThemeSelectScreen with a fake
// SuggestedProgressProvider locks the Desk (b)
// display verbatim and that one tap fires
// `onSuggestedSelected` with exactly the suggested
// asset; the app-root half locks the destination
// (tap → ModeSelectScreen, never the board, never
// the Store).
//
// Fixture conventions follow shelf_continue_test
// (the UI-4 precedent): fake providers, app pumps
// wrapped in KeyedSubtree(UniqueKey) for a cold
// start, a real database file under the setUp temp
// directory, and addTearDown for every view change.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';

/// Whole-second fixture moments (drift stores
/// DateTime as epoch seconds, S1-02 pattern).
final _t1 = DateTime.fromMillisecondsSinceEpoch(1764316800000);

PuzzleAsset _asset(
  String id,
  String theme,
  String title, {
  String creator = 'A Creator',
  String year = '',
  bool masterpiece = false,
}) => PuzzleAsset(
  id: id,
  theme: theme,
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/x/play.webp',
  thumbPath: 'packs/$id/thumb.webp',
  creator: creator,
  institution: 'the_met',
  masterpiece: masterpiece,
  creationYearText: year,
);

/// The pure-law catalog: three level-1 records in
/// each of the first three catalog themes, in
/// catalog order (animals, landscapes, space) and
/// manifest order inside each theme.
List<PuzzleAsset> _pureCatalog() => [
  _asset('animals_1_01', 'animals', 'Alpha One'),
  _asset('animals_1_02', 'animals', 'Alpha Two'),
  _asset('animals_1_03', 'animals', 'Alpha Three'),
  _asset('landscapes_1_01', 'landscapes', 'Land One'),
  _asset('landscapes_1_02', 'landscapes', 'Land Two'),
  _asset('landscapes_1_03', 'landscapes', 'Land Three'),
  _asset('space_1_01', 'space', 'Space One'),
  _asset('space_1_02', 'space', 'Space Two'),
  _asset('space_1_03', 'space', 'Space Three'),
];

Set<String> _ids(List<PuzzleAsset> assets) => {for (final a in assets) a.id};

/// Builds a Board.toMap()-shaped placed map without
/// going through the engine (the shelf_continue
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
/// S1-01 parser requires (the shelf_continue
/// precedent); title/creator/year/masterpiece vary.
Map<String, dynamic> _record(
  String id,
  String theme, {
  String title = '',
  String creator = 'A Creator',
  Object creationYear = 1900,
  bool masterpiece = false,
}) {
  return {
    'image_id': id,
    'theme': theme,
    'level': 1,
    'title': title.isEmpty ? 'Title $id' : title,
    'creator': {'name': creator},
    'creation_year': creationYear,
    'source': {'institution': 'A Museum'},
    'rights': {'status': 'cc0'},
    'image': {'file': '$theme/$id.jpg'},
    'text': {'en': 'A sentence for $id.'},
    'reviewed_by': 'James',
    'reviewed_on': '2026-12-02',
    if (masterpiece) 'masterpiece': true,
  };
}

AssetLoader _loaderFor(List<Map<String, dynamic>> records) =>
    AssetLoader(loadString: (_) async => jsonEncode(records));

/// Reads one record of the shipped manifest by id
/// (the shelf_continue precedent).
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

class _FakeSuggestedProvider implements SuggestedProgressProvider {
  _FakeSuggestedProvider(this.asset);

  final PuzzleAsset? asset;
  int calls = 0;

  @override
  Future<PuzzleAsset?> loadSuggestedPrint() async {
    calls++;
    return asset;
  }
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

List<ThemeViewModel> _catalog() => [
  _theme('animals', 'Animals'),
  _theme('landscapes', 'Landscapes'),
  _theme('space', 'Space'),
  _theme('maps', 'Maps'),
  _theme('landmarks', 'Landmarks'),
];

ContinueCardViewModel _card({
  String imageId = 'animals_1_01',
  String title = 'Alpha One',
  String themeId = 'animals',
  String themeName = 'Animals',
  int gridSize = 3,
  int percent = 12,
  String creatorName = '',
  String creationYearText = '',
}) => ContinueCardViewModel(
  imageId: imageId,
  title: title,
  themeId: themeId,
  themeName: themeName,
  gridSize: gridSize,
  percent: percent,
  thumbPath: 'packs/$imageId/thumb.webp',
  creatorName: creatorName,
  creationYearText: creationYearText,
);

/// Pumps the Shelf standalone with fake Desk
/// providers (the production wiring shape: the
/// providers' answers decide the Desk). A fresh
/// UniqueKey on the screen forces a cold state per
/// pump (the shelf_continue lesson (c)).
Future<void> _pumpDesk(
  WidgetTester tester, {
  ContinueCardViewModel? card,
  PuzzleAsset? suggested,
  _FakeContinueProvider? continueFake,
  _FakeSuggestedProvider? suggestedFake,
  ValueChanged<ContinueCardViewModel>? onContinue,
  ValueChanged<PuzzleAsset>? onSuggested,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: ThemeSelectScreen(
        key: UniqueKey(),
        provider: _FakeThemeProvider(_catalog()),
        onThemeSelected: (_) {},
        continueProvider: continueFake ?? _FakeContinueProvider(card),
        onContinueSelected: onContinue ?? (_) {},
        suggestedProvider: suggestedFake ?? _FakeSuggestedProvider(suggested),
        onSuggestedSelected: onSuggested ?? (_) {},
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
    dir = await Directory.systemTemp.createTemp('shelf_desk_test');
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

  testWidgets('UI5-T1-01 (Q1a) an in-progress game wins the Desk: '
      'title, home-piece percent and the plate line of the '
      'Continue target, never the suggested print', (tester) async {
    // Unit half: the percent is inProgressPercent of
    // the save — piece 6 sits at (2,2) but its home
    // is (1,2), so a placed-count mutant reads
    // 3/16 = 18 where the home count reads 2/16 =
    // 12. The card must also carry the plate data
    // of the target record (§2.2: computeContinueCard
    // fills creatorName/creationYearText from the
    // asset) — the stub fills neither, which is one
    // of this case's red drivers on this branch.
    final target = _asset(
      'animals_1_01',
      'animals',
      'Alpha One',
      creator: 'Rosa Bonheur',
      year: '1879',
    );
    final card = computeContinueCard(
      assets: [target, _asset('animals_1_02', 'animals', 'Alpha Two')],
      saves: [
        _save('animals_1_01', 4, {
          0: [0, 0],
          5: [1, 1],
          6: [2, 2],
        }, _t1),
      ],
      accessibleIds: const {'animals_1_01', 'animals_1_02'},
    );
    expect(card, isNotNull);
    expect(card!.percent, 12, reason: 'home pieces only, floor');
    expect(card.creatorName, 'Rosa Bonheur');
    expect(card.creationYearText, '1879');

    // Widget half: a suggested candidate exists at
    // the same time — the Desk is state (a), the
    // suggested provider is never consulted (§2.2
    // priority), and no "Suggested print" surface
    // appears. Plate line, both-fields form (§2.2):
    // "{creator}, {creationYear}" verbatim.
    final suggestedFake = _FakeSuggestedProvider(
      _asset('landscapes_1_01', 'landscapes', 'Land One'),
    );
    await _pumpDesk(
      tester,
      card: _card(
        percent: 12,
        creatorName: 'Rosa Bonheur',
        creationYearText: '1879',
      ),
      suggestedFake: suggestedFake,
    );
    expect(
      find.bySemanticsLabel('Continue, Alpha One, 12 percent'),
      findsOneWidget,
    );
    expect(find.text('Alpha One'), findsOneWidget);
    expect(find.text('12%'), findsOneWidget);
    expect(
      find.text('Rosa Bonheur, 1879'),
      findsOneWidget,
      reason: 'the plate line: creator, comma, creation year (C4)',
    );
    expect(find.text('Continue'), findsOneWidget, reason: 'the C3 button');
    expect(
      find.bySemanticsLabel(RegExp(r'^Suggested print,')),
      findsNothing,
      reason: 'no suggested node while a game is in progress',
    );
    expect(find.text('Suggested Print'), findsNothing);
    expect(
      suggestedFake.calls,
      0,
      reason: 'state (b) is asked only when Continue answers null (§2.2)',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-02 (Q1b) no game in progress: the suggestion '
      'is the first record of the first catalog theme, whatever '
      'the other themes\' progress', (tester) async {
    // Pure half: landscapes carries NO solves at
    // all (the lowest progress of the fixture) and
    // animals carries one (position 2, so position 1
    // stays a candidate) — a lowest-progress-theme
    // mutant picks Land One and fails; the catalog
    // order picks Alpha One.
    final assets = _pureCatalog();
    final picked = computeSuggestedPrint(
      assets: assets,
      accessibleIds: _ids(assets),
      solvedIds: const {'animals_1_02'},
    );
    expect(picked, isNotNull);
    expect(
      picked!.id,
      'animals_1_01',
      reason: 'catalog order, never lowest-progress theme (Q1.2)',
    );

    // Widget half: Desk state (b) verbatim — the
    // C5 sub-label, the title, the plate line in
    // its both-fields form, the C6 button, and the
    // §0.3.3 semantics label.
    final suggested = _asset(
      'animals_1_01',
      'animals',
      'Alpha One',
      creator: 'Creator One',
      year: '1901',
    );
    await _pumpDesk(tester, suggested: suggested);
    expect(
      find.bySemanticsLabel('Suggested print, Alpha One'),
      findsOneWidget,
    );
    expect(find.text('Suggested Print'), findsOneWidget, reason: 'C5');
    expect(find.text('Alpha One'), findsOneWidget);
    expect(find.text('Creator One, 1901'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget, reason: 'the C6 button');
    expect(
      find.bySemanticsLabel(RegExp(r'^Continue,')),
      findsNothing,
      reason: 'no Continue state without a save',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-03 (Q1c) theme 1 position 1 solved: the '
      'suggestion is theme 1 position 2', (tester) async {
    final assets = _pureCatalog();
    final picked = computeSuggestedPrint(
      assets: assets,
      accessibleIds: _ids(assets),
      solvedIds: const {'animals_1_01'},
    );
    expect(
      picked?.id,
      'animals_1_02',
      reason: 'the solved filter drops position 1 (mutant: no filter)',
    );

    // Widget half, plate line creator-only form
    // (§2.2): exactly "{creator}", no year, no comma.
    final suggested = _asset(
      'animals_1_02',
      'animals',
      'Alpha Two',
      creator: 'Creator Two',
    );
    await _pumpDesk(tester, suggested: suggested);
    expect(
      find.bySemanticsLabel('Suggested print, Alpha Two'),
      findsOneWidget,
    );
    expect(find.text('Creator Two'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-04 (Q1d) the free window of theme 1 is '
      'solved (unowned): the suggestion jumps to the first free '
      'print of theme 2, never the locked position 3, never '
      'filtered out by the Level 2 gate', (tester) async {
    // Unowned, freeCount 2: the accessible set is
    // the first two records of each theme. Both
    // animals free prints are solved. A mutant that
    // filters candidates by the Level 2 gate (§0.5.2:
    // closed for every theme while unowned) returns
    // null; a mutant that ignores the purchase
    // predicate returns the locked animals_1_03.
    final assets = _pureCatalog();
    final picked = computeSuggestedPrint(
      assets: assets,
      accessibleIds: const {
        'animals_1_01',
        'animals_1_02',
        'landscapes_1_01',
        'landscapes_1_02',
        'space_1_01',
        'space_1_02',
      },
      solvedIds: const {'animals_1_01', 'animals_1_02'},
    );
    expect(picked?.id, 'landscapes_1_01');

    // Widget half, plate line year-only form
    // (§2.2): exactly "{creationYear}".
    final suggested = _asset(
      'landscapes_1_01',
      'landscapes',
      'Land One',
      creator: '',
      year: '1880',
    );
    await _pumpDesk(tester, suggested: suggested);
    expect(
      find.bySemanticsLabel('Suggested print, Land One'),
      findsOneWidget,
    );
    expect(find.text('1880'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-05 (Q1e) unowned and every free print of '
      'every theme solved: no Desk at all, and the Shelf still '
      'carries all five folios', (tester) async {
    // Pure half (green by mechanism on this branch —
    // see the header): the only candidates the
    // predicate leaves open are all solved, so the
    // answer is null. A mutant that suggests a
    // locked print returns animals_1_03 and fails.
    final assets = _pureCatalog();
    const freeIds = {
      'animals_1_01',
      'animals_1_02',
      'landscapes_1_01',
      'landscapes_1_02',
      'space_1_01',
      'space_1_02',
    };
    expect(
      computeSuggestedPrint(
        assets: assets,
        accessibleIds: freeIds,
        solvedIds: freeIds,
      ),
      isNull,
    );

    // Widget half: the suggested provider IS
    // consulted (the stub never consults it — this
    // case's red driver on this branch), its null
    // answer leaves no Desk node of either state,
    // and all five folio heads are still reached,
    // in catalog order, by scrolling to the last.
    final suggestedFake = _FakeSuggestedProvider(null);
    await _pumpDesk(tester, suggestedFake: suggestedFake);
    expect(
      suggestedFake.calls,
      1,
      reason: 'the Desk asks state (b) when Continue answers null',
    );
    expect(find.bySemanticsLabel(RegExp(r'^Continue,')), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'^Suggested print,')), findsNothing);
    expect(find.text('Suggested Print'), findsNothing);
    expect(find.text('Begin'), findsNothing);
    final scrollable = find.byType(Scrollable).first;
    final seen = <String>{};
    final contentTops = <double>[];
    for (final name in [
      'Animals',
      'Landscapes',
      'Space',
      'Maps',
      'Landmarks',
    ]) {
      final head = find.bySemanticsLabel('$name theme');
      await tester.scrollUntilVisible(head, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(head, findsOneWidget);
      final pixels = tester.state<ScrollableState>(scrollable).position.pixels;
      contentTops.add(tester.getRect(head).top + pixels);
      seen.add(name);
    }
    expect(seen.length, 5, reason: 'five distinct folio heads reached');
    for (var i = 1; i < contentTops.length; i++) {
      expect(
        contentTops[i],
        greaterThan(contentTops[i - 1]),
        reason: 'folio heads lie in catalog (manifest) order down the '
            'scroll content',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-06 (Q1f) owned: theme 1 positions 1-2 '
      'solved, the suggestion is position 3; owned and nothing '
      'solved, it is position 1', (tester) async {
    final assets = _pureCatalog();
    expect(
      computeSuggestedPrint(
        assets: assets,
        accessibleIds: _ids(assets),
        solvedIds: const {'animals_1_01', 'animals_1_02'},
      )?.id,
      'animals_1_03',
      reason: 'owned: no free window caps the candidates (mutant: '
          'free window still applied when owned)',
    );
    expect(
      computeSuggestedPrint(
        assets: assets,
        accessibleIds: _ids(assets),
        solvedIds: const {},
      )?.id,
      'animals_1_01',
    );

    // Widget half, plate line both-empty form
    // (§2.2): the suggested record carries neither
    // creator nor year, so NO plate line is built —
    // no empty text and no ", " separator text.
    final suggested = _asset(
      'animals_1_03',
      'animals',
      'Alpha Three',
      creator: '',
      year: '',
    );
    await _pumpDesk(tester, suggested: suggested);
    expect(
      find.bySemanticsLabel('Suggested print, Alpha Three'),
      findsOneWidget,
    );
    expect(find.text('Alpha Three'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);
    expect(
      find.text(''),
      findsNothing,
      reason: 'both plate fields empty → no plate line is built (§2.2)',
    );
    expect(find.text(', '), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-07 (Q1g) owned and everything solved: no '
      'Desk at all', (tester) async {
    // Pure half (green by mechanism on this branch —
    // see the header): every candidate is solved, so
    // the answer is null. A mutant that falls back
    // to a just-solved print returns one and fails.
    final assets = _pureCatalog();
    expect(
      computeSuggestedPrint(
        assets: assets,
        accessibleIds: _ids(assets),
        solvedIds: _ids(assets),
      ),
      isNull,
    );

    // Widget half: the provider is consulted (red
    // driver on this branch — the stub never reads
    // it) and its null answer leaves no Desk.
    final suggestedFake = _FakeSuggestedProvider(null);
    await _pumpDesk(tester, suggestedFake: suggestedFake);
    expect(suggestedFake.calls, 1);
    expect(find.bySemanticsLabel(RegExp(r'^Continue,')), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'^Suggested print,')), findsNothing);
    expect(find.text('Suggested Print'), findsNothing);
    expect(find.text('Begin'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-08 one tap on Desk state (a) at the app '
      'root goes straight to the restored board — no mode '
      'select, no popup', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    // The save the tap must restore: piece 0 home,
    // piece 1 wrong at (1,0), the tray the full
    // reverse permutation (the UI4-T1-04 fixture).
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
    // The shipped record's own plate data, read from
    // the manifest rather than restated.
    final body = File('content/manifest.json').readAsStringSync();
    final records = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
    final record = records.firstWhere((r) => r['image_id'] == 'a1p1');
    final creatorName = (record['creator'] as Map<String, dynamic>)['name'];
    final yearText = '${record['creation_year']}';
    final card = ContinueCardViewModel(
      imageId: 'a1p1',
      title: asset.title,
      themeId: 'animals',
      themeName: 'Animals',
      gridSize: 3,
      percent: inProgressPercent(save.placed),
      thumbPath: asset.thumbPath,
      creatorName: creatorName as String,
      creationYearText: yearText,
    );
    // Cold start: a fresh subtree key unmounts any
    // previous app, navigator included.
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
    // The Desk heads the Shelf, above every folio.
    expect(
      tester.getRect(find.bySemanticsLabel(label)).top,
      lessThan(
        tester.getRect(find.bySemanticsLabel('Animals theme, locked')).top,
      ),
      reason: 'the Desk is the first Shelf surface (§2.1/§2.2)',
    );
    // The Desk's plate line (C4), verbatim from the
    // record — the surface that makes this the Desk
    // and not the old Continue card.
    expect(find.text('$creatorName, $yearText'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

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
      reason: 'no mode select stop (mutant: tap opens mode select)',
    );
    expect(
      find.byType(ContinueGameDialog),
      findsNothing,
      reason: 'no second confirmation popup',
    );
    final paint = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('jigsaw-board-painter')),
    );
    final painter = paint.painter! as JigsawBoardPainter;
    expect(painter.board.placedCount, 2);
    expect(painter.board.isHome(0), isTrue);
    expect(painter.board.isPlaced(1), isTrue);
    expect(painter.board.isHome(1), isFalse);
    expect(
      painter.trayOrder.order,
      const [8, 7, 6, 5, 4, 3, 2, 1, 0],
      reason: 'tray order restored from the save, not re-dealt '
          '(mutant: a fresh board without initialSave)',
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('UI5-T1-09 a tap on Desk state (b) fires the '
      'suggested selection with exactly the suggested asset '
      '(screen level), and at the app root goes through the '
      'shell guard to the mode select of that free print — '
      'never the board, never the Store', (tester) async {
    final handle = tester.ensureSemantics();

    // Screen half: the Desk's tap reports exactly
    // this asset through onSuggestedSelected and
    // nothing else fires (the identity lock — the
    // app-root half below locks the destination).
    final suggested = _asset(
      'animals_1_01',
      'animals',
      'Alpha One',
      creator: 'Creator One',
      year: '1901',
    );
    PuzzleAsset? tapped;
    var continueTaps = 0;
    await _pumpDesk(
      tester,
      suggested: suggested,
      onSuggested: (a) => tapped = a,
      onContinue: (_) => continueTaps++,
    );
    expect(
      find.bySemanticsLabel('Suggested print, Alpha One'),
      findsOneWidget,
    );
    expect(find.text('Suggested Print'), findsOneWidget);
    expect(find.text('Creator One, 1901'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Suggested print, Alpha One'));
    await tester.pumpAndSettle();
    expect(tapped, isNotNull, reason: 'one tap reports the suggestion');
    expect(tapped!.id, 'animals_1_01');
    expect(tapped!.theme, 'animals');
    expect(continueTaps, 0, reason: 'the Continue path never fires');
    expect(tester.takeException(), isNull);

    // App-root half: the PRODUCTION shell wiring
    // (MyApp builds the suggested provider from its
    // own dao/assetLoader/entitlementService — no
    // suggested override, no edit of lib/app.dart).
    // No save and no solve in the real database, the
    // Continue provider answers null, the account is
    // unowned: the suggestion is a1p1, position 1 of
    // the first catalog theme, a FREE print. The tap
    // must stop at its mode select (the tile guard
    // handler, §2.2/§2.7): a mutant that deals a
    // board shows JigsawPlayScreen, a mutant that
    // opens the Store shows no ModeSelectScreen.
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    final asset = _realAsset('a1p1');
    final continueFake = _FakeContinueProvider(null);
    // Cold start: a fresh subtree key unmounts the
    // screen-half app, navigator included.
    await tester.pumpWidget(
      KeyedSubtree(
        key: UniqueKey(),
        child: MyApp(
          dao: dao,
          assetLoader: AssetLoader(
            loadString: (_) async => _twoPuzzleManifest(),
          ),
          entitlementService: FakeEntitlementService(const {}),
          continueProvider: continueFake,
        ),
      ),
    );
    await _pumpReal(tester);

    final label = 'Suggested print, ${asset.title}';
    expect(
      find.bySemanticsLabel(label),
      findsOneWidget,
      reason: 'the app root shows Desk state (b) for the first free '
          'unsolved print (red driver on this branch: the shell '
          'never wires a suggested provider)',
    );
    expect(find.text('Suggested Print'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^Continue,')),
      findsNothing,
      reason: 'no save, so no Continue state',
    );

    await tester.tap(find.bySemanticsLabel(label));
    await _pumpReal(tester);

    expect(
      find.byType(ModeSelectScreen),
      findsOneWidget,
      reason: 'a free suggested print goes through the guard to its '
          'mode select (mutant: tap opens the Store)',
    );
    expect(
      find.byType(JigsawPlayScreen),
      findsNothing,
      reason: 'never straight to the board (mutant: tap deals a board)',
    );
    expect(
      find.byType(ContinueGameDialog),
      findsNothing,
      reason: 'no save exists, so no continue popup',
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('UI5-T1-10 Desk state (a) on a masterpiece: gold '
      'border, the Masterpiece pill, and the masterpiece '
      'segment in the node label', (tester) async {
    // Built through the PRODUCTION Continue provider
    // (loader + real DAO + fake entitlement), because
    // the masterpiece fact lives on the manifest
    // record — a canned view-model fixture cannot
    // carry it on this branch's stub surface.
    final dao = ProgressDao(openDb());
    await dao.saveInProgress(
      _save('animals_1_24', 3, {
        0: [0, 0],
      }, _t1),
    );
    final provider = AssetContinueProgressProvider(
      assetLoader: _loaderFor([
        _record(
          'animals_1_24',
          'animals',
          title: 'Golden Hind',
          creator: 'Maker One',
          creationYear: 1900,
          masterpiece: true,
        ),
        _record('animals_1_01', 'animals', title: 'Alpha One'),
      ]),
      progressDao: dao,
      entitlementService: FakeEntitlementService(const {'level1'}),
      entitlementId: 'level1',
      freeCount: 2,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(PaperFoxTokens.light),
        home: ThemeSelectScreen(
          key: UniqueKey(),
          provider: _FakeThemeProvider(_catalog()),
          onThemeSelected: (_) {},
          continueProvider: provider,
          onContinueSelected: (_) {},
        ),
      ),
    );
    await _pumpReal(tester);

    expect(
      find.bySemanticsLabel('Continue, Golden Hind, masterpiece, 11 percent'),
      findsOneWidget,
      reason: 'the §0.3.2 label: ", masterpiece" right after the title '
          '(mutant: label without the segment)',
    );
    expect(
      find.text('Masterpiece'),
      findsOneWidget,
      reason: 'the pill, in the tile pill\'s form (mutant: no pill)',
    );
    expect(find.text('Maker One, 1900'), findsOneWidget);
    // The gold border: a bordered decoration or card
    // shape that ENCLOSES the Desk's plate line
    // carries the token — asserted structurally from
    // the token, never by pixel (the UI4-T1-09
    // precedent). Scoped as an ancestor of the plate
    // line so a gold-ringed Masterpiece pill (which
    // does not enclose the plate line) cannot satisfy
    // it on a plain frame.
    final gold = PaperFoxTokens.light.masterpieceGold;
    bool hasGoldBorder(Element e) {
      final w = e.widget;
      if (w is Card) {
        final shape = w.shape;
        return shape is OutlinedBorder && shape.side.color == gold;
      }
      final Decoration? d;
      if (w is Container) {
        d = w.decoration;
      } else if (w is DecoratedBox) {
        d = w.decoration;
      } else {
        return false;
      }
      return d is BoxDecoration && d.border != null && d.border!.top.color == gold;
    }

    expect(
      find.ancestor(
        of: find.text('Maker One, 1900'),
        matching: find.byElementPredicate(hasGoldBorder),
      ),
      findsWidgets,
      reason: 'the Desk frame around the plate line is ringed in '
          'masterpieceGold (mutant: the plain frame)',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-11 the Desk hidden in landscape: no empty '
      'left column — the folio list takes the full width',
      (tester) async {
    // 856x384 dp: the two-column condition's own
    // surface (§2.5), with an empty candidate set.
    tester.view.physicalSize = const Size(856, 384);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final suggestedFake = _FakeSuggestedProvider(null);
    await _pumpDesk(tester, suggestedFake: suggestedFake);
    expect(
      suggestedFake.calls,
      1,
      reason: 'the Desk state was asked before it could be absent '
          '(red driver on this branch: the stub never asks)',
    );
    expect(find.bySemanticsLabel(RegExp(r'^Continue,')), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'^Suggested print,')), findsNothing);
    // One column, full width (Q1.5/§2.2): the first
    // folio head starts at the content edge and
    // spans essentially the whole surface — a kept
    // two-column frame with an empty left column
    // would push it past ~38% and shrink it to ~62%.
    final folio = find.bySemanticsLabel('Animals theme');
    expect(folio, findsOneWidget);
    final rect = tester.getRect(folio);
    expect(
      rect.left,
      lessThan(40),
      reason: 'no empty left column reserved for the absent Desk',
    );
    expect(
      rect.width,
      greaterThan(856 * 0.9),
      reason: 'the folio list takes the full width (mutant: '
          'two-column frame kept with an empty left column)',
    );
    expect(tester.takeException(), isNull);
  });
}
