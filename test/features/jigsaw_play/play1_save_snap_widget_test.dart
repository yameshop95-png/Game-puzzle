// PLAY-T1-W01..W06 — contract PLAY-1 sections
// 2.6/2.9/2.11/2.12/2.13(C), step 3 (SAV1/SNAP) of the
// review order. New widget cases only; the locked
// SAV1-T1-02/03/04/08/09/10/12/13 file and the service
// SNAP-T1-01..07 file (test/services/
// snap1_feedback_test.dart, no geometry) are NOT edited
// in this slice -- their helper migration is listed in
// the PR report, not silently claimed here.
//
// RED by design on the pre-PLAY-1 screen: no "Hint, x
// left", no M buttons, finger-centre drag with
// long-press, hints_used never written. State and rects
// come from the live painter + semantics overlay via
// test/helpers/play1_widget_helper.dart; databases are
// real files. Light and dark both run (the project
// owner's rule of 15/12);
// pixel assertions belong to the widget rect/hit/pixel
// slice, these cases pin behaviour and real rects.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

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

Future<MemoryImage> _image() async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  const colors = [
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
  final img = await rec.endRecording().toImage(300, 300);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

void main() {
  setUpAll(() async {
    for (final (family, files) in [
      (
        'Fraunces',
        const [
          'assets/fonts/Fraunces-400.ttf',
          'assets/fonts/Fraunces-600.ttf',
          'assets/fonts/Fraunces-900.ttf',
        ],
      ),
      (
        'Atkinson Hyperlegible',
        const [
          'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
          'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
        ],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load(f));
      }
      await loader.load();
    }
  });
  late Directory dir;
  late AppDatabase db;
  late ProgressDao dao;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('play1_w');
    db = AppDatabase(NativeDatabase(File('${dir.path}/db.sqlite')));
    dao = ProgressDao(db);
  });
  tearDown(() async {
    await db.close();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  InProgressSave save({int hints = 0}) => InProgressSave(
    imageId: _asset.id,
    gridSize: 3,
    placed: const {
      'gridSize': 3,
      'placed': {
        '0': [0, 0],
      },
    },
    // Reverse permutation: any colour recomputation
    // or reshuffle on restore goes red.
    trayOrder: const [8, 7, 6, 5, 4, 3, 2, 1, 0],
    elapsedMs: 61000,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(1764316800000),
    hintsUsed: hints,
  );

  Future<void> pump(
    WidgetTester tester, {
    InProgressSave? initial,
    ThemeMode mode = ThemeMode.light,
    FakeSoundService? sound,
  }) async {
    final image = await tester.runAsync(_image);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(PaperFoxTokens.light),
        darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
        themeMode: mode,
        home: JigsawPlayScreen(
          asset: _asset,
          image: image!,
          gridSize: 3,
          initialSave: initial,
          progressDao: dao,
          soundService: sound,
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
    });
    await tester.pump();
    await pumpRealDb(tester);
  }

  testWidgets('PLAY-T1-W01 restore keeps tray_order and hints, light', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    usePlay1View(tester);
    await pump(tester, initial: save(hints: 2));
    expect(play1Painter(tester).trayOrder.toList(), [
      8,
      7,
      6,
      5,
      4,
      3,
      2,
      1,
      0,
    ]);
    expect(play1Painter(tester).board.isHome(0), isTrue);
    expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
    h.dispose();
  });

  testWidgets('PLAY-T1-W02 restore keeps hints, dark; exhausted disabled', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    usePlay1View(tester);
    await tester.runAsync(() => dao.saveInProgress(save(hints: 3)));
    await pump(tester, initial: save(hints: 3), mode: ThemeMode.dark);
    final f = find.bySemanticsLabel('Hint, 0 left');
    expect(f, findsOneWidget);
    expect(play1IsDisabled(tester, f), isTrue);
    await tester.tap(f, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 1700));
    await pumpRealDb(tester);
    // No count past 3, no save invented by a dead button.
    expect(find.bySemanticsLabel('Hint, 0 left'), findsOneWidget);
    final stored = await tester.runAsync(() => dao.inProgressFor(_asset.id, 3));
    expect(stored!.hintsUsed, 3);
    expect(
      stored.updatedAt,
      save().updatedAt,
      reason: 'dead button writes nothing (decode clamp would hide a 4)',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-W03 hint on empty board: no 0-piece save, '
      'session count rides the first save', (tester) async {
    final h = tester.ensureSemantics();
    usePlay1View(tester);
    await pump(tester);
    await waitPlay1Dealt(tester);
    await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
    await tester.pump();
    expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    await pumpRealDb(tester);
    expect(
      await tester.runAsync(() => dao.inProgressFor(_asset.id, 3)),
      isNull,
      reason: 'a 0-piece save would fail decode',
    );
    await tester.pump(const Duration(milliseconds: 1700));
    final first = play1Painter(tester).trayOrder.order.first;
    await placeHomeViaSemantics(tester, first);
    await tester.pump(const Duration(milliseconds: 300));
    await pumpRealDb(tester);
    final stored = await tester.runAsync(() => dao.inProgressFor(_asset.id, 3));
    expect(stored, isNotNull);
    expect(stored!.hintsUsed, 1);
    expect(stored.trayOrder, play1Painter(tester).trayOrder.toList());
    h.dispose();
  });

  testWidgets('PLAY-T1-W04 hint with a save writes immediately, no move', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    usePlay1View(tester);
    await tester.runAsync(() => dao.saveInProgress(save(hints: 1)));
    await pump(tester, initial: save(hints: 1));
    // The first unplaced piece is strip index 0, so a
    // hint that never scrolls only shows after the
    // player has scrolled away.
    await tester.tap(find.bySemanticsLabel('Scroll pieces right'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      visibleTrayPieceRect(tester, 8),
      isNull,
      reason: 'precondition: scrolled away',
    );
    await tester.tap(find.bySemanticsLabel('Hint, 2 left'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      visibleTrayPieceRect(tester, 8),
      isNotNull,
      reason: 'hint brings first tray_order piece into frame',
    );
    expect(
      play1IsDisabled(tester, find.bySemanticsLabel('Scroll pieces left')),
      isTrue,
    );
    await pumpRealDb(tester);
    final stored = await tester.runAsync(() => dao.inProgressFor(_asset.id, 3));
    expect(
      stored!.hintsUsed,
      2,
      reason: 'counted at flash time, not at next move',
    );
    expect(stored.trayOrder, [8, 7, 6, 5, 4, 3, 2, 1, 0]);
    expect((stored.placed['placed'] as Map).keys, ['0']);
    await tester.pump(const Duration(milliseconds: 1700));
    h.dispose();
  });

  testWidgets('PLAY-T1-W05 snap by displayed centre through L48; '
      'one place sound; outside drop returns silent', (tester) async {
    final h = tester.ensureSemantics();
    usePlay1View(tester);
    final sound = FakeSoundService();
    await pump(tester, initial: save(), sound: sound);
    // (2,2) is full lift on A23; the taper case is the
    // third drag.
    final cell = emptyCellRect(tester, 2, 2);
    await dragTrayPieceToCentre(
      tester,
      8,
      cell.center,
      viaCentreGlobal: emptyCellRect(tester, 1, 1).center,
      onHeld: () {
        final body = play1BodyRect(tester);
        final centre = body.topLeft + play1Painter(tester).dragCenter!;
        expect(
          (centre - cell.center).distance,
          lessThan(0.6),
          reason: 'displayed centre, not finger, is on the cell',
        );
      },
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(play1Painter(tester).board.isHome(8), isTrue);
    expect(
      sound.playPlaceCount,
      1,
      reason: 'SNAP-1 hook once; 60 ms itself is SNAP-T1-01',
    );
    final before = play1Painter(tester).board.placedCount;
    void expectUnchanged() {
      expect(play1Painter(tester).board.placedCount, before);
      expect(sound.playPlaceCount, 1);
      expect(play1Painter(tester).board.isHome(0), isTrue);
      expect(play1Painter(tester).board.isHome(8), isTrue);
      expect(play1Painter(tester).trayOrder.toList(), [
        8,
        7,
        6,
        5,
        4,
        3,
        2,
        1,
        0,
      ]);
    }

    void expectCentreAt(Offset want, String reason) {
      final body = play1BodyRect(tester);
      final centre = body.topLeft + play1Painter(tester).dragCenter!;
      expect((centre - want).distance, lessThan(0.6), reason: reason);
    }

    // Drag 2: above the board, outside the 12 dp
    // expansion, derived from the real cell rect. A
    // centre clamped into the board would place (0,1).
    final r01 = emptyCellRect(tester, 0, 1);
    final above = Offset(r01.center.dx, r01.top - 24);
    expect(above.dy, greaterThan(play1BodyRect(tester).top));
    await dragTrayPieceToCentre(
      tester,
      7,
      above,
      onHeld: () => expectCentreAt(above, 'full lift, no clamp'),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expectUnchanged();
    // Drag 3: taper. Centre H-72 means finger H-48 and
    // lift 24; a fixed 48 lift misses by 24.
    final body = play1BodyRect(tester);
    final taper = body.topLeft + Offset(body.width / 2, body.height - 72);
    expect(taper.dy, greaterThan(emptyCellRect(tester, 2, 1).bottom + 12));
    await dragTrayPieceToCentre(
      tester,
      7,
      taper,
      onHeld: () => expectCentreAt(taper, 'taper: finger H-48, lift 24'),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expectUnchanged();
    h.dispose();
  });

  testWidgets('PLAY-T1-W06 M buttons real >=64x48; horizontal swipe '
      'scrolls and never grabs', (tester) async {
    final h = tester.ensureSemantics();
    usePlay1View(tester);
    await pump(tester, initial: save(), mode: ThemeMode.dark);
    for (final label in ['Scroll pieces left', 'Scroll pieces right']) {
      final r = tester.getRect(find.bySemanticsLabel(label));
      expect(r.width, greaterThanOrEqualTo(64), reason: label);
      expect(r.height, greaterThanOrEqualTo(48), reason: label);
    }
    expect(
      play1IsDisabled(tester, find.bySemanticsLabel('Scroll pieces left')),
      isTrue,
    );
    expect(
      play1IsDisabled(tester, find.bySemanticsLabel('Scroll pieces right')),
      isFalse,
    );
    final rect = await revealTrayPiece(tester, 8);
    final b6 = visibleTrayPieceRect(tester, 6)!;
    final g = await tester.startGesture(rect.center);
    await g.moveBy(const Offset(-13, 2)); // locks scroll at 12 dp
    await tester.pump();
    await g.moveBy(const Offset(-60, -40)); // never re-decided
    await tester.pump();
    expect(play1Painter(tester).dragPieceId, isNull);
    final a6 = visibleTrayPieceRect(tester, 6)!;
    expect(
      a6.left - b6.left,
      moreOrLessEquals(-73, epsilon: 1),
      reason: 'offset counts the pre-lock 13 dp',
    );
    await g.up();
    await tester.pump(const Duration(milliseconds: 600));
    expect(play1Painter(tester).board.placedCount, 1);
    h.dispose();
  });
}
