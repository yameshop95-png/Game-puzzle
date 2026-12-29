/// VPN — the painting's name at the top of the upright
/// screen.
///
/// Written by the same session that wrote the screen:
/// not an independent check. From the chat of 23 Dec
/// 2026, after the build was tried on an A23: "Tên chủ
/// đề màn dọc nè cho thấp xuống xíu, nếu dài thì xuống
/// hàng chứ k mất đi" (bring the name down a little; a
/// long name goes onto more lines instead of being cut
/// off). Chat words, for Paul to settle.
///
/// What is pinned:
///
///  * a long name goes onto more lines, at the mock's
///    size while there is room, and is not cut;
///  * the room comes from above the board: the board
///    keeps the size it has with a short name;
///  * the name never runs into the menu key or the
///    mat, also at the largest text size, and the
///    finished painting starts below it;
///  * on a screen with no room to spare nothing
///    overflows: the name gets smaller, down to 17,
///    then the board gives way for it (round 11, chat
///    of 24 Dec 2026, answer 2 to the review of
///    435577e), as far as the name needs (round 12, "Ok
///    cho nhỏ hơn 10% đi", the same day), never below
///    four tenths of its size; on this screen no name
///    is cut;
///  * all of this on the square board, which each case
///    checks it has, and the long name once more on
///    the wide board of a `full` painting.
///
/// The game's own fonts are loaded here, so that the
/// lines break where they break on a phone.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_text_measure.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import 'vintage_test_harness.dart';

/// An A23 upright as it is held: status bar on top and
/// the three-key bar at the bottom.
const Device _a23 = Device(
  '384x856 with bars',
  Size(384, 856),
  top: 27,
  bottom: 48,
  dpr: 2.8125,
);

const String _pantheon = 'Views of Rome: The Pantheon';

/// A name that takes two lines at the mock's size on an
/// A23 (landscapes_1_06).
const String _rocky = "The Rocky Mountains, Lander's Peak";

const ValueKey<String> _nameKey = ValueKey<String>('vintage-portrait-name');

/// The test painting under another name. It keeps the
/// test painting's framing, so the board stays the
/// square of the mock ([JigsawFraming.focalCrop]) unless
/// [framing] says otherwise: a copy that left the
/// framing out became a `full` painting, on a board of
/// its own shape, without a word (review of 47fc92f,
/// R7-TEST-04).
PuzzleAsset _named(String title, {JigsawFraming? framing}) => PuzzleAsset(
  id: testAsset.id,
  theme: testAsset.theme,
  level: testAsset.level,
  title: title,
  textEn: testAsset.textEn,
  playPath: testAsset.playPath,
  thumbPath: testAsset.thumbPath,
  creator: testAsset.creator,
  institution: testAsset.institution,
  creationYearText: testAsset.creationYearText,
  focalX: testAsset.focalX,
  focalY: testAsset.focalY,
  jigsawFraming: framing ?? testAsset.jigsawFraming,
);

/// The board is the square, as the name tests expect.
void _expectSquareBoard(WidgetTester tester, String why) {
  final board = liveLayout(tester).boardRect;
  expect(board.width, closeTo(board.height, 0.01), reason: '$why: $board');
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File(file).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  }
  await loader.load();
}

/// Every painting's name in the game.
List<String> _allNames() {
  final entries =
      jsonDecode(File('content/manifest.json').readAsStringSync())
          as List<dynamic>;
  return <String>[
    for (final entry in entries)
      (entry as Map<String, dynamic>)['title'] as String,
  ];
}

RenderParagraph _paragraph(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byKey(_nameKey),
        matching: find.byType(RichText),
      ),
    );

double _fontSize(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(_nameKey)).style!.fontSize!;

/// The name and the line under it, as drawn.
Rect _block(WidgetTester tester) => tester
    .getRect(find.byKey(_nameKey))
    .expandToInclude(tester.getRect(find.textContaining('PIECES')));

/// Checks that the name stays clear of the menu key
/// and the mat, inside its own area, and that the
/// finished painting will start below the top bar's
/// buttons (round 12: the name leaves the top when the
/// painting is done; chat, 24 Dec 2026, 10:43 AM).
void _expectClear(WidgetTester tester, {required String name}) {
  final layout = liveLayout(tester);
  final block = _block(tester);
  expect(
    block.top,
    greaterThanOrEqualTo(layout.titleRect.top - 0.5),
    reason: name,
  );
  expect(
    block.bottom,
    lessThanOrEqualTo(layout.titleRect.bottom + 0.5),
    reason: name,
  );
  expect(block.overlaps(layout.backRect), isFalse, reason: name);
  expect(block.overlaps(layout.restartRect), isFalse, reason: name);
  expect(
    layout.matRect.top - block.bottom,
    greaterThanOrEqualTo(12 - 0.5),
    reason: '$name: room above the mat',
  );
  // Round 13 (chat, 24 Dec 2026): the finished screen
  // has no top keys, so the painting starts at the top
  // of the safe area.
  expect(
    layout.doneMatRect.top,
    closeTo(layout.safeRect.top, 0.01),
    reason: '$name: the finished painting starts at the top',
  );
}

/// The name as drawn, with the line under it, stays 12
/// clear of the menu key's drawing (`spacing_min_dp`):
/// below it or beside it (chat, 29 Dec 2026: the name
/// stood too close to the key).
void _expectKeyClear(WidgetTester tester, {required String name}) {
  final key = liveLayout(tester).backRect;
  final block = _block(tester);
  final below = block.top - key.bottom;
  final beside = key.left - block.right;
  expect(
    math.max(below, beside),
    greaterThanOrEqualTo(12 - 0.5),
    reason: '$name: $below below the key, $beside beside it',
  );
}

void main() {
  setUpAll(() async {
    await loadTestPicture();
    await _loadFamily('Fraunces', <String>[
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
  });

  group('VPN-01 a long name goes onto more lines', () {
    testWidgets('VPN-01 A23: "$_rocky" is on two lines at the mock\'s '
        'size, whole, 12 clear of the menu key\'s drawing, and the board '
        'keeps its size', (tester) async {
      await pumpVintage(tester, device: _a23, asset: _named('Niagara'));
      _expectSquareBoard(tester, 'Niagara');
      final shortBoard = liveLayout(tester).boardRect;
      await leaveScreen(tester);

      await pumpVintage(tester, device: _a23, asset: _named(_rocky));
      _expectSquareBoard(tester, _rocky);
      final layout = liveLayout(tester);
      final paragraph = _paragraph(tester);
      expect(_fontSize(tester), 21);
      expect(paragraph.didExceedMaxLines, isFalse, reason: 'not cut');
      final name = tester.getRect(find.byKey(_nameKey));
      final line = 21 * 1.1;
      expect(name.height, closeTo(2 * line, 1), reason: 'two lines');
      // Its first line was level with the menu key, too
      // close to it (chat, 29 Dec 2026). Now, with no room
      // left over to stand wholly under the key, it keeps
      // 12 from the key's drawing at the side.
      _expectKeyClear(tester, name: _rocky);
      expect(layout.boardRect.size, shortBoard.size, reason: 'board size');
      _expectClear(tester, name: _rocky);
      expect(tester.takeException(), isNull);
    });

    testWidgets('VPN-01 A23: "$_pantheon", on two lines beside the menu '
        'key until 29 Dec 2026, stands under it on one line at the mock\'s '
        'size, whole, and the board keeps its size', (tester) async {
      await pumpVintage(tester, device: _a23, asset: _named('Niagara'));
      final shortBoard = liveLayout(tester).boardRect;
      final shortTop = tester.getRect(find.byKey(_nameKey)).top;
      await leaveScreen(tester);

      await pumpVintage(tester, device: _a23, asset: _named(_pantheon));
      _expectSquareBoard(tester, _pantheon);
      final layout = liveLayout(tester);
      expect(_fontSize(tester), 21);
      expect(_paragraph(tester).didExceedMaxLines, isFalse, reason: 'not cut');
      final name = tester.getRect(find.byKey(_nameKey));
      expect(name.height, closeTo(21 * 1.1, 1), reason: 'one line');
      expect(name.top, closeTo(shortTop, 0.5), reason: 'as the short name');
      expect(
        name.top - layout.backRect.bottom,
        greaterThanOrEqualTo(12 - 0.5),
        reason: 'under the key, 12 below its drawing',
      );
      expect(layout.boardRect.size, shortBoard.size, reason: 'board size');
      _expectClear(tester, name: _pantheon);
      expect(tester.takeException(), isNull);
    });
  });

  group('VPN-02 every name in the game, on an A23', () {
    testWidgets('VPN-02 none is cut, none runs into the menu key or the mat, '
        'and the board is the same size for all', (tester) async {
      final names = _allNames();
      expect(names, hasLength(greaterThan(100)));
      Size? board;
      final cut = <String>[];
      for (final name in names) {
        await pumpVintage(tester, device: _a23, asset: _named(name));
        _expectSquareBoard(tester, name);
        final layout = liveLayout(tester);
        board ??= layout.boardRect.size;
        expect(layout.boardRect.size, board, reason: name);
        if (_paragraph(tester).didExceedMaxLines) cut.add(name);
        _expectClear(tester, name: name);
        expect(tester.takeException(), isNull, reason: name);
        await leaveScreen(tester);
      }
      expect(cut, isEmpty, reason: 'cut names');
    });
  });

  group('VPN-03 at the largest text size', () {
    testWidgets('VPN-03 A23 at text size 1.35 and over: "$_pantheon" is '
        'whole and clear of everything, and the board keeps its size', (
      tester,
    ) async {
      await pumpVintage(tester, device: _a23, asset: _named('Niagara'));
      final shortBoard = liveLayout(tester).boardRect.size;
      await leaveScreen(tester);
      for (final scale in const <double>[1.35, 2]) {
        await pumpVintage(
          tester,
          device: _a23,
          asset: _named(_pantheon),
          textScale: scale,
        );
        _expectSquareBoard(tester, '$scale');
        expect(_paragraph(tester).didExceedMaxLines, isFalse, reason: '$scale');
        expect(liveLayout(tester).boardRect.size, shortBoard, reason: '$scale');
        _expectClear(tester, name: '$_pantheon at $scale');
        expect(tester.takeException(), isNull);
        await leaveScreen(tester);
      }
    });
  });

  // Changed in round 11 (chat, 24 Dec 2026, answer 2 to
  // the review of 435577e, R10-NAME-05): the name is
  // always whole. Its text gets smaller first, down to
  // 17; then the board gives way. Until round 11 the
  // board kept its size and a long name was cut at 17.
  // Round 11 let the board give a tenth at most and cut
  // the three names that needed more; round 12 ("Ok cho
  // nhỏ hơn 10% đi", the same day) lets it give as much
  // as the name needs, down to four tenths of its size,
  // and on this screen no name is cut any more.
  group('VPN-04 a screen with no room to spare above the board', () {
    testWidgets('VPN-04 384x729: nothing overflows; the name gets smaller, '
        'down to 17, then the board gives way for it as far as it needs; '
        'the longest name is whole', (tester) async {
      await pumpVintage(tester, device: a23Portrait, asset: _named('Niagara'));
      final shortLayout = liveLayout(tester);
      expect(_fontSize(tester), 21);
      await leaveScreen(tester);
      final side = shortLayout.boardRect.width;

      final longest = _allNames().reduce(
        (a, b) => a.length >= b.length ? a : b,
      );
      for (final name in <String>[_pantheon, longest]) {
        await pumpVintage(tester, device: a23Portrait, asset: _named(name));
        _expectSquareBoard(tester, name);
        final layout = liveLayout(tester);
        // The name may come down by the usual 8 once the
        // board has made room.
        expect(
          layout.titleRect.top,
          inInclusiveRange(
            shortLayout.titleRect.top,
            shortLayout.titleRect.top + 8,
          ),
          reason: name,
        );
        expect(
          layout.boardRect.width,
          greaterThanOrEqualTo(side * 0.4 - 0.5),
          reason: '$name: four tenths kept at least',
        );
        expect(_fontSize(tester), lessThan(21), reason: name);
        expect(_fontSize(tester), greaterThanOrEqualTo(17), reason: name);
        _expectClear(tester, name: name);
        expect(tester.takeException(), isNull, reason: name);
        expect(_paragraph(tester).didExceedMaxLines, isFalse, reason: name);
        if (name == longest) {
          // Until round 12 the case reported: the board
          // at nine tenths and the name cut. Now the board
          // gives more than a tenth, and the name is whole
          // at 17.
          expect(layout.boardRect.width, lessThan(side * 0.9));
          expect(_fontSize(tester), 17);
        }
        await leaveScreen(tester);
      }
    });

    testWidgets('VPN-04 384x729: every name in the game is whole, at 17 or '
        'more; the board gives way only for a name that needs it at 17, and '
        'keeps four tenths of its size at least', (tester) async {
      await pumpVintage(tester, device: a23Portrait, asset: _named('Niagara'));
      final side = liveLayout(tester).boardRect.width;
      await leaveScreen(tester);
      final over = <String>[];
      for (final name in _allNames()) {
        await pumpVintage(tester, device: a23Portrait, asset: _named(name));
        final board = liveLayout(tester).boardRect.width;
        expect(board, greaterThanOrEqualTo(side * 0.4 - 0.5), reason: name);
        expect(_fontSize(tester), greaterThanOrEqualTo(17), reason: name);
        if (_paragraph(tester).didExceedMaxLines) {
          over.add(name);
        } else if (board < side - 0.5) {
          // The board gave way only because the name
          // needed it at 17.
          expect(_fontSize(tester), 17, reason: name);
        }
        _expectClear(tester, name: name);
        expect(tester.takeException(), isNull, reason: name);
        await leaveScreen(tester);
      }
      // Until round 12 three names were cut here (the
      // PR's document, section 15.3); now none is.
      expect(over, isEmpty, reason: '$over');
    });
  });

  // The review of 47fc92f (R6-PERF-09) found the name
  // measured afresh on every build: every frame while
  // the tray scrolls or the finish plays.
  group('VPN-06 the name is measured once, not on every frame', () {
    for (final device in <Device>[_a23, a23Landscape]) {
      testWidgets('VPN-06 ${device.name}: a swipe of the tray and the whole '
          'finish lay no text out again', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          asset: _named(_pantheon),
          save: almostSolved(3),
          grid: 3,
        );
        await frames(tester, 600);
        final settled = VintageTextMeasure.layouts;
        await flingTray(tester);
        await frames(tester, 1000);
        expect(VintageTextMeasure.layouts, settled, reason: 'tray');
        await placeFirstHome(tester);
        await settleFinish(tester);
        // The finish may lay the name out for its new
        // room once, never once a frame (80 frames ran).
        expect(
          VintageTextMeasure.layouts - settled,
          lessThanOrEqualTo(8),
          reason: 'finish',
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VPN-05 on a board of the painting\'s own shape', () {
    testWidgets('VPN-05 A23: on the wide board of a `full` painting, '
        '"$_rocky" is on two lines at the mock\'s size, whole and clear '
        'of everything', (tester) async {
      // "$_pantheon" was the name here until 29 Dec 2026;
      // it now stands under the menu key on one line.
      await pumpVintage(
        tester,
        device: _a23,
        asset: _named(_rocky, framing: JigsawFraming.full),
      );
      final board = liveLayout(tester).boardRect;
      expect(board.width, greaterThan(board.height + 1), reason: '$board');
      expect(_fontSize(tester), 21);
      expect(_paragraph(tester).didExceedMaxLines, isFalse, reason: 'not cut');
      expect(
        tester.getRect(find.byKey(_nameKey)).height,
        closeTo(2 * 21 * 1.1, 1),
        reason: 'two lines',
      );
      _expectKeyClear(tester, name: _rocky);
      _expectClear(tester, name: _rocky);
      expect(tester.takeException(), isNull);
    });
  });
}
