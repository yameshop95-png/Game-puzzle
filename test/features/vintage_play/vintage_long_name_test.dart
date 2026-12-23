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
// lại." Then, round 12, the same day, to the question
// that report asked: "Ok cho nhỏ hơn 10% đi": the board
// gives way as far as the name needs. The build keeps a
// floor of its own, four tenths of the board's size, so
// that the board stays playable; every name is whole at
// 17 or more on the A23 at every text size. Only a name
// that would need the board under that floor (a small
// phone at a large text size) keeps the board at four
// tenths and gets smaller than 17 (on its side) or is
// cut at its end (upright): the cases reported. The
// story panel's head, too tall for its room on such a
// phone, scrolls, so that every line of the name can be
// brought into view.
//
// Then, the same day, after seeing the pictures at a
// large text size: "Nếu v thì cho cỡ chữ nhỏ đi nhé". On
// the play screen (not in the story panel) a long name
// at a large text size gets smaller first, down to what
// reads as 17 at the usual text size, and only then does
// the board give way: the board stays nearly as it is at
// the usual text size. Such a name does not grow with
// the phone's text size; that is a departure from the
// rule that text does, for Paul to record. "17 or more"
// in these tests is the size as drawn.
//
// These tests are written and locked by the same
// session that wrote the code: not independent, and
// they need a code owner's review.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_buttons.dart';
import 'package:game_puzzle/features/vintage_play/vintage_text_measure.dart';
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

/// Paul's A23 upright as the phone has it, with its
/// status bar and navigation bar (as in VPN).
const Device _a23Bars = Device(
  '384x856 with bars',
  Size(384, 856),
  top: 27,
  bottom: 48,
  dpr: 2.8125,
);

/// The share of the board the name may take at most:
/// the board keeps four tenths of its size.
const double _floor = 0.4;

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

/// How many lines [name] takes in the story panel's
/// head at [size], measured on the style and width it
/// is drawn with.
int _storyLinesAt(WidgetTester tester, String name, double size) {
  final element = tester.element(find.byKey(_storyTitle));
  final text = tester.widget<Text>(find.byKey(_storyTitle));
  final painter = TextPainter(
    text: TextSpan(
      text: name,
      style: DefaultTextStyle.of(
        element,
      ).style.merge(text.style!.copyWith(fontSize: size)),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(element),
  )..layout(maxWidth: _paragraph(tester, _storyTitle).constraints.maxWidth);
  final count = painter.computeLineMetrics().length;
  painter.dispose();
  return count;
}

/// Round 12 (chat, 24 Dec 2026, 10:43 AM: "tên dài thì
/// thu nhỏ lại 10%-15%"): in the story panel a long
/// name, one that needs more than two lines at 17, is at
/// 15, 12% under 17; any other name keeps 17 to 21.
void _expectStoryNameSize(WidgetTester tester, String name) {
  final size = _fontSize(tester, _storyTitle);
  if (_storyLinesAt(tester, name, 17) > 2) {
    expect(size, 15, reason: '$name: a long name, at 15');
  } else {
    expect(size, greaterThanOrEqualTo(17), reason: name);
    expect(size, lessThanOrEqualTo(21), reason: name);
  }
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
          'longer one smaller, down to 17, to keep to two lines; a long one, '
          'more than two lines at 17, at 15 on more lines; whole, above the '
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
          _expectStoryNameSize(tester, name);
          if (name == 'Niagara') expect(size, 21, reason: name);
          if (name == _longest) expect(size, 15, reason: name);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          final text = tester.widget<Text>(find.byKey(_storyTitle));
          expect(text.maxLines, isNull, reason: name);
          expect(text.overflow, isNot(TextOverflow.ellipsis), reason: name);
          // Smaller than 21 only to keep to two lines (one
          // on a very short panel); more lines only at 17
          // or, for a long name, at 15.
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
          'and keeps four tenths at least', (tester) async {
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
          greaterThanOrEqualTo(full * 0.4 - 0.5),
          reason: 'four tenths kept at least',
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

  group('VLN-03 every name: whole at 17 or more; the board gives way as far '
      'as the name needs, keeping four tenths at least', () {
    for (final (device, scale) in <(Device, double)>[
      (a23Landscape, 1),
      (a23Landscape, 1.35),
      (_a23Bars, 1),
      (_a23Bars, 1.35),
      (a23Portrait, 1.35),
      (_narrow, 1),
      (_narrow, 1.35),
      (const Device('360x640', Size(360, 640)), 1.35),
    ]) {
      testWidgets('VLN-03 ${device.name} at text size $scale: whole and '
          'reading as 17 or more, or the board at four tenths', (tester) async {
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
          expect(
            board,
            greaterThanOrEqualTo(full * _floor - 0.5),
            reason: name,
          );
          if (board < full - 0.5) gave++;
          expect(find.byKey(key), findsOneWidget, reason: '$name: shown');
          final size = _fontSize(tester, key);
          // As drawn: the size times the text size.
          final drawn = size * scale;
          final whole = _whole(tester, key);
          if (landscape && scale == 1) {
            // On its side at the usual text size a name is
            // never cut, measured as it is drawn.
            expect(whole, isTrue, reason: '$name: whole');
          }
          if (drawn < 17 - 0.05 || !whole) {
            over.add(name);
            expect(
              board,
              lessThan(full * _floor + 1.5),
              reason: '$name: only at the floor',
            );
          } else if (board < full - 0.5) {
            // The board gave way only because the name
            // needed it at its least size: at a large text
            // size, what reads as 17 ("Nếu v thì cho cỡ
            // chữ nhỏ đi nhé"), not 17 times the text size.
            expect(drawn, closeTo(17, 0.05), reason: '$name: the text first');
          }
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
        // On the A23, either way up and at either text
        // size, every name is whole and reads as 17 or
        // more: the board gives way as far as it needs,
        // never to the floor.
        if (device == a23Landscape ||
            device == _a23Bars ||
            device == a23Portrait) {
          expect(over, isEmpty, reason: '$over');
        }
        // At a large text size the board gives way about
        // as little as at the usual size: a long name gets
        // smaller first (at most a tenth of the board on
        // the A23 either way up).
        if ((device == a23Landscape || device == _a23Bars) && scale > 1) {
          expect(
            gave,
            lessThanOrEqualTo(2),
            reason: 'nearly the board as it was',
          );
        }
        // At the usual text size, on its side, the board
        // keeps its size for all but one name (which takes
        // less than a hundredth of it); upright, for all.
        if (device == a23Landscape && scale == 1) {
          expect(gave, lessThanOrEqualTo(1), reason: 'the board as it was');
        }
        if (device == _a23Bars && scale == 1) {
          expect(gave, 0, reason: 'the board as it was');
        }
      });
    }
  });

  group('VLN-04 the story panel at a large text size: the whole name can '
      'always be read', () {
    const head = ValueKey<String>('vintage-story-head');
    ScrollPosition headPosition(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(head),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    List<String> longestNames(int count) =>
        (_allNames()..sort((a, b) => b.length.compareTo(a.length)))
            .take(count)
            .toList();

    for (final device in <Device>[a23Landscape, _a23Bars, a23Portrait]) {
      testWidgets('VLN-04 ${device.name} at text size 1.35: each of the six '
          'longest names is whole in the head as it opens, with no need to '
          'scroll', (tester) async {
        for (final name in longestNames(6)) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            save: almostSolved(3),
            textScale: 1.35,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          // At most the head's own bottom margin and rule
          // (8 and 1) are left to scroll; never the name.
          expect(
            headPosition(tester).maxScrollExtent,
            lessThanOrEqualTo(9),
            reason: name,
          );
          expect(headPosition(tester).pixels, 0, reason: name);
          _expectStoryNameSize(tester, name);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          final title = tester.getRect(find.byKey(_storyTitle));
          final box = tester.getRect(find.byKey(head));
          expect(box.inflate(0.5).contains(title.topLeft), isTrue);
          expect(box.inflate(0.5).contains(title.bottomRight), isTrue);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }

    for (final device in <Device>[
      _narrow,
      const Device('720x360', Size(720, 360)),
    ]) {
      testWidgets('VLN-04 ${device.name} at text size 1.35: a name too tall '
          'for the head is not cut: the head scrolls, and every line of the '
          'name comes into view', (tester) async {
        var scrolled = 0;
        for (final name in longestNames(6)) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            save: almostSolved(3),
            textScale: 1.35,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          _expectStoryNameSize(tester, name);
          final box = tester.getRect(find.byKey(head));
          final story = tester.getRect(
            find.byKey(const ValueKey('vintage-story-scroll')),
          );
          expect(story.height, greaterThanOrEqualTo(64 - 0.5), reason: name);
          final position = headPosition(tester);
          // The name starts inside the head ...
          var title = tester.getRect(find.byKey(_storyTitle));
          expect(title.top, greaterThanOrEqualTo(box.top - 0.5), reason: name);
          if (position.maxScrollExtent > 0) {
            scrolled++;
            // ... and, once a finger pushes the head up as
            // far as it goes, ends inside it.
            await tester.drag(find.byKey(head), const Offset(0, -400));
            await frames(tester, 400);
            expect(
              position.pixels,
              closeTo(position.maxScrollExtent, 0.5),
              reason: name,
            );
            title = tester.getRect(find.byKey(_storyTitle));
          }
          expect(
            title.bottom,
            lessThanOrEqualTo(box.bottom + 0.5),
            reason: name,
          );
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
        // The two longest names of Hokusai's are too tall
        // for the head here.
        expect(scrolled, greaterThanOrEqualTo(2));
      });
    }
  });

  // The review of 66dd10f (PR205-01): a long name in the
  // story panel took the whole room of the three buttons,
  // which could go down to nothing. The buttons now come
  // first; the head takes what is left above the story,
  // and scrolls when the name needs more.
  group('VLN-05 after Skip the three buttons are whole, whatever the name', () {
    const head = ValueKey<String>('vintage-story-head');
    for (final (device, scale) in <(Device, double)>[
      (a23Landscape, 1),
      (a23Landscape, 1.35),
      (_a23Bars, 1),
      (_a23Bars, 1.35),
      (a23Portrait, 1.35),
      (mockLandscape, 1.35),
      (_narrow, 1.35),
      (_smallest, 1.35),
    ]) {
      testWidgets('VLN-05 ${device.name} at text size $scale: Next painting, '
          'Back to themes and Play again whole in the panel, the story at 64 '
          'or more, and every line of the name within reach', (tester) async {
        final names =
            (_allNames()..sort((a, b) => b.length.compareTo(a.length)))
                .take(4)
                .toList();
        for (final name in names) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            save: almostSolved(3),
            textScale: scale,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          await skipToButtons(tester);
          final panel = liveLayout(tester).storyRect;
          for (final label in <String>[
            'Next painting',
            'Back to themes',
            'Play again',
          ]) {
            final button = find.ancestor(
              of: find.text(label),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is VintagePlankButton ||
                    widget is VintageIvoryButton,
              ),
            );
            expect(button, findsOneWidget, reason: '$name: $label');
            final box = tester.getRect(button);
            expect(
              panel.inflate(0.5).contains(box.topLeft) &&
                  panel.inflate(0.5).contains(box.bottomRight),
              isTrue,
              reason: '$name: $label inside the panel',
            );
            expect(
              box.height,
              greaterThanOrEqualTo(48 - 0.01),
              reason: '$name: $label',
            );
          }
          final story = tester.getRect(
            find.byKey(const ValueKey('vintage-story-scroll')),
          );
          expect(story.height, greaterThanOrEqualTo(64 - 0.5), reason: name);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          _expectStoryNameSize(tester, name);
          // Every line of the name can be brought into
          // view with a finger.
          final position = tester
              .state<ScrollableState>(
                find
                    .descendant(
                      of: find.byKey(head),
                      matching: find.byType(Scrollable),
                    )
                    .first,
              )
              .position;
          final box = tester.getRect(find.byKey(head));
          var title = tester.getRect(find.byKey(_storyTitle));
          expect(title.top, greaterThanOrEqualTo(box.top - 0.5), reason: name);
          if (position.maxScrollExtent > 0) {
            await tester.drag(find.byKey(head), const Offset(0, -400));
            await frames(tester, 400);
            title = tester.getRect(find.byKey(_storyTitle));
          }
          expect(
            title.bottom,
            lessThanOrEqualTo(box.bottom + 0.5),
            reason: name,
          );
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  // The review of 66dd10f (PR205-03): the rule was only
  // measured on the square board. Upright, a tall board of
  // a `full` painting's own shape grows into the room above
  // it, and a long name at the mock's 21 took that room
  // first. Now the name takes only what its least size
  // needs before the board's own room.
  group('VLN-06 every `full` painting at its own shape', () {
    for (final (device, scale) in <(Device, double)>[
      (_a23Bars, 1),
      (_a23Bars, 1.35),
      (a23Landscape, 1),
      (a23Landscape, 1.35),
    ]) {
      testWidgets('VLN-06 ${device.name} at text size $scale: the name whole '
          'and reading as 17 or more; the board at least nine tenths of what '
          'it is with a short name, either way', (tester) async {
        final landscape = device.size.width > device.size.height;
        final key = landscape
            ? _landscapeName
            : const ValueKey<String>('vintage-portrait-name');
        final entries =
            (jsonDecode(File('content/manifest.json').readAsStringSync())
                    as List<dynamic>)
                .cast<Map<String, dynamic>>()
                .where((entry) => entry['jigsaw_framing'] == null)
                .toList();
        expect(entries, hasLength(greaterThan(40)));
        for (final entry in entries) {
          final id = entry['image_id'] as String;
          final title = entry['title'] as String;
          // The painting itself, small: only its shape
          // counts here.
          final picture = (await tester.runAsync(() async {
            final file = File(
              'content/packs/${entry['theme']}/${entry['level']}/$id/'
              'play.webp',
            );
            final codec = await ui.instantiateImageCodec(
              file.readAsBytesSync(),
              targetWidth: 96,
            );
            return (await codec.getNextFrame()).image;
          }))!;
          PuzzleAsset asset(String name) => PuzzleAsset(
            id: id,
            theme: entry['theme'] as String,
            level: 1,
            title: name,
            textEn: testAsset.textEn,
            playPath: testAsset.playPath,
            thumbPath: testAsset.thumbPath,
            creator: testAsset.creator,
            institution: testAsset.institution,
            creationYearText: testAsset.creationYearText,
            focalX: 0,
            focalY: 0,
            jigsawFraming: JigsawFraming.full,
          );
          Future<Rect> boardWith(String name) async {
            await pumpVintage(
              tester,
              device: device,
              asset: asset(name),
              image: TestImage.ready(picture),
              textScale: scale,
            );
            await frames(tester, 100);
            return liveLayout(tester).boardRect;
          }

          final short = await boardWith('Niagara');
          await leaveScreen(tester);
          final long = await boardWith(title);
          expect(
            long.width,
            greaterThanOrEqualTo(short.width * 0.9 - 0.5),
            reason: title,
          );
          expect(
            long.height,
            greaterThanOrEqualTo(short.height * 0.9 - 0.5),
            reason: title,
          );
          final size = _fontSize(tester, key);
          expect(size * scale, greaterThanOrEqualTo(17 - 0.05), reason: title);
          expect(_whole(tester, key), isTrue, reason: title);
          expect(tester.takeException(), isNull, reason: title);
          await leaveScreen(tester);
        }
      });
    }
  });

  // The review of 66dd10f (PR205-09): the store of text
  // sizes was too small for a long name on its side, and
  // the name was measured afresh on every frame.
  group('VLN-07 the longest name is measured once, not on every frame', () {
    for (final (device, scale) in <(Device, double)>[
      (a23Landscape, 1),
      (a23Landscape, 1.35),
      (_narrow, 1.35),
      (a23Portrait, 1.35),
    ]) {
      testWidgets('VLN-07 ${device.name} at text size $scale: a swipe of the '
          'tray and the whole finish lay no text out again', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          asset: _named(_longest),
          save: almostSolved(3),
          textScale: scale,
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

  // Round 12 (chat, 24 Dec 2026, 10:43 AM: "tên chủ đề ở
  // trên bỏ đi"): once the painting is done the name,
  // its theme and its pieces leave the top of the
  // screen, upright and on its side alike; the name
  // shows only in the story, and the painting has the
  // room it left.
  group('VLN-08 the finished screen has no name outside the story', () {
    for (final (device, scale) in <(Device, double)>[
      (_a23Bars, 1),
      (_a23Bars, 1.35),
      (a23Portrait, 1),
      (a23Landscape, 1),
      (a23Landscape, 1.35),
      (barsPortrait, 1),
    ]) {
      testWidgets('VLN-08 ${device.name} at text size $scale: the name '
          'block is gone, the painting is clear of every button, and upright '
          'it rises to the top bar', (tester) async {
        for (final name in <String>['Niagara', _longest]) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            save: almostSolved(3),
            textScale: scale,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          await skipToButtons(tester);
          final layer = find.byKey(const ValueKey('vintage-layer-name'));
          final opacity = tester.widget<Opacity>(
            find.descendant(of: layer, matching: find.byType(Opacity)).first,
          );
          expect(opacity.opacity, 0, reason: name);
          expect(
            tester.widget<Text>(find.byKey(_storyTitle)).data,
            name,
            reason: name,
          );
          final layout = liveLayout(tester);
          final done = layout.doneMatRect;
          for (final key in <String>[
            'vintage-back-button',
            'vintage-restart-button',
          ]) {
            final button = tester.getRect(find.byKey(ValueKey<String>(key)));
            expect(done.overlaps(button), isFalse, reason: '$name: $key');
          }
          expect(done.overlaps(layout.storyRect), isFalse, reason: name);
          if (!layout.landscape) {
            final bar = layout.backRect.bottom > layout.restartRect.bottom
                ? layout.backRect.bottom
                : layout.restartRect.bottom;
            expect(done.top, closeTo(bar + 6, 0.5), reason: name);
            expect(
              done.width,
              lessThanOrEqualTo(layout.matRect.width + 0.5),
              reason: '$name: never larger than the board was',
            );
          }
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });
}
