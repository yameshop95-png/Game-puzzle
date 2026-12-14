// Contract UI-3.1 §4 widget tests — the
// masterpiece completion: its own ritual inside
// its own cap, the gold seal variant, the three
// tiers landing on one final state, reduced
// motion, the new goldens, 200% text, cross-theme
// geometry, and the words path. Written and
// hash-locked BEFORE the implementation exists
// (stacked-PR process): on the test branch the
// screen ignores the masterpiece flag entirely
// (test-stack stub), so every case here is RED
// by design on the missing gold behaviour. The
// Generator must not edit, skip, or loosen these
// tests.
//
// Feat symbols this file assumes, all required
// by the contract:
// - `CompletionScreen.isMasterpiece` (§2.5);
// - the gold seal variant: the outer seal keeps
//   `ValueKey('completion-seal')`, its direct
//   child carries
//   `ValueKey('completion-seal-masterpiece')`
//   (§2.4);
// - the "brighten" layer of the masterpiece
//   ritual wraps the gold decoration in a
//   Transform that is a DESCENDANT of the keyed
//   seal. The contract (§4.2, the masterpiece
//   ritual case, part a) requires a key on that
//   layer but does not name it; this test stack
//   pins the name `completion-seal-glow` — the
//   feat must use exactly this key, and the
//   layer must be in the tree at the ritual's
//   50% mark (it is one Interval-driven layer of
//   the single controller, present from frame
//   one, not inserted only for its phase);
// - at the 50% mark the masterpiece seal subtree
//   carries exactly ONE more Transform/Opacity
//   layer than the ordinary seal subtree at its
//   own 50% mark (the brighten Transform; the
//   disc opacity never changes, §2.5) — the
//   number this stack pins under the contract's
//   "PR test pins the count" clause.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

const _story =
    'A lion stares straight at you, calm as a house cat, while '
    'a leopard, a wolf and a lamb rest side by side.';

const _seal = ValueKey('completion-seal');
const _sealMasterpiece = ValueKey('completion-seal-masterpiece');
const _glow = ValueKey('completion-seal-glow');

/// The real landmarks_1_24 story (667 characters) —
/// the longest story in the shipped manifest.
String _longestStory() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == 'landmarks_1_24') {
      return (record['text'] as Map<String, dynamic>)['en'] as String;
    }
  }
  throw StateError('landmarks_1_24 not found in the manifest');
}

/// A thresholds value read from the single
/// source — caps are never hard-coded in a test.
int _thresholdMs(String key) {
  final body = File('harness/thresholds.yaml').readAsStringSync();
  final match = RegExp('$key:\\s*(\\d+)').firstMatch(body);
  if (match == null) {
    throw StateError('$key not found in thresholds.yaml');
  }
  return int.parse(match.group(1)!);
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

void _useSurface(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  bool isMasterpiece = true,
  String puzzleName = 'Peaceable Kingdom',
  String? story = _story,
  bool dark = false,
  bool disableAnimations = false,
  bool accessibleNavigation = false,
  bool textScale200 = false,
  VoidCallback? onPlayAgain,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: disableAnimations,
            accessibleNavigation: accessibleNavigation,
            textScaler: textScale200
                ? const TextScaler.linear(2.0)
                : MediaQuery.of(context).textScaler,
          ),
          child: CompletionScreen(
            key: UniqueKey(),
            puzzleName: puzzleName,
            elapsed: const Duration(seconds: 298),
            isMasterpiece: isMasterpiece,
            onPlayAgain: onPlayAgain,
            image: MemoryImage(_onePixelPng),
            story: story,
          ),
        ),
      ),
    ),
  );
}

/// Transform + Opacity WIDGETS inside the keyed
/// seal — the ritual layers the seal itself
/// carries (the fade/scale transitions sit ABOVE
/// the keyed box and are not counted here).
int _sealLayerCount(WidgetTester tester) {
  var count = 0;
  count += tester
      .widgetList(
        find.descendant(of: find.byKey(_seal), matching: find.byType(Transform)),
      )
      .length;
  count += tester
      .widgetList(
        find.descendant(of: find.byKey(_seal), matching: find.byType(Opacity)),
      )
      .length;
  return count;
}

void _expectGoldSeal() {
  expect(find.byKey(_sealMasterpiece), findsOneWidget);
  expect(
    find.descendant(
      of: find.byKey(_seal),
      matching: find.byKey(_sealMasterpiece),
    ),
    findsOneWidget,
    reason: 'the gold variant hangs directly under the keyed seal (§2.4)',
  );
}

/// No text on the completion screen may be
/// coloured with the gold token (the §2.6 rule:
/// gold is graphics/UI, never text). Walks every
/// RichText span tree EXCEPT the seal's own: the
/// seal monogram is seal graphics, and §0.4(a)
/// REQUIRES it in gold — the ban is on the
/// screen's real text (name, story, Time,
/// buttons).
void _expectNoGoldText(WidgetTester tester, Color gold) {
  final sealTexts = tester
      .elementList(
        find.descendant(of: find.byKey(_seal), matching: find.byType(RichText)),
      )
      .toSet();
  for (final element in tester.elementList(find.byType(RichText))) {
    if (sealTexts.contains(element)) {
      continue;
    }
    final richText = element.widget as RichText;
    // TextSpan.visitChildren already walks the
    // whole span tree (it invokes the visitor on
    // every span, itself included) — a flat
    // visitor, no manual recursion.
    richText.text.visitChildren((span) {
      expect(
        span.style?.color,
        isNot(gold),
        reason: 'no completion-screen text may use the gold token',
      );
      return true;
    });
  }
}

/// Ordered semantics labels with state flags, the
/// UI-2 invariance pattern.
List<String> _semanticsLabels(WidgetTester tester) {
  final handle = tester.ensureSemantics();
  final labels = <String>[];
  void walk(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty) {
      final flags = data.flagsCollection;
      labels.add(
        '${data.label}'
        '|checked=${flags.isChecked}'
        '|selected=${flags.isSelected}'
        '|toggled=${flags.isToggled}',
      );
    }
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  final root = tester.binding.pipelineOwner.semanticsOwner?.rootSemanticsNode;
  if (root != null) {
    walk(root);
  }
  handle.dispose();
  return labels;
}

// --- Puzzle-select fixtures (for the two cases
// that span both screens; the tile file carries
// its own fuller set). ---

PuzzleAsset _tileAsset(String id, String title, {bool masterpiece = false}) =>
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

class _FakeProvider implements PuzzleProgressProvider {
  _FakeProvider(this.cards);

  final List<PuzzleCardViewModel> cards;

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => cards;
}

Future<MemoryImage> _tileImage() async {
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

/// UI-5 §1.5 group B: the tile surface inside
/// this completion harness is now the Shelf with
/// the Animals drawer open over the same tile
/// grid. The theme fake mirrors the card fixture's
/// counts and leaves the folio's optional
/// masterpiece fields at their defaults, so the
/// only "Masterpiece" pill on the surface is the
/// tile's own.
class _FakeThemeProvider implements ThemeProgressProvider {
  _FakeThemeProvider(this.themes);

  final List<ThemeViewModel> themes;

  @override
  Future<List<ThemeViewModel>> loadThemes() async => themes;
}

Future<void> _pumpTiles(
  WidgetTester tester,
  List<PuzzleCardViewModel> cards, {
  bool dark = false,
  bool textScale200 = false,
  void Function(PuzzleAsset)? onSelected,
}) async {
  final testImage = (await tester.runAsync(_tileImage))!;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: textScale200
                ? const TextScaler.linear(2.0)
                : MediaQuery.of(context).textScaler,
          ),
          child: ThemeSelectScreen(
            provider: _FakeThemeProvider([
              ThemeViewModel(
                themeId: 'animals',
                displayName: 'Animals',
                puzzleCount: cards.length,
                solvedCount: cards.where((c) => c.solved).length,
                nextLevelLocked: false,
              ),
            ]),
            onThemeSelected: (_) {},
            puzzleProvider: _FakeProvider(cards),
            onPuzzleSelected: onSelected ?? (_) {},
            openThemeId: 'animals',
          ),
        ),
      ),
    ),
  );
  // The Shelf has no imageFor: tile images arrive
  // through the production path. The generated
  // image is still precached against the Shelf
  // element so the fixture's decode step stays
  // exercised, as on the old surface.
  await tester.runAsync(
    () => precacheImage(
      testImage,
      tester.element(find.byType(ThemeSelectScreen)),
    ),
  );
  await tester.pumpAndSettle();
}

PuzzleCardViewModel _masterpieceTile() => PuzzleCardViewModel(
  asset: _tileAsset('animals_1_24', 'Omega', masterpiece: true),
  position: 24,
  solved: false,
  locked: false,
);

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

  tearDown(() {
    CompletionScreen.debugRitualTierOverride = null;
  });

  testWidgets('UI31-T1-08 masterpiece ritual inside its own cap', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    final cap = _thresholdMs('ritual_masterpiece_max_ms');
    // The masterpiece controller total is the cap
    // minus the 200ms settle margin (§0.5: 2800 of
    // 3000); the 50% marks below derive from the
    // two totals, never from a guessed number.
    const masterpieceTotal = 2800;
    const ordinaryTotal = 1800;

    // Baseline: the ordinary seal's own layer
    // count at the ordinary ritual's 50% mark.
    await _pumpScreen(tester, isMasterpiece: false);
    await tester.pump(const Duration(milliseconds: ordinaryTotal ~/ 2));
    final ordinaryLayers = _sealLayerCount(tester);

    await _pumpScreen(tester, isMasterpiece: true);
    await tester.pump(const Duration(milliseconds: masterpieceTotal ~/ 2));

    // (a) The brighten layer is in the tree, under
    // the seal, and the seal subtree carries
    // exactly one more Transform/Opacity layer
    // than the ordinary seal's.
    expect(find.byKey(_glow), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(_seal), matching: find.byKey(_glow)),
      findsOneWidget,
    );
    expect(
      _sealLayerCount(tester),
      ordinaryLayers + 1,
      reason: 'the brighten Transform is the one extra layer (§2.5)',
    );

    // (b) Inside the masterpiece cap the ritual
    // lands on the final state — gold seal — and
    // leaves nothing running or scheduled.
    await tester.pump(Duration(milliseconds: cap - masterpieceTotal ~/ 2));
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'the masterpiece ritual must finish inside its own cap',
    );
    // The final state is reached AT the cap, not after a settle.
    _expectGoldSeal();
    final monogram = find
        .descendant(of: find.byKey(_seal), matching: find.byType(RichText))
        .first;
    final atCap = tester.renderObject<RenderBox>(monogram).getTransformTo(null);
    // Nothing may move after the cap: a ticker-free
    // (Timer-driven) late phase is caught here.
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.renderObject<RenderBox>(monogram).getTransformTo(null),
      atCap,
      reason: 'the seal is already at rest at the cap',
    );
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpAndSettle();
    _expectGoldSeal();

    // (c) No gold text anywhere on the screen.
    _expectNoGoldText(tester, PaperFoxTokens.light.masterpieceGold);

    // The flag rules, not the identity: the same
    // screen built for the real masterpiece record
    // but with the flag false (what a position- or
    // name-derived feat would get wrong, §5) runs
    // the ordinary ritual and the ordinary seal.
    await _pumpScreen(tester, isMasterpiece: false);
    await tester.pumpAndSettle();
    expect(find.byKey(_sealMasterpiece), findsNothing);
    expect(find.byKey(_glow), findsNothing);
  });

  testWidgets('UI31-T1-09 three masterpiece tiers, one final state', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    final snapshots = <CompletionRitualTier, (List<Offset>, List<String>)>{};
    for (final tier in CompletionRitualTier.values) {
      CompletionScreen.debugRitualTierOverride = tier;
      await _pumpScreen(tester, isMasterpiece: true);
      await tester.pumpAndSettle();
      _expectGoldSeal();
      snapshots[tier] = (
        <Offset>[
          tester.getTopLeft(find.byType(Image)),
          tester.getTopLeft(find.text('Peaceable Kingdom')),
          tester.getTopLeft(find.text(_story)),
          tester.getTopLeft(find.text('Time: 4:58')),
          tester.getTopLeft(find.byKey(_seal)),
        ],
        _semanticsLabels(tester),
      );
    }
    final reference = snapshots[CompletionRitualTier.pageTurn]!;
    for (final tier in CompletionRitualTier.values) {
      expect(snapshots[tier]!.$1, reference.$1, reason: '$tier layout');
      expect(snapshots[tier]!.$2, reference.$2, reason: '$tier semantics');
    }
  });

  testWidgets('UI31-T1-10 reduced motion and TalkBack land at once', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    var calls = 0;
    await _pumpScreen(
      tester,
      isMasterpiece: true,
      disableAnimations: true,
      onPlayAgain: () => calls++,
    );
    _expectGoldSeal();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(find.text('Play again'));
    await tester.pump();
    expect(calls, 1);
    await tester.pumpAndSettle();

    await _pumpScreen(
      tester,
      isMasterpiece: true,
      accessibleNavigation: true,
    );
    _expectGoldSeal();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('UI31-T1-11 masterpiece completion goldens', (tester) async {
    // The UI-2/UI-3 shot frame exactly (390x844,
    // dpr 1.0, real fonts from setUpAll), settled
    // before the shot.
    _useSurface(tester, 390, 844);
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(
            dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
          ),
          home: CompletionScreen(
            key: UniqueKey(),
            puzzleName: 'Peaceable Kingdom',
            elapsed: const Duration(minutes: 2, seconds: 5),
            isMasterpiece: true,
            image: MemoryImage(_onePixelPng),
            story: 'A short story.',
            onPlayAgain: () {},
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CompletionScreen),
        matchesGoldenFile(
          dark
              ? '../../goldens/completion_masterpiece_dark.png'
              : '../../goldens/completion_masterpiece.png',
        ),
      );
    }
  });

  testWidgets('UI31-T1-12 text at 200% on 320dp: no overflow, all reachable', (
    tester,
  ) async {
    final story = _longestStory();
    _useSurface(tester, 320, 568);
    var calls = 0;
    for (final masterpiece in [false, true]) {
      await _pumpScreen(
        tester,
        isMasterpiece: masterpiece,
        story: story,
        textScale200: true,
        disableAnimations: true,
        onPlayAgain: () => calls++,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'no overflow at 320dp/200% (masterpiece: $masterpiece)',
      );
      await tester.scrollUntilVisible(
        find.text('Time: 4:58'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Time: 4:58').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Play again'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    expect(calls, 2);

    // The masterpiece pill at 200%: its text stays
    // inside the pill box (a fixed-height pill —
    // the feat mutant — clips it out).
    await _pumpTiles(tester, [_masterpieceTile()], textScale200: true);
    expect(tester.takeException(), isNull);
    final pillText = find.text('Masterpiece');
    expect(pillText, findsOneWidget);
    final pillBox = find.ancestor(
      of: pillText,
      matching: find.byType(Container),
    );
    final textRect = tester.getRect(pillText);
    final boxRect = tester.getRect(pillBox).inflate(1);
    expect(
      boxRect.contains(textRect.topLeft) &&
          boxRect.contains(textRect.bottomRight),
      isTrue,
      reason: 'the pill text must lie inside the pill at 200%',
    );
    // RenderParagraph is sized by its constraints, so the
    // containment above holds even when a fixed-height pill
    // clips the glyphs; the text must also get its full
    // laid-out height at its own width.
    final paragraph = tester.renderObject<RenderBox>(pillText);
    expect(
      paragraph.size.height,
      greaterThanOrEqualTo(
        paragraph.getMinIntrinsicHeight(paragraph.size.width) - 0.5,
      ),
      reason: 'a fixed-height pill must not squeeze the 200% text',
    );
    // The tile itself is still tappable.
    var selected = 0;
    await _pumpTiles(
      tester,
      [_masterpieceTile()],
      textScale200: true,
      onSelected: (_) => selected++,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('puzzle-card-animals_1_24')),
      100,
    );
    await tester.tap(find.byKey(const ValueKey('puzzle-card-animals_1_24')));
    await tester.pump();
    expect(selected, 1);
  });

  testWidgets('UI31-T1-13 two themes, one geometry', (tester) async {
    _useSurface(tester, 390, 844);
    final geometry = <bool, (Rect, Rect, List<String>)>{};
    for (final dark in [false, true]) {
      await _pumpScreen(
        tester,
        isMasterpiece: true,
        dark: dark,
        disableAnimations: true,
      );
      geometry[dark] = (
        tester.getRect(find.byType(Image)),
        tester.getRect(find.byKey(_seal)),
        _semanticsLabels(tester),
      );
    }
    // Field by field: a record holding a List
    // compares the list by identity, so the
    // semantics field goes through the matcher.
    expect(geometry[true]!.$1, geometry[false]!.$1);
    expect(geometry[true]!.$2, geometry[false]!.$2);
    expect(geometry[true]!.$3, geometry[false]!.$3);

    final tileGeometry = <bool, (Rect, Rect)>{};
    for (final dark in [false, true]) {
      _useSurface(tester, 800, 1000);
      await _pumpTiles(tester, [_masterpieceTile()], dark: dark);
      final card = find.byKey(const ValueKey('puzzle-card-animals_1_24'));
      final pillBox = find.ancestor(
        of: find.text('Masterpiece'),
        matching: find.byType(Container),
      );
      tileGeometry[dark] = (tester.getRect(card), tester.getRect(pillBox));
    }
    expect(tileGeometry[true]!.$1, tileGeometry[false]!.$1);
    expect(tileGeometry[true]!.$2, tileGeometry[false]!.$2);
  });

  testWidgets('UI31-T1-14 the words path runs the same masterpiece ritual', (
    tester,
  ) async {
    // Both completion paths construct this same
    // widget with the same flag (§2.5); the words
    // path differs only in the story it passes
    // (the record's text). The app.dart wiring is
    // guarded by the §7 grep gate and the existing
    // flow tests — this case pins the widget
    // behaviour the words path relies on.
    _useSurface(tester, 800, 1200);
    final cap = _thresholdMs('ritual_masterpiece_max_ms');
    await _pumpScreen(
      tester,
      isMasterpiece: true,
      story: 'The words path story for the same record.',
    );
    await tester.pump(Duration(milliseconds: cap));
    expect(tester.hasRunningAnimations, isFalse);
    _expectGoldSeal();
    await tester.pumpAndSettle();
    _expectGoldSeal();
    expect(find.text('The words path story for the same record.'), findsOneWidget);
  });
}
