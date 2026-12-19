// UI5-T1-12..24 — contract harness/contracts/UI-5.md
// §4.2 (the folio triptych, the accordion drawer, the
// ink line, the 1.4 column drop, the deep-return
// paths). Written and hash-locked BEFORE the
// implementation exists (stacked-PR process). On the
// test branch every case is RED through missing
// behaviour, never through a compile error — the stub
// surfaces pinned by the contract are already in
// place: ThemeViewModel.coverPrints / masterpieceTitle
// / masterpieceSolved and ThemeCoverPrint
// (theme_progress.dart), the screen's optional drawer
// parameters (puzzleProvider, onPuzzleSelected,
// openThemeId, onOpenThemeChanged, suggestedProvider,
// onSuggestedSelected — accepted, not read yet), the
// SHELF-VIS-1 dim constants (paper_fox_tokens.dart; the UI-5 veil constant is gone) and
// PuzzleAsset.focalX / focalY (asset_loader.dart).
// The Generator must not edit, skip, or loosen these
// tests.
//
// Known green-by-mechanism halves on this branch,
// named per the house rule:
//  * UI5-T1-14 (SỬA-KHÓA UI-5 E2, §4.3-E2): as
//    originally locked, half (ii) read disc on the
//    veiled composite — impossible on the shipped
//    tokens, because `disc` equals `surface` in
//    both sets, so the composite over the matching
//    extreme sits close to the disc itself
//    (measured 1.02 Light / 1.08 Dark against the
//    pinned 3.0). The feat adjudication swapped
//    the roles instead: the disc is `ink`, the
//    lock icon is `surface`; half (i) now reads
//    surface-on-ink and half (ii) ink on the
//    composite, and the widget half asserts the
//    disc/icon colours in both themes. The veil
//    token, the 3.0 threshold and
//    old 0.75 alpha held until SHELF-VIS-1 §2.1 (now fixed #140F0A at 0.40).
//  * UI5-T1-17 / UI5-T1-22 / UI5-T1-24 ride the old
//    navigation on the stub (theme tap pushes the
//    old puzzle select screen); each case carries an
//    explicit "no pushed select screen, still on the
//    Shelf" assert so the old road cannot satisfy it
//    by accident. (SỬA-KHÓA UI-5 E1: tên lớp cũ bị
//    gỡ khỏi file này theo điều kiện grep = 0 của
//    §4.3-E1; các assert vắng mặt tương ứng đã bị
//    xóa theo luật B2 vì mỗi ca đều có assert bề mặt
//    ngăn đi kèm.)
//
// SDK pin for UI5-T1-21 (contract §4.2 requires the
// file:line of the semantics API used):
// SemanticsProperties.expanded is
// packages/flutter/lib/src/semantics/semantics.dart:1868
// in the project SDK, and the matcher used here is
// isSemantics(hasExpandedState: ..., isExpanded: ...)
// — flutter_test matchers.dart:1069, whose
// hasExpandedState / isExpanded parameters are at
// matchers.dart:1125-1126. Unspecified isSemantics
// parameters are not checked, so the folio node's
// other flags stay unconstrained.
//
// Lessons of the earlier stacks, applied throughout:
//  (a) semantics COUNTS use the widget finder
//      find.bySemanticsLabel.
//  (b) a node is tapped only when it lies in the
//      frame; scrollUntilVisible precedes taps that
//      may start below the fold.
//  (c) app pumps wrap MyApp in a KeyedSubtree with a
//      UniqueKey, so each pump is a cold start.
//  (d) databases are real files under the setUp temp
//      directory (S1-02 pattern).
//  (e) every view/text-scale change registers its
//      reset with addTearDown.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/analytics_service.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/store_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_store.dart';

/// Whole-second fixture moments (drift stores
/// DateTime as epoch seconds, S1-02 §3).
final _t1 = DateTime.fromMillisecondsSinceEpoch(1764316800000);

PuzzleAsset _asset(
  String id,
  String theme,
  String title, {
  double focalX = 0,
  double focalY = 0,
  bool masterpiece = false,
}) => PuzzleAsset(
  id: id,
  theme: theme,
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/x/play.webp',
  thumbPath: 'packs/$id/thumb.webp',
  creator: 'A Painter',
  institution: 'the_met',
  focalX: focalX,
  focalY: focalY,
  masterpiece: masterpiece,
);

/// A manifest record with the full key set the
/// S1-01 parser requires (the puzzle_view_model_test
/// precedent); id/theme/level/title vary.
Map<String, dynamic> _record(
  String id,
  String theme, {
  int level = 1,
  String? title,
}) {
  return {
    'image_id': id,
    'theme': theme,
    'level': level,
    'title': title ?? 'Title $id',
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

/// A full S1-01 record for the app-shell cases (the
/// completion_flow_test manifest, generalised): the
/// loader validates the whole key set on this road.
Map<String, dynamic> _fullRecord(String id, String theme, String title) => {
  'image_id': id,
  'theme': theme,
  'level': 1,
  'title': title,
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
    'file': 'images/$id.jpg',
    'sha256':
        'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
    'short_side_px': 3085,
    'phash': '4d1d169899908684',
  },
  'text': {'en': 'A sample picture.'},
  'reviewed_by': 'James',
  'reviewed_on': '2026-11-28',
};

String _manifestOf(List<Map<String, dynamic>> records) => jsonEncode(records);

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

class _FakeThemeProvider implements ThemeProgressProvider {
  _FakeThemeProvider(this.themes);

  final List<ThemeViewModel> themes;

  @override
  Future<List<ThemeViewModel>> loadThemes() async => themes;
}

class _FakePuzzleProvider implements PuzzleProgressProvider {
  _FakePuzzleProvider(this.byTheme);

  final Map<String, List<PuzzleCardViewModel>> byTheme;
  int calls = 0;

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async {
    calls++;
    return byTheme[themeId] ?? const [];
  }
}

/// A puzzle provider whose FIRST load for
/// [failTheme] throws, counting calls per theme
/// (the feat-review A1a C-1 case: a failed drawer
/// load must be released when the player switches
/// folios, so the theme's next open loads again).
class _FlakyPuzzleProvider implements PuzzleProgressProvider {
  _FlakyPuzzleProvider(this.byTheme, {required this.failTheme});

  final Map<String, List<PuzzleCardViewModel>> byTheme;
  final String failTheme;
  final Map<String, int> callsByTheme = {};

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async {
    final n = (callsByTheme[themeId] ?? 0) + 1;
    callsByTheme[themeId] = n;
    if (themeId == failTheme && n == 1) {
      throw StateError('drawer load failed once');
    }
    return byTheme[themeId] ?? const [];
  }
}

class _FakeSuggestedProvider implements SuggestedProgressProvider {
  _FakeSuggestedProvider(this.asset);

  final PuzzleAsset? asset;

  @override
  Future<PuzzleAsset?> loadSuggestedPrint() async => asset;
}

ThemeCoverPrint _cover(
  String id, {
  bool locked = false,
  double focalX = 0,
  double focalY = 0,
}) => ThemeCoverPrint(
  imageId: id,
  thumbPath: 'packs/$id/thumb.webp',
  locked: locked,
  focalX: focalX,
  focalY: focalY,
);

ThemeViewModel _themeVm(
  String id,
  String name, {
  int solved = 0,
  int puzzles = 25,
  bool locked = false,
  List<ThemeCoverPrint> coverPrints = const [],
  String? masterpieceTitle,
  bool masterpieceSolved = false,
}) => ThemeViewModel(
  themeId: id,
  displayName: name,
  puzzleCount: puzzles,
  solvedCount: solved,
  nextLevelLocked: locked,
  coverPrints: coverPrints,
  masterpieceTitle: masterpieceTitle,
  masterpieceSolved: masterpieceSolved,
);

/// The five catalog folios, in catalog order; the
/// Animals entry is replaced by [animals] when a
/// case needs a specific first folio.
List<ThemeViewModel> _catalog({ThemeViewModel? animals}) => [
  animals ?? _themeVm('animals', 'Animals'),
  _themeVm('landscapes', 'Landscapes'),
  _themeVm('space', 'Space'),
  _themeVm('maps', 'Maps'),
  _themeVm('landmarks', 'Landmarks'),
];

PuzzleCardViewModel _tile(
  String id,
  String theme,
  String title,
  int position, {
  bool solved = false,
  bool locked = false,
  int? inProgressPercent,
  DateTime? solvedAt,
}) => PuzzleCardViewModel(
  asset: _asset(id, theme, title),
  position: position,
  solved: solved,
  locked: locked,
  inProgressPercent: inProgressPercent,
  solvedAt: solvedAt,
);

/// Four Animals tiles, positions 1-4.
List<PuzzleCardViewModel> _fourTiles({required List<bool> locked}) => [
  for (var i = 0; i < 4; i++)
    _tile(
      'animals_1_0${i + 1}',
      'animals',
      ['First', 'Second', 'Third', 'Fourth'][i],
      i + 1,
      locked: locked[i],
    ),
];

/// Pumps the Shelf standalone. A fresh UniqueKey on
/// the screen forces a cold state per pump (lesson
/// (c)). [textScaler] is installed through a
/// MediaQuery wrapper, the WID-PS-04 precedent.
Future<void> _pumpShelf(
  WidgetTester tester, {
  List<ThemeViewModel>? themes,
  PuzzleProgressProvider? puzzleProvider,
  void Function(PuzzleAsset asset)? onPuzzle,
  void Function(String themeId)? onTheme,
  String? openThemeId,
  void Function(String? themeId)? onOpenChanged,
  SuggestedProgressProvider? suggestedProvider,
  void Function(PuzzleAsset asset)? onSuggested,
  TextScaler? textScaler,
  bool dark = false,
}) async {
  Widget screen = ThemeSelectScreen(
    key: UniqueKey(),
    provider: _FakeThemeProvider(themes ?? _catalog()),
    onThemeSelected: onTheme ?? (_) {},
    puzzleProvider: puzzleProvider,
    onPuzzleSelected: onPuzzle,
    openThemeId: openThemeId,
    onOpenThemeChanged: onOpenChanged,
    suggestedProvider: suggestedProvider,
    onSuggestedSelected: onSuggested,
  );
  if (textScaler != null) {
    final inner = screen;
    screen = Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: inner,
      ),
    );
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: screen,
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

/// The §6.1 small-phone AVD surface (UI5-T1-15 (i)):
/// 360x800 logical pixels.
void _useSmallPhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Scrolls [finder] into the frame (lesson (b)) and
/// taps it, then settles.
Future<void> _tapInFrame(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The asset name an [Image] will load, unwrapping
/// the ResizeImage the Shelf's decode rule produces.
String _imageAssetName(Image image) {
  final provider = image.image;
  if (provider is ResizeImage) {
    final inner = provider.imageProvider;
    if (inner is AssetImage) return inner.assetName;
    return inner.toString();
  }
  if (provider is AssetImage) return provider.assetName;
  return provider.toString();
}

/// True when [element] paints a plain colour surface
/// (Container / DecoratedBox decoration, ColoredBox).
bool _paintsColor(Element element, bool Function(Color color) test) {
  final widget = element.widget;
  Color? color;
  if (widget is ColoredBox) {
    color = widget.color;
  } else if (widget is Container) {
    final decoration = widget.decoration;
    if (decoration is BoxDecoration) color = decoration.color;
  } else if (widget is DecoratedBox) {
    final decoration = widget.decoration;
    if (decoration is BoxDecoration) color = decoration.color;
  }
  return color != null && test(color);
}

/// The lock veil of §2.3: the theme's `surface` token
/// at exactly the production alpha constant (±0.01) —
/// the constant is read from production code, never
/// restated as a literal.
bool _isVeil(Element element, PaperFoxTokens tokens) {
  // SHELF-VIS-1 §4.12(a) re-lock: the veil is the FIXED
  // warm-black dim (mode-invariant), never a mode token.
  // [tokens] stays in the signature so call sites prove
  // the same layer in both modes.
  return _paintsColor(element, (color) {
    return (color.a - PaperFoxTokens.shelfLockedDimAlpha).abs() <= 0.01 &&
        color.r == PaperFoxTokens.shelfLockedDimColor.r &&
        color.g == PaperFoxTokens.shelfLockedDimColor.g &&
        color.b == PaperFoxTokens.shelfLockedDimColor.b;
  });
}

/// WCAG 2.1 relative luminance of an sRGB colour
/// (the paper_fox_tokens_test precedent).
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG 2.1 contrast ratio (order-independent).
double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// A non-linear [TextScaler] installed by UI5-T1-20
/// itself (contract §4.2): the scale at 14 and at 28
/// are pinned independently, with a straight
/// interpolation between the two pinned points, so a
/// threshold secretly measured at 28 (or anywhere
/// else) reads a different ratio than the pinned
/// measurement at 14.
class _PiecewiseTextScaler extends TextScaler {
  const _PiecewiseTextScaler({required this.at14, required this.at28});

  /// scale(14): the scaled size at the pinned base.
  final double at14;

  /// scale(28): the scaled size at twice the base.
  final double at28;

  @override
  double scale(double fontSize) {
    if (fontSize <= 14) return fontSize * (at14 / 14);
    if (fontSize >= 28) return fontSize * (at28 / 28);
    final t = (fontSize - 14) / 14;
    return at14 + (at28 - at14) * t;
  }

  // The deprecated estimate, kept consistent with
  // the pinned base point.
  // ignore: deprecated_member_use
  @override
  double get textScaleFactor => at14 / 14;
}

// ---------------------------------------------------------------------------
// App-shell geometry (the completion_flow_test
// precedent): drags read board state through the
// painter; the tray order comes from the app.
// ---------------------------------------------------------------------------

double _boardSide(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio - 32;

double _cell(WidgetTester tester) => _boardSide(tester) / 3;

Offset _cellCenter(WidgetTester tester, int row, int col) {
  final cell = _cell(tester);
  return Offset(16 + cell * (col + 0.5), 56 + cell * (row + 0.5));
}

double _trayScroll = 0;

double _trayCenterY(WidgetTester tester) => 56 + _boardSide(tester) + 8 + 56;

Offset _slotCenter(WidgetTester tester, int slot) {
  final cell = _cell(tester);
  return Offset(16 + cell * (slot + 0.5) - _trayScroll, _trayCenterY(tester));
}

double _scrollForSlot(WidgetTester tester, int slot) {
  final contentCenter = 16 + _cell(tester) * (slot + 0.5);
  final maxScroll = _cell(tester) * 9 - _boardSide(tester);
  final desired = contentCenter - (16 + _boardSide(tester) / 2);
  return desired.clamp(0.0, maxScroll);
}

Future<void> _scrollTrayTo(WidgetTester tester, int slot) async {
  final target = _scrollForSlot(tester, slot);
  final delta = target - _trayScroll;
  if (delta == 0) return;
  final gesture = await tester.startGesture(
    Offset(16 + _boardSide(tester) / 2, _trayCenterY(tester)),
  );
  await gesture.moveBy(Offset(-delta, 0));
  await tester.pump();
  await gesture.up();
  await tester.pump();
  _trayScroll = target;
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

Future<void> _dragFromTray(WidgetTester tester, int slot, Offset to) async {
  await _scrollTrayTo(tester, slot);
  final gesture = await tester.startGesture(_slotCenter(tester, slot));
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

/// Places one piece on its home cell, reading the
/// tray slot and the home cell from the live painter
/// state (the completion_flow_test precedent).
Future<void> _placeHome(WidgetTester tester, int pieceId) async {
  final painter = _painter(tester);
  final home = painter.board.homeOf(pieceId);
  await _dragFromTray(
    tester,
    painter.trayOrder.indexOf(pieceId),
    _cellCenter(tester, home.row, home.col),
  );
}

const StoreItem _storeItem = StoreItem(
  id: 'level1_pack',
  priceString: '\$6.49',
);

/// Pumps the whole app cold (lesson (c)) with a fake
/// manifest, a real file DAO and the fake services.
Future<void> _pumpApp(
  WidgetTester tester, {
  required ProgressDao dao,
  required String manifest,
  AnalyticsService? analytics,
  StoreService? storeService,
}) async {
  _trayScroll = 0;
  await tester.pumpWidget(
    KeyedSubtree(
      key: UniqueKey(),
      child: MyApp(
        dao: dao,
        assetLoader: AssetLoader(loadString: (_) async => manifest),
        entitlementService: FakeEntitlementService(const {}),
        analytics: analytics,
        storeService: storeService,
      ),
    ),
  );
  await _pumpReal(tester);
}

/// From an open Animals drawer at the app root:
/// tap tile a1p1, choose Jigsaw, solve all nine
/// pieces, land on the completion screen (the
/// completion_flow_test road, re-based on the
/// drawer per §2.7 E2/E3).
Future<void> _solveA1p1FromDrawer(WidgetTester tester) async {
  await _tapInFrame(tester, find.byKey(const ValueKey('puzzle-card-a1p1')));
  await _pumpReal(tester);
  expect(find.byType(ModeSelectScreen), findsOneWidget);
  await tester.tap(find.text('Jigsaw'));
  await _pumpReal(tester);
  expect(find.byType(JigsawPlayScreen), findsOneWidget);
  for (var piece = 0; piece < 9; piece++) {
    await _placeHome(tester, piece);
  }
  expect(_painter(tester).board.isComplete, isTrue);
  await _pumpReal(tester);
  expect(find.byType(CompletionScreen), findsOneWidget);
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
    dir = await Directory.systemTemp.createTemp('shelf_folio_test');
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

  testWidgets('UI5-T1-12 triptych on the closed folio: cells 1-2 are the first '
      'two records, cell 3 is veiled + disc-locked unowned and a plain '
      'print owned; coverPrints.locked equals computePuzzleCards.locked '
      'on the same fixture, unowned and owned', (tester) async {
    // Unit half (§2.3, X4): on ONE fixture, the
    // locked flag of every cover print equals the
    // locked flag computePuzzleCards computes for
    // the same position — the triptych and the
    // tiles share the one predicate. The stub
    // computeThemeViewModel never fills coverPrints,
    // so the length assert alone is red here.
    final records = [
      _record('animals_1_01', 'animals'),
      _record('animals_1_02', 'animals'),
      _record('animals_1_03', 'animals'),
      _record('animals_1_04', 'animals'),
    ];
    final dao = ProgressDao(openDb());
    for (final owned in [false, true]) {
      final pair = await tester.runAsync(() async {
        final vm = await computeThemeViewModel(
          'animals',
          assetLoader: _loaderFor(records),
          progressDao: dao,
          ownsBasePack: owned,
          threshold: 0.75,
          freeCount: 2,
        );
        final cards = await computePuzzleCards(
          'animals',
          assetLoader: _loaderFor(records),
          progressDao: dao,
          ownsBasePack: owned,
          freeCount: 2,
        );
        return (vm, cards);
      });
      final (vm, cards) = pair!;
      expect(
        vm.coverPrints,
        hasLength(3),
        reason: 'the triptych carries the first three level-1 records',
      );
      for (var i = 0; i < 3; i++) {
        expect(
          vm.coverPrints[i].imageId,
          'animals_1_0${i + 1}',
          reason: 'cell ${i + 1} is manifest record ${i + 1}',
        );
        expect(vm.coverPrints[i].imageId, cards[i].asset.id);
        expect(
          vm.coverPrints[i].locked,
          !owned && i == 2,
          reason: 'freeCount 2: only cell 3 is locked, and only unowned '
              '(owned=$owned)',
        );
        expect(
          vm.coverPrints[i].locked,
          cards[i].locked,
          reason:
              'coverPrints[$i].locked == computePuzzleCards[$i].locked '
              '(owned=$owned) — one predicate (X4)',
        );
      }
    }

    // Widget half, unowned: cell 3 (the first
    // record outside the free window of 2) is
    // veiled and carries the lock disc; cells 1-2
    // are plain prints. The folio's gate lock is
    // OFF in this fixture, so any lock icon inside
    // the folio is the cell-3 disc.
    List<ThemeViewModel> fixture({required bool owned}) => _catalog(
      animals: _themeVm(
        'animals',
        'Animals',
        puzzles: 4,
        coverPrints: [
          _cover('animals_1_01'),
          _cover('animals_1_02'),
          _cover('animals_1_03', locked: !owned),
        ],
      ),
    );
    await _pumpShelf(tester, themes: fixture(owned: false));
    final folio = find.bySemanticsLabel(RegExp(r'^Animals theme(,|$)'));
    expect(folio, findsOneWidget);
    final images = tester.widgetList<Image>(
      find.descendant(of: folio, matching: find.byType(Image)),
    );
    expect(
      [for (final image in images) _imageAssetName(image)],
      [
        'content/packs/animals_1_01/thumb.webp',
        'content/packs/animals_1_02/thumb.webp',
        'content/packs/animals_1_03/thumb.webp',
      ],
      reason: 'cells in manifest order, thumbs of records 1-3',
    );
    final cellImages = find.descendant(of: folio, matching: find.byType(Image));
    final cellRects = [
      for (var i = 0; i < 3; i++) tester.getRect(cellImages.at(i)),
    ];
    final veils = find.descendant(
      of: folio,
      matching: find.byElementPredicate(
        (e) => _isVeil(e, PaperFoxTokens.light),
      ),
    );
    expect(
      veils,
      findsWidgets,
      reason: 'cell 3 is veiled while its record is locked',
    );
    final veilCount = veils.evaluate().length;
    for (var v = 0; v < veilCount; v++) {
      final veilRect = tester.getRect(veils.at(v));
      expect(
        veilRect.contains(cellRects[2].center),
        isTrue,
        reason: 'the veil covers cell 3',
      );
      expect(
        veilRect.contains(cellRects[0].center),
        isFalse,
        reason: 'cell 1 is not veiled',
      );
      expect(
        veilRect.contains(cellRects[1].center),
        isFalse,
        reason: 'cell 2 is not veiled',
      );
    }
    final disc = find.descendant(of: folio, matching: find.byIcon(Icons.lock));
    expect(disc, findsOneWidget, reason: 'the lock disc sits on cell 3');
    expect(
      cellRects[2].contains(tester.getCenter(disc)),
      isTrue,
      reason: 'the lock disc is centred inside cell 3',
    );

    // Widget half, owned: cell 3 is a plain print —
    // no veil, no disc. A hard-coded "cell 3 is
    // always veiled" mutant fails here.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await _pumpShelf(tester, themes: fixture(owned: true));
    expect(folio, findsOneWidget);
    expect(
      tester
          .widgetList<Image>(
            find.descendant(of: folio, matching: find.byType(Image)),
          )
          .length,
      3,
    );
    expect(
      find.descendant(
        of: folio,
        matching: find.byElementPredicate(
          (e) => _isVeil(e, PaperFoxTokens.light),
        ),
      ),
      findsNothing,
      reason: 'no veil once the predicate opens cell 3',
    );
    expect(
      find.descendant(of: folio, matching: find.byIcon(Icons.lock)),
      findsNothing,
      reason: 'no lock disc once the predicate opens cell 3',
    );
  });

  testWidgets('UI5-T1-13 focal applies to the cover crop: a record with focal '
      '(0.5, -0.5) renders Alignment(0.5, -0.5) on its triptych cell '
      'and on the Desk, a record without focal renders Alignment.center', (
    tester,
  ) async {
    final focalAsset = _asset(
      'animals_1_01',
      'animals',
      'Focal Print',
      focalX: 0.5,
      focalY: -0.5,
    );
    await _pumpShelf(
      tester,
      themes: _catalog(
        animals: _themeVm(
          'animals',
          'Animals',
          puzzles: 4,
          coverPrints: [
            _cover('animals_1_01', focalX: 0.5, focalY: -0.5),
            _cover('animals_1_02'),
            _cover('animals_1_03'),
          ],
        ),
      ),
      suggestedProvider: _FakeSuggestedProvider(focalAsset),
      onSuggested: (_) {},
    );
    // Every rendering of the focal record's thumb —
    // its triptych cell AND the Desk's suggested
    // print (§2.8.3: every cover crop on the Shelf)
    // — crops at the record's focal point.
    final focalImages = tester.widgetList<Image>(
      find.byType(Image).hitTestable(),
    );
    final byAsset = <String, List<AlignmentGeometry>>{};
    for (final image in tester.widgetList<Image>(find.byType(Image))) {
      byAsset
          .putIfAbsent(_imageAssetName(image), () => [])
          .add(image.alignment);
    }
    expect(focalImages, isNotEmpty);
    expect(
      byAsset['content/packs/animals_1_01/thumb.webp'],
      hasLength(greaterThanOrEqualTo(2)),
      reason: 'the focal record renders on the Desk and on cell 1',
    );
    final folio = find.bySemanticsLabel(RegExp(r'^Animals theme(,|$)'));
    expect(folio, findsOneWidget);
    final inFolio = tester
        .widgetList<Image>(
          find.descendant(of: folio, matching: find.byType(Image)),
        )
        .where(
          (image) =>
              _imageAssetName(image) == 'content/packs/animals_1_01/thumb.webp',
        )
        .length;
    expect(inFolio, 1, reason: 'cell 1 of the triptych is the focal record');
    expect(
      byAsset['content/packs/animals_1_01/thumb.webp']!.length - inFolio,
      greaterThanOrEqualTo(1),
      reason: 'the Desk renders the focal record outside the folio',
    );
    for (final alignment in byAsset['content/packs/animals_1_01/thumb.webp']!) {
      expect(alignment, const Alignment(0.5, -0.5));
    }
    // A record without focal data crops at centre.
    expect(byAsset['content/packs/animals_1_02/thumb.webp'], isNotNull);
    for (final alignment in byAsset['content/packs/animals_1_02/thumb.webp']!) {
      expect(alignment, Alignment.center);
    }
  });

  testWidgets('UI5-T1-14 lock disc contrast (Q2.4): surface on ink and ink '
      'on the veiled composite reach 3.0 in Light and Dark, computed '
      'from the tokens and the production veil alpha; the widget '
      'veil on cell 3 is the surface token at that alpha, the disc '
      'is ink and its lock icon is surface', (tester) async {
    // Token half (§2.3, erratum §4.3-E2 — the disc
    // and the icon swapped roles): (i) surface on
    // ink (the icon on the disc); (ii) ink on the
    // composite of the theme's surface at
    // the old alpha (SHELF-VIS-1: now fixed #140F0A at shelfLockedDimAlpha) over #000000 and over
    // #FFFFFF, the smaller ratio of the two (the
    // disc on the veiled cell). The alpha is the
    // production constant, never a literal restated
    // here — a mutant that moves the constant to
    // 0.35 fails (ii).
    for (final tokens in [PaperFoxTokens.light, PaperFoxTokens.dark]) {
      expect(
        _contrast(
          PaperFoxTokens.shelfLockDiscInk,
          PaperFoxTokens.shelfLockDiscFace,
        ),
        greaterThanOrEqualTo(3.0),
        reason: 'surface on ink (${tokens.isDark ? 'dark' : 'light'})',
      );
      final veil = PaperFoxTokens.shelfLockedDimColor.withValues(
        alpha: PaperFoxTokens.shelfLockedDimAlpha,
      );
      final overBlack = Color.alphaBlend(veil, const Color(0xFF000000));
      final overWhite = Color.alphaBlend(veil, const Color(0xFFFFFFFF));
      // SHELF-VIS-1: cream face carries dark pictures,
      // ink border carries light ones — max of the two.
      final smaller = math.min(
        math.max(
          _contrast(PaperFoxTokens.shelfLockDiscFace, overBlack),
          _contrast(PaperFoxTokens.shelfLockDiscInk, overBlack),
        ),
        math.max(
          _contrast(PaperFoxTokens.shelfLockDiscFace, overWhite),
          _contrast(PaperFoxTokens.shelfLockDiscInk, overWhite),
        ),
      );
      expect(
        smaller,
        greaterThanOrEqualTo(3.0),
        reason:
            'ink on the veiled composite, worst extreme '
            '(${tokens.isDark ? 'dark' : 'light'})',
      );
    }

    // Widget half: on the rendered folio, cell 3's
    // veil is a surface painted with the surface
    // token (SHELF-VIS-1: now fixed #140F0A at shelfLockedDimAlpha ±0.01),
    // its disc is painted with the ink token and
    // the lock icon inside it with the surface
    // token (erratum §4.3-E2), in Light and in
    // Dark. A veil painted with a hard-coded alpha
    // or a different token fails here even when the
    // constant itself is untouched; a disc painted
    // with disc or an icon painted with ink fails
    // the colour asserts.
    for (final dark in [false, true]) {
      final tokens = dark ? PaperFoxTokens.dark : PaperFoxTokens.light;
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await _pumpShelf(
        tester,
        dark: dark,
        themes: _catalog(
          animals: _themeVm(
            'animals',
            'Animals',
            puzzles: 4,
            coverPrints: [
              _cover('animals_1_01'),
              _cover('animals_1_02'),
              _cover('animals_1_03', locked: true),
            ],
          ),
        ),
      );
      final folio = find.bySemanticsLabel(RegExp(r'^Animals theme(,|$)'));
      expect(folio, findsOneWidget);
      expect(
        find.descendant(
          of: folio,
          matching: find.byElementPredicate((e) => _isVeil(e, tokens)),
        ),
        findsWidgets,
        reason: 'cell 3 carries the surface veil at the production alpha',
      );
      expect(
        find.descendant(
          of: folio,
          matching: find.byElementPredicate(
            (e) => _paintsColor(
              e,
              (color) => color == PaperFoxTokens.shelfLockDiscFace,
            ),
          ),
        ),
        findsWidgets,
        reason: 'the lock disc is painted with the ink token (E2)',
      );
      final lockIcon = tester.widget<Icon>(
        find.descendant(of: folio, matching: find.byIcon(Icons.lock)),
      );
      expect(
        lockIcon.color,
        PaperFoxTokens.shelfLockDiscInk,
        reason: 'the lock icon is painted with the surface token (E2)',
      );
    }

    // Control: the same folio with no locked cover
    // carries no veil at all — a veil painted on
    // every cell regardless of the lock fails here.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await _pumpShelf(
      tester,
      themes: _catalog(
        animals: _themeVm(
          'animals',
          'Animals',
          puzzles: 4,
          coverPrints: [
            _cover('animals_1_01'),
            _cover('animals_1_02'),
            _cover('animals_1_03'),
          ],
        ),
      ),
    );
    final controlFolio = find.bySemanticsLabel(RegExp(r'^Animals theme(,|$)'));
    expect(
      controlFolio,
      findsOneWidget,
      reason: 'the control folio is on screen, so findsNothing below '
          'is not vacuous',
    );
    expect(
      find.descendant(
        of: controlFolio,
        matching: find.byElementPredicate(
          (e) => _isVeil(e, PaperFoxTokens.light),
        ),
      ),
      findsNothing,
      reason: 'no veil when no cover is locked',
    );
  });

  testWidgets('UI5-T1-15 accordion: (i) at the small-phone AVD size the first '
      'tile of the opened drawer lies fully inside the viewport; '
      '(ii) opening folio B closes A and anchors B\'s head at the '
      'top of the scroll region', (tester) async {
    _useSmallPhoneSurface(tester);
    final provider = _FakePuzzleProvider({
      'animals': _fourTiles(locked: const [false, false, true, true]),
      'landscapes': [
        _tile('landscapes_1_01', 'landscapes', 'Hills', 1),
        _tile('landscapes_1_02', 'landscapes', 'River', 2),
      ],
    });
    await _pumpShelf(
      tester,
      themes: _catalog(
        animals: _themeVm('animals', 'Animals', puzzles: 4, locked: true),
      ),
      puzzleProvider: provider,
      onPuzzle: (_) {},
    );
    final viewport = find.byType(Scrollable).first;

    // (i) Maestro's locked flow taps the first tile
    // right after opening the folio (§1.5 group C):
    // it must lie fully in frame without any
    // further scrolling.
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme, locked'));
    final firstTile = find.byKey(const ValueKey('puzzle-card-animals_1_01'));
    expect(firstTile, findsOneWidget);
    final tileRect = tester.getRect(firstTile);
    final viewRect = tester.getRect(viewport);
    expect(
      tileRect.top,
      greaterThanOrEqualTo(viewRect.top - 0.5),
      reason: 'the first tile starts inside the viewport',
    );
    expect(
      tileRect.bottom,
      lessThanOrEqualTo(viewRect.bottom + 0.5),
      reason: 'the first tile ends inside the viewport',
    );
    expect(tileRect.left, greaterThanOrEqualTo(viewRect.left - 0.5));
    expect(tileRect.right, lessThanOrEqualTo(viewRect.right + 0.5));

    // (ii) Opening B closes A (one drawer at a
    // time) and the post-open scroll anchors B's
    // head at the top of the scroll region (±1 dp).
    await _tapInFrame(tester, find.bySemanticsLabel('Landscapes theme'));
    expect(
      find.byKey(const ValueKey('puzzle-card-animals_1_01')),
      findsNothing,
      reason: 'drawer A closed when B opened',
    );
    // A tile merely scrolled out of a lazy list is
    // also absent; the folio's own expanded state
    // proves A is closed, not just off screen.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Animals theme, locked')),
      isSemantics(
        label: 'Animals theme, locked',
        hasExpandedState: true,
        isExpanded: false,
      ),
      reason: 'folio A states collapsed once B is open',
    );
    expect(
      find.byKey(const ValueKey('puzzle-card-landscapes_1_01')),
      findsOneWidget,
      reason: 'drawer B is open',
    );
    final headRect = tester.getRect(find.bySemanticsLabel('Landscapes theme'));
    expect(
      (headRect.top - tester.getRect(viewport).top).abs(),
      lessThanOrEqualTo(1.0),
      reason: 'the opened folio head is anchored at the viewport top',
    );
  });

  testWidgets(
    'UI5-T1-16 tapping the head of the open folio closes its drawer',
    (tester) async {
      final provider = _FakePuzzleProvider({
        'animals': _fourTiles(locked: const [false, false, true, true]),
      });
      String? selectedTheme;
      await _pumpShelf(
        tester,
        themes: _catalog(
          animals: _themeVm('animals', 'Animals', puzzles: 4, locked: true),
        ),
        puzzleProvider: provider,
        onPuzzle: (_) {},
        onTheme: (id) => selectedTheme = id,
      );
      final head = find.bySemanticsLabel('Animals theme, locked');
      await _tapInFrame(tester, head);
      expect(
        find.byKey(const ValueKey('puzzle-card-animals_1_01')),
        findsOneWidget,
        reason: 'the drawer opened on the first tap',
      );
      expect(selectedTheme, 'animals');

      // The head is anchored at the top after the
      // open, so the second tap lands in frame.
      selectedTheme = null;
      await tester.tap(head);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('puzzle-card-animals_1_01')),
        findsNothing,
        reason: 'the second tap on the open head closed the drawer',
      );
      expect(
        selectedTheme,
        isNull,
        reason: 'a closing tap does not re-report the theme (§2.7.1)',
      );
    },
  );

  testWidgets('UI5-T1-17 system back closes the drawer before it can leave '
      'the Shelf (app root)', (tester) async {
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    await _pumpApp(
      tester,
      dao: dao,
      manifest: _manifestOf([
        _fullRecord('a1p1', 'animals', 'Weaning the Calves'),
      ]),
    );
    expect(find.byType(ThemeSelectScreen), findsOneWidget);

    // Control shot: the result of a system back on
    // a Shelf with no drawer open, recorded in this
    // same case (§4.2).
    final controlResult = await tester.binding.handlePopRoute();
    await _pumpReal(tester);
    expect(find.byType(ThemeSelectScreen), findsOneWidget);

    // Open the Animals drawer. This is the drawer
    // in the Shelf, not a pushed screen.
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme, locked'));
    expect(
      find.byKey(const ValueKey('puzzle-card-a1p1')),
      findsOneWidget,
      reason: 'the drawer is open',
    );

    // First back: the drawer closes, the Shelf
    // stays, and the back is consumed — its result
    // differs from the control shot (a back that
    // closes the drawer AND still exits fails).
    final firstResult = await tester.binding.handlePopRoute();
    await _pumpReal(tester);
    expect(
      firstResult,
      isNot(controlResult),
      reason: 'the first back is handled by the drawer, not the root',
    );
    expect(
      find.byType(ThemeSelectScreen),
      findsOneWidget,
      reason: 'the first back did not leave the Shelf',
    );
    expect(
      find.byKey(const ValueKey('puzzle-card-a1p1')),
      findsNothing,
      reason: 'the first back closed the drawer',
    );

    // Second back, no drawer open: its result
    // equals the control shot exactly.
    final secondResult = await tester.binding.handlePopRoute();
    await _pumpReal(tester);
    expect(secondResult, controlResult);
    expect(
      find.byKey(const ValueKey('puzzle-card-a1p1')),
      findsNothing,
      reason: 'no drawer is open after the second back',
    );
  });

  testWidgets('UI5-T1-18 the drawer holds the extracted tiles: pinned tile '
      'labels from real DAO data (in-progress suffix, seal date), '
      'and a tile tap reports the right asset', (tester) async {
    // Fixture through the REAL DAO on a temp file
    // DB (the UI4-T1-11 pattern): tile 1 solved in
    // jigsaw at X (word solved later at Y — the
    // seal date is X), tile 2 carrying a save whose
    // newest placed map is 1 home piece of 9 = 11%.
    // Local noon keeps the calendar day stable for
    // every UTC offset (the UI4-T1-11 note).
    final x = DateTime(2025, 3, 5, 12);
    final y = DateTime(2025, 9, 20, 12);
    final dao = ProgressDao(openDb());
    final records = [
      _record('animals_1_01', 'animals', title: 'First'),
      _record('animals_1_02', 'animals', title: 'Second'),
      _record('animals_1_03', 'animals', title: 'Third'),
    ];
    final cards = await tester.runAsync(() async {
      await dao.markSolved('animals_1_01', ProgressModes.jigsaw, solvedAt: x);
      await dao.markSolved('animals_1_01', ProgressModes.word, solvedAt: y);
      final ats = await dao.solvedAts();
      return computePuzzleCards(
        'animals',
        assetLoader: _loaderFor(records),
        progressDao: dao,
        ownsBasePack: true,
        freeCount: 2,
        saves: [
          _save('animals_1_02', 3, {
            0: [0, 0],
            1: [1, 0],
          }, _t1),
        ],
        solvedAts: ats,
      );
    });
    expect(cards, isNotNull);
    PuzzleAsset? tapped;
    await _pumpShelf(
      tester,
      themes: _catalog(
        animals: _themeVm('animals', 'Animals', solved: 1, puzzles: 3),
      ),
      puzzleProvider: _FakePuzzleProvider({'animals': cards!}),
      onPuzzle: (asset) => tapped = asset,
    );
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme, 1 solved'));

    // The full §0.3.6 label forms, suffixes
    // included — a copied tile with a shortened
    // label fails here.
    expect(find.bySemanticsLabel('Puzzle 1, First, solved'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Puzzle 2, Second, in progress, 11 percent'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Puzzle 3, Third'), findsOneWidget);
    // The seal carries the earliest solve date,
    // formatted by the tile's own formatter.
    expect(
      find.text('5 Mar 2025'),
      findsOneWidget,
      reason: 'the seal date is the earliest solve across modes',
    );

    await _tapInFrame(
      tester,
      find.byKey(const ValueKey('puzzle-card-animals_1_02')),
    );
    expect(tapped, isNotNull);
    expect(
      tapped!.id,
      'animals_1_02',
      reason: 'a tile tap reports that tile\'s asset',
    );
  });

  testWidgets('UI5-T1-19 the ink line follows the data: after the last free '
      'tile at freeCount 2 and at freeCount 3, absent when owned, '
      'present at freeCount 0', (
      tester,
    ) async {
    const inkLabel = 'The Level 1 Pack unlocks all remaining prints';
    Future<void> pumpWith(List<PuzzleCardViewModel> cards) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await _pumpShelf(
        tester,
        themes: _catalog(animals: _themeVm('animals', 'Animals', puzzles: 4)),
        puzzleProvider: _FakePuzzleProvider({'animals': cards}),
        onPuzzle: (_) {},
      );
      await _tapInFrame(tester, find.bySemanticsLabel('Animals theme'));
    }

    Rect tileRect(int position) => tester.getRect(
      find.byKey(ValueKey('puzzle-card-animals_1_0$position')),
    );

    // (i) freeCount 2, unowned: the line sits
    // after tile 2, before the first locked tile,
    // carrying exactly the C9 text as a static
    // semantics node (§0.3.5).
    await pumpWith(_fourTiles(locked: const [false, false, true, true]));
    final line = find.bySemanticsLabel(inkLabel);
    expect(line, findsOneWidget);
    final lineRect = tester.getRect(line);
    expect(
      lineRect.top,
      greaterThanOrEqualTo(tileRect(2).bottom - 0.5),
      reason: 'the line follows the last free tile (position 2)',
    );
    expect(
      lineRect.bottom,
      lessThanOrEqualTo(tileRect(3).top + 0.5),
      reason: 'the line precedes the first locked tile (position 3)',
    );

    // (ii) freeCount 3: the line moves with the
    // data — a line pinned "after tile 2" fails.
    await pumpWith(_fourTiles(locked: const [false, false, false, true]));
    expect(line, findsOneWidget);
    final lineRect3 = tester.getRect(line);
    expect(
      lineRect3.top,
      greaterThanOrEqualTo(tileRect(3).bottom - 0.5),
      reason: 'at freeCount 3 the line follows tile 3',
    );
    expect(
      lineRect3.bottom,
      lessThanOrEqualTo(tileRect(4).top + 0.5),
      reason: 'at freeCount 3 the line precedes tile 4',
    );

    // (iii) Owned: no line, no lock badge anywhere
    // in the drawer (Q4.2).
    await pumpWith(_fourTiles(locked: const [false, false, false, false]));
    expect(line, findsNothing, reason: 'no ink line when nothing is locked');
    expect(
      find.bySemanticsLabel(RegExp(r', locked$')),
      findsNothing,
      reason: 'no locked tile in an owned drawer',
    );
    expect(
      find.byIcon(Icons.lock),
      findsNothing,
      reason: 'no lock badge in an owned drawer',
    );

    // (iv) freeCount 0, unowned: no free tile at
    // all — the line still appears, ahead of the
    // first locked tile (SỬA-KHÓA CÓ KIỂM SOÁT,
    // soát feat A1b Mục 1: the line's condition
    // is locked tiles existing, not a free band
    // before them; the pre-fix code gated the
    // line on a non-empty free band, so this
    // part is red there).
    await pumpWith(_fourTiles(locked: const [true, true, true, true]));
    expect(
      line,
      findsOneWidget,
      reason: 'the ink line appears even when no tile is free',
    );
    final lineRect0 = tester.getRect(line);
    expect(
      lineRect0.bottom,
      lessThanOrEqualTo(tileRect(1).top + 0.5),
      reason: 'at freeCount 0 the line precedes the first (locked) tile',
    );
  });

  testWidgets('UI5-FIX-A1a-C1 switching folios after a failed drawer load '
      'releases the failed theme: its next open loads again', (
      tester,
    ) async {
    // SỬA-KHÓA CÓ KIỂM SOÁT (soát feat A1a, mục
    // C-1): the case the review asked for. A
    // failed load is cached as an empty drawer;
    // the close-and-reopen road releases it
    // (INT-NG-06), but switching straight to
    // another folio never passed through the
    // close path, so the failed theme stayed
    // empty for the screen's whole life.
    final provider = _FlakyPuzzleProvider(
        {
          'animals': _fourTiles(locked: const [false, false, false, false]),
          'landscapes': [_tile('landscapes_1_01', 'landscapes', 'First', 1)],
        },
        failTheme: 'animals',
      );
    await _pumpShelf(
      tester,
      themes: _catalog(animals: _themeVm('animals', 'Animals', puzzles: 4)),
      puzzleProvider: provider,
      onPuzzle: (_) {},
    );
    // Open Animals: the first load fails, the
    // drawer shows empty.
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme'));
    expect(provider.callsByTheme['animals'], 1);
    expect(
      find.byKey(const ValueKey('puzzle-card-animals_1_01')),
      findsNothing,
      reason: 'the failed load leaves the drawer empty',
    );
    // Switch straight to Landscapes (no close).
    await _tapInFrame(tester, find.bySemanticsLabel('Landscapes theme'));
    expect(provider.callsByTheme['landscapes'], 1);
    // Reopen Animals: the failure was released
    // on the switch, so the load runs again and
    // the tiles land.
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme'));
    expect(
      provider.callsByTheme['animals'],
      2,
      reason: 'the next open of a failed theme loads again',
    );
    expect(
      find.byKey(const ValueKey('puzzle-card-animals_1_01')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI5-T1-20 the drawer drops 2 columns to 1 at text ratio 1.4 '
      'measured at the base size 14: linear fixtures at 1.3 / 1.4 / '
      '1.5 and two non-linear scalers disagreeing between 14 and 28', (
    tester,
  ) async {
    // Column count read from the first row's tile
    // rects: tiles sharing tile 1's top (±1 dp)
    // are its row mates.
    int columns() {
      final first = tester.getRect(
        find.byKey(const ValueKey('puzzle-card-animals_1_01')),
      );
      var count = 0;
      for (var i = 1; i <= 4; i++) {
        final rect = tester.getRect(
          find.byKey(ValueKey('puzzle-card-animals_1_0$i')),
        );
        if ((rect.top - first.top).abs() <= 1.0) count++;
      }
      return count;
    }

    Future<void> pumpWithScaler(TextScaler scaler) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await _pumpShelf(
        tester,
        themes: _catalog(animals: _themeVm('animals', 'Animals', puzzles: 4)),
        puzzleProvider: _FakePuzzleProvider({
          'animals': _fourTiles(locked: const [false, false, false, false]),
        }),
        onPuzzle: (_) {},
        textScaler: scaler,
      );
      await _tapInFrame(tester, find.bySemanticsLabel('Animals theme'));
    }

    // (i) Linear fixtures around the threshold.
    await pumpWithScaler(const TextScaler.linear(1.3));
    expect(columns(), 2, reason: 'ratio 1.3 keeps two columns');
    await pumpWithScaler(const TextScaler.linear(1.4));
    expect(columns(), 1, reason: 'ratio 1.4 drops to one column');
    await pumpWithScaler(const TextScaler.linear(1.5));
    expect(columns(), 1, reason: 'ratio 1.5 stays at one column');

    // (ii) Non-linear fixtures installed by this
    // file: the ratio AT 14 decides, the ratio at
    // 28 disagrees in both directions. A threshold
    // measured at scale(28)/28 fails one of these.
    const atThreshold = _PiecewiseTextScaler(at14: 19.6, at28: 33.6);
    expect(atThreshold.scale(14), 19.6);
    expect(atThreshold.scale(28), 33.6);
    await pumpWithScaler(atThreshold);
    expect(
      columns(),
      1,
      reason:
          'scale(14)/14 == 1.4 drops to one column even though '
          'scale(28)/28 == 1.2',
    );
    const belowThreshold = _PiecewiseTextScaler(at14: 18.2, at28: 42.0);
    expect(belowThreshold.scale(14), 18.2);
    expect(belowThreshold.scale(28), 42.0);
    await pumpWithScaler(belowThreshold);
    expect(
      columns(),
      2,
      reason:
          'scale(14)/14 == 1.3 keeps two columns even though '
          'scale(28)/28 == 1.5',
    );
  });

  testWidgets('UI5-T1-21 the folio label stays byte-identical to UI-4 and the '
      'drawer state rides the expanded semantics property only when '
      'the drawer is wired (§0.3.1)', (tester) async {
    final handle = tester.ensureSemantics();
    const label = 'Animals theme, 1 solved, locked';
    final folio = find.bySemanticsLabel(label);
    await _pumpShelf(
      tester,
      themes: _catalog(
        animals: _themeVm(
          'animals',
          'Animals',
          solved: 1,
          puzzles: 4,
          locked: true,
        ),
      ),
      puzzleProvider: _FakePuzzleProvider({
        'animals': _fourTiles(locked: const [false, false, true, true]),
      }),
      onPuzzle: (_) {},
    );
    expect(folio, findsOneWidget);
    // Equality, not startsWith: the label string
    // itself is the UI-4 form, byte for byte.
    expect(
      tester.getSemantics(folio).getSemanticsData().label,
      label,
      reason: 'the folio label is exactly the UI-4 form',
    );
    expect(
      tester.getSemantics(folio),
      isSemantics(label: label, hasExpandedState: true, isExpanded: false),
      reason: 'a wired folio starts collapsed, stated as a property',
    );

    await _tapInFrame(tester, folio);
    expect(
      tester.getSemantics(folio).getSemanticsData().label,
      label,
      reason: 'opening the drawer adds no word to the label',
    );
    expect(
      tester.getSemantics(folio),
      isSemantics(label: label, hasExpandedState: true, isExpanded: true),
      reason: 'the open state is the expanded property, nothing else',
    );

    await tester.tap(folio);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(folio).getSemanticsData().label, label);
    expect(
      tester.getSemantics(folio),
      isSemantics(label: label, hasExpandedState: true, isExpanded: false),
      reason: 'closing flips the property back',
    );

    // Unwired pump (the locked-fixture mode of
    // §2.4.2): the label is the same UI-4 form and
    // the node carries NO expanded state at all.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await _pumpShelf(
      tester,
      themes: _catalog(
        animals: _themeVm(
          'animals',
          'Animals',
          solved: 1,
          puzzles: 4,
          locked: true,
        ),
      ),
    );
    expect(folio, findsOneWidget);
    expect(tester.getSemantics(folio).getSemanticsData().label, label);
    expect(
      tester.getSemantics(folio),
      isSemantics(label: label, hasExpandedState: false),
      reason: 'no expanded property when the drawer is not wired',
    );
    handle.dispose();
  });

  testWidgets('UI5-T1-22 deep returns + theme_selected counting: (i) one '
      'event per opening tap at the app root, none on close; '
      '(ii) openThemeId initialisation fires neither callback; '
      '(iii) completing a puzzle returns to the Shelf with its '
      'drawer open and fresh counts', (tester) async {
    _useEmulatorSurface(tester);
    final manifest = _manifestOf([
      _fullRecord('a1p1', 'animals', 'Weaning the Calves'),
      _fullRecord('landscapes_1_01', 'landscapes', 'The Oxbow'),
    ]);

    // (i) App root, fake analytics injected into
    // MyApp (the analytics_flow_test pattern):
    // theme_selected counts opening taps only.
    final sink = FakeAnalyticsSink();
    final dao = ProgressDao(openDb());
    await _pumpApp(
      tester,
      dao: dao,
      manifest: manifest,
      analytics: SinkAnalyticsService(sink),
    );
    List<RecordedAnalyticsEvent> themeEvents() => [
      for (final event in sink.events)
        if (event.name == 'theme_selected') event,
    ];
    expect(themeEvents(), isEmpty);
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme, locked'));
    expect(themeEvents(), hasLength(1));
    expect(themeEvents().single.parameters, {'theme_id': 'animals'});
    // Opening a second theme while the first is
    // open fires exactly once, for the second.
    await _tapInFrame(
      tester,
      find.bySemanticsLabel('Landscapes theme, locked'),
    );
    expect(themeEvents(), hasLength(2));
    expect(themeEvents().last.parameters, {'theme_id': 'landscapes'});
    // Closing that drawer fires nothing.
    await _tapInFrame(
      tester,
      find.bySemanticsLabel('Landscapes theme, locked'),
    );
    expect(
      themeEvents(),
      hasLength(2),
      reason: 'a closing tap never fires theme_selected',
    );

    // (ii) Standalone: initialising from
    // openThemeId opens that drawer silently —
    // neither onThemeSelected nor
    // onOpenThemeChanged fires for the initial
    // open (§2.7.3).
    var themeCalls = 0;
    var openChangedCalls = 0;
    String? lastOpenChanged;
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await _pumpShelf(
      tester,
      themes: _catalog(
        animals: _themeVm('animals', 'Animals', puzzles: 4, locked: true),
      ),
      puzzleProvider: _FakePuzzleProvider({
        'landscapes': [_tile('landscapes_1_01', 'landscapes', 'The Oxbow', 1)],
      }),
      onPuzzle: (_) {},
      onTheme: (_) => themeCalls++,
      openThemeId: 'landscapes',
      onOpenChanged: (id) {
        openChangedCalls++;
        lastOpenChanged = id;
      },
    );
    expect(
      find.byKey(const ValueKey('puzzle-card-landscapes_1_01')),
      findsOneWidget,
      reason: 'the named drawer starts open',
    );
    expect(themeCalls, 0, reason: 'no onThemeSelected for an initial open');
    expect(
      openChangedCalls,
      0,
      reason: 'no onOpenThemeChanged for an initial open',
    );
    // Positive control: both callbacks are wired —
    // a user tap on another folio does fire them,
    // so the zeros above are not vacuous.
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme, locked'));
    expect(themeCalls, 1, reason: 'a user opening tap reports the theme');
    expect(
      openChangedCalls,
      greaterThanOrEqualTo(1),
      reason: 'a user opening tap reports the open change',
    );
    expect(lastOpenChanged, 'animals');

    // (iii) The completion road (the
    // completion_flow_test pattern): open the
    // Animals drawer, play a1p1 to completion,
    // "Back to themes" — the Shelf returns with
    // the Animals drawer open, the solved seal on
    // the tile, the folio count advanced, and no
    // extra theme_selected for the return.
    final sink3 = FakeAnalyticsSink();
    final dao3 = ProgressDao(openDb());
    await _pumpApp(
      tester,
      dao: dao3,
      manifest: manifest,
      analytics: SinkAnalyticsService(sink3),
    );
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme, locked'));
    int themeCount() =>
        sink3.events.where((e) => e.name == 'theme_selected').length;
    expect(themeCount(), 1, reason: 'the one opening tap of this part');
    final countBeforeLeaving = themeCount();
    await _solveA1p1FromDrawer(tester);
    await tester.tap(find.text('Back to themes'));
    await _pumpReal(tester);
    expect(find.byType(ThemeSelectScreen), findsOneWidget);
    expect(
      find.bySemanticsLabel('Puzzle 1, Weaning the Calves, solved'),
      findsOneWidget,
      reason: 'the drawer is open on return, its tile already sealed',
    );
    expect(
      find.bySemanticsLabel('Animals theme, 1 solved, locked'),
      findsOneWidget,
      reason: 'the folio count was reloaded, not left stale',
    );
    expect(
      themeCount(),
      countBeforeLeaving,
      reason: 'the deep return fires no theme_selected',
    );
  });

  testWidgets('UI5-T1-23 a cold start opens no drawer, even when a game is '
      'in progress in the Desk\'s theme', (tester) async {
    final handle = tester.ensureSemantics();
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    // An in-progress Animals board: piece 0 home,
    // piece 1 misplaced — 1 of 9 home = 11%.
    await dao.saveInProgress(
      _save('a1p1', 3, {
        0: [0, 0],
        1: [1, 0],
      }, _t1),
    );
    await _pumpApp(
      tester,
      dao: dao,
      manifest: _manifestOf([
        _fullRecord('a1p1', 'animals', 'Weaning the Calves'),
      ]),
    );
    // The Desk shows the in-progress game (its
    // Continue form on this branch)…
    expect(
      find.bySemanticsLabel('Continue, Weaning the Calves, 11 percent'),
      findsOneWidget,
      reason: 'the Desk carries the in-progress game',
    );
    // …but its theme's drawer stays closed (Q3.1):
    // the folio states collapsed and no tile of
    // the drawer is built.
    final folio = find.bySemanticsLabel('Animals theme, locked');
    expect(folio, findsOneWidget);
    expect(
      tester.getSemantics(folio),
      isSemantics(
        label: 'Animals theme, locked',
        hasExpandedState: true,
        isExpanded: false,
      ),
      reason: 'a cold start never auto-opens a drawer',
    );
    expect(
      find.byKey(const ValueKey('puzzle-card-a1p1')),
      findsNothing,
      reason: 'no drawer tile is built on a cold start',
    );
    expect(find.bySemanticsLabel(RegExp(r'^Puzzle \d')), findsNothing);
    handle.dispose();
  });

  testWidgets('UI5-T1-24 a locked tile in the drawer opens the Store; '
      'returning from the Store keeps that drawer open', (tester) async {
    _useEmulatorSurface(tester);
    final dao = ProgressDao(openDb());
    await _pumpApp(
      tester,
      dao: dao,
      manifest: _manifestOf([
        _fullRecord('a1p1', 'animals', 'Weaning the Calves'),
        _fullRecord('a1p2', 'animals', 'The Horse Fair'),
        _fullRecord('a1p3', 'animals', 'Ducks Resting in Sunshine'),
      ]),
      storeService: FakeStoreService(item: _storeItem),
    );
    // Unowned, freeCount 2: tile 3 is the locked
    // one. Open the Animals drawer in the Shelf.
    await _tapInFrame(tester, find.bySemanticsLabel('Animals theme, locked'));
    expect(
      find.bySemanticsLabel('Puzzle 3, Ducks Resting in Sunshine, locked'),
      findsOneWidget,
    );
    await _tapInFrame(tester, find.byKey(const ValueKey('puzzle-card-a1p3')));
    await _pumpReal(tester);
    expect(
      find.byType(StoreScreen),
      findsOneWidget,
      reason: 'a locked tile tap goes to the Store (E2 guard)',
    );
    expect(
      find.byType(ModeSelectScreen),
      findsNothing,
      reason: 'a locked tile never reaches mode select',
    );

    // Back from the Store: the Shelf reloads with
    // the same drawer still open (§2.7 E7).
    await tester.binding.handlePopRoute();
    await _pumpReal(tester);
    expect(find.byType(ThemeSelectScreen), findsOneWidget);
    expect(
      find.bySemanticsLabel('Puzzle 3, Ducks Resting in Sunshine, locked'),
      findsOneWidget,
      reason: 'the drawer of the locked tile\'s theme is still open',
    );
    expect(find.byKey(const ValueKey('puzzle-card-a1p1')), findsOneWidget);
  });
}
