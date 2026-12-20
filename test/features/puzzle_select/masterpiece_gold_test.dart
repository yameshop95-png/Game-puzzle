// Contract UI-3.1 §4 widget tests — the gold
// masterpiece treatment on the puzzle-select
// tile: gold border + disc pill before play, the
// gold double-ring seal after solving, ordinary
// tiles untouched. Written and hash-locked BEFORE
// the implementation exists (stacked-PR process):
// on the test branch the tile still uses the
// primary colour and the ordinary seal, so the
// gold cases are RED by design; the ordinary-tile
// case is a green-by-design guard. The Generator
// must not edit, skip, or loosen these tests.
//
// Feat symbols this file assumes, all required by
// the contract:
// - the tile border and pill read the
//   `masterpieceGold` token (§2.3); the pill is
//   disc + 1.5dp gold border + ink text;
// - the gold seal variant carries
//   `ValueKey('tile-seal-masterpiece')` and two
//   gold rings (outer 2dp, inner 1dp, §2.4) — the
//   cases below read widget STRUCTURE (keys,
//   borders, text styles), never pixels.
// - "is a masterpiece" is the manifest flag on
//   the asset, never the position (§1.3): the
//   fixtures put a flagged asset at position 7
//   and an unflagged one at position 24, and the
//   behaviour must follow the flag (the §5
//   position mutant).
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

const _goldSealKey = ValueKey('tile-seal-masterpiece');

PuzzleAsset _asset(String id, String title, {bool masterpiece = false}) =>
    PuzzleAsset(
      id: id,
      theme: 'animals',
      level: 1,
      title: title,
      textEn: 'A sentence for $id.',
      textEnWord: 'A sentence for $id.',
      masterpiece: masterpiece,
      playPath: 'packs/animals/1/$id/play.webp',
      thumbPath: 'packs/animals/1/$id/thumb.webp',
      creator: 'A Creator',
      institution: 'A Museum',
    );

PuzzleCardViewModel _card(
  String id,
  String title,
  int position, {
  bool solved = false,
  bool locked = false,
  bool masterpiece = false,
  DateTime? solvedAt,
}) {
  return PuzzleCardViewModel(
    asset: _asset(id, title, masterpiece: masterpiece),
    position: position,
    solved: solved,
    locked: locked,
    solvedAt: solvedAt,
  );
}

class _FakeProvider implements PuzzleProgressProvider {
  _FakeProvider(this.cards);

  final List<PuzzleCardViewModel> cards;

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => cards;
}

/// UI-5 §1.5 group B: the tiles now live in the
/// Animals drawer of the Shelf. The theme fake
/// mirrors the card fixture's counts and leaves
/// the folio's optional masterpiece fields at
/// their defaults, so the only masterpiece
/// signals on the surface are the tiles' own.
class _FakeThemeProvider implements ThemeProgressProvider {
  _FakeThemeProvider(this.themes);

  final List<ThemeViewModel> themes;

  @override
  Future<List<ThemeViewModel>> loadThemes() async => themes;
}

ThemeViewModel _animalsTheme(List<PuzzleCardViewModel> cards) =>
    ThemeViewModel(
      themeId: 'animals',
      displayName: 'Animals',
      puzzleCount: cards.length,
      solvedCount: cards.where((c) => c.solved).length,
      nextLevelLocked: false,
    );

Future<MemoryImage> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 300, 300),
    Paint()..color = const Color(0xFF5F7355),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(300, 300);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<void> _pumpScreen(
  WidgetTester tester,
  List<PuzzleCardViewModel> cards,
) async {
  tester.view.physicalSize = const Size(800, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // UI-5 §1.5 group B: the surface is now the
  // Shelf with the Animals drawer open over the
  // same tile grid; tile images arrive through
  // the production path (no imageFor on the
  // Shelf). The generated image is still
  // precached against the Shelf element so the
  // fixture's decode step stays exercised.
  final testImage = (await tester.runAsync(_testImage))!;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: ThemeSelectScreen(
        provider: _FakeThemeProvider([_animalsTheme(cards)]),
        onThemeSelected: (_) {},
        puzzleProvider: _FakeProvider(cards),
        onPuzzleSelected: (_) {},
        openThemeId: 'animals',
      ),
    ),
  );
  await tester.runAsync(
    () => precacheImage(
      testImage,
      tester.element(find.byType(ThemeSelectScreen)),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _cardFinder(String id) => find.byKey(ValueKey('puzzle-card-$id'));

BorderSide _cardBorder(String id, WidgetTester tester) {
  final card = tester.widget<Card>(_cardFinder(id));
  return (card.shape! as RoundedRectangleBorder).side;
}

Finder _pillText(String id) =>
    find.descendant(of: _cardFinder(id), matching: find.text('Masterpiece'));

Finder _pillBox(String id) => find.ancestor(
  of: _pillText(id),
  matching: find.byType(Container),
);

/// Every circular bordered decoration inside
/// [within] — the seal rings, read structurally.
List<Border> _circleBorders(Finder within, WidgetTester tester) {
  final borders = <Border>[];
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: within, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is BoxDecoration &&
        decoration.shape == BoxShape.circle &&
        decoration.border != null) {
      borders.add(decoration.border! as Border);
    }
  }
  return borders;
}

Color? _pfColor(String id, WidgetTester tester) {
  final pf = find.descendant(of: _cardFinder(id), matching: find.text('PF'));
  return tester.widget<Text>(pf).style?.color;
}

void main() {
  final tokens = PaperFoxTokens.light;

  testWidgets('UI31-T1-05 masterpiece tile is gold before play', (
    tester,
  ) async {
    await _pumpScreen(tester, [
      // Flagged, but NOT at position 24: the gold
      // must follow the flag (§1.3, §5 mutant).
      _card('animals_1_07', 'Eta', 7, masterpiece: true),
      // At position 24 but NOT flagged: no gold.
      _card('animals_1_24', 'Omega', 24),
    ]);

    final border = _cardBorder('animals_1_07', tester);
    expect(border.color, tokens.masterpieceGold);
    expect(border.width, 2);
    expect(_pillText('animals_1_07'), findsOneWidget);
    expect(
      tester.widget<Text>(_pillText('animals_1_07')).style?.color,
      tokens.ink,
      reason: 'pill text is ink (never small text on gold, §2.3)',
    );
    final pill = tester.widget<Container>(_pillBox('animals_1_07'));
    final pillDecoration = pill.decoration! as BoxDecoration;
    expect(pillDecoration.color, tokens.disc);
    expect(pillDecoration.border?.top.color, tokens.masterpieceGold);
    expect(pillDecoration.border?.top.width, 1.5);
    expect(
      find.bySemanticsLabel('Puzzle 7, masterpiece' /* SHELF-VIS-1 §4.12 re-lock: title hidden */),
      findsOneWidget,
    );

    // The unflagged position-24 tile stays
    // ordinary in every signal.
    final plainBorder = _cardBorder('animals_1_24', tester);
    expect(plainBorder.color, tokens.edge);
    expect(plainBorder.width, 1);
    expect(_pillText('animals_1_24'), findsNothing);
    expect(find.bySemanticsLabel('Puzzle 24, Omega'), findsOneWidget);
  });

  testWidgets('UI31-T1-06 ordinary tiles keep the UI-4 treatment', (
    tester,
  ) async {
    final solvedAt = DateTime(2026, 12, 5);
    await _pumpScreen(tester, [
      _card('animals_1_01', 'Alpha', 1),
      _card('animals_1_02', 'Beta', 2, solved: true, solvedAt: solvedAt),
    ]);

    final border = _cardBorder('animals_1_01', tester);
    expect(border.color, tokens.edge);
    expect(border.width, 1);
    expect(_pillText('animals_1_01'), findsNothing);
    expect(
      find.descendant(of: _cardFinder('animals_1_01'), matching: find.text('PF')),
      findsNothing,
    );

    // Solved ordinary tile: the single-ring fox
    // seal and the date, exactly as UI-4 shipped.
    expect(_pfColor('animals_1_02', tester), tokens.tertiaryFox);
    final rings = _circleBorders(_cardFinder('animals_1_02'), tester);
    expect(rings, hasLength(1));
    expect(rings.single.top.color, tokens.tertiaryFox);
    expect(rings.single.top.width, 2);
    expect(
      find.descendant(
        of: _cardFinder('animals_1_02'),
        matching: find.byKey(_goldSealKey),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: _cardFinder('animals_1_02'),
        matching: find.text(formatSolvedDate(solvedAt)),
      ),
      findsOneWidget,
    );
  });

  testWidgets('UI31-T1-07 solved masterpiece tile carries the gold seal', (
    tester,
  ) async {
    final solvedAt = DateTime(2026, 12, 5);
    await _pumpScreen(tester, [
      _card(
        'animals_1_24',
        'Omega',
        24,
        solved: true,
        masterpiece: true,
        solvedAt: solvedAt,
      ),
      _card('animals_1_08', 'Eta', 8, masterpiece: true),
      _card(
        'animals_1_09',
        'Theta',
        9,
        solved: true,
        locked: true,
        masterpiece: true,
        solvedAt: solvedAt,
      ),
    ]);

    // Solved masterpiece: the gold variant, found
    // by its key, with TWO gold rings (outer 2dp,
    // inner 1dp — §2.4) and a gold monogram; the
    // completion date still shows.
    expect(
      find.descendant(of: _cardFinder('animals_1_24'), matching: find.byKey(_goldSealKey)),
      findsOneWidget,
    );
    final goldRings = _circleBorders(_cardFinder('animals_1_24'), tester)
        .where((b) => b.top.color == tokens.masterpieceGold)
        .toList();
    expect(
      goldRings,
      hasLength(2),
      reason: 'the gold seal is a double ring, not a recolour',
    );
    expect(
      goldRings.map((b) => b.top.width),
      containsAll(<double>[2.0, 1.0]),
    );
    expect(_pfColor('animals_1_24', tester), tokens.masterpieceGold);
    expect(
      find.descendant(
        of: _cardFinder('animals_1_24'),
        matching: find.text(formatSolvedDate(solvedAt)),
      ),
      findsOneWidget,
    );

    // Unsolved masterpiece: no seal of any kind.
    expect(
      find.descendant(of: _cardFinder('animals_1_08'), matching: find.byKey(_goldSealKey)),
      findsNothing,
    );
    expect(
      find.descendant(of: _cardFinder('animals_1_08'), matching: find.text('PF')),
      findsNothing,
    );

    // Locked AND solved: the lock wins (UI-4
    // appendix) — no gold seal.
    expect(
      find.bySemanticsLabel('Puzzle 9, Theta, masterpiece, locked'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _cardFinder('animals_1_09'),
        matching: find.byIcon(Icons.lock),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _cardFinder('animals_1_09'), matching: find.byKey(_goldSealKey)),
      findsNothing,
    );
    expect(
      find.descendant(of: _cardFinder('animals_1_09'), matching: find.text('PF')),
      findsNothing,
    );
  });
}
