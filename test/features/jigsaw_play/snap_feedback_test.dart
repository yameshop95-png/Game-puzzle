// PLAY-1 section 2.13(C) migration (review-approved
// list + plan 19/12/2026): per-file strip geometry,
// long-press grab and the seeded fresh deal are gone.
// Real semantics rects, the real M scroll buttons and
// inverse L48 come from the shared PLAY-1 helper; the
// fresh colour order is read from the live painter.
// Every sound/haptic/position/completion assertion is
// unchanged. Scroll buttons are silent by contract
// (SOUND-1: exactly one playPlace call site, at the
// placement hook; section 2.12 gives the buttons no
// sound or haptic), so button reveals cannot pollute
// the counts. RED by design on the pre-PLAY-1 screen
// where a case needs the M buttons or the new grab.
// Contract MENU-1 §4.2 — Piece Snap Feedback at
// the placement hook (MENU-T1-41..45). Written
// and hash-locked BEFORE the feat exists
// (stacked-PR process): the stub sound service
// ignores the snap source, so Chime behaves
// exactly as SOUND-1 left it — T1-41 and T1-42
// hold on this branch, and the Haptic / Off cases
// (T1-43, T1-44) are RED by design. T1-45 drives
// Words through the shell in all three modes.
// The drag geometry is the locked sound_hook_test
// recipe. The Generator must not edit, skip, or
// loosen these tests.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/audioplayers_sound_service.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/services/sound_backend.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_menu_services.dart';
import '../../helpers/play1_widget_helper.dart';
import '../../services/fake_sound_service.dart';

const _asset = PuzzleAsset(
  id: 'animals_1_01',
  theme: 'animals',
  level: 1,
  title: 'Red Fox',
  textEn: 'A red fox sits in the grass.',
  playPath: 'packs/animals/1/animals_1_01/play.webp',
  thumbPath: 'packs/animals/1/animals_1_01/thumb.webp',
  creator: 'John James Audubon',
  institution: 'Smithsonian Institution',
);

void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Map<(int, int), Rect> _cells = {};

SemanticsHandle? _semantics;

/// Disposed inside the test body: the framework
/// verifies handles before tearDowns run.
void _endSemantics() {
  _semantics?.dispose();
  _semantics = null;
}

Rect _cellRect(int row, int col) => _cells[(row, col)]!;

Offset _centre(int row, int col) => _cellRect(row, col).center;

List<int> _order(WidgetTester tester) => _painter(tester).trayOrder.order;

/// Semantics on, fresh deal waited out, real cell rects
/// captured on the empty board (it does not move).
Future<void> _afterDeal(WidgetTester tester) async {
  _semantics ??= tester.ensureSemantics();
  await tester.pump();
  await waitPlay1Dealt(tester);
  _cells = captureCellRects(tester, 3);
}

Future<void> _dragFromTray(WidgetTester tester, int pieceId, Offset to) =>
    dragTrayPieceToCentre(tester, pieceId, to);

Future<void> _dragOnBoard(
  WidgetTester tester,
  int pieceId,
  Rect cellRect,
  Offset to,
) => dragBoardPieceToCentre(tester, pieceId, cellRect, to);

Future<MemoryImage> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const colors = <Color>[
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.brown,
  ];
  for (var i = 0; i < 9; i++) {
    canvas.drawRect(
      Rect.fromLTWH((i % 3) * 100.0, (i ~/ 3) * 100.0, 100, 100),
      Paint()..color = colors[i],
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(300, 300);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

Future<void> _placeHome(WidgetTester tester, int pieceId) async {
  final home = _painter(tester).board.homeOf(pieceId);
  await _dragFromTray(tester, pieceId, _centre(home.row, home.col));
}

/// One rig per case: a real AudioplayersSoundService
/// over the fake backend, its snap source preset
/// to [mode], a recording haptics fake, and the
/// play screen over it.
class _Rig {
  _Rig(this.mode);

  final SnapFeedback mode;
  final backend = FakeSoundBackend();
  final haptics = FakeHapticsService();
  late final source = ValueNotifier<SnapFeedback>(mode);
  late final service = AudioplayersSoundService(
    backend: backend,
    snapFeedbackSource: source,
    hapticsService: haptics,
  );

  int get placeSounds =>
      backend.playSfxCalls.where((e) => e == SoundEffect.place).length;

  Future<void> pump(WidgetTester tester) async {
    final image = await tester.runAsync(_testImage);
    await tester.pumpWidget(
      MaterialApp(
        home: JigsawPlayScreen(
          asset: _asset,
          image: image!,
          gridSize: 3,
          soundService: service,
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
    });
    await tester.pump();
    await _afterDeal(tester);
  }
}

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('menu_snap_test');
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  testWidgets(
    'MENU-T1-41 Chime with effects on sounds exactly one P1 per placement — including a swap that homes two pieces in one drop',
    (tester) async {
      _useEmulatorSurface(tester);
      final rig = _Rig(SnapFeedback.chime);
      addTearDown(rig.source.dispose);
      rig.service.setSoundEnabled(true);
      await rig.pump(tester);
      final order = _order(tester);

      await _placeHome(tester, order.first);
      expect(rig.placeSounds, 1);
      expect(rig.haptics.lightImpactCount, 0);

      // The SOUND-T1-06 swap recipe: two pieces
      // sit on each other's home cells; one drop
      // homes both — still exactly one P1 (Q7).
      final board = _painter(tester).board;
      final rest = order.where((id) => !board.isHome(id)).toList();
      final a = rest[0];
      final b = rest[1];
      final homeA = board.homeOf(a);
      final homeB = board.homeOf(b);
      await _dragFromTray(tester, a, _centre(homeB.row, homeB.col));
      expect(rig.placeSounds, 1);
      await _dragFromTray(tester, b, _centre(homeA.row, homeA.col));
      expect(rig.placeSounds, 1);
      await _dragOnBoard(
        tester,
        a,
        _cellRect(homeB.row, homeB.col),
        _centre(homeA.row, homeA.col),
      );
      expect(_painter(tester).board.isHome(a), isTrue);
      expect(_painter(tester).board.isHome(b), isTrue);
      expect(rig.placeSounds, 2);
      expect(rig.haptics.lightImpactCount, 0);
      _endSemantics();
    },
  );

  testWidgets(
    'MENU-T1-42 Chime with effects off is silent and does not fall back to a tap',
    (tester) async {
      _useEmulatorSurface(tester);
      final rig = _Rig(SnapFeedback.chime);
      addTearDown(rig.source.dispose);
      rig.service.setSoundEnabled(false);
      await rig.pump(tester);
      final order = _order(tester);

      await _placeHome(tester, order.first);
      expect(_painter(tester).board.isHome(order.first), isTrue);
      expect(rig.placeSounds, 0);
      expect(rig.haptics.lightImpactCount, 0);
      _endSemantics();
    },
  );

  testWidgets(
    'MENU-T1-43 Haptic taps exactly once per placement, never sounds P1, and ignores the effects switch',
    (tester) async {
      _useEmulatorSurface(tester);
      final rig = _Rig(SnapFeedback.haptic);
      addTearDown(rig.source.dispose);
      rig.service.setSoundEnabled(true);
      await rig.pump(tester);
      final order = _order(tester);

      await _placeHome(tester, order.first);
      expect(rig.haptics.lightImpactCount, 1);
      expect(rig.placeSounds, 0);

      // The tap is not an SFX: the Sound effects
      // switch does not gate it (§2.4.3).
      rig.service.setSoundEnabled(false);
      final board = _painter(tester).board;
      final next = order.firstWhere((id) => !board.isHome(id));
      await _placeHome(tester, next);
      expect(rig.haptics.lightImpactCount, 2);
      expect(rig.placeSounds, 0);
      _endSemantics();
    },
  );

  testWidgets(
    'MENU-T1-44 Off is silent in every sense, and a wrong drop is silent in all three modes',
    (tester) async {
      _useEmulatorSurface(tester);
      for (final mode in SnapFeedback.values) {
        final rig = _Rig(mode);
        rig.service.setSoundEnabled(true);
        await rig.pump(tester);
        final order = _order(tester);
        final piece = order.first;
        final home = _painter(tester).board.homeOf(piece);
        final wrongRow = (home.row + 1) % 3;
        await _dragFromTray(tester, piece, _centre(wrongRow, home.col));
        expect(
          rig.placeSounds,
          0,
          reason: 'a wrong drop sounded in mode $mode',
        );
        expect(
          rig.haptics.lightImpactCount,
          0,
          reason: 'a wrong drop tapped in mode $mode',
        );

        // The wrong drop left the piece on the board at
        // the wrong cell (S3-07; SOUND-T1-03 locks
        // positionOf == that cell): it goes home by a
        // drag on the board, not from the tray.
        await _dragOnBoard(
          tester,
          piece,
          _cellRect(wrongRow, home.col),
          _centre(home.row, home.col),
        );
        expect(_painter(tester).board.isHome(piece), isTrue);
        if (mode == SnapFeedback.off) {
          expect(rig.placeSounds, 0);
          expect(rig.haptics.lightImpactCount, 0);
        }
        rig.source.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
      _endSemantics();
    },
  );

  testWidgets(
    'MENU-T1-45 Words never sounds the place effect and never taps, in any mode; its completion chime still sounds once',
    (tester) async {
      final manifest = jsonEncode([
        {
          'image_id': 'a1p1',
          'theme': 'animals',
          'level': 1,
          'title': 'Title a1p1',
          'creator': {'name': 'A Creator'},
          'creation_year': 1900,
          'source': {'institution': 'A Museum'},
          'rights': {'status': 'cc0'},
          'image': {'file': 'animals/a1p1.jpg'},
          'text': {'en': 'A sentence.', 'en_word': 'One two.'},
          'reviewed_by': 'James',
          'reviewed_on': '2026-12-02',
        },
      ]);
      for (final mode in SnapFeedback.values) {
        final backend = FakeSoundBackend();
        final haptics = FakeHapticsService();
        final source = ValueNotifier<SnapFeedback>(mode);
        final service = AudioplayersSoundService(
          backend: backend,
          snapFeedbackSource: source,
          hapticsService: haptics,
        );
        service.setSoundEnabled(true);
        final db = AppDatabase(
          NativeDatabase(File('${dir.path}/db_$mode.sqlite')),
        );
        await tester.pumpWidget(
          MyApp(
            dao: ProgressDao(db),
            assetLoader: AssetLoader(loadString: (_) async => manifest),
            entitlementService: FakeEntitlementService(const {}),
            soundService: service,
            snapFeedbackSource: source,
            hapticsService: haptics,
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Animals'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('puzzle-card-a1p1')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Words'));
        await tester.pumpAndSettle();
        expect(find.byType(WordPlayScreen), findsOneWidget);

        // The pool is dealt in identity order in
        // tests (the locked word-flow recipe):
        // tap pool_0, pool_1 for "One two.".
        for (var i = 0; i < 2; i++) {
          await tester.tap(find.byKey(ValueKey('pool_$i')));
          await tester.pumpAndSettle();
        }
        expect(find.byType(CompletionScreen), findsOneWidget);
        expect(
          backend.playSfxCalls.where((e) => e == SoundEffect.place),
          isEmpty,
          reason: 'Words sounded a place effect in mode $mode',
        );
        expect(
          haptics.lightImpactCount,
          0,
          reason: 'Words tapped in mode $mode',
        );
        expect(
          backend.playSfxCalls.where((e) => e == SoundEffect.complete).length,
          1,
        );
        source.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      }
    },
  );
}
