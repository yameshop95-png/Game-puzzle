// The Continue cases ALBUM-1 displaced, restored
// (contract ALBUM-1 review round 1, item 11 of the
// verdict: every deleted case is accounted for).
//
// On main these lived in
// test/features/theme_select/shelf_continue_test.dart
// (deleted by the feat with the Shelf). Their LOGIC
// halves never depended on the Shelf — they pin
// computeContinueCard / computeThemeViewModel /
// computePuzzleCards, which still live in lib/ —
// so UI4-T1-01, UI4-T1-02, the unit halves of
// UI4-T1-06 and UI4-T1-10 are restored here with
// their fixtures and asserts unchanged in substance
// (the manifest records use the current parser
// shape). UI4-T1-03's widget half is adapted: the
// card now stands on Home, not the Shelf.
// UI4-T1-04 is adapted to the Home root: one tap on
// the card reaches the restored board.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_tile.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';

import '../../helpers/fake_entitlement.dart';

/// Whole-second fixture moments (drift stores
/// DateTime as epoch seconds), strictly increasing:
/// _t1 < _t2 < _t3.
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

/// A Board.toMap()-shaped placed map:
/// {pieceId: [row, col]} stated literally.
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

/// A manifest record in the current parser shape.
Map<String, dynamic> _record(String id, String theme, {int level = 1}) => {
  'image_id': id,
  'theme': theme,
  'level': level,
  'title': 'Title $id',
  'creator': {'name': 'A Painter', 'anonymous': false},
  'creation_year': 1900,
  'source': {
    'institution': 'the_met',
    'object_url': 'https://example.org/x',
    'record_id': '1',
    'license_text': 'CC0',
    'license_evidence_url': 'https://example.org',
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
    'short_side_px': 3000,
    'phash': '4d1d169899908684',
  },
  'text': {'en': 'A story.', 'en_word': 'A word sentence.'},
  'reviewed_by': 'reviewer',
  'reviewed_on': '2026-11-28',
};

AssetLoader _loaderFor(List<Map<String, dynamic>> records) =>
    AssetLoader(loadString: (_) async => jsonEncode(records));

/// Reads one record of the shipped manifest by id:
/// the fixture states real titles, never order.
PuzzleAsset _realAsset(String imageId) {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == imageId) {
      return PuzzleAsset(
        id: imageId,
        theme: record['theme'] as String,
        level: record['level'] as int,
        title: record['title'] as String,
        textEn: 'A story.',
        playPath: 'packs/x/play.webp',
        thumbPath: 'packs/x/thumb.webp',
        creator: 'A Painter',
        institution: 'the_met',
      );
    }
  }
  throw StateError('$imageId not found in the manifest');
}

/// The two-puzzle manifest of the restore suite
/// (a1p1 + a1p2 of the shipped content).
String _twoPuzzleManifest() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
  final picked = [
    for (final id in ['a1p1', 'a1p2'])
      records.firstWhere((r) => r['image_id'] == id),
  ];
  return jsonEncode(picked);
}

class _FakeContinueProvider implements ContinueProgressProvider {
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

class _FakeHomeProvider implements HomeProgressProvider {
  @override
  Future<HomeData> loadHome() async =>
      const HomeData(restoredCount: 0, totalCount: 125, paintings: []);
}

/// A PNG in three vertical stripes: white, black,
/// rgb(200, 50, 50) — painted and encoded by the
/// engine itself (the gallery pixel tests'
/// pattern), so a dim over the painting would read
/// as a known wrong pixel.
Future<Uint8List> _stripesPng() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 200, 600),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  canvas.drawRect(
    const Rect.fromLTWH(200, 0, 200, 600),
    Paint()..color = const Color(0xFF000000),
  );
  canvas.drawRect(
    const Rect.fromLTWH(400, 0, 200, 600),
    Paint()..color = const Color(0xFFC83232),
  );
  final image = await recorder.endRecording().toImage(600, 600);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// Serves the stripes as the Masterpiece's thumb
/// (the SHELF-VIS-1 pixel technique): a real
/// AssetManifest for the one key, the same bytes
/// for anything else (the panel's fox card), so no
/// image on the screen can fail to load.
class _ThumbBundle extends CachingAssetBundle {
  _ThumbBundle(this.binaries);

  final Map<String, List<int>> binaries;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage({
        for (final k in binaries.keys)
          k: [
            {'asset': k},
          ],
      })!;
    }
    final bytes = binaries[key] ?? binaries.values.first;
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }
}

/// drift answers from a background isolate; give
/// the real event loop a turn so pending DB work
/// lands, then settle.
Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  late Directory dir;
  final opened = <AppDatabase>[];

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('home_continue');
  });

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(File('${dir.path}/progress.sqlite')));
    opened.add(db);
    return db;
  }

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  test('UI4-T1-01 continue target: the newest valid save wins; ties '
      'break on (imageId, gridSize) ascending', () {
    final a = _asset('animals_1_01', 'animals', 'Alpha');
    final b = _asset('animals_1_02', 'animals', 'Beta');
    final c = _asset('space_1_01', 'space', 'Gamma');
    final assets = [a, b, c];
    const accessible = {'animals_1_01', 'animals_1_02', 'space_1_01'};

    // The newest save (A, _t3) sits in the MIDDLE of
    // the list. A's fixture carries a wrong-cell
    // piece: piece 6 sits at (2,2) but its home is
    // (1,2) — a percent that counts placed pieces
    // (3/16 = 18) instead of home pieces (2/16 = 12)
    // fails the percent assert.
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
    expect(card.percent, 12, reason: 'home pieces only, floor');
    expect(card.title, 'Alpha');
    expect(card.themeId, 'animals');
    expect(card.themeName, 'Animals');
    expect(card.thumbPath, a.thumbPath);

    // Tie on updatedAt: (imageId, gridSize)
    // ascending decides — imageId first, in BOTH
    // list orders.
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
      expect(tieImage!.imageId, 'animals_1_01');
      expect(tieImage.gridSize, 4);
    }

    // Same image, same moment, two grids: the
    // smaller grid wins, in both list orders.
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
      expect(tieGrid!.gridSize, 3);
    }
  });

  test('UI4-T1-02 access filter: a newer save outside the accessible '
      'set never captures the card', () {
    final a = _asset('animals_1_01', 'animals', 'Alpha');
    final b = _asset('animals_1_02', 'animals', 'Beta');
    final c = _asset('space_1_01', 'space', 'Gamma');
    final assets = [a, b, c];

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
    // skipped the same way.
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

    // Every save outside the set → no card.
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

  test('a Masterpiece save CAN be the Continue card, with its '
      'real placed count (verdict 8151160070, record corrected)', () {
    // The classification table once said "Continue
    // never picks a masterpiece" stands in
    // computeContinueCard. It does not: the
    // masterpiece exclusion lives in
    // computeSuggestedPrint (the removed Desk's
    // suggestion), and UI-4 §2.1 filters the card
    // by validity, access and recency only — the
    // solved state never filters it. A Masterpiece
    // with the newest save IS the card, and the
    // card carries the save's own placed count.
    // (No secrecy is lost, but not for the reason
    // an earlier wording here gave — "the wall
    // opens only a SOLVED Masterpiece" was false
    // and is struck, verdict 8222260268, blocker
    // 8: an owner opens EVERY Level 1 painting
    // from the wall, solved or not, so an unsolved
    // Masterpiece CAN hold a save. The secrecy
    // holds because the pick is filtered by the
    // same access law as the wall (UI4-T1-02):
    // the card never names a painting the player
    // could not open from the wall themselves.)
    final masterpiece = PuzzleAsset(
      id: 'animals_1_24',
      theme: 'animals',
      level: 1,
      title: 'The Masterpiece',
      textEn: 'A sentence.',
      masterpiece: true,
      playPath: 'packs/x/play.webp',
      thumbPath: 'packs/animals_1_24/thumb.webp',
      creator: 'A Painter',
      institution: 'the_met',
    );
    final plain = _asset('animals_1_01', 'animals', 'Alpha');
    final card = computeContinueCard(
      assets: [plain, masterpiece],
      saves: [
        _save('animals_1_01', 3, {
          0: [0, 0],
        }, _t1),
        _save('animals_1_24', 6, {
          0: [0, 0],
          1: [0, 1],
          2: [0, 2],
        }, _t3),
      ],
      accessibleIds: const {'animals_1_01', 'animals_1_24'},
    );
    expect(card, isNotNull);
    expect(card!.imageId, 'animals_1_24');
    expect(card.masterpiece, isTrue);
    expect(card.placedCount, 3);
    expect(card.gridSize, 6);
  });

  testWidgets('UI4-T1-03 (adapted to Home) both edges: no valid save '
      '→ no card; one valid save → the card shows on Home', (tester) async {
    // Unit half: an empty save list yields null.
    expect(
      computeContinueCard(
        assets: [_asset('animals_1_01', 'animals', 'Alpha')],
        saves: const [],
        accessibleIds: const {'animals_1_01'},
      ),
      isNull,
    );

    Future<void> pumpHome(ContinueCardViewModel? card) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: HomeScreen(
            key: UniqueKey(),
            continueProvider: _FakeContinueProvider(card),
            homeProvider: _FakeHomeProvider(),
            onContinueSelected: (_) {},
            onOpenWall: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // The provider answers null → Home carries no
    // Continue card (nor a placeholder).
    await pumpHome(null);
    expect(find.text('Continue'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    // Exactly one valid, accessible save → the card
    // appears.
    await pumpHome(
      const ContinueCardViewModel(
        imageId: 'animals_1_01',
        title: 'Red Fox',
        themeId: 'animals',
        themeName: 'Animals',
        gridSize: 3,
        percent: 11,
        placedCount: 1,
        thumbPath: 'packs/animals_1_01/thumb.webp',
        number: 1,
      ),
    );
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Red Fox'), findsOneWidget);
    // The panel (the Home rework,
    // 2026-12-28): the theme line carries the
    // "No. N" and the count stands on its own
    // line — the one combined line is gone.
    expect(find.text('ANIMALS · NO. 1'), findsOneWidget);
    expect(find.text('1 of 9 pieces'), findsOneWidget);
  });

  testWidgets('ALB-T1-18 a Masterpiece Continue card on Home: the '
      'thumb stands, the real name stands, and the '
      'painting stands undimmed (the SHV-T1-10 assert carried to '
      'Home; verdict 8222260268, blocker 5)', (tester) async {
    final stripes = await tester.runAsync(_stripesPng);
    // The shipped Masterpiece of Animals (the
    // manifest's own record): a game in progress
    // on it, three pieces home of its 6x6.
    const card = ContinueCardViewModel(
      imageId: 'a1p24',
      title: 'Peaceable Kingdom',
      themeId: 'animals',
      themeName: 'Animals',
      gridSize: 6,
      percent: 8,
      placedCount: 3,
      thumbPath: 'packs/a1p24/thumb.webp',
      creatorName: 'Edward Hicks',
      creationYearText: '1830',
      masterpiece: true,
      number: 24,
    );

    Future<void> pumpCard(bool dark) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _ThumbBundle({'content/packs/a1p24/thumb.webp': stripes!}),
          child: MaterialApp(
            theme: buildPaperFoxTheme(
              dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
            ),
            home: Builder(
              builder: (context) => MediaQuery(
                // The contract's clean state (i):
                // Reduce Motion on, so no theatre
                // layer stands over the painting
                // while it is measured.
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: HomeScreen(
                  key: UniqueKey(),
                  continueProvider: _FakeContinueProvider(card),
                  homeProvider: _FakeHomeProvider(),
                  onContinueSelected: (_) {},
                  onOpenWall: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The thumb's decode is real-async: give the
      // real loop a turn, then settle again.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    for (final dark in [false, true]) {
      await pumpCard(dark);
      // The real name and the card's own lines.
      expect(find.text('Peaceable Kingdom'), findsOneWidget);
      expect(find.text('ANIMALS · NO. 24'), findsOneWidget);
      expect(find.text('3 of 36 pieces'), findsOneWidget);
      expect(find.text('Edward Hicks, 1830'), findsOneWidget);
      // No pill stands on the card: the ruling
      // is settled — item 1 of the 1b answer set
      // keeps the build as it stands, with NO
      // Masterpiece pill on Home's Continue card
      // (contract ALBUM-1, case ALB-T1-18). The
      // absence is asserted outright (an earlier
      // version of this case asserted it, then
      // verdict 8228899771 blocker 7 had it
      // removed while the ruling stood open; the
      // ruling has since closed, and verdict
      // 8275534629 blocker 2 restores the assert).
      expect(
        find.text('Masterpiece'),
        findsNothing,
        reason:
            'no Masterpiece pill stands on the '
            'Continue card (1b item 1)',
      );
      // The thumb itself stands as the board's
      // picture.
      final thumb = tester.widget<AdaptiveThumbImage>(
        find.byType(AdaptiveThumbImage),
      );
      expect(thumb.thumbPath, 'packs/a1p24/thumb.webp');

      // No dim: a cell centre of the board reads
      // the source pixel, ±2 of 255 (the contract's
      // own tolerance), in both themes. The sample
      // avoids the piece lines (a cell centre), the
      // missing cell, the plaque and the disc (the
      // middle rows), and the stripe boundaries
      // (the source point must stand well inside a
      // stripe).
      final board = tester.getRect(find.byType(AdaptiveThumbImage));
      final missing = heroMissingPieceCell(6);
      Offset? sample;
      (int, int, int)? expected;
      final scale = board.width > board.height
          ? board.width / 600
          : board.height / 600;
      final visibleW = board.width / scale;
      final visibleH = board.height / scale;
      for (var row = 2; row <= 4 && sample == null; row++) {
        for (var col = 1; col <= 4 && sample == null; col++) {
          if ((row, col) == missing) continue;
          final centre = Offset(
            board.left + (col + 0.5) * board.width / 6,
            board.top + (row + 0.5) * board.height / 6,
          );
          final srcX = (600 - visibleW) / 2 + (centre.dx - board.left) / scale;
          final srcY = (600 - visibleH) / 2 + (centre.dy - board.top) / scale;
          if (srcX < 40 || srcX > 560 || srcY < 40 || srcY > 560) continue;
          if ((srcX - 200).abs() < 40 || (srcX - 400).abs() < 40) continue;
          sample = centre;
          expected = srcX < 200
              ? (255, 255, 255)
              : srcX < 400
              ? (0, 0, 0)
              : (200, 50, 50);
        }
      }
      expect(sample, isNotNull, reason: 'a measurable cell centre exists');
      // The thumb's decode is real-async: a capture
      // taken before it lands reads the hero frame's
      // gold container through the board, not the
      // painting. Wait — real delay, then a timed
      // pump — until the sample point reads as one
      // of the stripe colours (the painting
      // standing) before measuring. (A plain pump()
      // or a settle does not land the frame; the
      // timed pump does — measured on this case.)
      final element = tester.element(find.byType(HomeScreen));
      // captureImage returns the surface at logical
      // resolution (the real-render tests' own
      // convention): logical points index it 1:1 —
      // scaling by the view's devicePixelRatio
      // (3.0 in the test binding) reads a different
      // part of the screen entirely.
      final px = sample!.dx.round();
      final py = sample.dy.round();
      ui.Image? shot;
      ByteData? data;
      var standing = false;
      for (var attempt = 0; attempt < 12 && !standing; attempt++) {
        final captured = await tester.runAsync(() => captureImage(element));
        if (captured == null) continue;
        shot = captured;
        data = await tester.runAsync<ByteData>(() async {
          final bytes = await captured.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          return bytes!;
        });
        final i = (py * captured.width + px) * 4;
        final r = data!.getUint8(i);
        final g = data.getUint8(i + 1);
        final b = data.getUint8(i + 2);
        standing =
            (r > 250 && g > 250 && b > 250) ||
            (r < 5 && g < 5 && b < 5) ||
            ((r - 200).abs() <= 2 &&
                (g - 50).abs() <= 2 &&
                (b - 50).abs() <= 2);
        if (!standing) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      expect(
        standing,
        isTrue,
        reason: 'the thumb decoded and the painting stands',
      );
      final i = (py * shot!.width + px) * 4;
      final (er, eg, eb) = expected!;
      expect(
        (data!.getUint8(i) - er).abs(),
        lessThanOrEqualTo(2),
        reason: 'red channel at $sample (${dark ? 'dark' : 'light'})',
      );
      expect(
        (data.getUint8(i + 1) - eg).abs(),
        lessThanOrEqualTo(2),
        reason: 'green channel at $sample (${dark ? 'dark' : 'light'})',
      );
      expect(
        (data.getUint8(i + 2) - eb).abs(),
        lessThanOrEqualTo(2),
        reason: 'blue channel at $sample (${dark ? 'dark' : 'light'})',
      );
    }
  });

  testWidgets('UI4-T1-04 (adapted to Home) one tap from the app root '
      'reaches the restored board — no mode select, no popup', (tester) async {
    final dao = ProgressDao(openDb());
    // The save the tap must restore: piece 0 home,
    // piece 1 wrong at (1,0), the tray the full
    // reverse permutation.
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
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await _pumpReal(tester);

    expect(
      find.byType(JigsawPlayScreen),
      findsOneWidget,
      reason: 'one tap opened the play screen directly',
    );
    expect(
      find.byType(ModeSelectScreen),
      findsNothing,
      reason: 'no mode select stop',
    );
    expect(
      find.byType(ContinueGameDialog),
      findsNothing,
      reason: 'no second confirmation popup',
    );
  });

  test('UI4-T1-06 (unit half) the D4 inputs: solvedCount counts '
      'every record of the theme, the owned level-1 count does not '
      'leak into it', () async {
    // 13 level-1 + 12 level-2 records of one theme;
    // 12 of the level-1 and 7 of the level-2 are
    // solved (either mode) — 19 solved of 25
    // records, but only 12 inside the owned
    // level-1 set.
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
        // only → 1/9 = 11.
        _save('animals_1_01', 3, {
          0: [0, 0],
          1: [1, 0],
        }, _t2),
        // animals_1_01, older save (grid 4), listed
        // LAST: four home pieces → 4/16 = 25.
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
      reason: 'the newest save of the puzzle (by updatedAt)',
    );
    expect(cards[1].inProgressPercent, isNull, reason: 'no save → no badge');
    expect(cards[2].inProgressPercent, 33);
    expect(cards[0].solvedAt, isNull, reason: 'no solvedAts input → no date');
  });
}
