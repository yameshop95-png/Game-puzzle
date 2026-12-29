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
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_buttons.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_story_panel.dart';
import 'package:game_puzzle/features/vintage_play/vintage_text_measure.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';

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

/// The story's scroll position.
ScrollPosition _storyPosition(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('vintage-story-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// Where the count badge is drawn, its centre.
Offset _badgeCentre(WidgetTester tester) =>
    tester.getCenter(find.byKey(const ValueKey('vintage-count-badge')));

/// Whether the story panel's head is the start of the
/// story's scrolling content (round 13, chat, 24 Dec
/// 2026, 1:32 PM: "cuộn lên hết luôn cả ngang dọc", "Cả
/// tên ngắn tên dài luôn cho gọn": upright and on its
/// side, every name).
bool _headScrolls(WidgetTester tester) => find
    .descendant(
      of: find.byKey(const ValueKey('vintage-story-scroll')),
      matching: find.byKey(const ValueKey('vintage-story-head')),
    )
    .evaluate()
    .isNotEmpty;

/// How many scrolling things hold the name: one, the
/// story's (the head has no scroll of its own).
int _scrollsAbove(WidgetTester tester) => find
    .ancestor(of: find.byKey(_storyTitle), matching: find.byType(Scrollable))
    .evaluate()
    .length;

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
    // The name's own: since round 15 it follows the
    // system text size all the way (PR205C-03).
    textScaler: _paragraph(tester, _storyTitle).textScaler,
  )..layout(maxWidth: _paragraph(tester, _storyTitle).constraints.maxWidth);
  final count = painter.computeLineMetrics().length;
  painter.dispose();
  return count;
}

/// Whether every word of [name] (every piece a line
/// never breaks inside) fits the story panel's head
/// at [size], one pixel to spare.
bool _storyWordsFitAt(WidgetTester tester, String name, double size) {
  final element = tester.element(find.byKey(_storyTitle));
  final text = tester.widget<Text>(find.byKey(_storyTitle));
  final paragraph = _paragraph(tester, _storyTitle);
  final painter = TextPainter(
    text: TextSpan(
      text: VintageTextMeasure.unbreakable(name).join('\n'),
      style: DefaultTextStyle.of(
        element,
      ).style.merge(text.style!.copyWith(fontSize: size)),
    ),
    textDirection: TextDirection.ltr,
    textScaler: paragraph.textScaler,
  )..layout();
  final fits = painter.width <= paragraph.constraints.maxWidth - 1;
  painter.dispose();
  return fits;
}

/// Round 13 (chat, 24 Dec 2026, 10:43 AM: "tên dài thì
/// thu nhỏ lại 10%-15%"; 12:01 PM: "Tên chủ đề mà nhỏ
/// hơn chữ đọc truyện nhìn có mất cân đôi k"): in the
/// story panel a name is 21, smaller down to 18 (14%
/// under 21) to keep to two lines; one that needs more
/// than two lines at 18 stays at 18. It is never drawn
/// smaller than the story text under it. Round 15
/// (review of 5262fa3, PR205C-03; issue #2 8052005632,
/// item 4; at every text size, 8055136060, answer 1:
/// the user's answers in the main chat, 25 Dec 2026,
/// 12:19 and 2:42 PM): only where a word
/// would be broken at 18 is it smaller, down to the
/// story as drawn.
void _expectStoryNameSize(WidgetTester tester, String name) {
  final size = _fontSize(tester, _storyTitle);
  if (!_storyWordsFitAt(tester, name, 18)) {
    expect(size, lessThan(18), reason: '$name: a word too wide at 18');
  } else if (_storyLinesAt(tester, name, 18) > 2) {
    expect(size, 18, reason: '$name: a long name, at 18');
  } else {
    expect(size, greaterThanOrEqualTo(18), reason: name);
    expect(size, lessThanOrEqualTo(21), reason: name);
  }
  _expectNotUnderStory(tester, name);
}

/// The name in the story panel is drawn at least as
/// large as the story text (round 13).
void _expectNotUnderStory(WidgetTester tester, String name) {
  final title = tester.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byKey(_storyTitle),
      matching: find.byType(RichText),
    ),
  );
  // The story itself, found by its own text: since the
  // head scrolls with the story (round 13) the first text
  // in the scroll is the head's "pieces · finished" line,
  // not the story (review of the local round 13 build,
  // item 1.2).
  final text = tester
      .widget<VintageStoryPanel>(find.byType(VintageStoryPanel))
      .story;
  final story = tester.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byKey(const ValueKey('vintage-story-scroll')),
      matching: find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText() == text,
      ),
    ),
  );
  expect(story.text.style!.fontSize, inInclusiveRange(16, 21));
  final titleDrawn = title.textScaler.scale(title.text.style!.fontSize!);
  final storyDrawn = story.textScaler.scale(story.text.style!.fontSize!);
  expect(
    titleDrawn,
    greaterThanOrEqualTo(storyDrawn - 0.01),
    reason: '$name: the name ($titleDrawn) not under the story ($storyDrawn)',
  );
}

/// The board of the layout with no name at all: what
/// the board would be if no name asked for room.
double _boardWithoutName(Device device, {double scale = 1}) =>
    layoutFor(device, 3, labelScale: scale.clamp(1.0, 1.35)).boardRect.width;

/// The share of [screen] that [device] takes, by area,
/// the bars of each left out: the window less its own
/// bars over the screen less [bars] (round 19; issue #2
/// 8075652330, answer 1).
double _shareOf(Device device, Size screen, EdgeInsets bars) {
  final window =
      (device.size.width - device.left - device.right) *
      (device.size.height - device.top - device.bottom);
  final whole =
      (screen.width - bars.horizontal) * (screen.height - bars.vertical);
  return window / whole;
}

/// The most a window may take of its screen, by
/// [_shareOf], and still count as a third (issue #2
/// 8065008296, Q2; 8075652330, answer 1). VLN-17 uses
/// it, and VLN-25 fails if it moves.
const double _thirdMost = 0.35;

/// Whether [device], a part of [screen] with [bars],
/// counts as a third of it.
bool _isThird(Device device, Size screen, EdgeInsets bars) =>
    _shareOf(device, screen, bars) <= _thirdMost + 1e-9;

/// The keys, in `content/manifest.json`, of the two
/// Hokusai prints whose names alone may read 14 to 16 on
/// its side in a window over a third whose board is at
/// its floor with the gaps closed (issue #2 8075652330,
/// answer 2; the keys, 8079404084, point 1). Any other
/// name that reads under 17 or is cut in a window that
/// is not spared fails the test, so a new painting whose
/// name does not fit is found here (8079404084, point 2).
const Set<String> _hokusaiKeys = {'landscapes_1_10', 'landscapes_1_13'};

/// The names of the two prints of [_hokusaiKeys].
Set<String> get _hokusaiTwo {
  final entries =
      jsonDecode(File('content/manifest.json').readAsStringSync())
          as List<dynamic>;
  final names = <String>{
    for (final entry in entries)
      if (_hokusaiKeys.contains(
        (entry as Map<String, dynamic>)['image_id'] as String,
      ))
        entry['title'] as String,
  };
  expect(names, hasLength(2), reason: 'both keys are in the manifest');
  return names;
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

  group('VLN-01 the story panel: the whole name, never cut', () {
    for (final device in <Device>[
      barsPortrait,
      barsLandscape,
      a23Portrait,
      a23Landscape,
      _narrow,
    ]) {
      testWidgets('VLN-01 ${device.name}: a short name at the mock\'s 21; a '
          'longer one smaller, down to 18, to keep to two lines; a long one, '
          'more than two lines at 18, at 18 on more lines, never under the '
          'story text; whole, above the story, inside the panel', (
        tester,
      ) async {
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
          if (name == _longest) expect(size, 18, reason: name);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          final text = tester.widget<Text>(find.byKey(_storyTitle));
          expect(text.maxLines, isNull, reason: name);
          expect(text.overflow, isNot(TextOverflow.ellipsis), reason: name);
          // Smaller than 21 only to keep to two lines with
          // every word whole; more lines only at 18 (issue
          // #2 8052005632, item 5, and 8052178511, item 1;
          // no word broken at 21 to 18, 8075652330, answer
          // 3).
          final lines =
              (_paragraph(tester, _storyTitle).size.height / (size * 1.12))
                  .round();
          if (size > 18) {
            expect(lines, lessThanOrEqualTo(2), reason: '$name: $lines');
          }
          final title = tester.getRect(find.byKey(_storyTitle));
          final panel = liveLayout(tester).storyRect;
          expect(panel.inflate(0.5).contains(title.topLeft), isTrue);
          expect(panel.inflate(0.5).contains(title.bottomRight), isTrue);
          final story = tester.getRect(
            find.byKey(const ValueKey('vintage-story-scroll')),
          );
          // Round 13: every name, upright and on its
          // side, is the start of the story's scrolling
          // content, at the top of it as the panel opens.
          expect(_headScrolls(tester), isTrue, reason: name);
          expect(_storyPosition(tester).pixels, 0, reason: name);
          expect(title.top, greaterThanOrEqualTo(story.top), reason: name);
          expect(title.bottom, lessThanOrEqualTo(story.bottom), reason: name);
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
          '21 when two lines take it, else at the largest size down to 18 '
          'that does, else at 18', (tester) async {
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
          expect(size, greaterThanOrEqualTo(18), reason: name);
          if (size > 18) {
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
          'in the column under the menu key; the board gives way for it '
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
      (_smallest, 1),
      (_smallest, 1.35),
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
        // On 568 x 320 too, since round 13 gave the name
        // the room of the Restart button under the menu
        // key (review of the local round 13 build, item
        // 1.8): before, two names there were under 17.
        // And on 640 x 360 and 360 x 640 (review of
        // 996fe3b, PR205F-06: the floor no longer excuses
        // a name short there).
        if (device == a23Landscape ||
            device == _a23Bars ||
            device == a23Portrait ||
            device == _smallest ||
            device == _narrow ||
            device.name == '360x640') {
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

  // The floor: however long a name, the board keeps four
  // tenths of its size (review of the local round 13
  // build, section 3: no name in the game reaches it any
  // more, so a name made up to be too long stands in).
  group('VLN-03 the floor', () {
    final tooLong = List<String>.filled(14, 'Panorama of the River').join(' ');
    for (final (device, scale) in <(Device, double)>[
      (_smallest, 2),
      (_narrow, 2),
      (_smallest, 1),
      (const Device('360x640', Size(360, 640)), 2),
    ]) {
      testWidgets('VLN-03 ${device.name} at text size $scale: a name far too '
          'long leaves the board at four tenths, never less', (tester) async {
        final full = _boardWithoutName(device, scale: scale);
        await pumpVintage(
          tester,
          device: device,
          asset: _named(tooLong),
          textScale: scale,
        );
        final board = liveLayout(tester).boardRect.width;
        expect(board, greaterThanOrEqualTo(full * _floor - 0.5));
        expect(board, lessThan(full * _floor + 1.5), reason: 'at the floor');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VLN-04 the story panel at a large text size: the whole name can '
      'always be read', () {
    List<String> longestNames(int count) =>
        (_allNames()..sort((a, b) => b.length.compareTo(a.length)))
            .take(count)
            .toList();

    for (final device in <Device>[_a23Bars, a23Portrait]) {
      testWidgets('VLN-04 ${device.name} at text size 1.35: each of the six '
          'longest names is whole at the top of the story as it opens, with '
          'no need to scroll', (tester) async {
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
          expect(_headScrolls(tester), isTrue, reason: name);
          expect(_storyPosition(tester).pixels, 0, reason: name);
          _expectStoryNameSize(tester, name);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          final title = tester.getRect(find.byKey(_storyTitle));
          final story = tester.getRect(
            find.byKey(const ValueKey('vintage-story-scroll')),
          );
          expect(story.inflate(0.5).contains(title.topLeft), isTrue);
          expect(story.inflate(0.5).contains(title.bottomRight), isTrue);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }

    for (final device in <Device>[
      a23Landscape,
      _narrow,
      const Device('720x360', Size(720, 360)),
      _a23Bars,
      _smallest,
    ]) {
      // Round 13 (chat, 24 Dec 2026, 12:50 PM: "Cho cuộn
      // theo truyện"; 1:32 PM: "cuộn lên hết luôn cả ngang
      // dọc"): the head is the start of the story's
      // scrolling content. One thing scrolls; the name and
      // the badge go up with the story and come back with
      // it.
      testWidgets('VLN-04 ${device.name} at text size 1.35: a long name is '
          'not cut: the head scrolls with the story, every line of the name '
          'comes into view, and the badge goes with it', (tester) async {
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
          expect(_headScrolls(tester), isTrue, reason: name);
          expect(_scrollsAbove(tester), 1, reason: '$name: one scroll');
          final layout = liveLayout(tester);
          final story = tester.getRect(
            find.byKey(const ValueKey('vintage-story-scroll')),
          );
          expect(story.height, greaterThanOrEqualTo(64 - 0.5), reason: name);
          final position = _storyPosition(tester);
          expect(position.pixels, 0, reason: name);
          // The name starts at the top of the scroll ...
          final atTop = tester.getRect(find.byKey(_storyTitle));
          expect(atTop.top, greaterThanOrEqualTo(story.top), reason: name);
          expect(_badgeCentre(tester), layout.doneBadgeCenter, reason: name);
          // ... and every line of it can be brought into
          // view; the badge goes up as far as the name.
          final need = atTop.bottom - story.bottom;
          final to = (need > 0 ? need : 40.0).clamp(
            0.0,
            position.maxScrollExtent,
          );
          position.jumpTo(to);
          await frames(tester, 100);
          final moved = tester.getRect(find.byKey(_storyTitle));
          expect(moved.top, closeTo(atTop.top - to, 0.5), reason: name);
          expect(
            _badgeCentre(tester).dy,
            closeTo(layout.doneBadgeCenter.dy - to, 0.5),
            reason: name,
          );
          expect(moved.bottom, lessThanOrEqualTo(story.bottom + 0.5));
          // Back at the top, all is where it was.
          position.jumpTo(0);
          await frames(tester, 100);
          expect(tester.getRect(find.byKey(_storyTitle)), atTop, reason: name);
          expect(_badgeCentre(tester), layout.doneBadgeCenter, reason: name);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  // The review of 66dd10f (PR205-01): a long name in the
  // story panel took the whole room of the three buttons,
  // which could go down to nothing. The buttons now come
  // first; the head takes what is left above the story,
  // and scrolls when the name needs more.
  group('VLN-05 after Skip the three buttons are whole, whatever the name', () {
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
          // view with a finger. Round 13: the head
          // scrolls with the story; after Skip the story
          // is at its end, and a pull back to its top
          // brings the name back above it.
          expect(_headScrolls(tester), isTrue, reason: name);
          expect(_scrollsAbove(tester), 1, reason: '$name: one scroll');
          final position = _storyPosition(tester);
          position.jumpTo(0);
          await frames(tester, 100);
          final title = tester.getRect(find.byKey(_storyTitle));
          expect(title.top, greaterThanOrEqualTo(story.top), reason: name);
          // The words are drawn only inside the story's
          // scroll; the buttons lie below it.
          for (final label in <String>['Next painting', 'Play again']) {
            expect(
              tester.getRect(find.text(label)).top,
              greaterThanOrEqualTo(story.bottom - 0.5),
              reason: '$name: $label on the words',
            );
          }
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
      // Round 13 (chat, 24 Dec 2026: "khi bỏ tên chủ
      // đề và 2 icon đi thì khoảng trống rất nhiều"): no
      // keys at the top once done, so upright the
      // painting rises to the top of the safe area and
      // takes the full width where the height allows.
      testWidgets('VLN-08 ${device.name} at text size $scale: the name '
          'block and the top keys are gone, and upright the painting rises '
          'to the top of the safe area', (tester) async {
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
          expect(find.byKey(menuKey), findsNothing, reason: name);
          expect(done.overlaps(layout.storyRect), isFalse, reason: name);
          final safe = layout.safeRect.inflate(0.01);
          expect(safe.contains(done.topLeft), isTrue, reason: name);
          expect(safe.contains(done.bottomRight), isTrue, reason: name);
          if (!layout.landscape) {
            expect(done.top, closeTo(layout.safeRect.top, 0.01), reason: name);
            expect(
              layout.storyRect.height,
              greaterThanOrEqualTo(406),
              reason: '$name: the story no shorter than round 12 on the A23',
            );
          }
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  // Round 13 (chat, 24 Dec 2026, 12:01 PM): the name is
  // never smaller than the story text, also at a text
  // size past the head's cap of 1.35, where the story
  // keeps growing and the head would not.
  group('VLN-09 the name in the story panel is never drawn smaller than '
      'the story', () {
    for (final (device, scale) in <(Device, double)>[
      (_a23Bars, 1),
      (_a23Bars, 2),
      (a23Landscape, 1),
      (a23Landscape, 2),
    ]) {
      testWidgets('VLN-09 ${device.name} at text size $scale: a short name '
          'and the longest, each at least as large as the story text, whole', (
        tester,
      ) async {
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
          _expectNotUnderStory(tester, name);
          expect(_fontSize(tester, _storyTitle), greaterThanOrEqualTo(18));
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  // Round 13 (chat, 24 Dec 2026, 12:50 PM: "Cho cuộn theo
  // truyện"; 1:32 PM: "Nếu cuộn tên chủ đề thì là cuộn lên
  // hết luôn cả ngang dọc", "Cả tên ngắn tên dài luôn cho
  // gọn"): upright and on its side, for every name, the
  // head is the start of the story's scrolling content:
  // the pieces line, the name, the artist and the badge go
  // up with the story and come back with it.
  group('VLN-10 the head scrolls with the story, upright and on its side, '
      'for every name', () {
    final timeLine = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_TimePlayedLine',
    );
    PuzzleAsset shortStory(String title) => PuzzleAsset(
      id: testAsset.id,
      theme: testAsset.theme,
      level: testAsset.level,
      title: title,
      textEn: 'A short story.',
      playPath: testAsset.playPath,
      thumbPath: testAsset.thumbPath,
      creator: testAsset.creator,
      institution: testAsset.institution,
      creationYearText: testAsset.creationYearText,
      focalX: testAsset.focalX,
      focalY: testAsset.focalY,
      jigsawFraming: testAsset.jigsawFraming,
    );
    for (final device in <Device>[
      _a23Bars,
      a23Landscape,
      const Device('640x360', Size(640, 360)),
    ]) {
      for (final name in <String>[_longest, 'Niagara']) {
        for (final dark in const <bool>[false, true]) {
          for (final scale in const <double>[1, 1.35]) {
            final which = name == _longest ? 'the longest name' : 'Niagara';
            testWidgets('VLN-10 ${device.name}, $which, '
                '${dark ? 'dark' : 'light'}, text size $scale: the head opens '
                'whole at the top, the story under it; a pull takes name and '
                'badge up together, the badge cut at the border; Skip shows '
                'the time and the three buttons clear of the words; back at '
                'the top all is where it was', (tester) async {
              await pumpVintage(
                tester,
                device: device,
                asset: _named(name),
                save: almostSolved(3),
                dark: dark,
                textScale: scale,
              );
              await placeFirstHome(tester);
              await settleFinish(tester);
              final layout = liveLayout(tester);
              expect(_headScrolls(tester), isTrue);
              expect(_scrollsAbove(tester), 1, reason: 'one thing scrolls');
              final story = tester.getRect(
                find.byKey(const ValueKey('vintage-story-scroll')),
              );
              final position = _storyPosition(tester);
              expect(position.pixels, 0);
              final title = tester.getRect(find.byKey(_storyTitle));
              final kicker = tester.getRect(
                find.byKey(const ValueKey('vintage-story-kicker')),
              );
              expect(kicker.top, greaterThanOrEqualTo(story.top));
              expect(title.top, greaterThan(kicker.top));
              expect(_whole(tester, _storyTitle), isTrue);
              expect(_badgeCentre(tester), layout.doneBadgeCenter);
              // The story begins right under the head.
              final head = tester.getRect(
                find.byKey(const ValueKey('vintage-story-head')),
              );
              final words = tester.getRect(find.text(testAsset.textEn));
              expect(words.top, greaterThanOrEqualTo(head.bottom - 0.5));
              expect(words.top, lessThanOrEqualTo(head.bottom + 20));
              // A pull: name, pieces line and badge go up by
              // as much, together.
              final pull = math.min(60.0, position.maxScrollExtent - 10);
              expect(pull, greaterThan(20));
              position.jumpTo(pull);
              await frames(tester, 100);
              expect(
                tester.getRect(find.byKey(_storyTitle)).top,
                closeTo(title.top - pull, 0.5),
              );
              expect(
                tester
                    .getRect(find.byKey(const ValueKey('vintage-story-kicker')))
                    .top,
                closeTo(kicker.top - pull, 0.5),
              );
              expect(
                _badgeCentre(tester).dy,
                closeTo(layout.doneBadgeCenter.dy - pull, 0.5),
              );
              expect(_badgeCentre(tester).dx, layout.doneBadgeCenter.dx);
              // Going up, the badge is cut at the panel's
              // border, as the words are, and never drawn on
              // the painting or the screen's edge above.
              final clip = find.ancestor(
                of: find.byKey(const ValueKey('vintage-count-badge')),
                matching: find.byType(ClipRRect),
              );
              expect(clip, findsOneWidget);
              expect(
                tester.widget<ClipRRect>(clip).clipBehavior,
                isNot(Clip.none),
              );
              expectRectNear(
                tester.getRect(clip),
                layout.storyRect.deflate(1.5),
              );
              // Back at the top.
              position.jumpTo(0);
              await frames(tester, 100);
              expect(tester.getRect(find.byKey(_storyTitle)), title);
              expect(_badgeCentre(tester), layout.doneBadgeCenter);
              // Skip: the story at its end, the time line in
              // view, the three buttons whole and clear of
              // the words.
              await skipToButtons(tester);
              final after = tester.getRect(
                find.byKey(const ValueKey('vintage-story-scroll')),
              );
              expect(timeLine, findsOneWidget);
              final time = tester.getRect(timeLine);
              expect(time.top, greaterThanOrEqualTo(after.top - 0.5));
              expect(time.bottom, lessThanOrEqualTo(after.bottom + 0.5));
              for (final label in <String>[
                'Next painting',
                'Back to themes',
                'Play again',
              ]) {
                final button = tester.getRect(find.text(label));
                expect(layout.storyRect.contains(button.center), isTrue);
                expect(
                  button.top,
                  greaterThanOrEqualTo(after.bottom - 0.5),
                  reason: '$label under the story, not on it',
                );
                expect(find.text(label).hitTestable(), findsOneWidget);
              }
              // The badge went up with the head.
              expect(
                _badgeCentre(tester).dy,
                closeTo(layout.doneBadgeCenter.dy - position.pixels, 0.5),
              );
              // A pull back to the top brings the name and
              // the badge back.
              position.jumpTo(0);
              await frames(tester, 100);
              expect(
                tester.getRect(find.byKey(_storyTitle)).top,
                closeTo(title.top, 0.5),
              );
              expect(_badgeCentre(tester), layout.doneBadgeCenter);
              expect(tester.takeException(), isNull);
            });
          }
        }
      }
    }

    // Upright the panel and the painting keep their size:
    // only the reading room gains, by the head's height.
    testWidgets('VLN-10 upright the panel, the painting and the badge keep '
        'their place; the story\'s scroll takes the whole panel above the '
        'buttons', (tester) async {
      for (final device in <Device>[_a23Bars, a23Portrait, barsPortrait]) {
        await pumpVintage(
          tester,
          device: device,
          asset: _named(_longest),
          save: almostSolved(3),
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        final layout = liveLayout(tester);
        final want = layoutFor(device, 3, wholeAspect: testPictureAspect);
        expectRectNear(layout.storyRect, want.storyRect, within: 1);
        final story = tester.getRect(
          find.byKey(const ValueKey('vintage-story-scroll')),
        );
        // The panel's border is 1.5 on each side.
        expect(story.top, closeTo(layout.storyRect.top + 1.5, 0.5));
        expect(story.bottom, closeTo(layout.storyRect.bottom - 1.5, 0.5));
        await skipToButtons(tester);
        final after = tester.getRect(
          find.byKey(const ValueKey('vintage-story-scroll')),
        );
        expect(after.top, closeTo(layout.storyRect.top + 1.5, 0.5));
        expect(tester.takeException(), isNull);
        await leaveScreen(tester);
      }
    });

    // A short story that fits with its head: as before,
    // a small pull of 60 brings the buttons, and no
    // more; after Skip there is nothing to scroll and the
    // name is still in view.
    for (final device in <Device>[_a23Bars, a23Landscape]) {
      testWidgets('VLN-10 ${device.name}, a short story: a pull of 60, no '
          'more, before the buttons; after Skip nothing to scroll, the name, '
          'the time and the three buttons all in view', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          asset: shortStory('Niagara'),
          save: almostSolved(3),
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        final position = _storyPosition(tester);
        expect(position.maxScrollExtent, closeTo(60, 0.5));
        await skipToButtons(tester);
        await frames(tester, 200);
        expect(position.maxScrollExtent, 0);
        expect(position.pixels, 0);
        final story = tester.getRect(
          find.byKey(const ValueKey('vintage-story-scroll')),
        );
        final title = tester.getRect(find.byKey(_storyTitle));
        expect(story.inflate(0.5).contains(title.topLeft), isTrue);
        expect(story.inflate(0.5).contains(title.bottomRight), isTrue);
        final time = tester.getRect(timeLine);
        expect(time.bottom, lessThanOrEqualTo(story.bottom + 0.5));
        for (final label in <String>[
          'Next painting',
          'Back to themes',
          'Play again',
        ]) {
          expect(find.text(label).hitTestable(), findsOneWidget);
        }
        expect(_badgeCentre(tester), liveLayout(tester).doneBadgeCenter);
        expect(tester.takeException(), isNull);
      });
    }

    for (final (device, scale) in <(Device, double)>[
      // The smallest screens on their side, at a large
      // text size: the head is taller than the panel.
      (const Device('560x280', Size(560, 280)), 1.35),
      (const Device('540x270', Size(540, 270)), 2),
    ]) {
      testWidgets('VLN-10 ${device.name} at text size $scale: a head taller '
          'than its room is not cut, only one thing scrolls, and the whole '
          'head can be read', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          save: almostSolved(3),
          textScale: scale,
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        await skipToButtons(tester);
        await frames(tester, 200);
        expect(tester.takeException(), isNull);
        expect(_headScrolls(tester), isTrue);
        expect(_scrollsAbove(tester), 1, reason: 'one thing scrolls');
        final position = _storyPosition(tester);
        position.jumpTo(0);
        await frames(tester, 100);
        final story = tester.getRect(
          find.byKey(const ValueKey('vintage-story-scroll')),
        );
        final title = tester.getRect(find.byKey(_storyTitle));
        expect(title.top, greaterThanOrEqualTo(story.top));
        expect(_whole(tester, _storyTitle), isTrue);
        expect(_badgeCentre(tester), liveLayout(tester).doneBadgeCenter);
      });
    }

    // A screen reader reads the head first, then the
    // story, then the time line and the buttons, in the
    // order they are drawn.
    for (final device in <Device>[_a23Bars, a23Landscape]) {
      testWidgets('VLN-10 ${device.name}: a screen reader reads the pieces '
          'line, the name, the artist, the story, the time line and the '
          'three buttons, in that order', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpVintage(
          tester,
          device: device,
          asset: _named('Niagara'),
          save: almostSolved(3),
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        await skipToButtons(tester);
        await frames(tester, 200);
        _storyPosition(tester).jumpTo(0);
        await frames(tester, 100);
        final labels = tester.semantics
            .simulatedAccessibilityTraversal()
            .map((node) => node.label)
            .toList();
        int at(String part) =>
            labels.indexWhere((label) => label.contains(part));
        final order = <String>[
          'pieces \u00B7 finished',
          'Niagara',
          '${testAsset.creator} \u00B7 ${testAsset.creationYearText}',
          'painted Niagara in 1857',
          'Time played',
          'Next painting',
          'Back to themes',
          'Play again',
        ];
        for (final part in order) {
          expect(at(part), greaterThanOrEqualTo(0), reason: '$part: $labels');
        }
        for (var i = 1; i < order.length; i++) {
          expect(
            at(order[i]),
            greaterThan(at(order[i - 1])),
            reason: '${order[i - 1]} before ${order[i]}: $labels',
          );
        }
        handle.dispose();
      });
    }

    testWidgets('VLN-10 turning the phone while the story is pulled up loses '
        'nothing: the name and the badge go up by as much as the story, and '
        'come back with a pull, either way round', (tester) async {
      await pumpVintage(
        tester,
        device: barsLandscape,
        asset: _named(_longest),
        save: almostSolved(3),
      );
      await placeFirstHome(tester);
      await settleFinish(tester);
      expect(_headScrolls(tester), isTrue);
      _storyPosition(tester).jumpTo(80);
      await frames(tester, 100);
      for (final device in <Device>[barsPortrait, barsLandscape]) {
        useDevice(tester, device);
        await tester.pump();
        await frames(tester, 200);
        expect(tester.takeException(), isNull, reason: device.name);
        expect(_headScrolls(tester), isTrue, reason: device.name);
        expect(_whole(tester, _storyTitle), isTrue, reason: device.name);
        final layout = liveLayout(tester);
        final position = _storyPosition(tester);
        expect(
          _badgeCentre(tester).dy,
          closeTo(layout.doneBadgeCenter.dy - position.pixels, 0.5),
          reason: device.name,
        );
        position.jumpTo(0);
        await frames(tester, 100);
        final story = tester.getRect(
          find.byKey(const ValueKey('vintage-story-scroll')),
        );
        final title = tester.getRect(find.byKey(_storyTitle));
        expect(title.top, greaterThanOrEqualTo(story.top), reason: device.name);
        expect(_badgeCentre(tester), layout.doneBadgeCenter);
        position.jumpTo(math.min(80.0, position.maxScrollExtent - 10));
        await frames(tester, 100);
      }
    });
  });

  // Round 13 (chat, 24 Dec 2026, 7:28 PM: "Làm cả hai"):
  // on a large tablet held upright the story grows with
  // the panel's width, 17 up to 21, so a line keeps to
  // about 75 letters; the name is never smaller than it.
  // On its side a large tablet's story is 21 too (chat,
  // 24 Dec 2026, 10:40 PM: "21 cho tablet lớn"), and its
  // panel runs the whole safe height. Phones and the
  // small tablet keep 17 and 16.
  group('VLN-11 on a large tablet the story grows: with the panel upright, '
      'to 21 on its side', () {
    final timeLine = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_TimePlayedLine',
    );
    const story = ValueKey<String>('vintage-story-scroll');

    /// The longest story in the game.
    String longestStory() {
      final entries =
          jsonDecode(File('content/manifest.json').readAsStringSync())
              as List<dynamic>;
      return entries
          .map(
            (entry) =>
                ((entry as Map<String, dynamic>)['text']
                        as Map<String, dynamic>)['en']
                    as String,
          )
          .reduce((a, b) => a.length >= b.length ? a : b);
    }

    PuzzleAsset longest() => PuzzleAsset(
      id: testAsset.id,
      theme: testAsset.theme,
      level: testAsset.level,
      title: _longest,
      textEn: longestStory(),
      playPath: testAsset.playPath,
      thumbPath: testAsset.thumbPath,
      creator: testAsset.creator,
      institution: testAsset.institution,
      creationYearText: testAsset.creationYearText,
      focalX: testAsset.focalX,
      focalY: testAsset.focalY,
      jigsawFraming: testAsset.jigsawFraming,
    );

    RenderParagraph storyParagraph(WidgetTester tester, String text) =>
        tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        );

    /// Letters on the story's first line, as drawn.
    int firstLine(WidgetTester tester, String text) {
      final paragraph = storyParagraph(tester, text);
      final painter = TextPainter(
        text: paragraph.text,
        textDirection: TextDirection.ltr,
        textScaler: paragraph.textScaler,
      )..layout(maxWidth: paragraph.constraints.maxWidth);
      final end = painter.getLineBoundary(const TextPosition(offset: 0)).end;
      painter.dispose();
      return end;
    }

    test('VLN-11 the story\'s size: 17 upright and 16 on its side on a '
        'phone; on a tablet upright it grows with the panel, up to 21; on a '
        'large tablet on its side 21', () {
      double size(
        bool portrait,
        bool tablet,
        double width, {
        bool large = false,
      }) => VintageStoryPanel.storySizeFor(
        portrait: portrait,
        tablet: tablet,
        panelWidth: width,
        largeTablet: large,
      );
      expect(size(true, false, 371), 17);
      expect(size(true, false, 900), 17, reason: 'never on a phone');
      expect(size(false, false, 340), 16);
      expect(
        size(false, true, 427),
        16,
        reason: 'the small tablet on its side',
      );
      expect(size(false, true, 1200), 16, reason: 'only a large tablet');
      expect(
        size(false, true, 587, large: true),
        21,
        reason: 'large, on its side',
      );
      expect(
        size(false, true, 630, large: true),
        21,
        reason: 'large, on its side',
      );
      expect(
        size(true, true, 781, large: true),
        21,
        reason: 'upright, the panel still decides',
      );
      expect(
        size(true, true, 581, large: true),
        17,
        reason: 'upright, the panel still decides',
      );
      expect(size(true, true, 581), 17, reason: 'the small tablet');
      expect(size(true, true, 781), 21, reason: 'the large tablet');
      expect(size(true, true, 1400), 21, reason: 'never over 21');
      // Up to the panel where 21 is reached.
      for (var w = 581.0; w <= 28 + 36 * 21.5; w += 7) {
        final s = size(true, true, w);
        expect(s, inInclusiveRange(17, 21));
        // About 75 letters a line, never many more.
        expect((w - 28) / s, lessThanOrEqualTo(36 * 1.03 + 0.01));
      }
    });

    // A short name keeps the phone's proportion too: 21
    // over a story of 17, 26 over a story of 21.
    for (final (device, want) in <(Device, double)>[
      (const Device('800x1280 bars', Size(800, 1280), top: 24, bottom: 48), 26),
      (const Device('600x960 bars', Size(600, 960), top: 24, bottom: 48), 21),
      (const Device('1280x800 bars', Size(1280, 800), top: 24, bottom: 48), 26),
      (
        const Device('1366x1024 bars', Size(1366, 1024), top: 24, bottom: 48),
        26,
      ),
      (const Device('960x600 bars', Size(960, 600), top: 24, bottom: 48), 21),
      (a23Landscape, 21),
      (_a23Bars, 21),
    ]) {
      testWidgets('VLN-11 ${device.name}: a short name at $want', (
        tester,
      ) async {
        await pumpVintage(
          tester,
          device: device,
          asset: _named('Niagara'),
          save: almostSolved(3),
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        expect(_fontSize(tester, _storyTitle), want);
        _expectNotUnderStory(tester, 'Niagara');
        expect(tester.takeException(), isNull);
      });
    }

    for (final (device, want) in <(Device, double)>[
      (const Device('800x1280 bars', Size(800, 1280), top: 24, bottom: 48), 21),
      (const Device('600x960 bars', Size(600, 960), top: 24, bottom: 48), 17),
      (const Device('1280x800 bars', Size(1280, 800), top: 24, bottom: 48), 21),
      (const Device('1280x800', Size(1280, 800)), 21),
      (
        const Device('1366x1024 bars', Size(1366, 1024), top: 24, bottom: 48),
        21,
      ),
      (const Device('960x600 bars', Size(960, 600), top: 24, bottom: 48), 16),
      (_a23Bars, 17),
      (a23Landscape, 16),
    ]) {
      for (final scale in const <double>[1, 1.35]) {
        testWidgets('VLN-11 ${device.name}, text size $scale, the longest '
            'name with the longest story: the story at $want, the name never '
            'smaller and whole; after Skip the time line and the three '
            'buttons whole; a pull back brings the name', (tester) async {
          final asset = longest();
          await pumpVintage(
            tester,
            device: device,
            asset: asset,
            save: almostSolved(3),
            textScale: scale,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          expect(tester.takeException(), isNull);
          final paragraph = storyParagraph(tester, asset.textEn);
          expect(paragraph.text.style!.fontSize, want);
          _expectNotUnderStory(tester, _longest);
          // The longest name at its least size: 18 over a
          // story of 17 or 16, 22 over a story of 21.
          expect(_fontSize(tester, _storyTitle), want == 21 ? 22 : 18);
          expect(_whole(tester, _storyTitle), isTrue);
          if (scale == 1) {
            expect(
              firstLine(tester, asset.textEn),
              lessThanOrEqualTo(82),
              reason: 'about 75 letters a line',
            );
          }
          final layout = liveLayout(tester);
          expect(_badgeCentre(tester), layout.doneBadgeCenter);
          await skipToButtons(tester);
          final after = tester.getRect(find.byKey(story));
          expect(timeLine, findsOneWidget);
          final time = tester.getRect(timeLine);
          expect(time.top, greaterThanOrEqualTo(after.top - 0.5));
          expect(time.bottom, lessThanOrEqualTo(after.bottom + 0.5));
          for (final label in <String>[
            'Next painting',
            'Back to themes',
            'Play again',
          ]) {
            final button = tester.getRect(find.text(label));
            expect(layout.storyRect.contains(button.center), isTrue);
            expect(button.top, greaterThanOrEqualTo(after.bottom - 0.5));
            expect(find.text(label).hitTestable(), findsOneWidget);
          }
          _storyPosition(tester).jumpTo(0);
          await frames(tester, 100);
          expect(
            tester.getRect(find.byKey(_storyTitle)).top,
            greaterThanOrEqualTo(after.top),
          );
          expect(_badgeCentre(tester), layout.doneBadgeCenter);
          expect(tester.takeException(), isNull);
        });
      }
    }

    // On its side a large tablet's panel runs the whole
    // safe height, with the three buttons at its foot,
    // and the painting keeps its size beside it. The
    // small tablet and the phone keep their centred
    // panel.
    for (final device in const <Device>[
      Device('1280x800 bars', Size(1280, 800), top: 24, bottom: 48),
      Device('1280x800', Size(1280, 800)),
      Device('1366x1024 bars', Size(1366, 1024), top: 24, bottom: 48),
    ]) {
      testWidgets(
        'VLN-11 ${device.name}: the panel runs the whole safe height; after '
        'Skip the three buttons at its foot; the painting as large as beside '
        'the centred panel',
        (tester) async {
          final asset = longest();
          await pumpVintage(
            tester,
            device: device,
            asset: asset,
            save: almostSolved(3),
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          final layout = liveLayout(tester);
          expect(layout.largeTablet, isTrue);
          expect(layout.storyRect.top, closeTo(layout.safeRect.top, 0.01));
          expect(
            layout.storyRect.bottom,
            closeTo(layout.safeRect.bottom, 0.01),
          );
          expect(
            tester.getRect(find.byType(VintageStoryPanel)),
            layout.storyRect,
          );
          // The painting's room is left of the story, as it
          // was: as wide as the safe area left of the
          // story's gap, never narrower.
          expect(
            layout.doneMatRect.right,
            lessThanOrEqualTo(layout.storyRect.left - 13 + 0.01),
          );
          final room = layout.storyRect.left - 13 - layout.safeRect.left;
          expect(
            math.max(layout.doneMatRect.width, layout.doneMatRect.height),
            greaterThanOrEqualTo(math.min(room, layout.safeRect.height) - 0.5),
          );
          // With the test font every letter is a square, so
          // the story runs longer than on a device; that
          // every story shows whole there, with the game's
          // own fonts, is VTS-01.
          await skipToButtons(tester);
          final after = tester.getRect(find.byKey(story));
          expect(after.top, greaterThanOrEqualTo(layout.storyRect.top));
          expect(timeLine, findsOneWidget);
          for (final label in <String>[
            'Next painting',
            'Back to themes',
            'Play again',
          ]) {
            final button = tester.getRect(find.text(label));
            expect(button.bottom, lessThanOrEqualTo(layout.storyRect.bottom));
            expect(find.text(label).hitTestable(), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }

    for (final device in const <Device>[
      Device('960x600 bars', Size(960, 600), top: 24, bottom: 48),
      Device('960x600', Size(960, 600)),
      a23Landscape,
      Device('915x412 bars', Size(915, 412), top: 24, left: 32, bottom: 16),
    ]) {
      test('VLN-11 ${device.name}: not a large tablet; the panel stays '
          'centred, as before', () {
        final layout = layoutFor(device, 4, wholeAspect: 1);
        expect(layout.largeTablet, isFalse);
        final h = layout.safeRect.height;
        final half = math.min(
          h,
          ((layout.safeRect.width - 73) / 2).floorToDouble(),
        );
        // Round 20 (chat, 26 Dec 2026): on a fold or a
        // tablet (shortest side 600 or more) the finished
        // painting is as large as the mat was in play
        // while the story keeps 360.
        final p = device.size.shortestSide >= 600
            ? math.max(
                half,
                math.min(
                  layout.matRect.width,
                  layout.safeRect.width - 73 - 360,
                ),
              )
            : half;
        final tall = math.max(p, math.min(h, 320.0));
        expect(layout.storyRect.height, closeTo(tall, 0.01));
        expect(
          layout.storyRect.top - layout.safeRect.top,
          closeTo(layout.safeRect.bottom - layout.storyRect.bottom, 0.01),
        );
      });
    }
  });

  // Review of the local round 13 build, section 3: in a
  // story panel under 300 tall (a small phone on its side)
  // the name kept to one line, smaller down to 18; in a
  // taller panel it might take two lines at 21. Since
  // round 15 every panel allows two lines (review of
  // 5262fa3, point F).
  group('VLN-12 two lines on every panel; no word broken where a smaller '
      'size keeps it whole', () {
    // Review of the local round 13 build, section 3:
    // "Westminster Palace" was drawn "Westminste / r
    // Palace" at 21 on 640 x 360 at a large text size,
    // where it fits whole at 18.
    testWidgets('VLN-12 a line too narrow for "Westminster" at 21 but not at '
        '18: the name takes the largest size at which the word is whole', (
      tester,
    ) async {
      const title = 'Westminster Palace';
      // The name's own style (Fraunces 600 on 1.12).
      double wordWidth(double size) => VintageTextMeasure.of(
        'Westminster',
        TextStyle(
          fontFamily: 'Fraunces',
          fontWeight: FontWeight.w600,
          fontSize: size,
          height: 1.12,
        ),
        scaler: TextScaler.noScaling,
        maxLines: 1,
      ).width;
      final line = ((wordWidth(21) + wordWidth(18)) / 2).roundToDouble();
      // The head's words stand 14 from the left, 82 from
      // the right (the badge's corner), inside the 1.5
      // border.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: line + 3 + 14 + 82,
                height: 400,
                child: VintageStoryPanel(
                  palette: VintagePalette.light,
                  kicker: '9 pieces \u00B7 finished',
                  title: title,
                  credit: 'Charles Marion Russell \u00B7 1900',
                  story: 'A short story.',
                  timePlayed: '1 min',
                  portrait: false,
                  revealAtOnce: true,
                  onNextPainting: () {},
                  onBackToThemes: () {},
                  onPlayAgain: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      final size = _fontSize(tester, _storyTitle);
      expect(size, lessThan(21));
      expect(size, greaterThanOrEqualTo(18));
      expect(wordWidth(size), lessThanOrEqualTo(line - 1));
      expect(_whole(tester, _storyTitle), isTrue);
      expect(tester.takeException(), isNull);
    });

    const name = 'View from the Other Side of Fuji';
    Future<double> sizeIn(WidgetTester tester, double height) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                height: height,
                child: VintageStoryPanel(
                  palette: VintagePalette.light,
                  kicker: '9 pieces \u00B7 finished',
                  title: name,
                  credit: 'Katsushika Hokusai \u00B7 1830',
                  story: 'A short story.',
                  timePlayed: '1 min',
                  portrait: false,
                  revealAtOnce: true,
                  onNextPainting: () {},
                  onBackToThemes: () {},
                  onPlayAgain: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      return _fontSize(tester, _storyTitle);
    }

    // Round 15 (review of 5262fa3, point F; issue #2
    // 8052005632, item 5, the user's answer in the main
    // chat, 25 Dec 2026, 12:19 PM): a long name
    // is one that does not fit two lines at 21, on every
    // panel; until then a panel under 300 tall kept the
    // name to one line.
    testWidgets('VLN-12 "$name" in a panel 300 wide: two lines at 21, '
        'whether the panel is 250 or 400 tall', (tester) async {
      final short = await sizeIn(tester, 250);
      final shortWhole = _whole(tester, _storyTitle);
      final tall = await sizeIn(tester, 400);
      expect(tall, 21);
      expect(short, 21);
      expect(shortWhole, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('VLN-13 with the phone set to bold text, a name is sized as it is '
      'drawn', () {
    // Android's "Bold text" (iOS's Bold Text): [Text]
    // draws in bold over the name's own 600. Review of
    // the local round 13 build, section 3: the name was
    // measured at 600 and drawn at 900, so on its side
    // the name ran past its column (568 x 320: 6 of the 12
    // longest cut) and upright the screen overflowed.
    void boldOn(WidgetTester tester) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(boldText: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }

    final longest = (_allNames()..sort((a, b) => b.length - a.length))
        .take(12)
        .toList();
    for (final (device, scale) in <(Device, double)>[
      (_a23Bars, 1.35),
      (a23Landscape, 1.35),
      (_narrow, 1),
      (_smallest, 1),
    ]) {
      testWidgets('VLN-13 ${device.name} at text size $scale: the 12 longest '
          'names are whole on the play screen', (tester) async {
        boldOn(tester);
        final key = ValueKey(
          device.size.height > device.size.width
              ? 'vintage-portrait-name'
              : 'vintage-landscape-name',
        );
        for (final name in longest) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            textScale: scale,
          );
          await tester.pump(const Duration(milliseconds: 500));
          expect(
            MediaQuery.boldTextOf(tester.element(find.byKey(key))),
            isTrue,
          );
          expect(_whole(tester, key), isTrue, reason: name);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }

    testWidgets('VLN-13 the story panel on its side (A23, 370 wide): a name '
        'above 18 keeps to two lines as drawn, every word whole', (
      tester,
    ) async {
      var above = 0;
      for (final name in _allNames()) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(boldText: true),
            child: MaterialApp(
              home: Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 370,
                    height: 400,
                    child: VintageStoryPanel(
                      palette: VintagePalette.light,
                      kicker: '9 pieces \u00B7 finished',
                      title: name,
                      credit: 'A painter \u00B7 1900',
                      story: 'A short story.',
                      timePlayed: '1 min',
                      portrait: false,
                      revealAtOnce: true,
                      onNextPainting: () {},
                      onBackToThemes: () {},
                      onPlayAgain: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final size = _fontSize(tester, _storyTitle);
        if (size <= 18) continue;
        above++;
        final paragraph = _paragraph(tester, _storyTitle);
        final lines = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: name.length),
            )
            .map((b) => b.top.round())
            .toSet();
        expect(lines.length, lessThanOrEqualTo(2), reason: name);
        var at = 0;
        for (final word in name.split(RegExp(r'[\s\u2014]+'))) {
          if (word.isEmpty) continue;
          at = name.indexOf(word, at);
          final tops = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: at, extentOffset: at + word.length),
              )
              .map((b) => b.top.round())
              .toSet();
          expect(tops.length, 1, reason: '$name: "$word" broken');
          at += word.length;
        }
      }
      expect(above, greaterThan(20));
      expect(tester.takeException(), isNull);
    });
  });

  // The review of 5bc1fc4 (PR205B-10): upright, the name's
  // room was what a square board leaves, also for the 47
  // `full` paintings whose board is wide, as wide as the
  // square and less tall. The name was made smaller for
  // room the board never took. Now a wide board's own
  // height counts; the board itself does not change.
  group('VLN-14 upright, a wide board of the painting\'s own shape leaves its '
      'room to the name', () {
    for (final (device, scale) in <(Device, double)>[
      (a23Portrait, 1),
      (a23Portrait, 1.35),
      (_a23Bars, 1),
      (_a23Bars, 1.35),
    ]) {
      testWidgets('VLN-14 ${device.name} at text size $scale: the board as it '
          'is with a short name, and a name under its largest size only where '
          'the board leaves no more room', (tester) async {
        final entries =
            (jsonDecode(File('content/manifest.json').readAsStringSync())
                    as List<dynamic>)
                .cast<Map<String, dynamic>>()
                .where((entry) => entry['jigsaw_framing'] == null)
                .toList();
        var wide = 0;
        var under = 0;
        for (final entry in entries) {
          final id = entry['image_id'] as String;
          final title = entry['title'] as String;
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
          if (picture.width <= picture.height * 1.001) continue;
          wide++;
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
          expect(long.size, short.size, reason: '$title: the board');
          const key = ValueKey<String>('vintage-portrait-name');
          expect(_whole(tester, key), isTrue, reason: title);
          // Each gap keeps at least the least gap: the name
          // never takes room the board needs.
          final placed = liveLayout(tester);
          expect(
            placed.boardRect.inflate(VintageLayout.matPadding).top -
                placed.titleRect.bottom,
            greaterThanOrEqualTo(VintageLayout.portraitNameGap - 0.5),
            reason: '$title: the least gap above the board',
          );
          if (_fontSize(tester, key) < 21 - 0.01) {
            under++;
            // Under its largest size, the name has all the
            // room there is: from the name to the mat only
            // the least gap is left.
            final layout = liveLayout(tester);
            final mat = layout.boardRect.inflate(VintageLayout.matPadding);
            expect(
              mat.top - layout.titleRect.bottom,
              lessThanOrEqualTo(VintageLayout.portraitNameGap + 0.5),
              reason: '$title: room left between the name and the board',
            );
          }
          expect(tester.takeException(), isNull, reason: title);
          await leaveScreen(tester);
        }
        expect(wide, 47);
        if (device == a23Portrait && scale == 1.35) {
          expect(under, greaterThan(5));
        }
      });
    }
  });

  // The review of 5bc1fc4 (PR205B-05): on its side, at a
  // large text size, a name that fits the column at 17 was
  // drawn under 17, because the narrow width was tried at
  // the least size (17 as it reads) rather than at 17.
  group('VLN-15 on its side at a large text size, a name that fits the column '
      'at 17 is drawn at 17 or more', () {
    for (final device in <Device>[
      a23Landscape,
      const Device(
        '856x384 with bars',
        Size(856, 384),
        left: 27,
        right: 48,
        dpr: 2.8125,
      ),
    ]) {
      testWidgets('VLN-15 ${device.name} at text size 1.35: every name that '
          'fits the column at 17 is at 17 or more', (tester) async {
        var fit = 0;
        for (final name in _allNames()) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            textScale: 1.35,
          );
          await frames(tester, 100);
          final element = tester.element(find.byKey(_landscapeName));
          final scaler = MediaQuery.textScalerOf(element);
          final style = VintageTextMeasure.drawn(
            DefaultTextStyle.of(element).style,
            const TextStyle(
              fontFamily: 'Fraunces',
              fontWeight: FontWeight.w600,
              fontSize: 17,
              height: 1.12,
            ),
            bold: false,
          );
          final column = liveLayout(tester).titleRect;
          final room =
              column.height -
              (8 + 5 + 8 + scaler.scale(12) * 1.3 + 3 + scaler.scale(13) * 1.3);
          final words = name
              .split(RegExp(r'\s+'))
              .where((word) => word.isNotEmpty)
              .every(
                (word) =>
                    VintageTextMeasure.of(
                      word,
                      style,
                      scaler: scaler,
                      maxLines: 1,
                    ).width <=
                    column.width - 1,
              );
          final tall = VintageTextMeasure.of(
            name,
            style,
            scaler: scaler,
            maxWidth: column.width,
            textAlign: TextAlign.center,
          ).height;
          if (words && tall <= room) {
            fit++;
            expect(
              _fontSize(tester, _landscapeName),
              greaterThanOrEqualTo(17 - 0.01),
              reason: name,
            );
          }
          expect(_whole(tester, _landscapeName), isTrue, reason: name);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
        expect(fit, greaterThan(90));
      });
    }
  });

  // The review of 5262fa3 (PR205C-09): a line may break
  // before or after an em dash, but the name was measured
  // as if "Thunderstorm\u2014The" were one word, so on a
  // narrow screen on its side the board gave way for room
  // the name never needed.
  group('VLN-16 a line may break at an em dash', () {
    for (final device in <Device>[
      const Device('720x360', Size(720, 360)),
      _narrow,
      _smallest,
      a23Landscape,
    ]) {
      testWidgets('VLN-16 ${device.name}: a name with an em dash gets the '
          'board it gets with a space before the dash', (tester) async {
        final names = _allNames().where((n) => n.contains('\u2014')).toList();
        expect(names, hasLength(greaterThan(10)));
        for (final name in names) {
          Future<(Rect, double)> run(String title) async {
            await pumpVintage(tester, device: device, asset: _named(title));
            await frames(tester, 100);
            final board = liveLayout(tester).boardRect;
            final size = _fontSize(tester, _landscapeName);
            expect(_whole(tester, _landscapeName), isTrue, reason: title);
            expect(tester.takeException(), isNull, reason: title);
            await leaveScreen(tester);
            return (board, size);
          }

          final (spaced, _) = await run(name.replaceAll('\u2014', ' \u2014'));
          final (board, size) = await run(name);
          expect(
            board.width,
            greaterThanOrEqualTo(spaced.width - 0.5),
            reason: '$name: board',
          );
          expect(size, greaterThanOrEqualTo(17 - 0.01), reason: name);
        }
      });
    }

    // The case the record names (issue #2, 8052178511;
    // review of 4032c41, D-03): on the A23 on its side,
    // space_1_16 stays at 21. It is whole on three lines
    // there at 21 with or without the break at its dash
    // (review of 586b21e, PR205E-10), so this case holds
    // the size, not the break; the break itself is held
    // by the cases above.
    testWidgets('VLN-16 A23 on its side: "The Celestial Globe\u2014Southern '
        'Hemisphere" stays at 21, whole', (tester) async {
      const name = 'The Celestial Globe\u2014Southern Hemisphere';
      expect(_allNames(), contains(name));
      await pumpVintage(tester, device: a23Landscape, asset: _named(name));
      await frames(tester, 100);
      expect(_fontSize(tester, _landscapeName), closeTo(21, 0.01));
      expect(_whole(tester, _landscapeName), isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  // The review of 5262fa3 (PR205C-01) found names cut
  // with "..." upright and under 17 on its side in a
  // few very small windows, with the board already as
  // small as it may be. There the theme line goes and
  // the gaps close up (issue #2 8052005632, item 2).
  // The review of 4032c41 (D-01) found the A23's lower
  // half cut two names; the labels under Preview and
  // Hint make way there (issue #2 8055136060, answer 3:
  // the name whole, unless the board cannot be played).
  // The review of 586b21e (PR205E-01, 02) found it still
  // cut a little lower and with bold text: there the
  // name takes the place kept clear on its right, and an
  // empty mat gives its room too.
  //
  // The review of 996fe3b (PR205F-04) found names short
  // in windows over the line: a third of an upright
  // phone (412 x 313) and windows about 415 to 460 wide
  // on their side. On its side the gaps around the mat
  // now close up for a long name (the board keeps its
  // size), and the last size of a name reads as 14 at
  // every text size.
  //
  // One constant decides which windows may show a name
  // short (cut, or reading under 17): those whose board,
  // with no name at all and at text size 1, is under
  // [unplayable], 72 dp (at three by three each cell
  // under half the smallest touch target). The user kept
  // that line for every window in the main chat (25 Dec
  // 2026, 5:40 PM; issue #2 8058922266, answer 1). The
  // A23's upright lower half is never spared (the same,
  // answer 3, and 8075652330, answer 4: every name whole
  // there, at 17 or more). A window that is
  // a third of the screen or less (its share in
  // [partOf], 35% at most) is spared over the line too;
  // a whole screen or a half keeps the rule (issue #2
  // 8064528592, answer 2, and 8065008296, Q2 and Q3: the
  // user's answers, 25 Dec 2026, 10:00 and 10:44 PM).
  // There, on its side, a name may read as little as 14.
  //
  // A window over a third whose board is over the line
  // keeps the rule, with one exception on its side: where
  // the board is already at four tenths of its size and
  // the gaps around the mat have closed up, a name may
  // read under 17, down to 14, but always whole (review
  // of 83ae8f4, PR205G-01; issue #2 8075652330, answer
  // 2: the two Hokusai names may read 14 to 16 rather
  // than the board go under four tenths). Upright such a
  // window keeps 17 (the same answer). Every other window here that is not
  // spared shows every name whole and reading as 17 or
  // more. The code has no list of these windows: it is
  // the same layout everywhere, and this test checks the
  // windows listed only.
  //
  // [measured] holds, as measured at this head, for each
  // window and each variant in [variants]: names cut,
  // names reading under 17, names whose labels under
  // Preview and Hint went, names whose theme line went.
  // A window not listed: none of the four. No window may
  // lose more than measured. Only a window under the line
  // or a third may show a name cut; a window over a third
  // and over the line may show a name under 17 only on
  // its side, whole, with the board at four tenths and
  // the gaps closed. With another number here, a window
  // the rules no longer spare fails until its names are
  // given room.
  const unplayable = 1.5 * VintageLayout.touchFloor;
  // A window counts as a third only where it takes about
  // a third of the screen it is a part of or less, 35% at
  // most, by area (issue #2 8065008296, Q2: the user's
  // answer, 25 Dec 2026, 10:44 PM; the share is by area,
  // 8065081303), the phone's own bars left out of both:
  // the window less its bars over the screen less its
  // bars (issue #2 8075652330, answer 1). The
  // bars left out of a window are those its name gives:
  // "bar", the status bar on top (24; 27 on the A23);
  // "nav", the navigation bar under it (48 unless the
  // [Device] says otherwise); "bars", both; on a phone on
  // its side, the navigation bar may stand at its right.
  // The bars of the screen are its status bar and its
  // navigation bar, as [partOf] gives them. So 412 x 313
  // under the status bar of 412 x 915 (bars 24 and 48)
  // is 289 / 843, 34.3%; the lower part 412 x 324
  // over the navigation bar, 276 / 843, 32.7%, is a third
  // too, though 35.4% of the whole screen. Halves, the
  // two-thirds part and the whole screen keep the rule,
  // and so does the line of 72 dp. [partOf] gives, for
  // each window that is a part of a screen named here,
  // that screen and its bars; the bars of the split
  // screens are as the sizes of the windows: estimated,
  // not measured on a phone.
  const partOf = <String, (Size, EdgeInsets)>{
    'third 412x313 bar': (Size(412, 915), EdgeInsets.only(top: 24, bottom: 48)),
    'third 411x312 bar': (
      Size(411.43, 914.29),
      EdgeInsets.only(top: 24, bottom: 48),
    ),
    'third 428x317 bars': (
      Size(428, 926),
      EdgeInsets.only(top: 24, bottom: 16),
    ),
    'third 384x293 bar': (Size(384, 856), EdgeInsets.only(top: 27, bottom: 48)),
    'part 412x324 nav': (Size(412, 915), EdgeInsets.only(top: 24, bottom: 48)),
    'part 412x321 bar': (Size(412, 915), EdgeInsets.only(top: 24, bottom: 48)),
    'part 412x345 nav': (Size(412, 915), EdgeInsets.only(top: 24, bottom: 48)),
    'part 412x342 nav': (Size(412, 915), EdgeInsets.only(top: 24, bottom: 48)),
    'part 412x318 bar': (Size(412, 915), EdgeInsets.only(top: 24, bottom: 48)),
    'part 412x357 nav': (Size(412, 915), EdgeInsets.only(top: 24, bottom: 48)),
    'part 411x268': (Size(411, 731), EdgeInsets.only(top: 24, bottom: 48)),
    'part 411x268 bar': (Size(411, 731), EdgeInsets.only(top: 24, bottom: 48)),
    'part 411x256 nav': (Size(411, 731), EdgeInsets.only(top: 24, bottom: 48)),
    'part 411x300 bar': (Size(411, 731), EdgeInsets.only(top: 24, bottom: 48)),
    'part 411x321 nav': (Size(411, 731), EdgeInsets.only(top: 24, bottom: 48)),
    'part 360x293 nav': (Size(360, 800), EdgeInsets.only(top: 24, bottom: 48)),
    'side 337x412 bars': (Size(915, 412), EdgeInsets.only(top: 24, right: 48)),
  };
  const variants = <(double, bool)>[
    (0.85, false),
    (1, false),
    (1.35, false),
    (2, false),
    (1, true),
  ];
  const measured = <String, List<(int, int, int, int)>>{
    '533x320 bars': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    '568x320 bars': [
      (0, 0, 0, 1),
      (0, 0, 0, 1),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'A23 split 384x428': [
      (0, 0, 0, 0),
      (0, 0, 0, 0),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'A23 split 384x428 bar': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'A23 split 384x428 nav': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 3),
      (0, 0, 0, 3),
      (0, 0, 2, 2),
    ],
    'A23 split 384x423 nav': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 3),
      (0, 0, 0, 3),
      (0, 0, 2, 2),
    ],
    'A23 split 384x411 nav': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
    ],
    'A23 split 384x402 nav': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 16),
      (0, 0, 2, 16),
      (0, 0, 2, 3),
    ],
    'A23 split 384x412': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'A23 split 384x412 bar': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 3),
      (0, 0, 0, 3),
      (0, 0, 2, 2),
    ],
    'A23 split 424x384 bars': [
      (0, 0, 0, 16),
      (0, 0, 0, 16),
      (0, 0, 0, 17),
      (0, 0, 0, 17),
      (0, 0, 0, 20),
    ],
    'A23 split 400x384 bar': [
      (0, 0, 0, 27),
      (0, 0, 0, 27),
      (0, 0, 0, 27),
      (0, 0, 0, 27),
      (0, 0, 0, 31),
    ],
    'A23 split 392x360': [
      (0, 0, 0, 31),
      (0, 0, 0, 31),
      (0, 0, 0, 31),
      (0, 0, 0, 31),
      (0, 0, 0, 34),
    ],
    'split 390x422 bar': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'split 390x422 nav': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 3),
      (0, 0, 0, 3),
      (0, 0, 2, 2),
    ],
    'split 393x426 bar': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'split 393x426 nav': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'split 393x426 nav48': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 3),
      (0, 0, 0, 3),
      (0, 0, 1, 2),
    ],
    'split 412x457 nav': [
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
      (0, 0, 0, 2),
    ],
    'split 457x412 bars': [
      (0, 0, 0, 7),
      (0, 0, 0, 7),
      (0, 0, 0, 7),
      (0, 0, 0, 7),
      (0, 0, 0, 14),
    ],
    'split 433x412 bar': [
      (0, 0, 0, 14),
      (0, 0, 0, 14),
      (0, 0, 0, 16),
      (0, 0, 0, 16),
      (0, 0, 0, 18),
    ],
    'split 426x393 bars': [
      (0, 0, 0, 16),
      (0, 0, 0, 16),
      (0, 0, 0, 16),
      (0, 0, 0, 16),
      (0, 0, 0, 20),
    ],
    'split 360x400 bar': [
      (0, 0, 2, 2),
      (0, 0, 2, 2),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 2),
    ],
    'split 360x400 nav': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 4),
    ],
    'split 360x390 bar': [
      (0, 0, 2, 2),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 4),
    ],
    'split 360x390 nav': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 4),
    ],
    '360x380 nav': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 4),
    ],
    '384x400 nav': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 16),
      (0, 0, 2, 16),
      (0, 0, 2, 3),
    ],
    'split 400x360 bars': [
      (0, 0, 0, 27),
      (0, 0, 0, 27),
      (0, 0, 0, 27),
      (0, 0, 0, 27),
      (0, 0, 0, 31),
    ],
    'split 376x360 bar': [
      (0, 0, 0, 35),
      (0, 0, 0, 35),
      (0, 0, 0, 35),
      (0, 0, 0, 35),
      (0, 1, 0, 45),
    ],
    '384x380 bar': [
      (0, 0, 0, 34),
      (0, 0, 0, 34),
      (0, 0, 0, 35),
      (0, 0, 0, 35),
      (0, 0, 0, 38),
    ],
    'third 412x313 bar': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 23),
      (0, 0, 0, 23),
      (0, 2, 0, 29),
    ],
    'third 411x312 bar': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 23),
      (0, 0, 0, 23),
      (0, 2, 0, 29),
    ],
    'third 428x317 bars': [
      (0, 0, 0, 17),
      (0, 0, 0, 17),
      (0, 0, 0, 17),
      (0, 0, 0, 17),
      (0, 0, 0, 21),
    ],
    '415x360 bars': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 26),
    ],
    '420x360 bars': [
      (0, 0, 0, 19),
      (0, 0, 0, 19),
      (0, 0, 0, 19),
      (0, 0, 0, 19),
      (0, 0, 0, 24),
    ],
    '425x360 bar': [
      (0, 0, 0, 17),
      (0, 0, 0, 17),
      (0, 0, 0, 17),
      (0, 0, 0, 17),
      (0, 0, 0, 21),
    ],
    '360x375': [
      (0, 0, 2, 2),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 4),
    ],
    '360x375 bar': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 4),
    ],
    '360x375 nav': [
      (0, 0, 2, 3),
      (0, 0, 2, 3),
      (0, 0, 2, 24),
      (0, 0, 2, 24),
      (0, 0, 2, 4),
    ],
    '385x360': [
      (0, 0, 0, 34),
      (0, 0, 0, 34),
      (0, 0, 0, 35),
      (0, 0, 0, 35),
      (0, 0, 0, 38),
    ],
    '385x360 bars': [
      (0, 0, 0, 35),
      (0, 0, 0, 35),
      (0, 0, 0, 36),
      (0, 0, 0, 36),
      (0, 0, 0, 39),
    ],
    'part 412x324 nav': [
      (0, 1, 0, 23),
      (0, 1, 0, 23),
      (0, 1, 0, 29),
      (0, 1, 0, 29),
      (0, 2, 0, 31),
    ],
    'part 412x321 bar': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 23),
      (0, 0, 0, 23),
      (0, 2, 0, 29),
    ],
    'part 412x345 nav': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 2, 0, 29),
    ],
    'part 412x342 nav': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 23),
      (0, 0, 0, 23),
      (0, 2, 0, 29),
    ],
    'part 412x318 bar': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 23),
      (0, 0, 0, 23),
      (0, 2, 0, 29),
    ],
    'part 412x357 nav': [
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 21),
      (0, 0, 0, 27),
    ],
    'part 411x268': [
      (0, 2, 0, 29),
      (0, 2, 0, 29),
      (0, 2, 0, 30),
      (0, 2, 0, 30),
      (0, 2, 0, 38),
    ],
    'part 411x268 bar': [
      (0, 2, 0, 30),
      (0, 2, 0, 35),
      (0, 2, 0, 35),
      (0, 2, 0, 35),
      (0, 2, 0, 44),
    ],
    'part 411x256 nav': [
      (1, 3, 0, 48),
      (1, 3, 0, 64),
      (1, 3, 0, 64),
      (1, 3, 0, 64),
      (2, 3, 0, 67),
    ],
    'part 411x300 bar': [
      (0, 1, 0, 23),
      (0, 1, 0, 23),
      (0, 1, 0, 29),
      (0, 1, 0, 29),
      (0, 2, 0, 31),
    ],
    'part 411x321 nav': [
      (0, 1, 0, 23),
      (0, 1, 0, 23),
      (0, 1, 0, 29),
      (0, 1, 0, 29),
      (0, 2, 0, 31),
    ],
    'part 360x293 nav': [
      (2, 3, 0, 60),
      (2, 3, 0, 66),
      (2, 3, 0, 66),
      (2, 3, 0, 66),
      (2, 4, 0, 77),
    ],
    'side 337x412 bars': [
      (0, 0, 2, 4),
      (0, 0, 2, 4),
      (0, 0, 3, 4),
      (0, 0, 3, 4),
      (2, 0, 2, 6),
    ],
    'third 384x293 bar': [
      (0, 2, 0, 40),
      (0, 2, 0, 44),
      (0, 2, 0, 44),
      (0, 2, 0, 44),
      (0, 2, 0, 46),
    ],
  };
  group('VLN-17 the smallest windows: every name whole and reading as 17 '
      'or more and clear of the board and the controls, except where the '
      'board cannot be played or the window is a third of the screen, and, '
      'on its side, where the board is at four tenths with the gaps closed '
      '(only the two Hokusai names, whole, 14 to 16)', () {
    for (final device in <Device>[
      const Device('320x533', Size(320, 533)),
      const Device('320x568 bars', Size(320, 568), top: 24, bottom: 48),
      const Device('320x569 bars', Size(320, 569), top: 24, bottom: 48),
      const Device('533x320 bars', Size(533, 320), top: 24, left: 48),
      const Device('568x320 bars', Size(568, 320), top: 24, left: 48),
      // The A23 itself, and split in two: upright (top
      // half, with and without its status bar; the lower
      // half over the navigation bar, at the heights its
      // split may have, which no one has measured on the
      // phone yet) and on its side.
      a23Portrait,
      _a23Bars,
      a23Landscape,
      const Device('A23 split 384x428', Size(384, 428)),
      const Device('A23 split 384x428 bar', Size(384, 428), top: 27),
      const Device('A23 split 384x428 nav', Size(384, 428), bottom: 48),
      const Device('A23 split 384x423 nav', Size(384, 423), bottom: 48),
      const Device('A23 split 384x411 nav', Size(384, 411), bottom: 48),
      const Device('A23 split 384x402 nav', Size(384, 402), bottom: 48),
      const Device('A23 split 384x412', Size(384, 412)),
      const Device('A23 split 384x412 bar', Size(384, 412), top: 27),
      const Device(
        'A23 split 424x384 bars',
        Size(424, 384),
        top: 24,
        bottom: 16,
      ),
      const Device('A23 split 400x384 bar', Size(400, 384), top: 24),
      const Device('A23 split 392x360', Size(392, 360)),
      // Other phones split in two, upright and on their
      // side.
      const Device('split 390x422 bar', Size(390, 422), top: 24),
      const Device('split 390x422 nav', Size(390, 422), bottom: 34),
      const Device('split 393x426 bar', Size(393, 426), top: 24),
      const Device('split 393x426 nav', Size(393, 426), bottom: 24),
      const Device('split 393x426 nav48', Size(393, 426), bottom: 48),
      const Device('split 412x457 bar', Size(412, 457), top: 24),
      const Device('split 412x457 nav', Size(412, 457), bottom: 48),
      const Device('split 457x412 bars', Size(457, 412), top: 24, bottom: 16),
      const Device('split 433x412 bar', Size(433, 412), top: 24),
      const Device('split 426x393 bars', Size(426, 393), top: 24, bottom: 16),
      // Windows whose board cannot be played: 360 x 800
      // and 360 x 780 split in two, and smaller ones.
      const Device('split 360x400 bar', Size(360, 400), top: 24),
      const Device('split 360x400 nav', Size(360, 400), bottom: 48),
      const Device('split 360x390 bar', Size(360, 390), top: 24),
      const Device('split 360x390 nav', Size(360, 390), bottom: 48),
      const Device('360x380 nav', Size(360, 380), bottom: 48),
      const Device('384x400 nav', Size(384, 400), bottom: 48),
      const Device('split 400x360 bars', Size(400, 360), top: 24, bottom: 16),
      const Device('split 376x360 bar', Size(376, 360), top: 24),
      const Device('384x380 bar', Size(384, 380), top: 27),
      // Round 18 (review of 996fe3b, PR205F-04): a third
      // of an upright phone (412 x 915 and its kin), and
      // windows on their side whose board is just over
      // the line; under it, 360 x 375 and 385 x 360.
      const Device('third 412x313 bar', Size(412, 313), top: 24),
      const Device('third 411x312 bar', Size(411.43, 312), top: 24),
      const Device('third 428x317 bars', Size(428, 317), top: 24, bottom: 16),
      const Device('415x360 bars', Size(415, 360), top: 24, bottom: 16),
      const Device('420x360 bars', Size(420, 360), top: 24, bottom: 16),
      const Device('425x360 bar', Size(425, 360), top: 24),
      const Device('360x375', Size(360, 375)),
      const Device('360x375 bar', Size(360, 375), top: 24),
      const Device('360x375 nav', Size(360, 375), bottom: 48),
      const Device('385x360', Size(385, 360)),
      const Device('385x360 bars', Size(385, 360), top: 24, bottom: 16),
      // The rest of a screen split in thirds: two thirds
      // of 412 x 915 and of the A23 (384 x 856), above
      // or below; and a third of the A23.
      const Device('two-thirds 412x598 bar', Size(412, 598), top: 24),
      const Device('two-thirds 412x598 nav48', Size(412, 598), bottom: 48),
      const Device('two-thirds 384x559 bar', Size(384, 559), top: 27),
      const Device('two-thirds 384x559 nav', Size(384, 559), bottom: 48),
      const Device('third 384x293 bar', Size(384, 293), top: 27),
      // Round 19 (review of 83ae8f4, PR205G-01): parts of
      // an upright phone between a third and 44%, by the
      // whole screen, under its status bar or over its
      // navigation bar; on a tall phone (412 x 915) and a
      // low one (411 x 731), whose boards are just over
      // the line; 360 x 800, whose board is under it; and
      // a part of 915 x 412 on its side, upright.
      const Device('part 412x324 nav', Size(412, 324), bottom: 48),
      const Device('part 412x321 bar', Size(412, 321), top: 24),
      const Device('part 412x345 nav', Size(412, 345), bottom: 48),
      // Just under the line, beside the two just over it.
      const Device('part 412x342 nav', Size(412, 342), bottom: 48),
      const Device('part 412x318 bar', Size(412, 318), top: 24),
      const Device('part 412x357 nav', Size(412, 357), bottom: 48),
      const Device('part 411x268', Size(411, 268)),
      const Device('part 411x268 bar', Size(411, 268), top: 24),
      const Device('part 411x256 nav', Size(411, 256), bottom: 48),
      const Device('part 411x300 bar', Size(411, 300), top: 24),
      const Device('part 411x321 nav', Size(411, 321), bottom: 48),
      const Device('part 360x293 nav', Size(360, 293), bottom: 48),
      const Device('side 337x412 bars', Size(337, 412), top: 24, right: 48),
    ]) {
      for (final (index, (scale, bold)) in variants.indexed) {
        final (cutMost, underMost, labelsMost, themeMost) =
            measured[device.name]?[index] ?? (0, 0, 0, 0);
        final short = cutMost + underMost > 0;
        final split = partOf[device.name];
        final third = split != null && _isThird(device, split.$1, split.$2);
        testWidgets('VLN-17 ${device.name} at text size $scale'
            '${bold ? ', bold text' : ''}: '
            '${short ? '${third ? 'a third of the screen' : 'the board under '
                                'the line, or on its side at four tenths '
                                'with the gaps closed'}: at most $cutMost '
                      'cut, $underMost under 17' : 'every name whole and '
                      'reading as 17 or more'}; no name over the board or the '
            'controls; labels and theme lines no more than measured; the '
            'board at four tenths at least', (tester) async {
          final full = _boardWithoutName(device, scale: scale);
          final spared = _boardWithoutName(device) < unplayable || third;
          if (short) {
            // No way out by counts (verdict 8084920012, point
            // 3): outside a spared window every name is checked
            // below, one by one: whole, and under 17 only for
            // the two Hokusai keys, on its side, with the board
            // at four tenths and the gaps closed.
            expect(
              device.name.startsWith('A23') &&
                  device.name.contains('nav') &&
                  !device.landscape,
              isFalse,
              reason: 'the A23\'s lower half is never spared',
            );
          }
          var cut = 0;
          var under = 0;
          var labelsGone = 0;
          var themeGone = 0;
          // As the layout chooses: by the window, not by
          // its safe area (review of 4032c41, D-01).
          final landscape = device.landscape;
          final key = landscape
              ? _landscapeName
              : const ValueKey<String>('vintage-portrait-name');
          final hokusai = _hokusaiTwo;
          for (final name in _allNames()) {
            await pumpVintage(
              tester,
              device: device,
              asset: _named(name),
              textScale: scale,
              boldText: bold,
            );
            expect(find.byKey(key), findsOneWidget, reason: '$name: shown');
            // Where the line under the name stays, it is the
            // line itself.
            if (landscape &&
                find.textContaining(' PIECES').evaluate().isNotEmpty) {
              expect(find.text('9 PIECES'), findsOneWidget, reason: name);
            }
            if (find
                .textContaining(landscape ? ' PIECES' : 'PIECES')
                .evaluate()
                .isEmpty) {
              themeGone++;
            }
            final paragraph = _paragraph(tester, key);
            final drawn = paragraph.textScaler.scale(
              paragraph.text.style!.fontSize!,
            );
            if (drawn < 17 - 0.05) under++;
            if (!_whole(tester, key)) cut++;
            // On its side never under what reads as 14
            // (issue #2 8064528592, answer 3); upright never
            // under 17, in every window: the floor of 14 is
            // for the screen on its side only (8065008296,
            // Q3; PLAY-1 line 3), and upright a name keeps 17
            // and is cut where the board is 0 (review of
            // 141a5a5, 8080860426).
            expect(
              drawn,
              greaterThanOrEqualTo((landscape ? 14 : 17) - 0.05),
              reason: name,
            );
            final layout = liveLayout(tester);
            expect(
              layout.boardRect.width,
              greaterThanOrEqualTo(full * _floor - 0.5),
              reason: '$name: board',
            );
            // On its side, with the board at its floor for
            // the name, the name reads as 17 at most: it gets
            // smaller first, and does not draw larger into the
            // room the lines under it leave (review of the
            // board's geometry at 4c83326, H-02).
            if (landscape && layout.boardRect.width < full * _floor + 1.5) {
              expect(
                drawn,
                lessThanOrEqualTo(17 + 0.05),
                reason: '$name: over 17 with the board at its floor',
              );
            }
            // Where not spared, every name is whole, and a
            // name reads under 17 only if it is one of the
            // two Hokusai keys, on its side, with the board
            // at four tenths and the gaps around the mat
            // closed up (PR205G-01; issue #2 8075652330,
            // answer 2; 8079404084, points 1 and 2).
            if (!spared) {
              expect(_whole(tester, key), isTrue, reason: '$name: cut');
            }
            if (!spared && drawn < 17 - 0.05) {
              expect(landscape, isTrue, reason: '$name: upright under 17');
              expect(
                hokusai.contains(name),
                isTrue,
                reason: '$name: under 17, not one of the two Hokusai keys',
              );
              expect(_whole(tester, key), isTrue, reason: '$name: cut');
              expect(
                layout.boardRect.width,
                lessThan(full * _floor + 1.5),
                reason: '$name: under 17 with the board over its floor',
              );
              expect(
                layout.matRect.left - layout.titleRect.right,
                closeTo(VintageLayout.landscapeNameGapTight, 0.01),
                reason: '$name: under 17 with the gaps open',
              );
              expect(
                layout.trayRect.left - layout.matRect.right,
                closeTo(VintageLayout.landscapeNameGapTight, 0.01),
                reason: '$name: under 17 with the gaps open',
              );
            }
            // The name, as drawn, keeps clear of the menu
            // key, the mat, the three controls and the tray
            // (review of 996fe3b, PR205F-06).
            final text = (paragraph.localToGlobal(Offset.zero) & paragraph.size)
                .deflate(0.5);
            final others = <String, Rect>{
              'menu': layout.backRect,
              if (layout.matRect.width > 0) 'mat': layout.matRect,
              'preview': Rect.fromCircle(
                center: layout.previewCenter,
                radius: VintageLayout.controlDiameter / 2,
              ),
              'hint': Rect.fromCircle(
                center: layout.hintCenter,
                radius: VintageLayout.controlDiameter / 2,
              ),
              'badge': Rect.fromCircle(
                center: layout.badgeCenter,
                radius: VintageLayout.badgeDiameter / 2,
              ),
              'tray': layout.trayRect,
            };
            for (final MapEntry(key: what, value: rect) in others.entries) {
              expect(
                rect.overlaps(text),
                isFalse,
                reason: '$name: the name over the $what',
              );
            }
            if (find.text('Preview').evaluate().isEmpty) {
              labelsGone++;
              // The layer of keys still fills the window.
              final layers = find.ancestor(
                of: find.byKey(const ValueKey('vintage-layer-preview-label')),
                matching: find.byType(Stack),
              );
              expect(
                tester.getSize(layers.first).height,
                greaterThan(device.size.height / 2),
                reason: '$name: the screen drawn',
              );
              // Upright, the badge keeps clear of the tray
              // (review of 586b21e, PR205E-11).
              if (!landscape) {
                expect(
                  layout.trayRect.top -
                      (layout.badgeCenter.dy + VintageLayout.badgeDiameter / 2),
                  greaterThanOrEqualTo(
                    VintageLayout.portraitBadgeTrayGap - 0.01,
                  ),
                  reason: '$name: badge and tray',
                );
              }
            }
            expect(tester.takeException(), isNull, reason: name);
            await leaveScreen(tester);
          }
          expect(cut, lessThanOrEqualTo(cutMost), reason: 'names cut');
          expect(under, lessThanOrEqualTo(underMost), reason: 'under 17');
          expect(labelsGone, lessThanOrEqualTo(labelsMost), reason: 'labels');
          expect(themeGone, lessThanOrEqualTo(themeMost), reason: 'themes');
        });
      }
    }

    // On the A23 itself, either way up, the theme line
    // always stays: the last resort is for the smallest
    // windows only.
    for (final device in <Device>[a23Portrait, _a23Bars, a23Landscape]) {
      for (final scale in const <double>[0.85, 1, 1.35]) {
        testWidgets('VLN-17 ${device.name} at text size $scale: every name '
            'keeps its theme line and the labels under Preview and Hint', (
          tester,
        ) async {
          final landscape = device.size.width > device.size.height;
          for (final name in _allNames()) {
            await pumpVintage(
              tester,
              device: device,
              asset: _named(name),
              textScale: scale,
            );
            // The line itself, word for word: on its side
            // "9 PIECES" under the theme, upright "LANDMARKS ·
            // 9 PIECES" (a local list once stood in for the
            // number there).
            expect(
              landscape
                  ? find.text('9 PIECES')
                  : find.text('LANDMARKS \u00B7 9 PIECES'),
              findsOneWidget,
              reason: name,
            );
            // And the labels under Preview and Hint.
            expect(find.text('Preview'), findsOneWidget, reason: name);
            expect(find.text('Hint'), findsOneWidget, reason: name);
            await leaveScreen(tester);
          }
        });
      }
    }
  });

  // Where the labels under Preview and Hint make way for
  // the name, the two keys keep their names for a screen
  // reader (review of 4032c41, D-01). Round 20: at 384 x
  // 428 over the bar the tray's pieces now give way
  // first (chat, 26 Dec 2026), so the labels stay there;
  // the A23's lower half at its least height, 384 x 402
  // over the bar, still loses them.
  testWidgets('VLN-17 the A23\'s lower half, the longest name: no labels '
      'under Preview and Hint, the name whole; the keys still read "Preview" '
      'and "Hint, 3 left"', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpVintage(
      tester,
      device: const Device('A23 split 384x402 nav', Size(384, 402), bottom: 48),
      asset: _named(_longest),
    );
    const key = ValueKey<String>('vintage-portrait-name');
    expect(_whole(tester, key), isTrue);
    expect(find.text('Preview'), findsNothing);
    expect(find.text('Hint'), findsNothing);
    expect(find.bySemanticsLabel('Preview'), findsOneWidget);
    expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    expect(liveLayout(tester).labelHeight, 0);
    // The screen is still all there: the layer that holds
    // the keys fills the window (a label left out as a
    // bare box once shrank it to nothing, so nothing was
    // drawn and no touch landed), and the menu key opens
    // its box.
    final layers = find.ancestor(
      of: find.byKey(const ValueKey('vintage-layer-preview-label')),
      matching: find.byType(Stack),
    );
    expect(tester.getSize(layers.first).height, greaterThan(300));
    await tester.tap(find.bySemanticsLabel('Menu'));
    await frames(tester, 40);
    expect(find.text('Back to Home'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  // Upright on a tablet the story grows with the
  // panel's width, from 17 to 21, and the name keeps
  // its proportion (21 and 18 over 17): at each step,
  // a dp short of it and at it (the Duet room's table,
  // 25 Dec 2026).
  group('VLN-18 upright on a tablet, the story at each step', () {
    for (final (width, story, short, long)
        in <(double, double, double, double)>[
          (676, 17, 21, 18),
          (677, 18, 22, 19),
          (712, 18, 22, 19),
          (713, 19, 23, 20),
          (748, 19, 23, 20),
          (749, 20, 25, 21),
          (784, 20, 25, 21),
          (785, 21, 26, 22),
        ]) {
      for (final (title, want) in <(String, double)>[
        ('Niagara', short),
        (_longest, long),
      ]) {
        testWidgets('VLN-18 ${width.toInt()}x1024, '
            '${title == 'Niagara' ? 'a short' : 'the longest'} name: the '
            'story at $story, the name at $want', (tester) async {
          await pumpVintage(
            tester,
            device: Device('${width.toInt()}x1024', Size(width, 1024)),
            asset: _named(title),
            save: almostSolved(3),
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(testAsset.textEn),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.text.style!.fontSize, story);
          expect(_fontSize(tester, _storyTitle), want);
          expect(_whole(tester, _storyTitle), isTrue);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  // The review of 5262fa3 (PR205C-03; issue #2
  // 8052005632, item 4, the user's answer in the main
  // chat, 25 Dec 2026, 12:19 PM): in the story
  // panel the name followed the system text size only
  // up to 1.35, the story all the way, so at 2.0 every
  // name was drawn at the story's size. Now it follows
  // all the way, and gets smaller only where a word
  // would be broken, never under the story.
  group('VLN-19 the story panel\'s name at the largest text size', () {
    final letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

    /// Lines of the name broken inside a word.
    int brokenWords(WidgetTester tester) {
      final paragraph = _paragraph(tester, _storyTitle);
      final text = paragraph.text.toPlainText();
      final painter = TextPainter(
        text: paragraph.text,
        textDirection: TextDirection.ltr,
        textScaler: paragraph.textScaler,
      )..layout(maxWidth: paragraph.constraints.maxWidth);
      var broken = 0;
      var at = 0;
      while (at < text.length) {
        final end = painter.getLineBoundary(TextPosition(offset: at)).end;
        if (end <= at) break;
        if (end < text.length &&
            letter.hasMatch(text[end - 1]) &&
            letter.hasMatch(text[end])) {
          broken++;
        }
        at = end;
        while (at < text.length && text[at] == ' ') {
          at++;
        }
      }
      painter.dispose();
      return broken;
    }

    for (final device in <Device>[a23Portrait, a23Landscape]) {
      testWidgets('VLN-19 ${device.name} at text size 2: a short name drawn '
          'at twice 21, not at the story\'s size', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          asset: _named('Niagara'),
          save: almostSolved(3),
          textScale: 2,
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        final paragraph = _paragraph(tester, _storyTitle);
        expect(paragraph.text.style!.fontSize, 21);
        expect(paragraph.textScaler.scale(21), closeTo(42, 0.01));
        _expectNotUnderStory(tester, 'Niagara');
        expect(tester.takeException(), isNull);
      });

      // At 5262fa3, with every name at the story's size,
      // 10 names upright and 14 on its side had a word
      // broken; the review reckoned 15 and 19 with the
      // limit simply lifted.
      final most = device == a23Portrait ? 10 : 14;
      testWidgets('VLN-19 ${device.name} at text size 2: every name at 18 '
          'or more as the text size draws it, smaller only for a word that '
          'would be broken, never under the story; at most $most names with '
          'a word broken', (tester) async {
        var broken = 0;
        for (final name in _allNames()) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            save: almostSolved(3),
            textScale: 2,
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          _expectStoryNameSize(tester, name);
          expect(_whole(tester, _storyTitle), isTrue, reason: name);
          if (brokenWords(tester) > 0) broken++;
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
        expect(broken, lessThanOrEqualTo(most));
      });
    }
  });

  // The review of 4032c41 (D-02) found the story panel's
  // name drawn at 16 to 17 on small screens on their
  // side. The user kept it (issue #2 8055136060, answer
  // 1: under 18 only where a word would break, never
  // under the story text, at every text size; the
  // user's answer in the main chat, 25 Dec 2026, 2:42
  // PM): here every name is held to that, one by one.
  group('VLN-20 the story panel on small screens on their side, every text '
      'size: under 18 only for a word that would break', () {
    // As measured at 586b21e, names under 18 at the
    // three text sizes.
    const underMost = <String, List<int>>{
      '568x320': [15, 40, 97],
      '533x320 bars': [40, 88, 120],
      '640x360': [0, 19, 71],
    };
    for (final device in <Device>[
      const Device('568x320', Size(568, 320)),
      const Device('533x320 bars', Size(533, 320), top: 24, left: 48),
      const Device('640x360', Size(640, 360)),
    ]) {
      for (final (index, scale) in const <double>[1, 1.35, 2].indexed) {
        final most = underMost[device.name]![index];
        testWidgets('VLN-20 ${device.name} at text size $scale: a name under '
            '18 only where a word of it is too wide at 18, then as large as '
            'its words allow, never under the story; every name whole', (
          tester,
        ) async {
          var under = 0;
          for (final name in _allNames()) {
            await pumpVintage(
              tester,
              device: device,
              asset: _named(name),
              save: almostSolved(3),
              textScale: scale,
            );
            await placeFirstHome(tester);
            await settleFinish(tester);
            _expectStoryNameSize(tester, name);
            expect(_whole(tester, _storyTitle), isTrue, reason: name);
            final size = _fontSize(tester, _storyTitle);
            if (size < 18) {
              under++;
              // Smaller only as far as its words ask: at the
              // next whole size up a word would not fit (the
              // story's size, where it stops, included).
              expect(
                _storyWordsFitAt(tester, name, size.floorToDouble() + 1),
                isFalse,
                reason: '$name: at $size, no smaller than its words ask',
              );
            }
            expect(tester.takeException(), isNull, reason: name);
            await leaveScreen(tester);
          }
          // Not more than measured at 586b21e (doc 17.12):
          // the rule above decides each name; this holds
          // the count against a rule that quietly lets
          // more go.
          expect(under, lessThanOrEqualTo(most), reason: 'names under 18');
        });
      }
    }
  });

  // A system text size below 1 still shows every name at
  // 17 or more as seen (the user's answer in the main
  // chat, 25 Dec 2026, 5:40 PM; issue #2 8058922266,
  // answer 4; review of 586b21e, PR205E-05: at 0.85 a
  // name read 14.45).
  group('VLN-21 system text below 1: every name reads as 17 or more', () {
    for (final device in <Device>[
      mockPortrait,
      mockLandscape,
      barsPortrait,
      barsLandscape,
      tabletPortrait,
      tabletLandscape,
    ]) {
      for (final scale in const <double>[0.85, 0.9]) {
        testWidgets('VLN-21 ${device.name} at text size $scale: every name '
            'whole, as 17 or more', (tester) async {
          final key = device.landscape
              ? _landscapeName
              : const ValueKey<String>('vintage-portrait-name');
          for (final name in _allNames()) {
            await pumpVintage(
              tester,
              device: device,
              asset: _named(name),
              textScale: scale,
            );
            final paragraph = _paragraph(tester, key);
            final drawn = paragraph.textScaler.scale(
              paragraph.text.style!.fontSize!,
            );
            expect(drawn, greaterThanOrEqualTo(17 - 0.05), reason: name);
            expect(_whole(tester, key), isTrue, reason: name);
            await leaveScreen(tester);
          }
        });
      }
    }
  });

  // Round 18 (review of 996fe3b, PR205F-04): on its side,
  // with the board at its floor and a long name still
  // short of room at 17 without the lines under it, the
  // gaps on each side of the mat close up from 13 to 6
  // and the name's column runs from 4 under the menu key
  // to the bottom of the safe area. The board keeps its
  // size.
  group('VLN-22 on its side, a long name gets the room around the mat '
      'before it gets smaller', () {
    const device = Device('415x360 bars', Size(415, 360), top: 24, bottom: 16);
    testWidgets('VLN-22 ${device.name}: the longest name, whole at 17, the '
        'gaps closed up to 6', (tester) async {
      await pumpVintage(tester, device: device, asset: _named(_longest));
      final layout = liveLayout(tester);
      final paragraph = _paragraph(tester, _landscapeName);
      expect(
        paragraph.textScaler.scale(paragraph.text.style!.fontSize!),
        greaterThanOrEqualTo(17 - 0.05),
      );
      expect(_whole(tester, _landscapeName), isTrue);
      expect(
        layout.matRect.left - layout.titleRect.right,
        closeTo(VintageLayout.landscapeNameGapTight, 0.01),
      );
      expect(
        layout.trayRect.left - layout.matRect.right,
        closeTo(VintageLayout.landscapeNameGapTight, 0.01),
      );
      expect(layout.titleRect.top, closeTo(layout.backRect.bottom + 4, 0.01));
      expect(layout.titleRect.bottom, closeTo(layout.safeRect.bottom, 0.01));
      expect(
        layout.boardRect.width,
        greaterThanOrEqualTo(_boardWithoutName(device) * _floor - 0.5),
      );
      expect(tester.takeException(), isNull);
    });
    for (final (device, name) in <(Device, String)>[
      (device, 'Niagara'),
      (a23Landscape, _longest),
      (_narrow, _longest),
    ]) {
      testWidgets('VLN-22 ${device.name}, $name: the gaps stay 13', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, asset: _named(name));
        final layout = liveLayout(tester);
        expect(layout.matRect.left - layout.titleRect.right, closeTo(13, 0.01));
        expect(layout.trayRect.left - layout.matRect.right, closeTo(13, 0.01));
        expect(
          layout.titleRect.top,
          closeTo(layout.backRect.bottom + 12, 0.01),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  // On its side the very last size of a name short of
  // room reads as 14 at every text size (issue #2
  // 8064528592, answer 3: the user's answer in the main
  // chat, 25 Dec 2026, 10:00 PM). It was 12 at the size
  // itself: drawn at 10.2 at 0.85, and at 16.2 at 1.35
  // and more, where a name was then cut. Of the windows
  // of VLN-17, names of the game reach it in third
  // 384x293 bar and part 411x268 bar, in bold, and in
  // part 411x256 nav and part 360x293 nav at every text
  // size; a name made up to be too long stands in here,
  // so that the floor shows at every text size in one
  // window.
  group('VLN-23 on its side, the last size reads as 14 at every text size', () {
    final tooLong = List<String>.filled(6, _longest).join(' ');
    const device = Device('third 412x313 bar', Size(412, 313), top: 24);
    for (final scale in const <double>[0.85, 1, 1.35, 2]) {
      testWidgets('VLN-23 ${device.name} at text size $scale: a name far too '
          'long reads as 14', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          asset: _named(tooLong),
          textScale: scale,
        );
        final paragraph = _paragraph(tester, _landscapeName);
        expect(
          paragraph.textScaler.scale(paragraph.text.style!.fontSize!),
          closeTo(14, 0.05),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  // With no board left there is no empty mat either, also
  // for a short name: an empty mat of 12 stood over the
  // row of the count badge (review of 996fe3b, noted at
  // 360 x 380 over a 48 bar). In a window too short even
  // for the top bar, the controls and the tray, the name
  // ends where the controls begin (360 x 375 over a 48
  // bar, at a large text size).
  group('VLN-24 with no board, no empty mat, and the name above the '
      'controls', () {
    for (final (device, scale) in <(Device, double)>[
      (const Device('360x380 nav', Size(360, 380), bottom: 48), 1),
      (const Device('360x380 nav', Size(360, 380), bottom: 48), 1.35),
      (const Device('360x375 nav', Size(360, 375), bottom: 48), 1.35),
    ]) {
      testWidgets('VLN-24 ${device.name} at text size $scale', (tester) async {
        for (final name in <String>['Niagara', _pantheon, _oxbow]) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            textScale: scale,
          );
          final layout = liveLayout(tester);
          expect(layout.boardRect.width, 0, reason: name);
          expect(layout.matRect.width, 0, reason: name);
          final controlsTop =
              layout.badgeCenter.dy - VintageLayout.badgeDiameter / 2;
          expect(
            layout.titleRect.bottom,
            lessThanOrEqualTo(controlsTop + 0.01),
            reason: name,
          );
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  // On its side too, a board of 0 leaves no empty mat
  // (issue #2 8079232870, Q4; the user's answer is
  // 8079404084, answer 4): before round 20 a mat of
  // 1 to 12 stood there with no board in it. That
  // happens only where the width inside the margins is
  // 311 or less: windows 328 to 339 wide had the empty
  // mat, or 362 to 373 with a 48 bar at their side.
  group('VLN-26 on its side with no board, no empty mat', () {
    test('VLN-26 the layout: no board, no mat, at every width', () {
      for (final (left, right) in <(double, double)>[
        (0, 0),
        (48, 0),
        (0, 48),
      ]) {
        for (var width = 300.0; width <= 400; width++) {
          for (final height in <double>[120, 200, 290]) {
            final layout = vintageLayoutFor(
              size: Size(width, height),
              gridSize: 3,
              insetLeft: left,
              insetTop: 24,
              insetRight: right,
            );
            final where = '${width}x$height left $left right $right';
            if (layout.boardRect.width <= 0) {
              expect(layout.matRect.width, 0, reason: where);
              expect(layout.matRect.height, 0, reason: where);
              expect(layout.boardRect.width, 0, reason: where);
              expect(layout.doneMatRect.width, 0, reason: where);
            } else {
              expect(
                layout.matRect.width,
                closeTo(
                  layout.boardRect.width + 2 * VintageLayout.matPadding,
                  0.01,
                ),
                reason: where,
              );
            }
          }
        }
      }
      // The last window with no board, and the first with
      // one.
      final last = vintageLayoutFor(size: const Size(339, 200), gridSize: 3);
      final first = vintageLayoutFor(size: const Size(340, 200), gridSize: 3);
      expect(last.boardRect.width, 0);
      expect(first.boardRect.width, greaterThan(0));
    });

    for (final device in <Device>[
      const Device('side 339x200', Size(339, 200)),
      const Device('side 330x200 bar', Size(330, 200), top: 24),
      const Device('side 373x240 bars', Size(373, 240), top: 24, left: 48),
    ]) {
      testWidgets('VLN-26 ${device.name}: no board, no mat, the name shown, '
          'nothing over the tray', (tester) async {
        for (final name in <String>['Niagara', _pantheon, _oxbow]) {
          await pumpVintage(tester, device: device, asset: _named(name));
          final layout = liveLayout(tester);
          expect(layout.boardRect.width, 0, reason: name);
          expect(layout.matRect.width, 0, reason: name);
          expect(layout.doneMatRect.width, 0, reason: name);
          expect(find.byKey(_landscapeName), findsOneWidget, reason: name);
          final paragraph = _paragraph(tester, _landscapeName);
          final text = (paragraph.localToGlobal(Offset.zero) & paragraph.size)
              .deflate(0.5);
          expect(text.overlaps(layout.trayRect), isFalse, reason: name);
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
      });
    }
  });

  // On its side the board never gets smaller as the window
  // gets wider, with the names of the game too: the board
  // takes all the room there is (issue #2 8080860426,
  // point 1). A long name takes its room from the board,
  // down to the board's floor, and then the lines under it
  // go; the board does not take their room back, or it
  // would shrink where the window grows enough for the
  // lines to come back (review of the board's geometry at
  // 4c83326, H-02). VLS-03 holds this for every shape of
  // board without a name.
  group('VLN-27 on its side, with the names of the game, no board '
      'gets smaller as the window gets wider', () {
    for (final device in <Device>[
      const Device('360 high', Size(361, 360)),
      const Device('320 high, bars', Size(321, 320), top: 24, left: 48),
      const Device('412 high, bars', Size(413, 412), top: 24, right: 48),
    ]) {
      for (final scale in <double>[1, 1.35]) {
        testWidgets('VLN-27 ${device.name}, text size $scale: the four '
            'longest names and a short one, every 3 dp from 361 to 1000 '
            'wide', (tester) async {
          final names = [..._allNames()]
            ..sort((a, b) => b.length.compareTo(a.length));
          for (final name in <String>[...names.take(4), 'Niagara']) {
            var before = 0.0;
            for (var w = device.size.height + 1; w <= 1000; w += 3) {
              await pumpVintage(
                tester,
                device: Device(
                  device.name,
                  Size(w, device.size.height),
                  top: device.top,
                  left: device.left,
                  right: device.right,
                ),
                asset: _named(name),
                textScale: scale,
              );
              final board = liveLayout(tester).boardRect.width;
              expect(
                board,
                greaterThanOrEqualTo(before - 0.01),
                reason: '$name: $w wide',
              );
              before = board;
              await leaveScreen(tester);
            }
          }
        });
      }
    }
  });

  // Where the line of a third falls, pinned by windows on
  // either side of it: 35% of the screen at most, by
  // area, the bars of both left out (issue #2 8065008296,
  // Q2; 8075652330, answer 1). Two windows just under it
  // count as thirds and two just over it do not, so that
  // moving [_thirdMost] either way, or counting the bars
  // again, fails here (review of 4c83326, M-12).
  group('VLN-25 the line of a third, and the two Hokusai names', () {
    const phone = Size(412, 915);
    const phoneBars = EdgeInsets.only(top: 24, bottom: 48);
    test('VLN-25 35% at most, the bars left out', () {
      expect(_thirdMost, 0.35);
      for (final (device, under) in <(Device, bool)>[
        (const Device('part 412x342 nav', Size(412, 342), bottom: 48), true),
        (const Device('part 412x318 bar', Size(412, 318), top: 24), true),
        (const Device('part 412x345 nav', Size(412, 345), bottom: 48), false),
        (const Device('part 412x321 bar', Size(412, 321), top: 24), false),
      ]) {
        final share = _shareOf(device, phone, phoneBars);
        expect(
          share,
          under ? inInclusiveRange(0.345, 0.35) : inExclusiveRange(0.35, 0.355),
          reason: device.name,
        );
        expect(_isThird(device, phone, phoneBars), under, reason: device.name);
      }
    });

    // In a window over a third on its side, whose board
    // is at four tenths with the gaps closed, only the two
    // Hokusai names read under 17: both of them, whole,
    // 14 to 16; every other name reads as 17 or more
    // (8075652330, answer 2).
    testWidgets('VLN-25 part 411x268 bar: only the two Hokusai names read '
        'under 17, whole, 14 to 16', (tester) async {
      const device = Device('part 411x268 bar', Size(411, 268), top: 24);
      expect(_isThird(device, const Size(411, 731), phoneBars), isFalse);
      final full = _boardWithoutName(device);
      final under = <String>{};
      for (final name in _allNames()) {
        await pumpVintage(tester, device: device, asset: _named(name));
        final paragraph = _paragraph(tester, _landscapeName);
        final drawn = paragraph.textScaler.scale(
          paragraph.text.style!.fontSize!,
        );
        expect(_whole(tester, _landscapeName), isTrue, reason: '$name: cut');
        if (drawn < 17 - 0.05) {
          under.add(name);
          expect(drawn, greaterThanOrEqualTo(14 - 0.05), reason: name);
          final layout = liveLayout(tester);
          expect(
            layout.boardRect.width,
            lessThan(full * _floor + 1.5),
            reason: '$name: board over its floor',
          );
        }
        expect(tester.takeException(), isNull, reason: name);
        await leaveScreen(tester);
      }
      expect(under, _hokusaiTwo);
    });
  });
}
