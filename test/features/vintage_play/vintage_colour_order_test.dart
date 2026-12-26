// Tests of the tray order of a new game on the vintage
// play screen: pieces grouped by colour, the one
// warm/cool rule of PLAY-1 §2.13(A)
// (lib/features/vintage_play/vintage_colour_order.dart).
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), for PLAY-1 rule 3 of the
// list on issue #2 (comment 7964385732). The Generator
// must not edit, skip or loosen these tests.
//
// VCO-05 pins the order PLAY-1 §2.13(A) itself pins for
// the real painting a1p1 at 3 x 3. The contract says:
// if Flutter's decoder gives another order, stop and
// report the difference — do not change the pinned
// numbers to make the test pass.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_colour_order.dart';

/// A picture of [width] x [height] where every pixel is
/// coloured by [colour] (red, green, blue).
Uint8List _picture(
  int width,
  int height,
  (int, int, int) Function(int x, int y) colour, {
  int alpha = 255,
}) {
  final bytes = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final (r, g, b) = colour(x, y);
      final at = (y * width + x) * 4;
      bytes[at] = r;
      bytes[at + 1] = g;
      bytes[at + 2] = b;
      bytes[at + 3] = alpha;
    }
  }
  return bytes;
}

/// A square picture of [grid] x [grid] flat blocks of
/// [block] pixels; [colours] gives each block's colour
/// by piece id.
Uint8List _blocks(int grid, int block, List<(int, int, int)> colours) =>
    _picture(
      grid * block,
      grid * block,
      (x, y) => colours[(y ~/ block) * grid + (x ~/ block)],
    );

void main() {
  group('VCO-01 bright to dark, then warm to cool in each row', () {
    test('VCO-01 a 2 x 2 picture worked out by hand', () {
      // id: colour            Y      warm
      // 0: (200, 200, 200)    200.0     0
      // 1: (250, 250, 100)    239.2   150
      // 2: ( 10,  10, 200)     23.7  -190
      // 3: (200,  20,  20)     58.3   180
      // Bright to dark: 1, 0, 3, 2. Rows of two:
      // [1, 0] and [3, 2]. Warm to cool inside each:
      // [1, 0] (150 > 0) and [3, 2] (180 > -190).
      final order = vintageColourOrder(
        rgba: _blocks(2, 4, const [
          (200, 200, 200),
          (250, 250, 100),
          (10, 10, 200),
          (200, 20, 20),
        ]),
        width: 8,
        height: 8,
        gridSize: 2,
        focalX: 0,
        focalY: 0,
      );
      expect(order, <int>[1, 0, 3, 2]);
    });

    test('VCO-01 warm to cool reorders inside a row, never across rows', () {
      // Row one (brightest three): ids 0, 1, 2 with the
      // coolest first in brightness. Row two: 3, 4, 5.
      // Row three: 6, 7, 8.
      final order = vintageColourOrder(
        rgba: _blocks(3, 2, const [
          (200, 240, 255), // 0  Y 232.6  warm  -55
          (255, 230, 150), // 1  Y 229.5  warm  105
          (230, 225, 220), // 2  Y 225.7  warm   10
          (100, 150, 200), // 3  Y 143.0  warm -100
          (200, 130, 60), //  4  Y 139.8  warm  140
          (140, 135, 130), // 5  Y 135.7  warm   10
          (20, 40, 90), //    6  Y  39.4  warm  -70
          (90, 20, 10), //    7  Y  34.2  warm   80
          (30, 30, 30), //    8  Y  30.0  warm    0
        ]),
        width: 6,
        height: 6,
        gridSize: 3,
        focalX: 0,
        focalY: 0,
      );
      expect(order, <int>[1, 2, 0, 4, 5, 3, 7, 8, 6]);
    });

    test('VCO-01 every piece exactly once, for every grid', () {
      for (final grid in const <int>[3, 4, 6, 8]) {
        final order = vintageColourOrder(
          rgba: _picture(
            grid * 5,
            grid * 5,
            (x, y) => (
              (x * 37 + y * 11) % 256,
              (x * 5 + y * 71) % 256,
              (x * y) % 256,
            ),
          ),
          width: grid * 5,
          height: grid * 5,
          gridSize: grid,
          focalX: 0,
          focalY: 0,
        )!;
        expect(order, hasLength(grid * grid));
        expect(order.toSet(), hasLength(grid * grid));
        expect(order.every((id) => id >= 0 && id < grid * grid), isTrue);
      }
    });
  });

  group('VCO-02 ties and repeatability', () {
    test('VCO-02 pieces of exactly the same colour keep the order of '
        'their ids', () {
      final order = vintageColourOrder(
        rgba: _blocks(3, 2, List.filled(9, (120, 120, 120))),
        width: 6,
        height: 6,
        gridSize: 3,
        focalX: 0,
        focalY: 0,
      );
      expect(order, <int>[0, 1, 2, 3, 4, 5, 6, 7, 8]);
    });

    test('VCO-02 the same picture gives the same order every time: '
        'nothing is shuffled', () {
      Uint8List make() => _picture(
        60,
        60,
        (x, y) => ((x * 13) % 256, (y * 17) % 256, (x + y) % 256),
      );
      final first = vintageColourOrder(
        rgba: make(),
        width: 60,
        height: 60,
        gridSize: 6,
        focalX: 0,
        focalY: 0,
      );
      for (var i = 0; i < 5; i++) {
        expect(
          vintageColourOrder(
            rgba: make(),
            width: 60,
            height: 60,
            gridSize: 6,
            focalX: 0,
            focalY: 0,
          ),
          first,
        );
      }
    });

    test('VCO-02 alpha takes no part', () {
      (int, int, int) colour(int x, int y) =>
          ((x * 40) % 256, (y * 60) % 256, (x * y * 9) % 256);
      final opaque = vintageColourOrder(
        rgba: _picture(6, 6, colour),
        width: 6,
        height: 6,
        gridSize: 3,
        focalX: 0,
        focalY: 0,
      );
      final clear = vintageColourOrder(
        rgba: _picture(6, 6, colour, alpha: 0),
        width: 6,
        height: 6,
        gridSize: 3,
        focalX: 0,
        focalY: 0,
      );
      expect(clear, opaque);
    });
  });

  group('VCO-03 the picture is measured where the board shows it', () {
    test('VCO-03 a wide picture: only the square at the focal point '
        'counts', () {
      // 12 wide, 4 high, three 4 x 4 squares side by
      // side. The left square is bright at the top; the
      // middle one bright at the bottom-left; the right
      // one bright at the bottom-right.
      (int, int, int) colour(int x, int y) {
        final square = x ~/ 4;
        final lx = x % 4;
        final bright = switch (square) {
          0 => y < 2,
          1 => y >= 2 && lx < 2,
          _ => y >= 2 && lx >= 2,
        };
        // The bright pieces are also a little warm, so
        // each leads its row.
        return bright ? (250, 250, 240) : (10, 10, 10);
      }

      List<int>? at(double focalX) => vintageColourOrder(
        rgba: _picture(12, 4, colour),
        width: 12,
        height: 4,
        gridSize: 2,
        focalX: focalX,
        focalY: 0,
      );
      // Left square: the two top pieces are bright.
      expect(at(-1), <int>[0, 1, 2, 3]);
      // Middle square: only the bottom-left piece (2).
      expect(at(0), <int>[2, 0, 1, 3]);
      // Right square: only the bottom-right piece (3).
      expect(at(1), <int>[3, 0, 1, 2]);
    });

    test('VCO-03 a pixel belongs to the piece its centre is in', () {
      // 3 pixels across two pieces: the cut is at 1.5,
      // which is the centre of the middle pixel — it
      // belongs to the right-hand piece (half-open).
      // Left piece: pixel 0. Right piece: pixels 1, 2.
      final order = vintageColourOrder(
        rgba: _picture(
          3,
          3,
          // Column 0 dim, column 1 very bright, column 2
          // dark: if the middle column were counted on
          // the left, the left pieces would be brighter.
          (x, y) => switch (x) {
            0 => (100, 100, 100),
            1 => (255, 255, 255),
            _ => (0, 0, 0),
          },
        ),
        width: 3,
        height: 3,
        gridSize: 2,
        focalX: 0,
        focalY: 0,
      );
      // Right pieces average 127.5 > left pieces 100.
      // Rows: pixel rows 0 | 1, 2 — the same colours, so
      // ties fall back to the id: 1 before 3, 0 before 2.
      expect(order, <int>[1, 3, 0, 2]);
    });
  });

  group('VCO-04 a picture that cannot be measured', () {
    test('VCO-04 wrong byte count, empty picture, a piece with no pixel', () {
      expect(
        vintageColourOrder(
          rgba: Uint8List(10),
          width: 4,
          height: 4,
          gridSize: 2,
          focalX: 0,
          focalY: 0,
        ),
        isNull,
      );
      expect(
        vintageColourOrder(
          rgba: Uint8List(0),
          width: 0,
          height: 0,
          gridSize: 3,
          focalX: 0,
          focalY: 0,
        ),
        isNull,
      );
      // 2 x 2 pixels cut into 3 x 3: the middle pieces
      // contain no pixel centre.
      expect(
        vintageColourOrder(
          rgba: _picture(2, 2, (x, y) => (9, 9, 9)),
          width: 2,
          height: 2,
          gridSize: 3,
          focalX: 0,
          focalY: 0,
        ),
        isNull,
      );
      expect(
        vintageColourOrder(
          rgba: _picture(4, 4, (x, y) => (9, 9, 9)),
          width: 4,
          height: 4,
          gridSize: 0,
          focalX: 0,
          focalY: 0,
        ),
        isNull,
      );
    });

    testWidgets('VCO-04 a file that cannot be read or decoded gives no '
        'order, and no error', (tester) async {
      final missing = await tester.runAsync(
        () => loadVintageColourOrder(
          loadBytes: () async => throw const FileSystemException('gone'),
          gridSize: 3,
          focalX: 0,
          focalY: 0,
        ),
      );
      expect(missing, isNull);
      final garbage = await tester.runAsync(
        () => loadVintageColourOrder(
          loadBytes: () async =>
              ByteData.view(Uint8List.fromList(List.filled(64, 7)).buffer),
          gridSize: 3,
          focalX: 0,
          focalY: 0,
        ),
      );
      expect(garbage, isNull);
    });
  });

  group('VCO-05 the order PLAY-1 pins for a real painting', () {
    testWidgets('VCO-05 a1p1 at 3 x 3 is [1, 2, 0, 4, 8, 7, 5, 6, 3]', (
      tester,
    ) async {
      // PLAY-1 §2.13(A): play.webp 1600 x 1296, focal
      // (-0.15, -0.1), source square x = 129.2, y = 0,
      // side 1296.
      Future<List<int>?> order(int grid) => loadVintageColourOrder(
        loadBytes: () async => ByteData.view(
          (await File(
            'content/packs/animals/1/a1p1/play.webp',
          ).readAsBytes()).buffer,
        ),
        gridSize: grid,
        focalX: -0.15,
        focalY: -0.1,
      );
      final three = await tester.runAsync(() => order(3));
      expect(three, <int>[1, 2, 0, 4, 8, 7, 5, 6, 3]);
      // The same file again: the same order.
      expect(await tester.runAsync(() => order(3)), three);
      // Larger grids: every piece once.
      for (final grid in const <int>[4, 6]) {
        final larger = (await tester.runAsync(() => order(grid)))!;
        expect(larger.toSet(), hasLength(grid * grid));
        expect(larger, hasLength(grid * grid));
      }
    });
  });
}
