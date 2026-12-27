// Shared helpers of the vintage play screen tests
// (test/features/vintage_play). Not a test itself.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), from the P0 test list on
// issue #2 (comment 7964381066). The Generator must not
// edit, skip or loosen these tests.
//
// Everything a test needs to know about where things are
// comes from the screen's own layout object
// (`vintageLayoutFor`), never from numbers copied here.
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_badge.dart';
import 'package:game_puzzle/features/vintage_play/vintage_board_painter.dart';
import 'package:game_puzzle/features/vintage_play/vintage_geometry.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_motion.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/sound_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// A screen to run a test on: logical size and the
/// device's own insets.
class Device {
  const Device(
    this.name,
    this.size, {
    this.top = 0,
    this.bottom = 0,
    this.left = 0,
    this.right = 0,
    this.dpr = 2,
  });

  final String name;
  final Size size;
  final double top;
  final double bottom;
  final double left;
  final double right;
  final double dpr;

  bool get landscape => size.width > size.height;
}

/// The phone the mock was drawn for, on its side and
/// upright.
const Device mockLandscape = Device('844x390', Size(844, 390));
const Device mockPortrait = Device('390x844', Size(390, 844));

/// Paul's Galaxy A23, on its side (the body measured
/// in PLAY-1) and upright.
const Device a23Landscape = Device('784.7x359.8', Size(784.7, 359.8));
const Device a23Portrait = Device('384x729', Size(384, 729));

/// A tablet, both ways.
const Device tabletLandscape = Device('1280x800', Size(1280, 800));
const Device tabletPortrait = Device('800x1280', Size(800, 1280));

/// A phone with system bars, both ways.
const Device barsPortrait = Device(
  '412x915 bars',
  Size(412, 915),
  top: 24,
  bottom: 16,
);
const Device barsLandscape = Device(
  '915x412 bars',
  Size(915, 412),
  top: 24,
  left: 32,
  bottom: 16,
);

const List<Device> pinnedDevices = <Device>[
  mockLandscape,
  a23Landscape,
  mockPortrait,
  a23Portrait,
  tabletLandscape,
  tabletPortrait,
];

/// A painting with a story long enough to scroll.
const PuzzleAsset testAsset = PuzzleAsset(
  id: 'landmarks_1_24',
  theme: 'landmarks',
  level: 1,
  title: 'Niagara',
  textEn:
      'Frederic Edwin Church painted Niagara in 1857 from the '
      'Canadian side of the Horseshoe Falls. He left out the '
      'near bank, so the viewer seems to stand on the water at '
      'the very lip of the fall. The canvas is more than two '
      'metres wide. When it was shown in New York, people paid '
      'to see this one painting and queued in the street. It '
      'then travelled to London, where the critic John Ruskin '
      'is said to have looked for the trick behind the rainbow '
      'and found only paint. The picture made Church the most '
      'famous painter in America. He went on to paint the '
      'Andes, icebergs off Labrador and the ruins of Petra, '
      'always from sketches made on the spot. Niagara now '
      'hangs in the National Gallery of Art in Washington.',
  playPath: 'packs/landmarks/1/landmarks_1_24/play.webp',
  thumbPath: 'packs/landmarks/1/landmarks_1_24/thumb.webp',
  creator: 'Frederic Edwin Church',
  institution: 'National Gallery of Art',
  creationYearText: '1857',
  // Played on the square of the mock (`focal_crop`,
  // the 71 paintings that keep it). The board of a
  // painting played at its own shape has tests of its
  // own, on [fullAsset].
  jigsawFraming: JigsawFraming.focalCrop,
);

/// The same painting played at its own shape: a `full`
/// painting (no `jigsaw_framing` in the manifest), whose
/// board takes the picture's shape up to 1.5 either way
/// (chat, 23 Dec 2026: "Đúng cả hai").
const PuzzleAsset fullAsset = PuzzleAsset(
  id: 'landmarks_1_24',
  theme: 'landmarks',
  level: 1,
  title: 'Niagara',
  textEn:
      'Frederic Edwin Church painted Niagara in 1857 from the '
      'Canadian side of the Horseshoe Falls.',
  playPath: 'packs/landmarks/1/landmarks_1_24/play.webp',
  thumbPath: 'packs/landmarks/1/landmarks_1_24/thumb.webp',
  creator: 'Frederic Edwin Church',
  institution: 'National Gallery of Art',
  creationYearText: '1857',
);

/// An image provider a test controls: it has a picture
/// at once, fails at once, or stays pending until the
/// test says otherwise.
class TestImage extends ImageProvider<TestImage> {
  TestImage.ready(ui.Image image) : _completer = _TestImageCompleter() {
    _completer.deliver(image);
  }

  TestImage.failing() : _completer = _TestImageCompleter(failing: true);

  TestImage.pending() : _completer = _TestImageCompleter();

  final _TestImageCompleter _completer;

  /// The first frame arrives now.
  void deliver(ui.Image image) => _completer.deliver(image);

  /// The picture turns out to be unreadable now.
  void fail() => _completer.failNow();

  @override
  Future<TestImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<TestImage>(this);

  @override
  ImageStreamCompleter loadImage(TestImage key, ImageDecoderCallback decode) =>
      _completer;
}

class _TestImageCompleter extends ImageStreamCompleter {
  _TestImageCompleter({this.failing = false});

  bool failing;
  bool _reported = false;

  void deliver(ui.Image image) => setImage(ImageInfo(image: image.clone()));

  void failNow() {
    failing = true;
    if (hasListeners) _report();
  }

  void _report() {
    if (_reported) return;
    _reported = true;
    reportError(exception: 'test picture cannot be read', silent: true);
  }

  @override
  void addListener(ImageStreamListener listener) {
    super.addListener(listener);
    // Reported only once someone who can take an error
    // listens (the image cache listens first, and
    // cannot), so the error always has a handler.
    if (failing && listener.onError != null) _report();
  }
}

ui.Image? _picture;

/// A small picture (120 x 90, four coloured quarters),
/// made once. Call from setUpAll: making a picture is
/// real asynchronous work.
Future<void> loadTestPicture() async {
  if (_picture != null) return;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const quarters = <Color>[
    Color(0xFFB04A2F),
    Color(0xFF2F6CB0),
    Color(0xFF3F8F4F),
    Color(0xFFD8B24A),
  ];
  for (var i = 0; i < 4; i++) {
    canvas.drawRect(
      Rect.fromLTWH((i % 2) * 60, (i ~/ 2) * 45, 60, 45),
      Paint()..color = quarters[i],
    );
  }
  _picture = await recorder.endRecording().toImage(120, 90);
}

/// The small picture itself (after [loadTestPicture]).
ui.Image testPicture() => _picture!;

/// A provider that has its first frame at once.
TestImage readyImage() => TestImage.ready(_picture!);

/// A save of [imageId] at [grid] with [homeIds] on
/// their home cells and [others] (piece id -> cell) on
/// any cell.
InProgressSave saveWith(
  int grid,
  Iterable<int> homeIds, {
  String imageId = 'landmarks_1_24',
  Map<int, CellPos> others = const <int, CellPos>{},
  List<int>? trayOrder,
  int seed = 7,
  int elapsedMs = 0,
}) {
  final order =
      trayOrder ??
      (List<int>.generate(grid * grid, (i) => i)..shuffle(Random(seed)));
  return InProgressSave(
    imageId: imageId,
    gridSize: grid,
    placed: {
      'gridSize': grid,
      'placed': {
        for (final id in homeIds) '$id': [id ~/ grid, id % grid],
        for (final entry in others.entries)
          '${entry.key}': [entry.value.row, entry.value.col],
      },
    },
    trayOrder: order,
    elapsedMs: elapsedMs,
    updatedAt: DateTime(2026, 12, 23),
  );
}

/// Every piece of a [grid] board but [missing] on its
/// home cell.
InProgressSave almostSolved(
  int grid, {
  int missing = 4,
  int elapsedMs = 0,
  List<int>? trayOrder,
}) => saveWith(
  grid,
  List<int>.generate(grid * grid, (i) => i).where((i) => i != missing),
  elapsedMs: elapsedMs,
  trayOrder: trayOrder,
);

/// A DAO that only writes down what it was asked. No
/// database: nothing here waits on real time.
class FakeDao implements ProgressDao {
  final List<InProgressSave> saves = <InProgressSave>[];
  final List<(String, int)> deletes = <(String, int)>[];
  final List<({String imageId, String mode, int? timeSeconds})> solved =
      <({String imageId, String mode, int? timeSeconds})>[];

  /// Every call, in order: 'save', 'delete', 'solved'.
  final List<String> log = <String>[];

  /// The settings rows written (key to value), kept
  /// apart from [log] (round 22: the hints used of a
  /// saved game are one of them).
  final Map<String, String> settingValues = <String, String>{};

  /// Every settings write, in order, as 'key=value'.
  final List<String> settingWrites = <String>[];

  /// Transactions run, counted.
  int transactions = 0;

  @override
  Future<String?> getSetting(String key) async => settingValues[key];

  @override
  Future<void> setSetting(String key, String value) async {
    settingValues[key] = value;
    settingWrites.add('$key=$value');
  }

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) {
    transactions++;
    return action();
  }

  @override
  Future<void> saveInProgress(InProgressSave save) async {
    log.add('save');
    saves.add(save);
  }

  @override
  Future<void> deleteInProgress(String imageId, int gridSize) async {
    log.add('delete');
    deletes.add((imageId, gridSize));
  }

  @override
  Future<void> markSolved(
    String imageId,
    String mode, {
    required DateTime solvedAt,
    int? timeSeconds,
  }) async {
    log.add('solved');
    solved.add((imageId: imageId, mode: mode, timeSeconds: timeSeconds));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('FakeDao: ${invocation.memberName}');
}

/// The cells a save says are taken: piece id -> cell.
Map<int, CellPos> placedOf(InProgressSave save) {
  final placed = save.placed['placed']! as Map;
  return {
    for (final entry in placed.entries)
      int.parse(entry.key as String): CellPos(
        (entry.value as List)[0] as int,
        (entry.value as List)[1] as int,
      ),
  };
}

/// A sound service that counts.
class SoundRecorder implements SoundService {
  int places = 0;
  int completions = 0;

  @override
  bool get musicEnabled => true;
  @override
  bool get soundEnabled => true;
  @override
  int get currentTrackIndex => 0;
  @override
  Future<void> start() async {}
  @override
  void playPlace() => places++;
  @override
  void playCompletion({required bool masterpiece}) => completions++;
  @override
  void setMusicEnabled(bool enabled) {}
  @override
  void setSoundEnabled(bool enabled) {}
  @override
  void handleLifecycle(AppLifecycleState state) {}
  @override
  Future<void> dispose() async {}
}

/// What the screen-reader was told, in order.
List<String> recordAnnouncements(WidgetTester tester) {
  final said = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (dynamic message) async {
      final map = message as Map<dynamic, dynamic>;
      if (map['type'] == 'announce') {
        said.add((map['data'] as Map<dynamic, dynamic>)['message'] as String);
      }
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return said;
}

const ValueKey<String> shotRootKey = ValueKey<String>('vintage-test-root');

void useDevice(WidgetTester tester, Device device) {
  tester.view.devicePixelRatio = device.dpr;
  tester.view.physicalSize = device.size * device.dpr;
  tester.view.padding = FakeViewPadding(
    top: device.top * device.dpr,
    bottom: device.bottom * device.dpr,
    left: device.left * device.dpr,
    right: device.right * device.dpr,
  );
  tester.view.viewPadding = tester.view.padding;
  addTearDown(tester.view.reset);
}

/// Builds the vintage screen on [device].
Future<void> pumpVintage(
  WidgetTester tester, {
  required Device device,
  ImageProvider? image,
  PuzzleAsset asset = testAsset,
  int grid = 3,
  bool dark = false,
  InProgressSave? save,
  int hintsUsed = 0,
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
  VoidCallback? onSoundAction,
  ValueNotifier<bool>? soundOverlayOpen,
  ValueChanged<bool>? onPlayingChanged,
  Future<List<int>?> Function()? trayOrderSource,
  int? seed = 7,
  ValueNotifier<ThemeMode>? themeSetting,
  ValueNotifier<bool>? keepScreenOnSetting,
  List<Object>? settingsLog,
}) async {
  useDevice(tester, device);
  // The shell's settings, as the app holds them: a pick
  // in the menu box's Settings changes the value, and
  // the app (theme included) is built again with it.
  final listenables = <Listenable>[?themeSetting, ?keepScreenOnSetting];
  await tester.pumpWidget(
    ListenableBuilder(
      listenable: Listenable.merge(listenables),
      builder: (context, _) => _vintageApp(
        device: device,
        image: image,
        asset: asset,
        grid: grid,
        dark: dark,
        save: save,
        hintsUsed: hintsUsed,
        dao: dao,
        sound: sound,
        textScale: textScale,
        boldText: boldText,
        reduceMotion: reduceMotion,
        accessibleNavigation: accessibleNavigation,
        clock: clock,
        onSolved: onSolved,
        onNext: onNext,
        onBack: onBack,
        onSoundAction: onSoundAction,
        soundOverlayOpen: soundOverlayOpen,
        onPlayingChanged: onPlayingChanged,
        trayOrderSource: trayOrderSource,
        seed: seed,
        themeSetting: themeSetting,
        keepScreenOnSetting: keepScreenOnSetting,
        settingsLog: settingsLog,
      ),
    ),
  );
  await tester.pump();
}

Widget _vintageApp({
  required Device device,
  required ImageProvider? image,
  required PuzzleAsset asset,
  required int grid,
  required bool dark,
  required InProgressSave? save,
  int hintsUsed = 0,
  required ProgressDao? dao,
  required SoundService? sound,
  required double textScale,
  required bool boldText,
  required bool reduceMotion,
  required bool accessibleNavigation,
  required Duration Function()? clock,
  required void Function(Duration)? onSolved,
  required VoidCallback? onNext,
  required VoidCallback? onBack,
  required VoidCallback? onSoundAction,
  required ValueNotifier<bool>? soundOverlayOpen,
  required ValueChanged<bool>? onPlayingChanged,
  required Future<List<int>?> Function()? trayOrderSource,
  required int? seed,
  required ValueNotifier<ThemeMode>? themeSetting,
  required ValueNotifier<bool>? keepScreenOnSetting,
  required List<Object>? settingsLog,
}) {
  return RepaintBoundary(
    key: shotRootKey,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      themeMode:
          themeSetting?.value ?? (dark ? ThemeMode.dark : ThemeMode.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          // False leaves the phone's own setting, so that
          // a test that sets bold text there still has it.
          boldText: boldText || MediaQuery.of(context).boldText,
          disableAnimations: reduceMotion,
          accessibleNavigation: accessibleNavigation,
        ),
        child: child!,
      ),
      home: VintagePlayScreen(
        asset: asset,
        image: image ?? readyImage(),
        themeName: 'Landmarks',
        gridSize: grid,
        rng: seed == null ? null : Random(seed),
        trayOrderSource: trayOrderSource,
        initialSave: save,
        initialHintsUsed: hintsUsed,
        progressDao: dao,
        soundService: sound,
        onSolved: onSolved,
        onNextPainting: onNext,
        onBackToThemes: onBack,
        onSoundAction: onSoundAction,
        soundOverlayOpen: soundOverlayOpen,
        onPlayingChanged: onPlayingChanged,
        clockSource: clock,
        themeMode: themeSetting?.value,
        onThemeModeChanged: themeSetting == null
            ? null
            : (mode) {
                settingsLog?.add(mode);
                themeSetting.value = mode;
              },
        keepScreenOn: keepScreenOnSetting?.value ?? false,
        onKeepScreenOnChanged: keepScreenOnSetting == null
            ? null
            : (on) {
                settingsLog?.add(on);
                keepScreenOnSetting.value = on;
              },
      ),
    ),
  );
}

/// Takes the screen away (after putting the app back
/// in the foreground: no frames are drawn while it is
/// paused).
Future<void> leaveScreen(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

/// Expects [actual] to be [expected] to within
/// [within] on every side.
void expectRectNear(
  Rect actual,
  Rect expected, {
  double within = 0.01,
  String reason = '',
}) {
  expect(actual.left, closeTo(expected.left, within), reason: '$reason left');
  expect(actual.top, closeTo(expected.top, within), reason: '$reason top');
  expect(
    actual.right,
    closeTo(expected.right, within),
    reason: '$reason right',
  );
  expect(
    actual.bottom,
    closeTo(expected.bottom, within),
    reason: '$reason bottom',
  );
}

/// The shape (width over height) of [testPicture]: the
/// whole painting the finished screen shows (round 13).
const double testPictureAspect = 120 / 90;

/// The layout the screen itself computes for [device].
/// [wholeAspect] is the whole painting's shape, which
/// sets the finished painting's place (round 13); the
/// screen passes its picture's.
VintageLayout layoutFor(
  Device device,
  int grid, {
  double labelScale = 1,
  double? wholeAspect,
}) => vintageLayoutFor(
  size: device.size,
  gridSize: grid,
  insetLeft: device.left,
  insetTop: device.top,
  insetRight: device.right,
  insetBottom: device.bottom,
  labelScale: labelScale,
  wholeAspect: wholeAspect,
);

VintageBoardPainter boardPainter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('vintage-board-painter')),
            )
            .painter!
        as VintageBoardPainter;

VintageTrayPainter trayPainter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('vintage-tray-painter')),
            )
            .painter!
        as VintageTrayPainter;

/// The tray painter, or null once the tray has left
/// the screen (the puzzle is finished).
VintageTrayPainter? trayPainterOrNull(WidgetTester tester) {
  final finder = find.byKey(const ValueKey('vintage-tray-painter'));
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<CustomPaint>(finder).painter! as VintageTrayPainter;
}

/// The painter of the pieces in the air: the one a
/// finger holds, with the outline of the cell under it,
/// and those gliding to a place. What it reports about
/// the held piece is live: it is read at the moment of
/// asking, not at the last build.
VintageMotionPainter motionPainter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('vintage-motion-painter')),
            )
            .painter!
        as VintageMotionPainter;

VintageMotion motionOf(WidgetTester tester) => motionPainter(tester).motion;

/// Whether the tray is closing up or opening right now.
bool traySliding(WidgetTester tester) {
  final slide = trayPainterOrNull(tester)?.slide;
  return slide != null && slide.value < 1;
}

/// Lets every piece in the air arrive and the tray
/// close up: frames of 16 ms, the way a phone draws
/// them, until nothing moves any more.
Future<void> settleMotion(WidgetTester tester) async {
  for (var frame = 0; frame < 200; frame++) {
    if (!motionOf(tester).moving && !traySliding(tester)) break;
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(motionOf(tester).moving, isFalse, reason: 'pieces still in the air');
  expect(traySliding(tester), isFalse, reason: 'tray still sliding');
  // The frame in which the board and the tray draw what
  // has arrived.
  await tester.pump();
}

Board boardOf(WidgetTester tester) => boardPainter(tester).art.board;

VintageLayout liveLayout(WidgetTester tester) => boardPainter(tester).layout;

List<int> trayOf(WidgetTester tester) => trayPainter(tester).trayPieces;

VintageCountBadge badge(WidgetTester tester) =>
    tester.widget<VintageCountBadge>(
      find.byKey(const ValueKey('vintage-count-badge')),
    );

Offset cellCentre(VintageLayout layout, CellPos pos) => Offset(
  layout.boardRect.left + layout.cellWidth * (pos.col + 0.5),
  layout.boardRect.top + layout.cellHeight * (pos.row + 0.5),
);

Rect cellRect(VintageLayout layout, CellPos pos) => Rect.fromLTWH(
  layout.boardRect.left + layout.cellWidth * pos.col,
  layout.boardRect.top + layout.cellHeight * pos.row,
  layout.cellWidth,
  layout.cellHeight,
);

/// Where slot [index] of the tray is on screen now.
Rect slotNow(WidgetTester tester, int index) =>
    liveLayout(tester).slotRect(index, trayPainter(tester).trayScroll);

/// Where the finger has to be for a lifted piece to be
/// shown with its centre at [centre]: the lift rule,
/// turned round.
Offset fingerFor(VintageLayout layout, Offset centre) {
  final bottom = layout.bodyRect.bottom;
  final plain = centre.dy + kVintageLift;
  final y = plain <= bottom - kVintageLiftBand
      ? plain
      : (centre.dy + kVintageLift * bottom / kVintageLiftBand) /
            (1 + kVintageLift / kVintageLiftBand);
  return Offset(centre.dx, y);
}

/// A free cell that is not the home of [pieceId].
CellPos wrongFreeCell(Board board, int pieceId) {
  final home = board.homeOf(pieceId);
  for (var row = 0; row < board.gridSize; row++) {
    for (var col = 0; col < board.gridSize; col++) {
      final pos = CellPos(row, col);
      if (pos != home && board.pieceAt(pos) == null) return pos;
    }
  }
  throw StateError('no free wrong cell');
}

/// Several frames, so that animations really advance.
Future<void> frames(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Starts a drag on the tray piece in slot [index]:
/// down on the slot, then far enough across the tray
/// for the piece to be picked up. The gesture is left
/// open.
Future<TestGesture> liftFromTray(WidgetTester tester, int index) async {
  final layout = liveLayout(tester);
  final start = slotNow(tester, index).center;
  final gesture = await tester.startGesture(start);
  // Across the tray: sideways out of the two-column
  // tray, upwards out of the one-row tray.
  final step = layout.landscape ? const Offset(-10, 0) : const Offset(0, -10);
  await gesture.moveBy(step);
  await gesture.moveBy(step);
  await tester.pump();
  return gesture;
}

/// Drags the tray piece in slot [index] so that it is
/// let go with its centre at [centre].
Future<void> dragFromTray(WidgetTester tester, int index, Offset centre) async {
  final gesture = await liftFromTray(tester, index);
  final finger = fingerFor(liveLayout(tester), centre);
  await gesture.moveTo(finger);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

/// Drags the board piece on [from] so that it is let
/// go with its centre at [centre].
Future<void> dragFromBoard(
  WidgetTester tester,
  CellPos from,
  Offset centre,
) async {
  final layout = liveLayout(tester);
  final gesture = await tester.startGesture(cellCentre(layout, from));
  await gesture.moveBy(const Offset(0, -10));
  await gesture.moveBy(const Offset(0, -10));
  await tester.pump();
  await gesture.moveTo(fingerFor(layout, centre));
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

/// Presses a tray arrow the way a finger does: a tap in
/// the middle of its touch target.
Future<void> pressArrow(WidgetTester tester, {required bool forward}) async {
  final layout = liveLayout(tester);
  final drawn = forward ? layout.arrowForwardRect : layout.arrowBackRect;
  await tester.tapAt(layout.arrowTouchRect(drawn).center);
}

/// A quick scroll along the tray, let go while still
/// moving, so that the tray glides on by itself. The
/// first frame of the glide has been pumped.
Future<void> flingTray(WidgetTester tester, {int fromSlot = 1}) async {
  final layout = liveLayout(tester);
  final step = layout.landscape ? const Offset(0, -30) : const Offset(-30, 0);
  final gesture = await tester.startGesture(slotNow(tester, fromSlot).center);
  for (var i = 1; i <= 5; i++) {
    await gesture.moveBy(step, timeStamp: Duration(milliseconds: 10 * i));
  }
  await tester.pump();
  await gesture.up(timeStamp: const Duration(milliseconds: 60));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

/// A point of the tray piece in slot [index] that lies
/// inside [zone] right now, or null when the slot and
/// the zone do not overlap by at least [least] each way.
Offset? pointOfSlotIn(
  WidgetTester tester,
  int index,
  Rect zone, {
  double least = 6,
}) {
  final shared = slotNow(tester, index).intersect(zone);
  if (shared.width < least || shared.height < least) return null;
  return shared.center;
}

/// Taps the tray piece in slot [index], then [cell].
Future<void> tapPlace(WidgetTester tester, int index, CellPos cell) async {
  await tester.tapAt(slotNow(tester, index).center);
  await tester.pump();
  await tester.tapAt(cellCentre(liveLayout(tester), cell));
  await tester.pump();
}

/// Taps the first tray piece onto its home cell.
Future<int> placeFirstHome(WidgetTester tester) async {
  final piece = trayOf(tester).first;
  await tapPlace(tester, 0, boardOf(tester).homeOf(piece));
  return piece;
}

/// Solves what is left of the board by taps.
Future<void> solveByTaps(WidgetTester tester) async {
  while (!boardOf(tester).isComplete) {
    await placeFirstHome(tester);
    await tester.pump(const Duration(milliseconds: 350));
  }
}

/// Lets the finish run to its end (the screen
/// rearranges, the badge finishes, the Skip key
/// appears).
Future<void> settleFinish(WidgetTester tester) => frames(tester, 4000);

/// The top bar's one key (round 13, chat 24 Dec 2026:
/// "Cỡ 17 3 gạch"): three lines, in the top left.
const ValueKey<String> menuKey = ValueKey<String>('vintage-menu-button');

/// Opens the menu with its key and waits for the box.
Future<void> openMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(menuKey));
  await tester.pump(const Duration(milliseconds: 300));
}

/// "Restart" in the menu: the box asks "Start this
/// puzzle again?" (it does not start yet).
Future<void> askRestart(WidgetTester tester) async {
  await openMenu(tester);
  await tester.tap(find.byKey(const ValueKey('vintage-menu-restart')));
  await tester.pump(const Duration(milliseconds: 300));
}

/// "Restart" in the menu, then "Restart" in its
/// question: a new game.
Future<void> restartFromMenu(WidgetTester tester) async {
  await askRestart(tester);
  await tester.tap(find.byKey(const ValueKey('vintage-menu-restart-yes')));
  await tester.pump(const Duration(milliseconds: 300));
}

/// Taps Skip and waits until the three buttons have
/// come in and answer.
Future<void> skipToButtons(WidgetTester tester) async {
  await tester.tap(find.text('Skip \u203A'));
  await frames(tester, 2000);
}

/// The save and delete calls are queued one after the
/// other: let the queue run.
Future<void> flushSaves(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// What a screen reader would stop at, in order.
List<String> spokenLabels(WidgetTester tester) => tester.semantics
    .simulatedAccessibilityTraversal()
    .map((node) => node.label)
    .where((label) => label.isNotEmpty)
    .toList();

/// The colour drawn at [points] (logical pixels) right
/// now.
Future<List<Color>> coloursAt(WidgetTester tester, List<Offset> points) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(shotRootKey),
  );
  final result = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    final height = image.height;
    image.dispose();
    return points.map((point) {
      final x = point.dx.round().clamp(0, width - 1);
      final y = point.dy.round().clamp(0, height - 1);
      final at = (y * width + x) * 4;
      return Color.fromARGB(
        data!.getUint8(at + 3),
        data.getUint8(at),
        data.getUint8(at + 1),
        data.getUint8(at + 2),
      );
    }).toList();
  });
  return result!;
}

Future<Color> colourAt(WidgetTester tester, Offset point) async =>
    (await coloursAt(tester, <Offset>[point])).single;
