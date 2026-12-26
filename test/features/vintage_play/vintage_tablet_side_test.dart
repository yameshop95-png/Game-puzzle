// VTS — the finished story on a large tablet on its
// side (round 13 of PR #205). The chat, 24 Dec 2026,
// 10:40 PM, answering the question of the story's size
// there: "21 cho tablet lớn". So on a large tablet on
// its side the story is 21, not 16, and the name grows
// with it to 26 (short) and 22 (long), never smaller
// than the story; the 600 by 960 tablet and the phones
// keep 16. At 21 the centred panel was too short for a
// story and its three buttons, so on a large tablet on
// its side the panel runs the whole safe height; its
// width, and so the painting beside it, stay as they
// were. Chat words, not a §0 of Paul's.
//
// Round 20 (issue #2 8080221222, change 3): on a
// tablet on its side the finished painting is as large
// as the board was in play, and the story takes the
// rest, still at 21. On a large tablet the story is then
// 360 to 627 wide, by the shape of each painting's board
// (360 to 451 for a square one), so a long story scrolls:
// after Skip, at 1280 x 800, 73 of the 125 with the bars
// and 90 without, and at 1024 x 768 all 125 (round 21;
// round 20 counted 54 and 81, as if every board were
// square). With a square board a line holds 29 to 48
// letters (it was 45 to 70). After
// Skip, as on a phone, the time line and the three
// buttons are in view at once, the story at its end;
// before it, the fade and the copper chevron say there
// is more. Asked, the user kept the painting large
// there (chat, 26 Dec 2026; chat words, not §0).
//
// These tests load the game's own fonts (Fraunces for
// the name, Atkinson Hyperlegible for the story), so
// lines and heights are the ones drawn on a device, and
// check every story in the game.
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
import 'package:game_puzzle/features/vintage_play/vintage_story_panel.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';

import 'vintage_test_harness.dart';

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File(file).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  }
  await loader.load();
}

/// Every painting in the game: its name, its creator
/// and year, its story.
List<(String, String, String)> _paintings() {
  final entries =
      (jsonDecode(File('content/manifest.json').readAsStringSync()) as List)
          .cast<Map<String, dynamic>>();
  return <(String, String, String)>[
    for (final entry in entries)
      (
        entry['title'] as String,
        '${(entry['creator'] as Map)['name'] ?? ''} \u00B7 '
            '${entry['creation_year'] ?? ''}',
        (entry['text'] as Map)['en'] as String,
      ),
  ];
}

const ValueKey<String> _scroll = ValueKey<String>('vintage-story-scroll');
const ValueKey<String> _title = ValueKey<String>('vintage-story-title');
final Finder _timeLine = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == '_TimePlayedLine',
);

/// The panel alone, where the layout puts it on
/// [device], already past Skip.
Future<void> _pumpPanel(
  WidgetTester tester,
  Device device, {
  required String title,
  required String credit,
  required String story,
  double textScale = 1,
  bool dark = false,
  bool revealAtOnce = true,
}) async {
  final layout = layoutFor(device, 4, wholeAspect: 1);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Stack(
          children: <Widget>[
            Positioned.fromRect(
              rect: layout.storyRect,
              child: VintageStoryPanel(
                key: ValueKey<String>(title),
                palette: VintagePalette.of(isDark: dark),
                kicker: '16 pieces \u00B7 finished',
                title: title,
                credit: credit,
                story: story,
                timePlayed: '12 min 40 s',
                portrait: !layout.landscape,
                revealAtOnce: revealAtOnce,
                largeTablet: layout.largeTablet,
                onNextPainting: () {},
                onBackToThemes: () {},
                onPlayAgain: () {},
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(_scroll),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

/// Letters on the first line of [text], as drawn.
int _firstLine(WidgetTester tester, String text) {
  final paragraph = _paragraph(tester, text);
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: TextDirection.ltr,
    textScaler: paragraph.textScaler,
  )..layout(maxWidth: paragraph.constraints.maxWidth);
  final end = painter.getLineBoundary(const TextPosition(offset: 0)).end;
  painter.dispose();
  return end;
}

double _drawn(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final size =
      paragraph.text.style?.fontSize ??
      (paragraph.text as TextSpan).children!.first.style!.fontSize!;
  return paragraph.textScaler.scale(size);
}

void main() {
  setUpAll(() async {
    await _loadFamily('Fraunces', <String>[
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', <String>[
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });

  final paintings = _paintings();
  final longestName = paintings
      .reduce((a, b) => a.$1.length >= b.$1.length ? a : b)
      .$1;

  group('VTS-01 a large tablet on its side: the story at 21, its three '
      'buttons in view after Skip', () {
    for (final device in const <Device>[
      Device('1280x800 bars', Size(1280, 800), top: 24, bottom: 48),
      Device('1280x800', Size(1280, 800)),
      Device('1366x1024 bars', Size(1366, 1024), top: 24, bottom: 48),
    ]) {
      testWidgets('VTS-01 ${device.name}: every one of the '
          '${paintings.length} stories, after Skip, at 21 with its name '
          '(26, or 22 at least when long, never under the story); the time '
          'line and the three buttons in view at once; 28 to 70 letters a '
          'line', (tester) async {
        useDevice(tester, device);
        final layout = layoutFor(device, 4, wholeAspect: 1);
        expect(layout.largeTablet, isTrue);
        for (final (title, credit, story) in paintings) {
          await _pumpPanel(
            tester,
            device,
            title: title,
            credit: credit,
            story: story,
            revealAtOnce: false,
          );
          // Skip, as a player who does not want to read:
          // the story jumps to its end above the time
          // line and the buttons, in the next frame.
          await tester.tap(find.text('Skip \u203A'));
          await tester.pump();
          await tester.pump();
          final position = _position(tester);
          expect(
            position.pixels,
            closeTo(position.maxScrollExtent, 0.5),
            reason: '$title: at its end after Skip',
          );
          expect(
            _paragraph(tester, story).text.style!.fontSize,
            21,
            reason: title,
          );
          final titleSize = tester.widget<Text>(find.byKey(_title)).style!;
          expect(titleSize.fontSize, inInclusiveRange(22, 26), reason: title);
          expect(
            _drawn(tester, find.byKey(_title)),
            greaterThanOrEqualTo(21),
            reason: '$title: never under the story',
          );
          // A long story scrolls; the time line and the
          // buttons stay in view under it.
          final read = tester.getRect(find.byKey(_scroll));
          expect(
            tester.getRect(_timeLine).bottom,
            lessThanOrEqualTo(read.bottom),
            reason: title,
          );
          for (final label in <String>[
            'Next painting',
            'Back to themes',
            'Play again',
          ]) {
            final button = tester.getRect(find.text(label));
            expect(button.top, greaterThanOrEqualTo(read.bottom - 0.5));
            expect(button.bottom, lessThanOrEqualTo(layout.storyRect.bottom));
            expect(find.text(label).hitTestable(), findsOneWidget);
          }
          // A line holds 28 letters at least (until round 20
          // the floor was 45): since round 20 the painting
          // keeps its size on a wide tablet on its side (the
          // user's choice, issue #2 8080860426, point 8), so
          // the story can be as narrow as 360, where a line at
          // 21 holds 29 letters or more (verdict 8084920012,
          // point 9). The widths are in the header.
          final letters = _firstLine(tester, story);
          expect(letters, inInclusiveRange(28, 70), reason: title);
          expect(tester.takeException(), isNull, reason: title);
        }
      });
    }

    testWidgets('VTS-01 1280x800, the longest story: before Skip the fade and '
        'the chevron say there is more; Skip brings the time line and the '
        'three buttons into view at once', (tester) async {
      const device = Device('1280x800', Size(1280, 800));
      useDevice(tester, device);
      final layout = layoutFor(device, 4, wholeAspect: 1);
      final (title, credit, story) = paintings.reduce(
        (a, b) => a.$3.length >= b.$3.length ? a : b,
      );
      await _pumpPanel(
        tester,
        device,
        title: title,
        credit: credit,
        story: story,
        revealAtOnce: false,
      );
      expect(_position(tester).maxScrollExtent, greaterThan(0));
      final chevron = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.painter.runtimeType.toString() == '_MoreChevronPainter',
      );
      expect(chevron, findsOneWidget);
      final fade = tester.widget<AnimatedOpacity>(
        find
            .ancestor(of: chevron, matching: find.byType(AnimatedOpacity))
            .first,
      );
      expect(fade.opacity, 1, reason: 'there is more');
      final chevronRect = tester.getRect(chevron);
      expect(
        chevronRect.bottom,
        lessThanOrEqualTo(layout.storyRect.bottom + 0.5),
        reason: 'in the panel',
      );
      await tester.tap(find.text('Skip \u203A'));
      await tester.pump();
      await tester.pump();
      final read = tester.getRect(find.byKey(_scroll));
      expect(tester.getRect(_timeLine).bottom, lessThanOrEqualTo(read.bottom));
      for (final label in <String>[
        'Next painting',
        'Back to themes',
        'Play again',
      ]) {
        expect(
          tester.getRect(find.text(label)).bottom,
          lessThanOrEqualTo(layout.storyRect.bottom),
          reason: label,
        );
        expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
      }
      final position = _position(tester);
      expect(position.pixels, closeTo(position.maxScrollExtent, 0.5));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('VTS-01 1280x800 bars: a short name at 26, the longest at '
        '22, both whole; light and dark alike', (tester) async {
      const device = Device(
        '1280x800 bars',
        Size(1280, 800),
        top: 24,
        bottom: 48,
      );
      useDevice(tester, device);
      for (final dark in const <bool>[false, true]) {
        for (final (title, want) in <(String, double)>[
          ('Niagara', 26),
          (longestName, 22),
        ]) {
          final (_, credit, story) = paintings.firstWhere((p) => p.$1 == title);
          await _pumpPanel(
            tester,
            device,
            title: title,
            credit: credit,
            story: story,
            dark: dark,
          );
          expect(
            tester.widget<Text>(find.byKey(_title)).style!.fontSize,
            want,
            reason: title,
          );
          final paragraph = _paragraph(tester, title);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('VTS-01 1280x800 bars, text size 1.35: the story grows with '
        'it and scrolls; the name and the three buttons stay whole', (
      tester,
    ) async {
      const device = Device(
        '1280x800 bars',
        Size(1280, 800),
        top: 24,
        bottom: 48,
      );
      useDevice(tester, device);
      final layout = layoutFor(device, 4, wholeAspect: 1);
      final (_, credit, story) = paintings.firstWhere(
        (p) => p.$1 == longestName,
      );
      await _pumpPanel(
        tester,
        device,
        title: longestName,
        credit: credit,
        story: story,
        textScale: 1.35,
      );
      expect(_drawn(tester, find.text(story)), closeTo(21 * 1.35, 0.01));
      expect(
        _drawn(tester, find.byKey(_title)),
        greaterThanOrEqualTo(21 * 1.35 - 0.01),
      );
      expect(_position(tester).maxScrollExtent, greaterThan(0));
      for (final label in <String>[
        'Next painting',
        'Back to themes',
        'Play again',
      ]) {
        final button = tester.getRect(find.text(label));
        expect(button.bottom, lessThanOrEqualTo(layout.storyRect.bottom));
        expect(find.text(label).hitTestable(), findsOneWidget);
      }
      _position(tester).jumpTo(_position(tester).maxScrollExtent);
      await tester.pump();
      expect(_timeLine.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('VTS-02 the small tablet and the phone on their side keep 16 and '
      'the centred panel', () {
    for (final device in <Device>[
      const Device('960x600 bars', Size(960, 600), top: 24, bottom: 48),
      const Device('960x600', Size(960, 600)),
      // Opened foldables on their side (review of the
      // local round 13 build, item 2.2, and the second
      // look).
      const Device('841x673 bars', Size(841, 673), top: 24, bottom: 48),
      const Device('883x852 bars', Size(883, 852), top: 24, bottom: 48),
      barsLandscape,
      a23Landscape,
    ]) {
      testWidgets('VTS-02 ${device.name}: the story at 16, the panel as '
          'before', (tester) async {
        useDevice(tester, device);
        final layout = layoutFor(device, 4, wholeAspect: 1);
        expect(layout.largeTablet, isFalse);
        final (title, credit, story) = paintings.firstWhere(
          (p) => p.$1 == 'Niagara',
        );
        await _pumpPanel(
          tester,
          device,
          title: title,
          credit: credit,
          story: story,
        );
        expect(_paragraph(tester, story).text.style!.fontSize, 16);
        expect(tester.widget<Text>(find.byKey(_title)).style!.fontSize, 21);
        expect(
          layout.storyRect.top - layout.safeRect.top,
          closeTo(layout.safeRect.bottom - layout.storyRect.bottom, 0.01),
          reason: 'centred top to bottom',
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VTS-03 a 4:3 tablet and a 753 by 1205 one on their side are large: '
      'the story at 21, the panel the whole safe height', () {
    for (final device in <Device>[
      const Device('1024x768 bars', Size(1024, 768), top: 24, bottom: 48),
      const Device('1205x753 bars', Size(1205, 753), top: 24, bottom: 48),
    ]) {
      testWidgets('VTS-03 ${device.name}: the story at 21, the short name '
          'at 26, the panel from the top of the safe area to its foot', (
        tester,
      ) async {
        useDevice(tester, device);
        final layout = layoutFor(device, 4, wholeAspect: 1);
        expect(layout.largeTablet, isTrue);
        final (title, credit, story) = paintings.firstWhere(
          (p) => p.$1 == 'Niagara',
        );
        await _pumpPanel(
          tester,
          device,
          title: title,
          credit: credit,
          story: story,
        );
        expect(_paragraph(tester, story).text.style!.fontSize, 21);
        expect(tester.widget<Text>(find.byKey(_title)).style!.fontSize, 26);
        expect(layout.storyRect.top, closeTo(layout.safeRect.top, 0.01));
        expect(layout.storyRect.bottom, closeTo(layout.safeRect.bottom, 0.01));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
