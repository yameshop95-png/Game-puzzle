// VLN — the painting's name is always shown whole: in
// the story panel at 100%, and on a narrow screen on its
// side, as on the upright screen (round 11 of PR #205;
// chat, 24 Dec 2026, answer 2 to the review of 435577e,
// recorded in issue #2 comment 8008869064; the size of
// 17 is in sp in the app, comment 8009455554). Chat
// words, not a §0 of Paul's.
//
// The rule, in their words: "Tên luôn hiện đủ và xuống
// hàng, không cắt '…', không ẩn. Thiếu chỗ thì thu chữ
// trước, nhỏ nhất cỡ 17. Vẫn thiếu thì khung truyện
// nhường bớt phần cuộn, còn màn ngang hẹp thu bàn vừa
// đủ. Nếu bàn phải nhỏ đi quá 10% thì dừng và trình
// lại." A name that would need the board smaller than
// nine tenths is the case to report: the board stays at
// nine tenths and the name gets smaller than 17 (on its
// side) or is cut at its end (upright).
//
// These tests are written and locked by the same
// session that wrote the code: not independent, and
// they need a code owner's review.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import 'vintage_test_harness.dart';

const _storyTitle = ValueKey<String>('vintage-story-title');
const _landscapeName = ValueKey<String>('vintage-landscape-name');

const String _pantheon = 'Views of Rome: The Pantheon';
const String _oxbow =
    'View from Mount Holyoke, Northampton, Massachusetts, after a '
    'Thunderstorm\u2014The Oxbow';

/// A 16:9 phone on its side: the name column gives way
/// to 96.
const Device _narrow = Device('640x360', Size(640, 360));

/// The smallest phone on its side: the name column
/// gives way to 62, where until round 11 the name was
/// left out.
const Device _smallest = Device('568x320', Size(568, 320));

PuzzleAsset _named(String title) => PuzzleAsset(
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
  jigsawFraming: testAsset.jigsawFraming,
);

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

String get _longest =>
    _allNames().reduce((a, b) => a.length >= b.length ? a : b);

RenderParagraph _paragraph(WidgetTester tester, Key key) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.byKey(key), matching: find.byType(RichText)),
    );

double _fontSize(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).style!.fontSize!;

/// Whether the whole of the text is drawn: no line cut
/// off, faded out or left out.
bool _whole(WidgetTester tester, Key key) {
  final paragraph = _paragraph(tester, key);
  return !paragraph.didExceedMaxLines &&
      paragraph.size.height + 0.5 >=
          paragraph.getMaxIntrinsicHeight(paragraph.size.width);
}

/// The board of the layout with no name at all: what
/// the board would be if no name asked for room.
double _boardWithoutName(Device device, {double scale = 1}) =>
    layoutFor(device, 3, labelScale: scale.clamp(1.0, 1.35)).boardRect.width;

void main() {
  setUpAll(() async {
    await loadTestPicture();
    await _loadFamily('Fraunces', <String>[
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
  });

  group('VLN-01 the story panel: the whole name, never cut', () {
    for (final device in <Device>[
      barsPortrait,
      barsLandscape,
      a23Portrait,
      a23Landscape,
      _narrow,
    ]) {
      testWidgets('VLN-01 ${device.name}: a short name at the mock\'s 21; a '
          'long one smaller, down to 17, then on more lines; whole, above the '
          'story, inside the panel', (tester) async {
        for (final name in <String>['Niagara', _pantheon, _oxbow, _longest]) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            save: almostSolved(3),
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          final size = _fontSize(tester, _storyTitle);
          expect(size, greaterThanOrEqualTo(17), reason: name);
          expect(size, lessThanOrEqualTo(21), reason: name);
          if (name == 'Niagara') expect(size, 21, reason: name);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          final text = tester.widget<Text>(find.byKey(_storyTitle));
          expect(text.maxLines, isNull, reason: name);
          expect(text.overflow, isNot(TextOverflow.ellipsis), reason: name);
          // Smaller than 21 only to keep to two lines (one
          // on a very short panel); more lines only at 17.
          final lines =
              (_paragraph(tester, _storyTitle).size.height / (size * 1.12))
                  .round();
          if (size > 17) {
            expect(lines, lessThanOrEqualTo(2), reason: '$name: $lines');
          }
          final title = tester.getRect(find.byKey(_storyTitle));
          final panel = liveLayout(tester).storyRect;
          expect(panel.inflate(0.5).contains(title.topLeft), isTrue);
          expect(panel.inflate(0.5).contains(title.bottomRight), isTrue);
          // The story scrolls below the name, and keeps
          // some room of its own.
          final story = tester.getRect(
            find.byKey(const ValueKey('vintage-story-scroll')),
          );
          expect(story.top, greaterThanOrEqualTo(title.bottom), reason: name);
          expect(story.height, greaterThanOrEqualTo(64 - 0.5), reason: name);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  group('VLN-01 the story panel: the size is the largest that keeps two '
      'lines', () {
    for (final device in <Device>[barsPortrait, barsLandscape]) {
      testWidgets('VLN-01 ${device.name}: measured as drawn, each name is at '
          '21 when two lines take it, else at the largest size down to 17 '
          'that does, else at 17', (tester) async {
        for (final name in <String>[
          _pantheon,
          'Rooster, Hen and Chicken with Spiderwort',
          'The Grand Canal with the Rialto Bridge and the Fondaco dei '
              'Tedeschi, Venice',
          'Haemisphaerium Stellatum Boreale cum Subiecto Haemisphaerio '
              'Terrestri',
          _oxbow,
        ]) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            save: almostSolved(3),
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          expect(liveLayout(tester).storyRect.height, greaterThan(320));
          final element = tester.element(find.byKey(_storyTitle));
          final text = tester.widget<Text>(find.byKey(_storyTitle));
          final width = _paragraph(tester, _storyTitle).constraints.maxWidth;
          final scaler = MediaQuery.textScalerOf(element);
          int lines(double size) {
            final painter = TextPainter(
              text: TextSpan(
                text: name,
                style: DefaultTextStyle.of(
                  element,
                ).style.merge(text.style!.copyWith(fontSize: size)),
              ),
              textDirection: TextDirection.ltr,
              textScaler: scaler,
            )..layout(maxWidth: width);
            final count = painter.computeLineMetrics().length;
            painter.dispose();
            return count;
          }

          final size = text.style!.fontSize!;
          if (size > 17) {
            expect(lines(size), lessThanOrEqualTo(2), reason: name);
          }
          if (size < 21) {
            expect(lines(size + 1), greaterThan(2), reason: '$name at $size');
          }
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  group('VLN-02 on its side, a narrow screen: the name is shown, whole', () {
    for (final device in <Device>[_narrow, _smallest]) {
      testWidgets('VLN-02 ${device.name}: "$_pantheon" whole at 17 or more, '
          'in the column under Back and Restart; the board gives way for it '
          'by a tenth at most', (tester) async {
        await pumpVintage(tester, device: device, asset: _named(_pantheon));
        await frames(tester, 300);
        final layout = liveLayout(tester);
        expect(find.byKey(_landscapeName), findsOneWidget, reason: 'shown');
        expect(_fontSize(tester, _landscapeName), greaterThanOrEqualTo(17));
        expect(_whole(tester, _landscapeName), isTrue);
        final name = tester.getRect(find.byKey(_landscapeName));
        expect(layout.titleRect.inflate(0.5).contains(name.topLeft), isTrue);
        expect(
          layout.titleRect.inflate(0.5).contains(name.bottomRight),
          isTrue,
        );
        expect(name.overlaps(layout.matRect), isFalse);
        expect(name.overlaps(layout.backRect), isFalse);
        expect(name.overlaps(layout.restartRect), isFalse);
        final full = _boardWithoutName(device);
        expect(
          layout.boardRect.width,
          greaterThanOrEqualTo(full * 0.9 - 0.5),
          reason: 'a tenth at most',
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('VLN-02 ${_smallest.name}: every name is shown (until round '
        '11 none was, in a column of 62)', (tester) async {
      for (final name in _allNames()) {
        await pumpVintage(tester, device: _smallest, asset: _named(name));
        expect(find.byKey(_landscapeName), findsOneWidget, reason: name);
        await leaveScreen(tester);
      }
    });
  });

  group('VLN-03 every name, the board never gives more than a tenth', () {
    for (final (device, scale) in <(Device, double)>[
      (a23Landscape, 1),
      (_narrow, 1),
      (_narrow, 1.35),
      (const Device('360x640', Size(360, 640)), 1.35),
    ]) {
      testWidgets('VLN-03 ${device.name} at text size $scale: whole at 17 or '
          'more, or the board at nine tenths', (tester) async {
        final full = _boardWithoutName(device, scale: scale);
        final landscape = device.size.width > device.size.height;
        final key = landscape
            ? _landscapeName
            : const ValueKey<String>('vintage-portrait-name');
        final over = <String>[];
        var gave = 0;
        for (final name in _allNames()) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            textScale: scale,
          );
          final board = liveLayout(tester).boardRect.width;
          expect(board, greaterThanOrEqualTo(full * 0.9 - 0.5), reason: name);
          if (board < full - 0.5) gave++;
          expect(find.byKey(key), findsOneWidget, reason: '$name: shown');
          final size = _fontSize(tester, key);
          final whole = _whole(tester, key);
          if (landscape && scale == 1) {
            // On its side at the usual text size even a
            // name over the limit is never cut: it is set
            // smaller instead, measured as it is drawn.
            expect(whole, isTrue, reason: '$name: whole');
          }
          if (size < 17 || !whole) {
            over.add(name);
            expect(
              board,
              lessThan(full * 0.9 + 1.5),
              reason: '$name: only at nine tenths',
            );
          }
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
        // On the A23 on its side, at the usual text size,
        // every name is whole at 17 or more, and the board
        // keeps its size for all but one (which takes less
        // than a hundredth of it).
        if (device == a23Landscape && scale == 1) {
          expect(gave, lessThanOrEqualTo(1), reason: 'the board as it was');
          expect(over, isEmpty, reason: '$over');
        }
      });
    }
  });
}
