// Contract WORDS-1 widget tests — harness/contracts/WORDS-1.md §4
// (WAF-T1-01..WAF-T1-11). Written and hash-locked BEFORE the feat
// exists (stacked-PR process): on the test branch every WAF case is
// RED by design — the artwork-first layout, the zoom route, the
// two-column breakpoint function and the stopwatch injection point
// do not exist yet (contract §4, "Danh sách đỏ kỳ vọng"). The
// Generator must not edit, skip, or loosen these tests.
//
// Two feat-side names are pinned HERE because the contract pins
// their behaviour but not their spelling, following the UI-3
// precedent (`CompletionScreen.debugRitualTierOverride`):
//   * `wordPlayUsesTwoColumns(Size)` in
//     lib/features/word_play/word_play_layout.dart (contract §2.3
//     pins this one verbatim), and
//   * `WordPlayScreen.debugStopwatchOverride` — a static
//     `@visibleForTesting` Stopwatch? the screen uses instead of a
//     real Stopwatch and start()s in initState exactly as it does
//     today (contract §2.2: the injection point must let a test
//     supply a fake stopwatch with readable elapsed/isRunning).
//
// State hygiene (contract §4): flutter_test does not reset
// tester.view or tester.platformDispatcher between tests in one
// file, so every case that changes surface, padding or
// accessibility flags restores them with addTearDown. Every sized
// case sets its surface explicitly — none relies on the default
// 800x600 surface, not even the "800x600: one column" case.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/word/sentence.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_select_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_layout.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';

const String _notice = 'Not quite — try rearranging';

/// The 1x1 transparent PNG of UI2-T5-07, used wherever the
/// contract's golden khuôn calls for a MemoryImage stand-in.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

/// A real manifest record as a [PuzzleAsset], with the loader's
/// own path formula (lib/services/asset_loader.dart:191-192).
PuzzleAsset _realAsset(String imageId) {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == imageId) {
      final text = record['text'] as Map<String, dynamic>;
      final theme = record['theme'] as String;
      final level = record['level'] as int;
      final alt = text['en_alt'] as List<dynamic>?;
      return PuzzleAsset(
        id: imageId,
        theme: theme,
        level: level,
        title: record['title'] as String,
        textEn: text['en'] as String,
        textEnWord: text['en_word'] as String?,
        textEnAlt: [for (final a in alt ?? const []) a as String],
        playPath: 'packs/$theme/$level/$imageId/play.webp',
        thumbPath: 'packs/$theme/$level/$imageId/thumb.webp',
        creator: 'Test Creator',
        institution: 'Test Museum',
      );
    }
  }
  throw StateError('$imageId not found in the manifest');
}

/// WORDS-2 controlled lock edit: the pre-WORDS-2 en_word of
/// space_1_09 (31 tokens), frozen verbatim so the "long sentence
/// scrolls at the pinned surface" premise of WAF-T1-01/03/04/07/08c
/// no longer depends on manifest content. Source:
/// git show e224e7a:content/manifest.json, record space_1_09.
const String _kLongWordSentence31 =
    'Tycho Brahe was the greatest sky-watcher of his age, and he lost part of his nose in a duel over mathematics, wearing a metal one for the rest of his life.';

/// space_1_09's real record with [_kLongWordSentence31] as its word
/// sentence. Alternates are cleared: the real en_alt list belongs to
/// the new WORDS-2 sentence, not to the frozen one.
PuzzleAsset _longSentenceAsset() {
  final real = _realAsset('space_1_09');
  return PuzzleAsset(
    id: real.id,
    theme: real.theme,
    level: real.level,
    title: real.title,
    textEn: real.textEn,
    textEnWord: _kLongWordSentence31,
    textEnAlt: const [],
    playPath: real.playPath,
    thumbPath: real.thumbPath,
    creator: real.creator,
    institution: real.institution,
  );
}

/// Every real L1 record that carries a word sentence.
List<PuzzleAsset> _allWordAssets() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  final assets = <PuzzleAsset>[];
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    final text = record['text'] as Map<String, dynamic>;
    if (text['en_word'] != null) {
      assets.add(_realAsset(record['image_id'] as String));
    }
  }
  return assets;
}

/// A generated image of exactly [w]x[h] pixels, so a fixture's
/// aspect ratio is the test's own input (contract §4: the render
/// ratio must equal the source ratio).
Future<MemoryImage> _imageOf(WidgetTester tester, int w, int h) async {
  final image = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Paint()..color = const Color(0xFF8A6D4B),
    );
    canvas.drawRect(
      Rect.fromLTWH(w / 4, h / 4, w / 2, h / 2),
      Paint()..color = const Color(0xFF33526B),
    );
    final picture = recorder.endRecording();
    final img = await picture.toImage(w, h);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return MemoryImage(data!.buffer.asUint8List());
  });
  return image!;
}

/// The fake stopwatch of contract §2.2: `implements Stopwatch`
/// (never a loose mock), `advance` adds only while running, and
/// start/stop/reset keep exact dart:core semantics — in
/// particular `reset()` zeroes the elapsed but PRESERVES the
/// running state.
class _FakeStopwatch implements Stopwatch {
  int _microseconds = 0;
  bool _running = false;

  void advance(Duration d) {
    if (_running) _microseconds += d.inMicroseconds;
  }

  @override
  Duration get elapsed => Duration(microseconds: _microseconds);

  @override
  int get elapsedMicroseconds => _microseconds;

  @override
  int get elapsedMilliseconds => _microseconds ~/ 1000;

  @override
  int get elapsedTicks => _microseconds;

  @override
  int get frequency => 1000000;

  @override
  bool get isRunning => _running;

  @override
  void start() => _running = true;

  @override
  void stop() => _running = false;

  @override
  void reset() => _microseconds = 0;
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

/// Sets the test surface explicitly and restores it afterwards
/// (contract §4 state hygiene).
void _setSurface(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// The 200% text-scale wrapper of the WID-WP tests: a MediaQuery
/// override directly under MaterialApp replaces only the
/// textScaler.
Widget _scaledApp(Widget home, {bool dark = false}) {
  return MaterialApp(
    theme: buildPaperFoxTheme(
      dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
    ),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(2.0)),
        child: home,
      ),
    ),
  );
}

Future<void> _pumpWords(
  WidgetTester tester, {
  required PuzzleAsset asset,
  required ImageProvider image,
  List<Duration>? completions,
  bool dark = false,
  List<NavigatorObserver> observers = const [],
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      navigatorObservers: observers,
      home: WordPlayScreen(
        asset: asset,
        image: image,
        rng: Random(42),
        onCompleted: completions?.add,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _artwork(String title) => find.bySemanticsLabel('Artwork: $title');

Rect _frameRect(WidgetTester tester, String title) =>
    tester.getRect(_artwork(title));

Finder _scrollView() => find.byType(SingleChildScrollView);

/// The text region's scrollable, identified structurally (the
/// Scrollable that contains the word bank) so the two-column
/// cases do not depend on which scroll widget the feat uses
/// there; R4's SingleChildScrollView pin is asserted separately
/// in WAF-T1-07.
Finder _textScrollable() => find
    .ancestor(
      of: find.text('Word bank'),
      matching: find.byType(Scrollable),
    )
    .first;

Rect _scrollRect(WidgetTester tester) => tester.getRect(_textScrollable());

ScrollableState _scrollState(WidgetTester tester) =>
    tester.state<ScrollableState>(_textScrollable());

Future<void> _tapPool(WidgetTester tester, int index) async {
  final chip = find.byKey(ValueKey('pool_$index'));
  await tester.ensureVisible(chip);
  await tester.pump();
  await tester.tap(chip);
  await tester.pump();
}

Future<void> _tapAnswer(WidgetTester tester, int index) async {
  final chip = find.byKey(ValueKey('answer_$index'));
  await tester.ensureVisible(chip);
  await tester.pump();
  await tester.tap(chip);
  await tester.pump();
}

/// The node that carries a chip's tap: the S2-04 label sits on a
/// container node with no tap action of its own; the tap lives on
/// the ElevatedButton node inside it.
FinderBase<SemanticsNode> _chipTapNode(String s204Label) =>
    find.semantics.descendant(
      of: find.semantics.byLabel(s204Label),
      matching: find.semantics.byAction(ui.SemanticsAction.tap),
    );

/// The rect of [inner]'s column in a two-column split: the
/// outermost ancestor of [inner] that does not also contain
/// [other] (contract §2.3: the rect of the column itself, never
/// of a widget inside it).
Rect _columnRect(WidgetTester tester, Finder inner, Finder other) {
  final otherElement = other.evaluate().single;
  bool holdsOther(Element root) {
    var found = identical(root, otherElement);
    void visit(Element e) {
      if (found) return;
      if (identical(e, otherElement)) {
        found = true;
        return;
      }
      e.visitChildElements(visit);
    }

    if (!found) root.visitChildElements(visit);
    return found;
  }

  final start = inner.evaluate().single;
  var column = start;
  start.visitAncestorElements((ancestor) {
    if (holdsOther(ancestor)) return false;
    column = ancestor;
    return true;
  });
  final box = column.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// The system Back (contract §2.2): the platform popRoute, not an
/// on-screen BackButton — WidgetTester.pageBack() needs one, and
/// the zoom route does not have to show one.
Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// Opens the zoom route the TalkBack way (contract §4 pins
/// tester.semantics.tap for this screen's gestures) and asserts
/// the zoom is up.
Future<void> _openZoom(WidgetTester tester, String title) async {
  tester.semantics.tap(find.semantics.byLabel('Artwork: $title'));
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel('Close artwork'),
    findsOneWidget,
    reason: 'the zoom route must be open',
  );
}

Future<void> _closeZoom(WidgetTester tester) async {
  tester.semantics.tap(find.semantics.byLabel('Close artwork'));
  await tester.pumpAndSettle();
  expect(find.bySemanticsLabel('Close artwork'), findsNothing);
}

double _zoomScale(WidgetTester tester) {
  final viewer = tester.widget<InteractiveViewer>(
    find.byType(InteractiveViewer),
  );
  expect(
    viewer.transformationController,
    isNotNull,
    reason:
        'contract §2.2: the feat wires a TransformationController '
        'to the zoom viewer (double-tap drives it)',
  );
  return viewer.transformationController!.value.getMaxScaleOnAxis();
}

Future<void> _doubleTapZoom(WidgetTester tester) async {
  final center = tester.getCenter(find.byType(InteractiveViewer));
  await tester.tapAt(center);
  await tester.pump(const Duration(milliseconds: 60));
  await tester.tapAt(center);
  await tester.pumpAndSettle();
}

/// The semantics labels of the word screen's subtree, in tree
/// order — the light/dark equality evidence of WAF-T1-09.
List<String> _semanticsLabels(WidgetTester tester) {
  final start = tester.semantics.find(find.byType(WordPlayScreen));
  final labels = <String>[];
  bool walk(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren(walk);
    return true;
  }

  walk(start);
  return labels;
}

class _PushCounter extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushes++;
  }
}

/// The a1p1 manifest record of INT-WP (real record + text.en_word),
/// for the shell-driven WAF-T1-02.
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

void main() {
  // Real fonts for the WAF-T1-10 goldens, loaded exactly like
  // ui2_dark_goldens_test.dart:151-161 (contract §4/WAF-T1-10).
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

  testWidgets(
    'WAF-T1-01 artwork geometry at 390x844 with the 31-token fixture, R3 two full bank rows, R5 safe-area insets',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final asset = _longSentenceAsset();
      // Premise guard (WORDS-2 controlled lock edit): the frozen
      // fixture must stay a 31-token sentence under the engine's
      // own tokenizer, or the scroll premise below is vacuous.
      expect(
        Sentence.parse(_kLongWordSentence31).length,
        31,
        reason: 'the frozen fixture must stay a 31-token sentence',
      );
      final image = await _imageOf(tester, 1262, 1000);
      await _pumpWords(tester, asset: asset, image: image);

      // The frame: full width (less the page padding), capped at
      // 40% of the body (844 - 56 AppBar = 788 -> 315.2), never
      // the old 64dp thumb. Mutant: BoxFit.cover or a 64x64 frame.
      final frame = _frameRect(tester, asset.title);
      expect(frame.width, greaterThanOrEqualTo(350));
      expect(frame.height, closeTo(315.2, 0.6));
      expect(frame.height, greaterThan(100));
      expect(frame.top, greaterThanOrEqualTo(56));

      // The picture itself: contained, never cropped, spanning
      // the frame's width. Mutant: fit cover/fill.
      final imageWidget = tester.widget<Image>(find.byType(Image));
      expect(imageWidget.fit, BoxFit.contain);
      final imageRect = tester.getRect(find.byType(Image));
      expect(imageRect.width, greaterThanOrEqualTo(frame.width - 4));
      expect(imageRect.left, greaterThanOrEqualTo(frame.left - 0.6));
      expect(imageRect.right, lessThanOrEqualTo(frame.right + 0.6));
      expect(imageRect.top, greaterThanOrEqualTo(frame.top - 0.6));
      expect(imageRect.bottom, lessThanOrEqualTo(frame.bottom + 0.6));

      // R3 at this size, 100% text, scroll offset 0: at least two
      // FULL rows of word-bank chips inside the scroll viewport —
      // a frame that eats the text region fails here.
      final viewport = _scrollRect(tester);
      final rows = <double, List<Rect>>{};
      for (var i = 0; i < 31; i++) {
        final rect = tester.getRect(find.byKey(ValueKey('pool_$i')));
        rows
            .putIfAbsent((rect.top * 2).roundToDouble() / 2, () => [])
            .add(rect);
      }
      var fullRows = 0;
      for (final row in rows.values) {
        if (row.every(
          (r) =>
              r.top >= viewport.top - 0.6 && r.bottom <= viewport.bottom + 0.6,
        )) {
          fullRows++;
        }
      }
      expect(
        fullRows,
        greaterThanOrEqualTo(2),
        reason: 'R3: two full word-bank rows must be visible',
      );

      // R5 at this size: real (non-zero) SafeArea insets keep the
      // frame and the scroll region inside the safe area. Mutant:
      // no SafeArea wrapper.
      tester.view.padding = const FakeViewPadding(top: 30, bottom: 20);
      addTearDown(tester.view.resetPadding);
      await _pumpWords(tester, asset: asset, image: image);
      final frameInset = _frameRect(tester, asset.title);
      expect(frameInset.top, greaterThanOrEqualTo(56 + 30 - 0.6));
      expect(_scrollRect(tester).bottom, lessThanOrEqualTo(844 - 20 + 0.6));
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-02 image sources through the real shell: Words and word-path completion use ResizeImage(play, 1080); the zoom builds a bare AssetImage',
    (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final dir = Directory.systemTemp.createTempSync('waf_t1_02_shell');
      final db = AppDatabase(
        NativeDatabase(File('${dir.path}/game_puzzle.sqlite')),
      );
      addTearDown(() async {
        await db.close();
        if (await dir.exists()) await dir.delete(recursive: true);
      });

      Future<void> pumpReal() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(db),
          assetLoader: AssetLoader(loadString: (_) async => _manifestA1p1()),
          entitlementService: FakeEntitlementService(const {}),
        ),
      );
      await pumpReal();
      await tester.tap(find.text('Animals'));
      await pumpReal();
      // UI-5 §4.3: assert điều hướng → bề mặt ngăn
      expect(find.byType(PuzzleSelectScreen), findsNothing);
      expect(find.byKey(const ValueKey('puzzle-card-a1p1')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('puzzle-card-a1p1')));
      await pumpReal();
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await tester.tap(find.text('Words'));
      await pumpReal();
      expect(find.byType(WordPlayScreen), findsOneWidget);

      // The shell must hand the Words screen the play image at
      // the shared 1080 decode cap — not the 600px thumb.
      // Mutant: _thumbImage wired back into either call site.
      const playName = 'content/packs/animals/1/a1p1/play.webp';
      final screen = tester.widget<WordPlayScreen>(find.byType(WordPlayScreen));
      expect(screen.image, isA<ResizeImage>());
      final wordsProvider = screen.image as ResizeImage;
      expect(wordsProvider.width, 1080);
      expect(wordsProvider.imageProvider, isA<AssetImage>());
      expect((wordsProvider.imageProvider as AssetImage).assetName, playName);

      // The zoom builds its own bare AssetImage from the asset's
      // playPath (contract §2.2) — exactly one Image in the tree
      // carries the play asset as a bare AssetImage, and it is
      // not a ResizeImage.
      await _openZoom(tester, 'Weaning the Calves');
      final barePlayImages = [
        for (final img in tester.widgetList<Image>(find.byType(Image)))
          if (img.image is AssetImage &&
              (img.image as AssetImage).assetName == playName)
            img,
      ];
      expect(
        barePlayImages,
        hasLength(1),
        reason: 'only the zoom image is a bare AssetImage(play)',
      );
      await _closeZoom(tester);

      // Solve the ván; the word-path CompletionScreen must carry
      // the same 1080 play expression (S4-05 §6 as amended by
      // WORDS-1 §0.5(a)).
      for (var i = 0; i < 11; i++) {
        await _tapPool(tester, i);
      }
      await pumpReal();
      expect(find.byType(CompletionScreen), findsOneWidget);
      final completion = tester.widget<CompletionScreen>(
        find.byType(CompletionScreen),
      );
      expect(completion.image, isA<ResizeImage>());
      final completionProvider = completion.image as ResizeImage;
      expect(completionProvider.width, 1080);
      expect(
        (completionProvider.imageProvider as AssetImage).assetName,
        playName,
      );
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-03 the artwork frame is pinned: scrolling the text region to the end leaves its rect exactly unchanged',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final asset = _longSentenceAsset();
      final image = await _imageOf(tester, 1262, 1000);
      await _pumpWords(tester, asset: asset, image: image);

      final before = _frameRect(tester, asset.title);
      final position = _scrollState(tester).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(position.pixels, greaterThan(0));

      // Mutant: one shared scroll view (the frame scrolls away).
      expect(_frameRect(tester, asset.title), before);
      expect(find.text(asset.title), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-04 zoom keeps the ván, the scroll offset and the running fake stopwatch; elapsed after zoom is exactly e0 + delta',
    (tester) async {
      // The fake's own dart:core semantics first (contract §2.2):
      // advance while stopped is a no-op; reset() zeroes the
      // elapsed but preserves the running state. Mutant: a fake
      // whose reset() also stops the clock.
      final probe = _FakeStopwatch();
      probe.advance(const Duration(seconds: 5));
      expect(probe.elapsed, Duration.zero);
      expect(probe.isRunning, isFalse);
      probe.start();
      probe.advance(const Duration(seconds: 5));
      expect(probe.elapsed, const Duration(seconds: 5));
      probe.reset();
      expect(probe.elapsed, Duration.zero);
      expect(probe.isRunning, isTrue);
      probe.advance(const Duration(seconds: 2));
      expect(probe.elapsed, const Duration(seconds: 2));
      probe.stop();
      probe.advance(const Duration(seconds: 3));
      expect(probe.elapsed, const Duration(seconds: 2));
      probe.reset();
      expect(probe.elapsed, Duration.zero);
      expect(probe.isRunning, isFalse);

      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final fake = _FakeStopwatch();
      WordPlayScreen.debugStopwatchOverride = fake;
      addTearDown(() => WordPlayScreen.debugStopwatchOverride = null);
      // maps_1_01 is the real shipped record (22 tokens): the case
      // solves the real sentence, with its real alternates. At
      // 390x844 its text region must really scroll (asserted
      // below); with a1p1 (11 tokens) it does not — the offset
      // clamps to 0 and the case can never pass. space_1_09 (20
      // tokens since WORDS-2) no longer scrolls at this surface
      // (measured offset 0), so the case moved to maps_1_01 per the
      // WAF-T1-04 adjudication. If a content change stops it
      // scrolling, switch to another real record: never drop the
      // scroll assertion.
      final asset = _realAsset('maps_1_01');
      final image = await _imageOf(tester, 1262, 1000);
      final completions = <Duration>[];
      await _pumpWords(
        tester,
        asset: asset,
        image: image,
        completions: completions,
      );
      expect(
        fake.isRunning,
        isTrue,
        reason: 'the screen starts its stopwatch in initState',
      );

      // A full but wrong row (the last two tokens swapped) raises
      // the notice: the zoom must keep the notice too.
      for (final i in [for (var k = 0; k < 20; k++) k, 21, 20]) {
        await _tapPool(tester, i);
      }
      // Pin the real sentence length: a content change must fail
      // here, loudly, not somewhere in the taps below.
      expect(find.byKey(const ValueKey('answer_21')), findsOneWidget);
      expect(find.byKey(const ValueKey('answer_22')), findsNothing);
      expect(find.text(_notice), findsOneWidget);
      expect(completions, isEmpty);
      final position = _scrollState(tester).position;
      position.jumpTo(position.maxScrollExtent / 2);
      await tester.pump();
      final offsetBefore = position.pixels;
      expect(offsetBefore, greaterThan(0));
      Map<int, Rect> answerRects() => {
        for (var i = 0; i < 22; i++)
          i: tester.getRect(find.byKey(ValueKey('answer_$i'))),
      };
      final rowBefore = answerRects();
      // e0 must be non-zero: with e0 == 0 a stopwatch reset on
      // opening the zoom still ends at e0 + delta.
      fake.advance(const Duration(seconds: 7));
      final e0 = fake.elapsed;
      expect(e0, const Duration(seconds: 7));

      await _openZoom(tester, asset.title);
      fake.advance(const Duration(seconds: 5));
      expect(
        fake.isRunning,
        isTrue,
        reason: 'the clock must not pause while the zoom is open',
      );
      await _closeZoom(tester);

      // Mutants: pushReplacement / rebuilt State (ván lost),
      // stopwatch reset or paused by the zoom, scroll region
      // rewound to the top, notice cleared.
      expect(fake.elapsed, e0 + const Duration(seconds: 5));
      expect(fake.isRunning, isTrue);
      // Same chips, same order, same scroll offset: every answer
      // chip is exactly where it was.
      expect(answerRects(), rowBefore);
      expect(find.text(_notice), findsOneWidget);
      expect(_scrollState(tester).position.pixels, closeTo(offsetBefore, 0.6));
      expect(completions, isEmpty);

      // Put the last two back in order: exactly one completion,
      // carrying that elapsed.
      await _tapAnswer(tester, 20);
      await _tapAnswer(tester, 21);
      await _tapPool(tester, 20);
      await _tapPool(tester, 21);
      expect(completions, [e0 + const Duration(seconds: 5)]);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-05a zoom scale follows the three separate rules of §2.2: double-tap 1-2-4-1, Zoom in 1-2-4 then disabled, Zoom out 4-2-1 then disabled',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1200, 900);
      await _pumpWords(tester, asset: asset, image: image);
      await _openZoom(tester, asset.title);

      // Direct pump: no shell hands any provider here and the main
      // image is a MemoryImage, so the zoom image can only be
      // AssetImage('content/<playPath>') if the Words screen builds
      // it itself from widget.asset.playPath (contract §2.2).
      // Mutants: the zoom reuses widget.image, or takes a provider
      // handed in from outside (shell-supplied zoom provider).
      final zoomImage = tester.widget<Image>(
        find.descendant(
          of: find.byType(InteractiveViewer),
          matching: find.byType(Image),
        ),
      );
      expect(zoomImage.image, isA<AssetImage>());
      expect(zoomImage.image, isNot(isA<ResizeImage>()));
      expect(
        (zoomImage.image as AssetImage).assetName,
        'content/${asset.playPath}',
      );

      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      expect(viewer.minScale, 1);
      expect(viewer.maxScale, 4);
      expect(_zoomScale(tester), closeTo(1, 0.001));

      // Double-tap chain: 1 -> 2 -> 4 -> 1 (only a double-tap at
      // the cap returns to 1).
      await _doubleTapZoom(tester);
      expect(_zoomScale(tester), closeTo(2, 0.05));
      await _doubleTapZoom(tester);
      expect(_zoomScale(tester), closeTo(4, 0.05));
      await _doubleTapZoom(tester);
      expect(_zoomScale(tester), closeTo(1, 0.05));

      // Zoom in chain: 1 -> 2 -> 4, then the button is DISABLED
      // at the cap (onPressed null, no SemanticsAction.tap) and
      // activating it anyway changes nothing — it must NOT wrap
      // back to 1. Mutant: one shared formula for double-tap and
      // the + button (the + button wraps 4 -> 1).
      tester.semantics.tap(find.semantics.byLabel('Zoom in'));
      await tester.pumpAndSettle();
      expect(_zoomScale(tester), closeTo(2, 0.05));
      tester.semantics.tap(find.semantics.byLabel('Zoom in'));
      await tester.pumpAndSettle();
      expect(_zoomScale(tester), closeTo(4, 0.05));
      final zoomInAtCap = tester
          .getSemantics(find.bySemanticsLabel('Zoom in'))
          .getSemanticsData();
      expect(
        zoomInAtCap.hasAction(ui.SemanticsAction.tap),
        isFalse,
        reason: 'a disabled button exposes no tap action',
      );
      expect(
        zoomInAtCap.flagsCollection.isEnabled,
        ui.Tristate.isFalse,
        reason: 'the button declares the disabled semantics state',
      );
      await tester.tap(find.bySemanticsLabel('Zoom in'));
      await tester.pumpAndSettle();
      expect(_zoomScale(tester), closeTo(4, 0.05));

      // Zoom out chain: 4 -> 2 -> 1, then disabled at the floor.
      tester.semantics.tap(find.semantics.byLabel('Zoom out'));
      await tester.pumpAndSettle();
      expect(_zoomScale(tester), closeTo(2, 0.05));
      tester.semantics.tap(find.semantics.byLabel('Zoom out'));
      await tester.pumpAndSettle();
      expect(_zoomScale(tester), closeTo(1, 0.05));
      final zoomOutAtFloor = tester
          .getSemantics(find.bySemanticsLabel('Zoom out'))
          .getSemanticsData();
      expect(zoomOutAtFloor.hasAction(ui.SemanticsAction.tap), isFalse);
      expect(zoomOutAtFloor.flagsCollection.isEnabled, ui.Tristate.isFalse);
      await tester.tap(find.bySemanticsLabel('Zoom out'));
      await tester.pumpAndSettle();
      expect(_zoomScale(tester), closeTo(1, 0.05));

      // Both ways out of the zoom work: the close button and the
      // system Back (the platform popRoute, see _systemBack).
      await _closeZoom(tester);
      await _openZoom(tester, asset.title);
      await _systemBack(tester);
      expect(find.bySemanticsLabel('Close artwork'), findsNothing);
      expect(find.byType(WordPlayScreen), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-05b two artwork taps with no pump between push exactly one zoom route, and the guard releases after the pop',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final observer = _PushCounter();
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1200, 900);
      await _pumpWords(
        tester,
        asset: asset,
        image: image,
        observers: [observer],
      );
      final baseline = observer.pushes;

      // Pinned mechanism (contract §4): tester.semantics.tap —
      // a pointer tap's second strike is swallowed by the
      // Navigator (_cancelActivePointers), so tester.tap would
      // let a missing-guard mutant pass green.
      tester.semantics.tap(find.semantics.byLabel('Artwork: ${asset.title}'));
      tester.semantics.tap(find.semantics.byLabel('Artwork: ${asset.title}'));
      await tester.pumpAndSettle();
      expect(
        observer.pushes,
        baseline + 1,
        reason: 'the Words screen guard flag allows one push',
      );
      expect(find.bySemanticsLabel('Close artwork'), findsOneWidget);

      // The flag is released in the finally after the push
      // completes (the pop): opening again works, exactly once.
      await _closeZoom(tester);
      await _openZoom(tester, asset.title);
      expect(observer.pushes, baseline + 2);
      await _closeZoom(tester);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-05c once the ván is completed, tapping the artwork opens no zoom',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final observer = _PushCounter();
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1200, 900);
      final completions = <Duration>[];
      await _pumpWords(
        tester,
        asset: asset,
        image: image,
        completions: completions,
        observers: [observer],
      );
      for (var i = 0; i < 11; i++) {
        await _tapPool(tester, i);
      }
      expect(completions, hasLength(1));
      final baseline = observer.pushes;

      // The artwork node still exists (the frame is still on
      // screen); its tap must do nothing now.
      expect(_artwork(asset.title), findsOneWidget);
      try {
        tester.semantics.tap(find.semantics.byLabel('Artwork: ${asset.title}'));
      } on StateError {
        // A feat that also drops the tap action once completed
        // satisfies "opens no zoom" equally.
      }
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close artwork'), findsNothing);
      expect(observer.pushes, baseline);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-05d while the zoom guard flag is up, _pick and _return are blocked too: the last chip cannot complete the ván mid-push',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1200, 900);
      final completions = <Duration>[];
      await _pumpWords(
        tester,
        asset: asset,
        image: image,
        completions: completions,
      );
      // Ten of eleven tokens placed, in order; pool_10 ('mood.')
      // is the last chip.
      for (var i = 0; i < 10; i++) {
        await _tapPool(tester, i);
      }
      expect(find.byKey(const ValueKey('answer_9')), findsOneWidget);

      // No pump between the three strikes (contract §4 pins
      // tester.semantics.tap for all three): open the zoom (flag
      // goes up), then strike the last pool chip and an answer
      // chip while the flag is up. A chip strike targets the
      // button node that owns the tap (_chipTapNode): the S2-04
      // label node itself has no tap action.
      tester.semantics.tap(find.semantics.byLabel('Artwork: ${asset.title}'));
      tester.semantics.tap(_chipTapNode('mood., in word bank'));
      tester.semantics.tap(
        _chipTapNode('Every, in your sentence, position 1 of 10'),
      );
      await tester.pumpAndSettle();

      // Mutant: the flag guards only the zoom opening, not
      // _pick/_return — the last chip would fire onCompleted and
      // the shell's pushReplacement would replace the zoom
      // route itself (contract §2.2).
      expect(
        completions,
        isEmpty,
        reason: '_pick must be blocked while the flag is up',
      );
      // The zoom did open — the block is in the handlers, not in
      // the artwork tap.
      expect(find.bySemanticsLabel('Close artwork'), findsOneWidget);

      // The Words route is offstage under the opaque zoom (the
      // default finders skip it), so the board is read after the
      // zoom is closed.
      await _closeZoom(tester);
      expect(completions, isEmpty);
      expect(find.byKey(const ValueKey('pool_10')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('answer_0')),
        findsOneWidget,
        reason: '_return must be blocked while the flag is up',
      );
      expect(find.byKey(const ValueKey('answer_9')), findsOneWidget);
      await _tapPool(tester, 10);
      expect(completions, hasLength(1));
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-05e with disableAnimations set at platform level, the zoom opens at its final state and its route stays opaque',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1200, 900);
      await _pumpWords(tester, asset: asset, image: image);

      tester.semantics.tap(find.semantics.byLabel('Artwork: ${asset.title}'));
      await tester.pump();
      expect(find.bySemanticsLabel('Close artwork'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      final route = ModalRoute.of(
        tester.element(find.byType(InteractiveViewer)),
      );
      expect(route, isNotNull);
      expect(
        route!.opaque,
        isTrue,
        reason: 'disabling animations must not change the route',
      );
      // Immediate close (verdict C6): one pump after the
      // semantics tap the zoom is gone and nothing animates.
      tester.semantics.tap(find.semantics.byLabel('Close artwork'));
      await tester.pump();
      expect(find.bySemanticsLabel('Close artwork'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-05f with accessibleNavigation set at platform level, the zoom opens at its final state and its route stays opaque',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1200, 900);
      await _pumpWords(tester, asset: asset, image: image);

      tester.semantics.tap(find.semantics.byLabel('Artwork: ${asset.title}'));
      await tester.pump();
      expect(find.bySemanticsLabel('Close artwork'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      final route = ModalRoute.of(
        tester.element(find.byType(InteractiveViewer)),
      );
      expect(route, isNotNull);
      expect(route!.opaque, isTrue);
      // Immediate close (verdict C6): one pump after the
      // semantics tap the zoom is gone and nothing animates.
      tester.semantics.tap(find.semantics.byLabel('Close artwork'));
      await tester.pump();
      expect(find.bySemanticsLabel('Close artwork'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-06 both distribution tails fit the fixed frame: portrait 0.601 and panorama 2.424, same frame height, nothing cropped',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);

      final portrait = _realAsset('space_1_02');
      final portraitImage = await _imageOf(tester, 601, 1000);
      await _pumpWords(tester, asset: portrait, image: portraitImage);
      final portraitFrame = _frameRect(tester, portrait.title);
      expect(portraitFrame.height, closeTo(315.2, 0.6));
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
      // Nothing cropped (§2.1): the image box lies inside the frame
      // on all four edges. Mutant: an Image sized to the frame width
      // (taller than the frame) clipped by a frame-height ClipRect —
      // fit is still contain, no exception, but the picture is cut.
      final portraitRect = tester.getRect(find.byType(Image));
      expect(portraitRect.left, greaterThanOrEqualTo(portraitFrame.left - 0.6));
      expect(portraitRect.right, lessThanOrEqualTo(portraitFrame.right + 0.6));
      expect(portraitRect.top, greaterThanOrEqualTo(portraitFrame.top - 0.6));
      expect(
        portraitRect.bottom,
        lessThanOrEqualTo(portraitFrame.bottom + 0.6),
      );
      expect(tester.takeException(), isNull);

      final panorama = _realAsset('landmarks_1_08');
      final panoramaImage = await _imageOf(tester, 2424, 1000);
      await _pumpWords(tester, asset: panorama, image: panoramaImage);
      final panoramaFrame = _frameRect(tester, panorama.title);
      // The frame is FIXED (contract §0.4): identical height for
      // both tails. Mutants: a frame sized per-picture aspect, a
      // fixed 4:3 frame, or BoxFit.fill.
      expect(panoramaFrame.height, closeTo(portraitFrame.height, 0.6));
      expect(panoramaFrame.height, closeTo(315.2, 0.6));
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
      final imageRect = tester.getRect(find.byType(Image));
      expect(imageRect.left, greaterThanOrEqualTo(panoramaFrame.left - 0.6));
      expect(imageRect.right, lessThanOrEqualTo(panoramaFrame.right + 0.6));
      expect(imageRect.top, greaterThanOrEqualTo(panoramaFrame.top - 0.6));
      expect(imageRect.bottom, lessThanOrEqualTo(panoramaFrame.bottom + 0.6));
      expect(tester.takeException(), isNull);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-07 stress 320x568 at 200%: R1 title cap, R2 budget equation, R4 single non-lazy scroll region, full-height notice, and all 125 real sentences lay out clean',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 320, 568);
      // Pinned stress fixture (contract §4): the 31-token
      // sentence of space_1_09 under the longest title in the
      // data (landscapes_1_10, 145 characters).
      final sentenceAsset = _longSentenceAsset();
      final titleAsset = _realAsset('landscapes_1_10');
      final stress = PuzzleAsset(
        id: sentenceAsset.id,
        theme: sentenceAsset.theme,
        level: sentenceAsset.level,
        title: titleAsset.title,
        textEn: sentenceAsset.textEn,
        textEnWord: sentenceAsset.textEnWord,
        playPath: sentenceAsset.playPath,
        thumbPath: sentenceAsset.thumbPath,
        creator: sentenceAsset.creator,
        institution: sentenceAsset.institution,
      );
      final image = await _imageOf(tester, 1262, 1000);
      await tester.pumpWidget(
        _scaledApp(
          WordPlayScreen(asset: stress, image: image, rng: Random(42)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // R1: the title widget itself is capped at 2 lines with an
      // ellipsis (not merely "does not overflow").
      final titleWidget = tester.widget<Text>(find.text(titleAsset.title));
      expect(titleWidget.maxLines, 2);
      expect(titleWidget.overflow, TextOverflow.ellipsis);
      final titleRect = tester.getRect(find.text(titleAsset.title));
      expect(titleRect.height, lessThanOrEqualTo(96 + 0.6));
      expect(titleRect.height, greaterThanOrEqualTo(80));

      // R2, the pinned budget at exactly this size (contract
      // §2.1): body B = 568 - 56 = 512; frame <= 204.8 (40% of
      // B); title = 96; total fixed vertical padding <= 40; so
      // the scroll region = B - frame - title - padding >= 171.2
      // >= B/3 = 170.7. If the geometry cannot satisfy the
      // equation the step STOPS (contract §2.1) — this test is
      // that stop, it does not negotiate.
      const b = 512.0;
      // "~40%" is a CEILING, never a two-sided approximation
      // (contract §0.4, §2.1 R2): the frame may not exceed 0.4 * B
      // beyond float noise, and it stays at the cap (not shrunk by
      // the text scale) within 0.6dp below it.
      const eps = 0.01;
      final frame = _frameRect(tester, titleAsset.title);
      expect(frame.height, lessThanOrEqualTo(0.4 * b + eps));
      expect(frame.height, greaterThanOrEqualTo(0.4 * b - 0.6));
      // The artwork is NOT shrunk by the text scale (§2.1).
      expect(frame.width, greaterThanOrEqualTo(280));
      final viewport = _scrollRect(tester);
      // R2 measures a SEPARATE scroll region stacked under the
      // frame and the title. With one shared scroll the
      // "viewport" is the whole body and every R2 line below
      // passes (mutant: Expanded / separate scroll removed).
      expect(titleRect.top, greaterThanOrEqualTo(frame.bottom - 0.6));
      expect(viewport.top, greaterThanOrEqualTo(titleRect.bottom - 0.6));
      // The budget has only ~0.53dp of slack (contract §2.1), so
      // the floor and the padding cap take float noise only — no
      // 0.6dp tolerance that would exceed the whole slack.
      expect(
        viewport.height,
        greaterThanOrEqualTo(b / 3 - eps),
        reason: 'R2: the scroll region is at least 1/3 of the body',
      );
      final fixedPadding =
          b - frame.height - titleRect.height - viewport.height;
      expect(
        fixedPadding,
        lessThanOrEqualTo(40 + eps),
        reason: 'total fixed vertical padding is capped at 40dp',
      );

      // R4: exactly one SingleChildScrollView, and all 31 pool
      // chips exist BEFORE any scrolling (no lazy building).
      // Mutant: ListView.builder — the last pool keys would not
      // exist yet.
      expect(_scrollView(), findsOneWidget);
      for (var i = 0; i < 31; i++) {
        expect(
          find.byKey(ValueKey('pool_$i')),
          findsOneWidget,
          reason: 'pool_$i must be built eagerly',
        );
      }
      // Every chip is reachable by scrolling the text region.
      final lastChip = find.byKey(const ValueKey('pool_30'));
      await tester.ensureVisible(lastChip);
      await tester.pump();
      expect(lastChip, findsOneWidget);

      // The notice is no longer clipped by the old 20dp
      // SizedBox: a full wrong row shows it at full line height.
      for (final i in [1, 0, for (var k = 2; k < 31; k++) k]) {
        await _tapPool(tester, i);
      }
      expect(find.text(_notice), findsOneWidget);
      final noticeRect = tester.getRect(find.text(_notice));
      expect(
        noticeRect.height,
        greaterThan(20),
        reason: 'the 20dp notice cap of S2-01 is gone (§1)',
      );
      expect(noticeRect.height, greaterThanOrEqualTo(28));
      expect(tester.takeException(), isNull);

      // The zoom opener still works at the stress size.
      await _openZoom(tester, titleAsset.title);
      await _closeZoom(tester);

      // The whole real catalogue at the same stress size: no
      // sentence may throw a layout exception. Each screen gets
      // its own key: without it the element (and its State) is
      // reused, initState never runs again and the first sentence
      // is laid out 125 times.
      final small = await _imageOf(tester, 120, 96);
      final catalogue = _allWordAssets();
      expect(catalogue, hasLength(125));
      for (final asset in catalogue) {
        await tester.pumpWidget(
          _scaledApp(
            WordPlayScreen(
              key: ValueKey(asset.id),
              asset: asset,
              image: small,
              rng: Random(42),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: 'layout exception for ${asset.id}',
        );
        final tokens = Sentence.parse(asset.textEnWord!).tokens.length;
        expect(find.byKey(ValueKey('pool_${tokens - 1}')), findsOneWidget);
        expect(find.byKey(ValueKey('pool_$tokens')), findsNothing);
      }
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-08a two columns at 1112x834: artwork left, text right, column ratio in [55%, 60%], right-column scroll leaves the artwork unmoved',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 1112, 834);
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1262, 1000);
      await _pumpWords(tester, asset: asset, image: image);

      // Two disjoint columns: artwork left, text region right.
      final left = _columnRect(
        tester,
        _artwork(asset.title),
        _textScrollable(),
      );
      final right = _columnRect(
        tester,
        _textScrollable(),
        _artwork(asset.title),
      );
      expect(left.right, lessThanOrEqualTo(right.left + 0.6));
      expect(
        _frameRect(tester, asset.title).center.dx,
        lessThan(_scrollRect(tester).center.dx),
      );
      // The pinned measurement (§2.3): the LEFT COLUMN's rect
      // width over the body width inside the SafeArea (no insets
      // here: 1112) — never the rect of a widget inside a column.
      final ratio = left.width / 1112;
      expect(
        ratio,
        greaterThanOrEqualTo(0.55),
        reason: 'column ratio below the [55%, 60%] band',
      );
      expect(
        ratio,
        lessThanOrEqualTo(0.60),
        reason: 'column ratio above the [55%, 60%] band',
      );

      // Scrolling the right column does not drag the artwork: the
      // artwork lies outside the text region's scrollable. (With
      // real sentences this column does not overflow at
      // 1112x834, so a drag here would prove nothing; the
      // scrolling half is exercised in WAF-T1-08c.)
      expect(
        find.descendant(of: _textScrollable(), matching: _artwork(asset.title)),
        findsNothing,
      );
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-08b portrait tablet 834x1112 and the default test surface 800x600 stay one column',
    (tester) async {
      final handle = tester.ensureSemantics();
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1262, 1000);

      // 834x1112: wide but PORTRAIT — the breakpoint reads the
      // orientation too. Mutant: width-only breakpoint.
      _setSurface(tester, 834, 1112);
      await _pumpWords(tester, asset: asset, image: image);
      var frame = _frameRect(tester, asset.title);
      var scroll = _scrollRect(tester);
      expect(frame.bottom, lessThanOrEqualTo(scroll.top + 0.6));
      expect(scroll.width, greaterThanOrEqualTo(834 - 40));

      // 800x600, set explicitly like every sized case: one
      // column. This cell is the golden guard of §2.3 — a
      // two-column answer here would lock the wrong layout into
      // the regenerated 800x600 goldens.
      _setSurface(tester, 800, 600);
      await _pumpWords(tester, asset: asset, image: image);
      frame = _frameRect(tester, asset.title);
      scroll = _scrollRect(tester);
      expect(frame.bottom, lessThanOrEqualTo(scroll.top + 0.6));
      expect(scroll.width, greaterThanOrEqualTo(800 - 40));
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-08c phone landscape (h < 480) is two 50/50 columns at 100% and 200%, and R5 holds at 844x390',
    (tester) async {
      final handle = tester.ensureSemantics();
      // space_1_09 (31 tokens): the right column really scrolls at
      // both phone-landscape sizes, so "chips reachable" and
      // "scrolling does not drag the artwork" are not vacuous.
      final asset = _longSentenceAsset();
      final image = await _imageOf(tester, 1262, 1000);

      // 568x320 and 844x390 (the h < 480 branch), each at 100% and
      // at 200% text (contract §4): two columns split 50/50, no
      // overflow, chips reachable, the artwork still visible.
      for (final scaled in [false, true]) {
        for (final size in [const Size(568, 320), const Size(844, 390)]) {
          final at = '$size at ${scaled ? 200 : 100}%';
          _setSurface(tester, size.width, size.height);
          if (scaled) {
            await tester.pumpWidget(
              _scaledApp(
                WordPlayScreen(asset: asset, image: image, rng: Random(42)),
              ),
            );
            await tester.pumpAndSettle();
          } else {
            await _pumpWords(tester, asset: asset, image: image);
          }
          expect(tester.takeException(), isNull, reason: at);
          final left = _columnRect(
            tester,
            _artwork(asset.title),
            _textScrollable(),
          );
          final right = _columnRect(
            tester,
            _textScrollable(),
            _artwork(asset.title),
          );
          expect(
            left.right,
            lessThanOrEqualTo(right.left + 0.6),
            reason: 'two columns at $at',
          );
          // 50/50 on the column rects inside the SafeArea (§2.3),
          // off by at most 1dp. The h < 480 branch wins over the
          // width branch — 844x390 splits evenly too, NOT 55-60%.
          expect(
            (left.width - right.width).abs(),
            lessThanOrEqualTo(1.0),
            reason: at,
          );
          // The artwork in the left column stays visible: larger
          // than the old 64dp thumb and fully on screen.
          final frame = _frameRect(tester, asset.title);
          expect(frame.width, greaterThan(64), reason: at);
          expect(frame.height, greaterThan(64), reason: at);
          expect(
            frame.bottom,
            lessThanOrEqualTo(size.height + 0.6),
            reason: at,
          );
          // Chips stay reachable: scrolling the right column brings
          // the last chip fully into its viewport, and the scroll
          // leaves the artwork where it was.
          final lastChip = find.byKey(const ValueKey('pool_30'));
          await tester.ensureVisible(lastChip);
          await tester.pump();
          expect(
            _scrollState(tester).position.pixels,
            greaterThan(0),
            reason: at,
          );
          final viewport = _scrollRect(tester);
          final chip = tester.getRect(lastChip);
          expect(
            chip.top,
            greaterThanOrEqualTo(viewport.top - 0.6),
            reason: at,
          );
          expect(
            chip.bottom,
            lessThanOrEqualTo(viewport.bottom + 0.6),
            reason: at,
          );
          expect(_frameRect(tester, asset.title), frame, reason: at);
        }
      }

      // R5 at 844x390: non-zero insets (48dp, a real landscape
      // notch, wider than any page padding) keep both columns
      // inside the safe area.
      _setSurface(tester, 844, 390);
      tester.view.padding = const FakeViewPadding(left: 48, right: 48);
      addTearDown(tester.view.resetPadding);
      await _pumpWords(tester, asset: asset, image: image);
      final left = _columnRect(
        tester,
        _artwork(asset.title),
        _textScrollable(),
      );
      final right = _columnRect(
        tester,
        _textScrollable(),
        _artwork(asset.title),
      );
      expect(left.left, greaterThanOrEqualTo(48 - 0.6));
      expect(right.right, lessThanOrEqualTo(844 - 48 + 0.6));
      handle.dispose();
    },
  );

  test(
    'WAF-T1-08d breakpoint truth table: wordPlayUsesTwoColumns matches every pinned boundary cell',
    () {
      // The pinned table of §2.3 — each cell asserted exactly;
      // a mutant that flips any single boundary cell fails the
      // matching line.
      expect(wordPlayUsesTwoColumns(const Size(834, 833)), isTrue);
      expect(wordPlayUsesTwoColumns(const Size(834, 834)), isFalse);
      expect(wordPlayUsesTwoColumns(const Size(833, 480)), isFalse);
      expect(wordPlayUsesTwoColumns(const Size(833, 479)), isTrue);
      expect(wordPlayUsesTwoColumns(const Size(800, 600)), isFalse);
      // The four narrative sizes of §2.3.
      expect(wordPlayUsesTwoColumns(const Size(1112, 834)), isTrue);
      expect(wordPlayUsesTwoColumns(const Size(834, 1112)), isFalse);
      expect(wordPlayUsesTwoColumns(const Size(568, 320)), isTrue);
      expect(wordPlayUsesTwoColumns(const Size(844, 390)), isTrue);
    },
  );

  testWidgets(
    'WAF-T1-09 semantics: pinned labels and hint, the title read exactly once, S2-04 zone labels kept, light tree equals dark tree, zoom bar geometry and opaque background',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final asset = _realAsset('a1p1');
      final image = await _imageOf(tester, 1200, 900);
      await _pumpWords(tester, asset: asset, image: image);

      // The pinned label + hint pair (§2.5): the hint carries
      // the guidance, the label is the title only. Mutants: no
      // label (today's state), guidance stuffed into the label.
      final artworkNode = tester.getSemantics(_artwork(asset.title));
      final artworkData = artworkNode.getSemanticsData();
      expect(artworkData.label, 'Artwork: ${asset.title}');
      // onTapHint (§2.5) is a hint override of the tap action — it
      // lives in SemanticsNode.hintOverrides, not in
      // SemanticsData.hint, which must stay empty.
      expect(artworkNode.hintOverrides?.onTapHint, 'view full screen');
      expect(artworkData.hint, isEmpty);
      expect(artworkData.hasAction(ui.SemanticsAction.tap), isTrue);

      // The title is read exactly once in the semantics tree:
      // the visible title text and the artwork label must be
      // merged/excluded on one side (§2.5).
      final lightLabels = _semanticsLabels(tester);
      expect(
        lightLabels.where((l) => l.contains(asset.title)).length,
        1,
        reason: 'the title must appear once in the semantics tree',
      );

      // The S2-04 invariants survive: both zones stay labelled
      // containers.
      for (final zone in ['Your sentence', 'Word bank']) {
        expect(
          find.byWidgetPredicate(
            (w) => w is Semantics && w.container && w.properties.label == zone,
          ),
          findsOneWidget,
          reason: zone,
        );
      }

      // Light tree == dark tree.
      await _pumpWords(tester, asset: asset, image: image, dark: true);
      expect(_semanticsLabels(tester), lightLabels);
      await _pumpWords(tester, asset: asset, image: image);

      // Zoom controls: pinned labels, every button >= 56x56,
      // gaps >= 12dp, and the bar behind them is OPAQUE
      // (rubric §5.1 geometry, contract §2.2).
      await _openZoom(tester, asset.title);
      final buttonRects = <String, Rect>{};
      for (final label in ['Close artwork', 'Zoom in', 'Zoom out']) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
        buttonRects[label] = tester.getRect(find.bySemanticsLabel(label));
        expect(
          buttonRects[label]!.width,
          greaterThanOrEqualTo(56 - 0.6),
          reason: '$label width',
        );
        expect(
          buttonRects[label]!.height,
          greaterThanOrEqualTo(56 - 0.6),
          reason: '$label height',
        );
      }
      final sorted = buttonRects.values.toList()
        ..sort((a, b) => a.left.compareTo(b.left));
      for (var i = 0; i + 1 < sorted.length; i++) {
        expect(
          sorted[i + 1].left - sorted[i].right,
          greaterThanOrEqualTo(12 - 0.6),
          reason: 'zoom bar buttons are at least 12dp apart',
        );
      }
      // The bar is the NEAREST background painted behind all three
      // buttons (walking up from their closest common ancestor):
      // it must be opaque, and it must be a bar — not the page's
      // own Scaffold/Material, which an open-ended walk reaches
      // whenever the bar itself is translucent or missing.
      List<Element> chainOf(String label) {
        final start = tester.element(find.bySemanticsLabel(label));
        final chain = <Element>[start];
        start.visitAncestorElements((e) {
          chain.add(e);
          return true;
        });
        return chain;
      }

      final chains = [for (final label in buttonRects.keys) chainOf(label)];
      final common = chains.first.firstWhere(
        (e) => chains.every((chain) => chain.contains(e)),
      );
      Color? barColor;
      Rect? barRect;
      for (final element in chains.first.skipWhile(
        (e) => !identical(e, common),
      )) {
        final w = element.widget;
        Color? color;
        if (w is ColoredBox) {
          color = w.color;
        } else if (w is Container) {
          final d = w.decoration;
          color = d is BoxDecoration ? d.color : w.color;
        } else if (w is DecoratedBox) {
          final d = w.decoration;
          if (d is BoxDecoration) color = d.color;
        } else if (w is Material && w.type != MaterialType.transparency) {
          color = w.color;
        }
        if (color == null) continue;
        barColor = color;
        final box = element.renderObject! as RenderBox;
        barRect = box.localToGlobal(Offset.zero) & box.size;
        break;
      }
      expect(barColor, isNotNull, reason: 'the zoom buttons sit on a bar');
      expect(
        barColor!.a,
        1.0,
        reason: 'the zoom control bar sits on an opaque token surface',
      );
      expect(
        barRect!.height,
        lessThan(844 / 2),
        reason: 'a bar, not the whole page behind the picture',
      );
      await _closeZoom(tester);
      handle.dispose();
    },
  );

  testWidgets(
    'WAF-T1-10 golden word_play_wide at 1112x834 by the local shot() khuôn, main image a 1x1 MemoryImage',
    (tester) async {
      _setSurface(tester, 1112, 834);
      final asset = _realAsset('a1p1');
      // The shot() khuôn of §5.1, copied locally (the original is
      // a local function inside ui2_dark_goldens_test.dart's
      // main() and cannot be imported): pumpWidget -> pump ->
      // runAsync 30ms -> pump. No fake time is advanced.
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: WordPlayScreen(
            asset: asset,
            image: MemoryImage(_onePixelPng),
            rng: Random(42),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
      // Feat-side binding (§5.1): the screen is at its final
      // state at t = 0 — nothing may still be animating.
      expect(tester.hasRunningAnimations, isFalse);
      if (Platform.isLinux) {
        await expectLater(
          find.byType(WordPlayScreen),
          matchesGoldenFile('../../goldens/word_play_wide.png'),
        );
      }
    },
  );

  testWidgets(
    'WAF-T1-10 golden word_zoom at 390x844 by its own pinned capture order (no shot(), no 30ms wait, no fake time)',
    (tester) async {
      // Pinned order (contract §4/WAF-T1-10): surface 390x844,
      // dpr 1.0 -> disableAnimations at platform level (with the
      // teardown clear) -> pumpWidget -> pump -> open the zoom
      // by tester.semantics.tap (semantics are already enabled
      // in testWidgets — this case takes no ensureSemantics()
      // handle at all) -> pump -> runAsync precache of the real
      // play asset -> pump -> capture.
      _setSurface(tester, 390, 844);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final asset = _realAsset('a1p1');
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: WordPlayScreen(
            asset: asset,
            image: MemoryImage(_onePixelPng),
            rng: Random(42),
          ),
        ),
      );
      await tester.pump();
      tester.semantics.tap(find.semantics.byLabel('Artwork: ${asset.title}'));
      await tester.pump();
      await tester.runAsync(
        () => precacheImage(
          AssetImage('content/${asset.playPath}'),
          tester.element(find.byType(WordPlayScreen, skipOffstage: false)),
        ),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      if (Platform.isLinux) {
        await expectLater(
          find.byType(Scaffold).last,
          matchesGoldenFile('../../goldens/word_zoom.png'),
        );
      }
    },
  );

  testWidgets(
    'WAF-T1-11 a missing image leaves a frame-sized empty paper frame, opens no zoom, and the ván still completes',
    (tester) async {
      final handle = tester.ensureSemantics();
      _setSurface(tester, 390, 844);
      final asset = _realAsset('a1p1');
      final completions = <Duration>[];
      await _pumpWords(
        tester,
        asset: asset,
        image: const AssetImage('content/packs/animals/1/a1p1/nope.webp'),
        completions: completions,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // The empty frame keeps the frame's size — it does not
      // collapse to a 0dp (or 64dp) box. Mutant: an errorBuilder
      // returning a zero-size box.
      final imageRect = tester.getRect(find.byType(Image));
      expect(imageRect.height, greaterThan(150));
      expect(imageRect.width, greaterThanOrEqualTo(350));

      // Tapping the empty frame opens no zoom.
      await tester.tapAt(imageRect.center);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close artwork'), findsNothing);

      // The ván plays through to completion.
      for (var i = 0; i < 11; i++) {
        await _tapPool(tester, i);
      }
      expect(completions, hasLength(1));
      handle.dispose();
    },
  );
}
