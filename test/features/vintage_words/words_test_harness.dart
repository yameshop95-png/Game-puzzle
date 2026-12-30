// Shared helpers of the Words screen's tests
// (test/features/vintage_words). Not a test itself.
//
// Where things are comes from the screen's own layout,
// read off its painters, never from numbers copied here.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/vintage_words/words_finish.dart';
import 'package:game_puzzle/features/vintage_words/words_game.dart';
import 'package:game_puzzle/features/vintage_words/words_layout.dart';
import 'package:game_puzzle/features/vintage_words/words_painters.dart';
import 'package:game_puzzle/features/vintage_words/words_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/sound_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../vintage_play/vintage_test_harness.dart';

export '../vintage_play/vintage_test_harness.dart'
    show
        Device,
        SoundRecorder,
        TestImage,
        a23Landscape,
        a23Portrait,
        barsLandscape,
        barsPortrait,
        leaveScreen,
        loadTestPicture,
        mockLandscape,
        mockPortrait,
        pinnedDevices,
        readyImage,
        recordAnnouncements,
        shotRootKey,
        tabletLandscape,
        tabletPortrait,
        testPicture,
        useDevice;

/// The type of everything on the screen that names none of
/// its own, as the app's theme gives it to the Scaffold
/// there: what words and names are measured on. WID-WJA-60
/// holds it to the screen's.
const TextStyle wordsTestBase = TextStyle(
  fontFamily: 'Atkinson Hyperlegible',
  letterSpacing: 0.25,
);

/// A Galaxy A23, as the app gets its window there:
/// 1080 x 2408 pixels at 2.8125 to one, the status bar 24.2
/// over the window, the three keys outside it. Upright this
/// is the window that puts the Jigsaw's board where a
/// photograph of the phone has it (issue #2, comment
/// 8170184570: from 359 to 1360 pixels down). On its side the
/// camera's strip is outside too, as in PLAY-1's 784.7.
///
/// [a23Portrait] and [a23Landscape] are smaller: what the
/// old play screen had left, upright under its app bar.
const Device a23Up = Device('A23 384x808.2', Size(384, 808.2), top: 24.2);
const Device a23Side = Device('A23 784.7x384', Size(784.7, 384), top: 24.2);

/// Seven words, one of them twice ("The", "the"), which
/// open the painting's story.
const PuzzleAsset wordsAsset = PuzzleAsset(
  id: 'landmarks_1_24',
  theme: 'landmarks',
  level: 1,
  title: 'Niagara',
  textEn:
      'The river bends at the last lip. Frederic Edwin Church '
      'painted Niagara in 1857 from the Canadian side of the '
      'Horseshoe Falls. He left out the near bank, so the viewer '
      'seems to stand on the water at the very lip of the fall. '
      'The canvas is more than two metres wide. When it was '
      'shown in New York, people paid to see this one painting '
      'and queued in the street. It then travelled to London, '
      'where the critic John Ruskin is said to have looked for '
      'the trick behind the rainbow and found only paint. The '
      'picture made Church the most famous painter in America.',
  textEnWord: 'The river bends at the last lip.',
  playPath: 'packs/landmarks/1/landmarks_1_24/play.webp',
  thumbPath: 'packs/landmarks/1/landmarks_1_24/thumb.webp',
  creator: 'Frederic Edwin Church',
  institution: 'National Gallery of Art',
  creationYearText: '1857',
  jigsawFraming: JigsawFraming.focalCrop,
);

/// The same painting played at its own shape.
const PuzzleAsset wordsFullAsset = PuzzleAsset(
  id: 'landmarks_1_24',
  theme: 'landmarks',
  level: 1,
  title: 'Niagara',
  textEn: 'Church painted it in 1857. The river bends at the last lip.',
  textEnWord: 'The river bends at the last lip.',
  playPath: 'packs/landmarks/1/landmarks_1_24/play.webp',
  thumbPath: 'packs/landmarks/1/landmarks_1_24/thumb.webp',
  creator: 'Frederic Edwin Church',
  institution: 'National Gallery of Art',
  creationYearText: '1857',
);

/// The same painting with the mark of a masterpiece, which
/// it is in the game's own manifest, one of five.
const PuzzleAsset wordsMasterpiece = PuzzleAsset(
  id: 'landmarks_1_24',
  theme: 'landmarks',
  level: 1,
  title: 'Niagara',
  textEn: 'The river bends at the last lip. Church painted it in 1857.',
  textEnWord: 'The river bends at the last lip.',
  playPath: 'packs/landmarks/1/landmarks_1_24/play.webp',
  thumbPath: 'packs/landmarks/1/landmarks_1_24/thumb.webp',
  creator: 'Frederic Edwin Church',
  institution: 'National Gallery of Art',
  creationYearText: '1857',
  jigsawFraming: JigsawFraming.focalCrop,
  masterpiece: true,
);

/// Twenty-two words, as many as the longest sentence of the
/// game has: they never all fit in the tray at once.
const PuzzleAsset wordsLongAsset = PuzzleAsset(
  id: 'landmarks_1_10',
  theme: 'landmarks',
  level: 1,
  title: 'Westminster Palace',
  textEn: 'The palace floats on its river.',
  textEnWord:
      'Like his other London plates, this one wears a border of '
      'his own sketches, a frame of little scenes around the scene.',
  playPath: 'packs/landmarks/1/landmarks_1_10/play.webp',
  thumbPath: 'packs/landmarks/1/landmarks_1_10/thumb.webp',
  creator: 'F\u00E9lix-Hilaire Buhot',
  institution: 'National Gallery of Art',
  creationYearText: '1884',
  jigsawFraming: JigsawFraming.focalCrop,
);

/// A store without a database, as [FakeDao] is, that also
/// keeps the unfinished games of Words.
class WordsFakeDao extends FakeDao {
  /// The rows, by painting.
  final Map<String, WordsInProgressSave> games =
      <String, WordsInProgressSave>{};

  /// The game kept of [imageId], as the shell reads it.
  WordsSave? kept(String imageId) {
    final row = games[imageId];
    if (row == null) return null;
    return (
      sentence: row.sentenceHash,
      order: row.trayOrder,
      places: row.placed,
      hints: row.hintsUsed,
      elapsedMs: row.elapsedMs,
    );
  }

  @override
  Future<void> saveWordsInProgress(WordsInProgressSave save) async =>
      games[save.imageId] = save;

  @override
  Future<WordsInProgressSave?> wordsInProgressFor(String imageId) async =>
      games[imageId];

  @override
  Future<void> deleteWordsInProgress(String imageId) async =>
      games.remove(imageId);
}

/// A [SoundRecorder] that also writes down which of the two
/// chimes a finished puzzle asked for.
class ChimeRecorder extends SoundRecorder {
  final List<bool> masterpieces = <bool>[];

  @override
  void playCompletion({required bool masterpiece}) {
    masterpieces.add(masterpiece);
    super.playCompletion(masterpiece: masterpiece);
  }
}

/// The 125 paintings of the game's own manifest.
Future<List<PuzzleAsset>> gamePaintings() => AssetLoader(
  loadString: (path) async => File(path).readAsStringSync(),
).load();

/// The shape of every painting's picture, width over
/// height, read from the head of its file.
Future<Map<String, double>> paintingShapes(List<PuzzleAsset> paintings) async {
  final shapes = <String, double>{};
  for (final painting in paintings) {
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      File('content/${painting.playPath}').readAsBytesSync(),
    );
    final picture = await ui.ImageDescriptor.encoded(buffer);
    shapes[painting.id] = picture.width / picture.height;
    picture.dispose();
    buffer.dispose();
  }
  return shapes;
}

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File(file).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  }
  await loader.load();
}

/// The game's own type: words are measured in it.
Future<void> loadGameFonts() async {
  await _load('Fraunces', [
    'assets/fonts/Fraunces-400.ttf',
    'assets/fonts/Fraunces-600.ttf',
  ]);
  await _load('Atkinson Hyperlegible', [
    'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
    'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
  ]);
}

/// Shows the screen on [device]; with [settings], the menu has
/// the app's three settings in it, as from the shell.
/// [soundSheet] is true while the shell's Sound sheet stands
/// over the game; the menu's Sound opens it.
Future<void> pumpWords(
  WidgetTester tester, {
  Device device = a23Up,
  ImageProvider? image,
  PuzzleAsset asset = wordsAsset,
  bool dark = false,
  WordsSave? saved,
  String themeName = 'Landmarks',
  bool told = true,
  ProgressDao? dao,
  SoundService? sound,
  double textScale = 1,
  bool boldText = false,
  bool reduceMotion = false,
  bool accessibleNavigation = false,
  Duration Function()? clock,
  void Function(Duration)? onSolved,
  VoidCallback? onNext,
  VoidCallback? onBack,
  ValueChanged<bool>? onPlayingChanged,
  bool settings = false,
  ValueNotifier<bool>? soundSheet,
  int seed = 7,
}) async {
  useDevice(tester, device);
  await tester.pumpWidget(
    RepaintBoundary(
      key: shotRootKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildPaperFoxTheme(PaperFoxTokens.light),
        darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            boldText: boldText,
            disableAnimations: reduceMotion,
            accessibleNavigation: accessibleNavigation,
          ),
          child: child!,
        ),
        home: WordsPlayScreen(
          asset: asset,
          image: image ?? readyImage(),
          themeName: themeName,
          rng: Random(seed),
          saved: saved,
          told: told,
          progressDao: dao,
          soundService: sound,
          onSolved: onSolved,
          onNextPainting: onNext,
          onBackToThemes: onBack,
          onPlayingChanged: onPlayingChanged,
          clockSource: clock,
          onSoundAction: settings ? () => soundSheet?.value = true : null,
          soundOverlayOpen: soundSheet,
          themeMode: settings ? ThemeMode.system : null,
          onThemeModeChanged: settings ? (_) {} : null,
          onKeepScreenOnChanged: settings ? (_) {} : null,
        ),
      ),
    ),
  );
  await tester.pump();
}

T _painter<T extends CustomPainter>(WidgetTester tester, String key) =>
    tester.widget<CustomPaint>(find.byKey(ValueKey<String>(key))).painter! as T;

WordsBoardPainter boardOf(WidgetTester tester) =>
    _painter<WordsBoardPainter>(tester, 'words-board-painter');
WordsTrayPainter trayOf(WidgetTester tester) =>
    _painter<WordsTrayPainter>(tester, 'words-tray-painter');
WordsMotionPainter motionOf(WidgetTester tester) =>
    _painter<WordsMotionPainter>(tester, 'words-motion-painter');

/// The words on their way into the story; null when they
/// are all home or the game is still on.
WordsFlightPainter? flightOf(WidgetTester tester) {
  final found = find.byKey(const ValueKey('words-flight-painter'));
  if (found.evaluate().isEmpty) return null;
  return tester.widget<CustomPaint>(found).painter! as WordsFlightPainter;
}

WordsGame gameOf(WidgetTester tester) => boardOf(tester).game;
WordsLayout layoutOf(WidgetTester tester) => boardOf(tester).layout;

/// The words in the tray, from its start.
List<String> trayWords(WidgetTester tester) => trayOf(tester).words;

/// Where the pieces of the tray lie now.
List<Rect> slotsOf(WidgetTester tester) {
  final tray = trayOf(tester);
  return tray.layout.slots(tray.words.length, tray.scroll);
}

/// Where a piece whose word belongs in [place] lies in the
/// tray.
Rect slotFor(WidgetTester tester, int place) {
  final tray = trayOf(tester);
  final wanted = gameOf(tester).sentence.tokens[place].keys.join();
  for (var i = 0; i < tray.pieces.length; i++) {
    final word = tray.words[i].toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    if (word == wanted) return slotsOf(tester)[i];
  }
  fail('no word for place ${place + 1} in the tray');
}

Rect placeOf(WidgetTester tester, int place) =>
    layoutOf(tester).placeRect(place);

/// Lets everything in the air come to rest, in frames of a
/// phone.
Future<void> rest(WidgetTester tester, [int ms = 900]) async {
  for (var t = 0; t < ms; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// Scrolls the tray, with its own arrows, until [slot]'s
/// middle can be touched.
Future<Rect> bringIn(WidgetTester tester, Rect Function() slot) async {
  for (var i = 0; i < 40; i++) {
    final layout = layoutOf(tester);
    final well = layout.landscape
        ? layout.wellRect.deflate(46)
        : layout.wellRect.deflate(4);
    final at = slot();
    if (layout.landscape
        ? at.center.dy > well.top && at.center.dy < well.bottom
        : at.center.dx > well.left && at.center.dx < well.right) {
      return at;
    }
    final on = layout.landscape
        ? at.center.dy >= well.bottom
        : at.center.dx >= well.right;
    await tester.tapAt(
      (on ? layout.arrowForwardRect : layout.arrowBackRect).center,
    );
    await rest(tester, 320);
  }
  fail('the tray never showed the word');
}

/// Taps the word that belongs in [word], lying in the tray,
/// and then the empty [place].
Future<void> tapInto(
  WidgetTester tester,
  int word,
  int place, {
  bool land = true,
}) async {
  final slot = await bringIn(tester, () => slotFor(tester, word));
  await tester.tapAt(slot.center);
  await tester.pump();
  await tester.tapAt(placeOf(tester, place).center);
  await tester.pump();
  if (land) await rest(tester);
}

/// Taps the word that belongs in [place] into it.
Future<void> tapRight(WidgetTester tester, int place, {bool land = true}) =>
    tapInto(tester, place, place, land: land);

/// Puts every word but the last [left] in its place.
Future<void> solveTo(WidgetTester tester, int left) async {
  final count = gameOf(tester).length;
  for (var place = 0; place < count - left; place++) {
    if (gameOf(tester).isRight(place)) continue;
    await tapRight(tester, place);
  }
}

/// Lifts what lies at [from], carries it so that its
/// middle is over [to], and lets go, unless [drop] is
/// false: the finger is given back either way.
Future<TestGesture> dragTo(
  WidgetTester tester,
  Offset from,
  Offset to, {
  bool drop = true,
}) async {
  final layout = layoutOf(tester);
  final gesture = await tester.startGesture(from);
  // Across the tray: a pick-up, not a scroll.
  await gesture.moveBy(
    layout.landscape ? const Offset(-24, 0) : const Offset(0, -24),
  );
  await tester.pump(const Duration(milliseconds: 16));
  // The piece is held 48 above the finger, less near the
  // bottom of the screen.
  final bottom = layout.bodyRect.bottom;
  var finger = to.dy + 48;
  if (bottom - finger < 96) finger = (to.dy + bottom * 0.5) / 1.5;
  await gesture.moveTo(Offset(to.dx, finger));
  await tester.pump(const Duration(milliseconds: 16));
  if (!drop) return gesture;
  await gesture.up();
  await tester.pump();
  return gesture;
}
