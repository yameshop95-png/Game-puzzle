// P0 widget tests of the vintage play screen: what
// happens at 100%.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), from the P0 test list on
// issue #2 (comment 7964381066): cases FS100-01 to
// FS100-06 and VLS-08. The Generator must not edit,
// skip or loosen these tests.
//
// James's rule for this screen (22 Dec 2026): at 100%
// only the story shows. The small "Time played" line
// and the three buttons come after the story has been
// read to its end, or after "Skip".
//
// One thing here is newer than the P0 list: the three
// buttons do not answer until they have come in (0.8 s
// after they start to appear). That is the fix for bug
// 5 of the review on issue #2 (comment 7964270312); the
// tests below wait for it before they press a button.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/features/vintage_play/vintage_story_panel.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import 'vintage_test_harness.dart';

const _storyScroll = ValueKey<String>('vintage-story-scroll');
const _skip = 'Skip \u203A';
const _buttons = <String>['Next painting', 'Back to themes', 'Play again'];

/// The same painting with a story of one short line.
const PuzzleAsset _shortStory = PuzzleAsset(
  id: 'landmarks_1_24',
  theme: 'landmarks',
  level: 1,
  title: 'Niagara',
  textEn: 'A short story.',
  playPath: 'packs/landmarks/1/landmarks_1_24/play.webp',
  thumbPath: 'packs/landmarks/1/landmarks_1_24/thumb.webp',
  creator: 'Frederic Edwin Church',
  institution: 'National Gallery of Art',
  creationYearText: '1857',
);

ScrollPosition _story(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byKey(_storyScroll),
        matching: find.byType(Scrollable),
      ),
    )
    .position;

Finder _timeLine() => find.bySemanticsLabel(RegExp(r'^Time played '));

/// How far [label]'s button has faded in, 0 to 1.
double _fade(WidgetTester tester, String label) => tester
    .widget<FadeTransition>(
      find
          .ancestor(of: find.text(label), matching: find.byType(FadeTransition))
          .first,
    )
    .opacity
    .value;

final RegExp _clockLike = RegExp(r'\d+:\d\d');

/// Every text on screen that reads like a clock (every
/// Text is drawn by one RichText).
List<String> _clockTexts(WidgetTester tester) => <String>[
  for (final text in tester.widgetList<RichText>(find.byType(RichText)))
    text.text.toPlainText(),
].where(_clockLike.hasMatch).toList();

/// The first moments of the time line and the buttons
/// coming in: the time line starts to show about a
/// tenth of a second after the story has been read.
Future<void> _letTimeLineIn(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 150));
}

void main() {
  setUpAll(loadTestPicture);

  tearDown(() {
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
  });

  group('FS100-01 read to the end, then the time and the buttons', () {
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('FS100-01 ${device.name}: only the story at first; within '
          '6 of the end the time line comes, then the buttons one after '
          'the other', (tester) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await placeFirstHome(tester);
        await settleFinish(tester);
        expect(find.bySemanticsLabel('Completed'), findsWidgets);
        expect(find.text('9 pieces \u00B7 finished'), findsOneWidget);
        expect(find.textContaining('Church painted Niagara'), findsOneWidget);
        expect(_timeLine(), findsNothing);
        for (final label in _buttons) {
          expect(find.text(label), findsNothing, reason: label);
        }
        expect(find.text(_skip), findsOneWidget);

        final position = _story(tester);
        expect(position.maxScrollExtent, greaterThan(60));
        // Nearly there is not there.
        position.jumpTo(position.maxScrollExtent - 7);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(_timeLine(), findsNothing);
        expect(find.text('Next painting'), findsNothing);
        // Within 6: read. The time line comes first.
        position.jumpTo(position.maxScrollExtent - 6);
        await _letTimeLineIn(tester);
        expect(_timeLine(), findsOneWidget);
        expect(find.text(_skip), findsNothing, reason: 'nothing left to skip');
        for (final label in _buttons) {
          expect(_fade(tester, label), 0, reason: '$label after the time');
        }
        // Then the buttons, one after the other: the
        // plank starts before the two ivory keys.
        await tester.pump(const Duration(milliseconds: 150));
        expect(_fade(tester, 'Next painting'), greaterThan(0));
        expect(_fade(tester, 'Back to themes'), 0);
        expect(_fade(tester, 'Play again'), 0);
        await tester.pump(const Duration(milliseconds: 250));
        expect(_fade(tester, 'Back to themes'), greaterThan(0));
        expect(_fade(tester, 'Play again'), greaterThan(0));
        expect(
          _fade(tester, 'Next painting'),
          greaterThan(_fade(tester, 'Play again')),
        );
        await frames(tester, 600);
        for (final label in _buttons) {
          expect(_fade(tester, label), 1, reason: label);
        }
        // The time line stays in view at the end of the
        // story.
        expect(
          tester.getRect(_timeLine()).bottom,
          lessThanOrEqualTo(
            tester.getRect(find.byKey(_storyScroll)).bottom + 0.5,
          ),
        );
      });
    }

    testWidgets('FS100-01 a real pull of the story to its end does it', (
      tester,
    ) async {
      await pumpVintage(tester, device: barsPortrait, save: almostSolved(3));
      await placeFirstHome(tester);
      await settleFinish(tester);
      for (var i = 0; i < 12 && _timeLine().evaluate().isEmpty; i++) {
        await tester.drag(find.byKey(_storyScroll), const Offset(0, -150));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await frames(tester, 1000);
      expect(_timeLine(), findsOneWidget);
      for (final label in _buttons) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('FS100-01 a story short enough to fit still takes a pull '
        'of 60', (tester) async {
      await pumpVintage(
        tester,
        device: barsPortrait,
        asset: _shortStory,
        save: almostSolved(3),
      );
      await placeFirstHome(tester);
      await settleFinish(tester);
      expect(find.text('A short story.'), findsOneWidget);
      final position = _story(tester);
      expect(position.maxScrollExtent, closeTo(60, 0.01));
      expect(_timeLine(), findsNothing, reason: 'not by a timer');
      await tester.pump(const Duration(seconds: 30));
      expect(_timeLine(), findsNothing, reason: 'still not by a timer');
      position.jumpTo(53);
      await tester.pump();
      await tester.pump();
      expect(_timeLine(), findsNothing);
      position.jumpTo(60);
      await _letTimeLineIn(tester);
      expect(_timeLine(), findsOneWidget);
    });

    testWidgets('FS100-01 a reader already at the end when the beat of 0.9 '
        's passes has read it: the time line comes with the beat, not '
        'before; Skip does not wait for the beat', (tester) async {
      await pumpVintage(tester, device: barsPortrait, save: almostSolved(3));
      await placeFirstHome(tester);
      await tester.pump(const Duration(milliseconds: 100));
      final position = _story(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(_timeLine(), findsNothing, reason: 'the beat has not passed');
      // Changed in round 11 (chat, 24 Dec 2026, answer 1
      // to the review of 435577e): Skip is there with the
      // story panel, before the beat.
      expect(find.text(_skip).hitTestable(), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      await _letTimeLineIn(tester);
      expect(_timeLine(), findsOneWidget);
      expect(VintageStoryPanel.readyDelay, const Duration(milliseconds: 900));
    });

    testWidgets('FS100-01 Skip is there and answers in the first frame the '
        'story panel is up, fully drawn, for a screen reader too', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpVintage(tester, device: barsPortrait, save: almostSolved(3));
      await placeFirstHome(tester);
      await tester.pump();
      // The first frame with the panel in it: Skip is in
      // it, answers, and has no fade of its own (the panel
      // as a whole comes in over 0.45 s; Skip comes with
      // it, not after).
      expect(find.byType(VintageStoryPanel), findsOneWidget);
      expect(find.text(_skip), findsOneWidget);
      final own = tester
          .widgetList<AnimatedOpacity>(
            find.ancestor(
              of: find.text(_skip),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .map((o) => o.opacity);
      expect(own.every((o) => o == 1), isTrue, reason: '$own');
      expect(
        find
            .ancestor(
              of: find.text(_skip),
              matching: find.byType(IgnorePointer),
            )
            .evaluate()
            .map((e) => (e.widget as IgnorePointer).ignoring),
        everyElement(isFalse),
      );
      // Once the panel has come in (0.75 s after the last
      // piece, before the beat of 0.9 s), a screen reader
      // hears Skip and the press shows the rest at once.
      await tester.pump(const Duration(milliseconds: 750));
      expect(find.bySemanticsLabel(RegExp('Skip')), findsOneWidget);
      expect(find.text(_skip).hitTestable(), findsOneWidget);
      await tester.tap(find.text(_skip));
      await tester.pump();
      expect(_timeLine(), findsOneWidget);
      for (final label in _buttons) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      handle.dispose();
    });

    // The review of 66dd10f (PR205-04): Skip pressed
    // before the beat of 0.9 s left the beat to fire
    // afterwards and start the chevron's nod behind the
    // buttons, where it kept going.
    testWidgets('FS100-01 Skip before the beat: once the buttons are in, '
        'nothing is left moving; the chevron never starts to nod', (
      tester,
    ) async {
      await pumpVintage(tester, device: barsPortrait, save: almostSolved(3));
      await placeFirstHome(tester);
      await tester.pump(const Duration(milliseconds: 750));
      await tester.tap(find.text(_skip));
      await frames(tester, 4000);
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      for (final label in _buttons) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });
  });

  group('FS100-02 Skip', () {
    // Changed on 23 Dec 2026 from the P0 list's "the
    // story slides to its end in 380 ms, then the time
    // line and the buttons come": in the chat that day
    // they said that after Skip the three buttons and the
    // time line come at once ("Có, hiện ngay"). Chat
    // words, for Paul to settle.
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('FS100-02 ${device.name}: in the frame after the press the '
          'time line and the three buttons are there, whole, and the story '
          'is at its end', (tester) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await placeFirstHome(tester);
        await settleFinish(tester);
        final position = _story(tester);
        expect(position.pixels, 0);
        expect(_timeLine(), findsNothing);
        await tester.tap(find.text(_skip));
        await tester.pump();
        expect(_timeLine(), findsOneWidget);
        for (final label in _buttons) {
          expect(find.text(label), findsOneWidget, reason: label);
          expect(_fade(tester, label), 1, reason: label);
        }
        expect(find.text(_skip), findsNothing);
        await tester.pump();
        expect(position.pixels, position.maxScrollExtent);
        expect(
          tester.getRect(_timeLine()).bottom,
          lessThanOrEqualTo(
            tester.getRect(find.byKey(_storyScroll)).bottom + 0.5,
          ),
          reason: 'the time line can be seen',
        );
      });
    }

    // Changed in round 10 from "the buttons answer 1.2 s
    // after the press": the review of 47fc92f asked
    // whether that was "at once" (question 7), and the
    // chat answered "Theo hết gợi ý": they answer as soon
    // as they show. Chat words, for Paul to settle.
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('FS100-02 ${device.name}: the buttons answer in the frame '
          'after the press, except on the spot where Skip was', (tester) async {
        var nexts = 0;
        var backs = 0;
        await pumpVintage(
          tester,
          device: device,
          save: almostSolved(3),
          onNext: () => nexts++,
          onBack: () => backs++,
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        final skipAt = tester.getRect(find.text(_skip)).inflate(8);
        await tester.tap(find.text(_skip));
        await tester.pump();
        final foot = find.byKey(const ValueKey('vintage-story-foot'));
        expect(tester.widget<IgnorePointer>(foot).ignoring, isFalse);
        // A button clear of where Skip was answers now.
        final clear = <String>[
          for (final label in <String>['Next painting', 'Back to themes'])
            if (!tester.getRect(find.text(label)).overlaps(skipAt)) label,
        ];
        expect(clear, isNotEmpty);
        await tester.tap(find.text(clear.first));
        await tester.pump();
        if (clear.first == 'Next painting') {
          expect(nexts, 1);
        } else {
          expect(backs, 1);
        }
        expect(boardOf(tester).isComplete, isTrue);
      });
    }

    testWidgets('FS100-02 the tap on Skip itself presses nothing that comes '
        'to lie under the finger, and the spot answers once no tap has come '
        'there for a double-tap time', (tester) async {
      await pumpVintage(tester, device: barsLandscape, save: almostSolved(3));
      await placeFirstHome(tester);
      await settleFinish(tester);
      final at = tester.getCenter(find.text(_skip));
      // Held down on Skip, let go: one Skip, nothing more.
      final finger = await tester.startGesture(at);
      await tester.pump(const Duration(milliseconds: 80));
      await finger.up();
      await tester.pump();
      expect(_timeLine(), findsOneWidget);
      // "Play again" now lies where Skip was.
      expect(
        tester
            .getRect(
              find
                  .ancestor(
                    of: find.text('Play again'),
                    matching: find.byType(GestureDetector),
                  )
                  .first,
            )
            .contains(at),
        isTrue,
        reason: 'the case this guards',
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(at);
      await tester.pump();
      expect(boardOf(tester).isComplete, isTrue, reason: 'second tap');
      // Quiet for a double-tap time: the spot answers.
      await tester.pump(
        VintageStoryPanel.skipSpotQuiet + const Duration(milliseconds: 20),
      );
      await tester.tapAt(at);
      await frames(tester, 500);
      expect(boardOf(tester).placedCount, 0, reason: 'a new game');
      expect(trayOf(tester), hasLength(9));
    });

    testWidgets('FS100-02 a double tap on Skip is one Skip', (tester) async {
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        onSolved: solved.add,
      );
      await placeFirstHome(tester);
      await settleFinish(tester);
      final at = tester.getCenter(find.text(_skip));
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 120));
      // The second tap lands where "Play again" now is.
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 120));
      expect(_timeLine(), findsOneWidget);
      expect(boardOf(tester).isComplete, isTrue, reason: 'nothing restarted');
      await frames(tester, 1500);
      expect(tester.takeException(), isNull);
      expect(_timeLine(), findsOneWidget);
      expect(boardOf(tester).isComplete, isTrue, reason: 'nothing restarted');
      expect(find.text('9 pieces \u00B7 finished'), findsOneWidget);
      expect(solved, hasLength(1));
    });

    testWidgets('FS100-02 leaving the screen just after Skip is '
        'safe', (tester) async {
      await pumpVintage(tester, device: barsPortrait, save: almostSolved(3));
      await placeFirstHome(tester);
      await settleFinish(tester);
      await tester.tap(find.text(_skip));
      await tester.pump(const Duration(milliseconds: 100));
      await leaveScreen(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('FS100-02 reduce motion: Skip is there at once and the '
        'time and the buttons are there at once', (tester) async {
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        reduceMotion: true,
      );
      await placeFirstHome(tester);
      await tester.pump();
      // No rearranging to wait for, no beat.
      expect(find.byKey(const ValueKey('vintage-tray-painter')), findsNothing);
      expect(badge(tester).shown, 9);
      expect(find.text(_skip).hitTestable(), findsOneWidget);
      await tester.tap(find.text(_skip));
      await tester.pump();
      await tester.pump();
      expect(_timeLine(), findsOneWidget);
      for (final label in _buttons) {
        expect(_fade(tester, label), 1, reason: label);
      }
    });

    testWidgets('FS100-02 with a screen reader nothing is hidden behind a '
        'scroll: the time and the buttons are there from the start', (
      tester,
    ) async {
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3),
        accessibleNavigation: true,
      );
      await placeFirstHome(tester);
      await settleFinish(tester);
      expect(_timeLine(), findsOneWidget);
      for (final label in _buttons) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text(_skip), findsNothing);
    });
  });

  group('FS100-03 the three buttons', () {
    for (final device in <Device>[barsLandscape, barsPortrait]) {
      testWidgets('FS100-03 ${device.name}: the plank above, the two ivory '
          'keys side by side below; 48 to the touch; each calls its own '
          'action once', (tester) async {
        var nexts = 0;
        var backs = 0;
        await pumpVintage(
          tester,
          device: device,
          save: almostSolved(3),
          onNext: () => nexts++,
          onBack: () => backs++,
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        await skipToButtons(tester);
        final next = tester.getRect(find.text('Next painting'));
        final back = tester.getRect(find.text('Back to themes'));
        final again = tester.getRect(find.text('Play again'));
        expect(next.bottom, lessThanOrEqualTo(back.top));
        expect(next.bottom, lessThanOrEqualTo(again.top));
        expect(
          back.center.dy,
          closeTo(again.center.dy, 0.5),
          reason: 'one row',
        );
        expect(back.right, lessThanOrEqualTo(again.left));
        final story = tester.getRect(
          find.byKey(const ValueKey('vintage-story-0')),
        );
        for (final label in _buttons) {
          final touch = tester.getRect(
            find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(GestureDetector),
                )
                .first,
          );
          expect(touch.height, greaterThanOrEqualTo(48), reason: label);
          expect(touch.width, greaterThanOrEqualTo(48), reason: label);
          expect(story.contains(touch.center), isTrue, reason: label);
          expect(find.bySemanticsLabel(label), findsOneWidget);
        }
        await tester.tap(find.text('Next painting'));
        await tester.pump();
        expect(nexts, 1);
        expect(backs, 0);
        await tester.tap(find.text('Back to themes'));
        await tester.pump();
        expect(nexts, 1);
        expect(backs, 1);
        expect(boardOf(tester).isComplete, isTrue, reason: 'neither restarts');
      });
    }

    testWidgets('FS100-03 "Back to themes" with nothing wired goes back to '
        'the first screen', (tester) async {
      useDevice(tester, barsPortrait);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const Scaffold(body: Text('mode select')),
                      ),
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VintagePlayScreen(
                          asset: testAsset,
                          image: readyImage(),
                          themeName: 'Landmarks',
                          initialSave: almostSolved(3),
                        ),
                      ),
                    );
                  },
                  child: const Text('the shelf'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('the shelf'));
      await frames(tester, 600);
      expect(find.byType(VintagePlayScreen), findsOneWidget);
      await placeFirstHome(tester);
      await settleFinish(tester);
      await skipToButtons(tester);
      await tester.tap(find.text('Back to themes'));
      await frames(tester, 800);
      expect(find.byType(VintagePlayScreen), findsNothing);
      expect(find.text('mode select'), findsNothing);
      expect(find.text('the shelf'), findsOneWidget);
    });
  });

  group('FS100-04 the last piece, however it gets there', () {
    final ways = <String, Future<void> Function(WidgetTester)>{
      'a tap': (tester) => placeFirstHome(tester),
      'a drag': (tester) => dragFromTray(
        tester,
        0,
        cellCentre(liveLayout(tester), const CellPos(1, 1)),
      ),
      'a screen reader': (tester) async {
        // The tray order of the save puts piece 4 first.
        tester.semantics.tap(
          find.semantics.byLabel('Piece 1, in tray, not placed'),
        );
        await tester.pump();
        tester.semantics.tap(
          find.semantics.byLabel('Empty cell, row 2 column 2'),
        );
        await tester.pump();
      },
    };
    for (final entry in ways.entries) {
      testWidgets('FS100-04 ${entry.key}: reported once, one chime, the '
          'story is there, and the board and tray answer to nothing', (
        tester,
      ) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        final solved = <Duration>[];
        await pumpVintage(
          tester,
          device: barsLandscape,
          save: almostSolved(
            3,
            trayOrder: const <int>[4, 0, 1, 2, 3, 5, 6, 7, 8],
          ),
          dao: dao,
          sound: sound,
          onSolved: solved.add,
        );
        final playLayout = liveLayout(tester);
        await entry.value(tester);
        expect(boardOf(tester).isComplete, isTrue);
        expect(solved, hasLength(1));
        expect(sound.completions, 1);
        expect(sound.places, 1);
        await tester.pump();
        expect(find.byType(VintageStoryPanel), findsOneWidget);
        await settleFinish(tester);
        expect(find.bySemanticsLabel('Completed'), findsWidgets);
        expect(find.text('9 pieces \u00B7 finished'), findsOneWidget);
        expect(trayPainterOrNull(tester), isNull, reason: 'the tray is gone');
        expect(
          find.byKey(const ValueKey('vintage-preview-button')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('vintage-hint-button')), findsNothing);
        expect(
          find.byKey(const ValueKey('vintage-tray-forward')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('vintage-tray-back')), findsNothing);
        // Touches where the board and the tray were.
        for (final spot in <Offset>[
          cellCentre(playLayout, const CellPos(1, 1)),
          playLayout.matRect.center,
          liveLayout(tester).doneMatRect.center,
        ]) {
          await tester.tapAt(spot);
          await tester.pump();
        }
        expect(boardPainter(tester).selectedPieceId, isNull);
        expect(boardOf(tester).isComplete, isTrue);
        expect(solved, hasLength(1));
        expect(sound.completions, 1);
        await leaveScreen(tester);
        await flushSaves(tester);
        expect(dao.log, isEmpty, reason: 'the finished board is not saved');
      });
    }
  });

  group('FS100-05 the "Time played" line', () {
    testWidgets('FS100-05 it shows the assembly time as it stood at the '
        'last piece, earlier sessions included; the same time that was '
        'reported; nothing afterwards changes it', (tester) async {
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3, elapsedMs: 125000),
        clock: () => now,
        onSolved: solved.add,
      );
      // While playing no clock is shown anywhere, also
      // not in the Restart sheet.
      await tester.pump(const Duration(seconds: 3));
      expect(_clockTexts(tester), isEmpty);
      expect(find.textContaining('Time'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('vintage-restart-button')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_clockTexts(tester), isEmpty);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump(const Duration(milliseconds: 300));

      now += const Duration(seconds: 7);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 132)]);
      // Before the story has been read: no time.
      await settleFinish(tester);
      expect(_timeLine(), findsNothing);
      expect(_clockTexts(tester), isEmpty);
      // Reading, the Restart sheet and the background.
      now += const Duration(seconds: 1000);
      await tester.tap(find.byKey(const ValueKey('vintage-restart-button')));
      await tester.pump(const Duration(milliseconds: 300));
      now += const Duration(seconds: 1000);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump(const Duration(milliseconds: 300));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      now += const Duration(seconds: 1000);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await skipToButtons(tester);
      expect(find.bySemanticsLabel('Time played 2:12'), findsOneWidget);
      expect(_clockTexts(tester).join('|'), contains('2:12'));
      expect(_clockTexts(tester), hasLength(1), reason: 'shown once');
      now += const Duration(seconds: 1000);
      await tester.pump(const Duration(seconds: 5));
      expect(find.bySemanticsLabel('Time played 2:12'), findsOneWidget);
    });

    testWidgets('FS100-05 from an hour up it reads hours, minutes and '
        'seconds', (tester) async {
      var now = Duration.zero;
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: almostSolved(3, elapsedMs: 3720000),
        clock: () => now,
      );
      now += const Duration(seconds: 5);
      await placeFirstHome(tester);
      await settleFinish(tester);
      await skipToButtons(tester);
      expect(find.bySemanticsLabel('Time played 1:02:05'), findsOneWidget);
    });
  });

  group('FS100-06 Play again', () {
    testWidgets('FS100-06 the story goes, the game is back: badge 0, three '
        'hints, time from zero, the save deleted; the new game saves; and '
        'its finish is again the story alone', (tester) async {
      final dao = FakeDao();
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3, elapsedMs: 300000),
        dao: dao,
        clock: () => now,
        onSolved: solved.add,
      );
      // A hint used in the first game.
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await tester.pump(const Duration(milliseconds: 1700));
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      await placeFirstHome(tester);
      await settleFinish(tester);
      await skipToButtons(tester);
      now += const Duration(seconds: 400);
      await tester.tap(find.text('Play again'));
      await frames(tester, 600);
      await flushSaves(tester);

      expect(find.bySemanticsLabel('Completed'), findsNothing);
      expect(find.text('9 pieces \u00B7 finished'), findsNothing);
      for (final label in _buttons) {
        expect(find.text(label), findsNothing, reason: label);
      }
      expect(_timeLine(), findsNothing);
      expect(trayPainter(tester).trayPieces, hasLength(9));
      expect(boardOf(tester).placedCount, 0);
      expect(badge(tester).shown, 0);
      expect(badge(tester).total, 9);
      expect(badge(tester).finish, 0);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('vintage-preview-button')),
        findsOneWidget,
      );
      expect(boardPainter(tester).matNow, liveLayout(tester).matRect);
      expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
      expect(dao.saves, isEmpty);

      // The new game is saved like any other, with its
      // own time.
      now += const Duration(seconds: 6);
      await placeFirstHome(tester);
      await flushSaves(tester);
      expect(dao.saves, hasLength(1));
      expect(dao.saves.single.elapsedMs, 6000);
      expect(placedOf(dao.saves.single), hasLength(1));

      // Solved a second time: the story alone again.
      now += const Duration(seconds: 4);
      await solveByTaps(tester);
      expect(solved, <Duration>[
        const Duration(seconds: 300),
        const Duration(seconds: 10),
      ]);
      await settleFinish(tester);
      expect(find.text('9 pieces \u00B7 finished'), findsOneWidget);
      expect(_timeLine(), findsNothing);
      expect(find.text('Play again'), findsNothing);
      expect(find.text(_skip), findsOneWidget);
      expect(_story(tester).pixels, 0, reason: 'a fresh story, from the top');
      await skipToButtons(tester);
      expect(find.bySemanticsLabel('Time played 0:10'), findsOneWidget);
    });
  });

  group('VLS-08 the layout at 100%', () {
    for (final device in pinnedDevices) {
      testWidgets('VLS-08 ${device.name}: the painting and the story side '
          'by side, the badge on the panel\'s corner, the tray and the '
          'play buttons gone, Skip and the three buttons within reach', (
        tester,
      ) async {
        var nexts = 0;
        await pumpVintage(
          tester,
          device: device,
          save: almostSolved(3),
          onNext: () => nexts++,
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        expect(tester.takeException(), isNull);
        final layout = liveLayout(tester);
        expect(layout, layoutFor(device, 3));
        final screen = Offset.zero & device.size;
        // The painting has moved to its finished place.
        expect(boardPainter(tester).matNow, layout.doneMatRect);
        // The story is where the layout says.
        final story = tester.getRect(
          find.byKey(const ValueKey('vintage-story-0')),
        );
        expect(story.left, closeTo(layout.storyRect.left, 0.01));
        expect(story.top, closeTo(layout.storyRect.top, 0.01));
        expect(story.right, closeTo(layout.storyRect.right, 0.01));
        expect(story.bottom, closeTo(layout.storyRect.bottom, 0.01));
        expect(story.overlaps(layout.doneMatRect), isFalse);
        for (final button in [layout.backRect, layout.restartRect]) {
          expect(story.overlaps(button), isFalse);
          expect(layout.doneMatRect.overlaps(button), isFalse);
        }
        expect(screen.contains(story.topLeft), isTrue);
        expect(screen.contains(story.bottomRight - const Offset(1, 1)), isTrue);
        // The badge has come to rest on the panel's
        // corner, full.
        final count = tester.getCenter(
          find.byKey(const ValueKey('vintage-count-badge')),
        );
        expect(count.dx, closeTo(layout.doneBadgeCenter.dx, 0.01));
        expect(count.dy, closeTo(layout.doneBadgeCenter.dy, 0.01));
        expect(story.contains(count), isTrue);
        expect(badge(tester).shown, 9);
        expect(badge(tester).finish, 1);
        // Back and Restart are still there.
        expect(
          tester.getCenter(find.byKey(const ValueKey('vintage-back-button'))),
          layout.backRect.center,
        );
        expect(
          tester.getCenter(
            find.byKey(const ValueKey('vintage-restart-button')),
          ),
          layout.restartRect.center,
        );
        // Nothing of the game is left to press.
        expect(trayPainterOrNull(tester), isNull);
        for (final key in const <String>[
          'vintage-preview-button',
          'vintage-hint-button',
          'vintage-tray-back',
          'vintage-tray-forward',
        ]) {
          expect(find.byKey(ValueKey<String>(key)), findsNothing, reason: key);
        }
        // Skip can be pressed, and then the three
        // buttons, all inside the panel.
        final skip = tester.getRect(find.text(_skip));
        expect(story.contains(skip.center), isTrue);
        expect(find.text(_skip).hitTestable(), findsOneWidget);
        await skipToButtons(tester);
        expect(tester.takeException(), isNull);
        for (final label in _buttons) {
          final rect = tester.getRect(find.text(label));
          expect(story.contains(rect.topLeft), isTrue, reason: label);
          expect(story.contains(rect.bottomRight), isTrue, reason: label);
          expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
        }
        await tester.tap(find.text('Next painting'));
        await tester.pump();
        expect(nexts, 1);
      });
    }

    testWidgets('VLS-08 turning the phone at 100% keeps the finish', (
      tester,
    ) async {
      await pumpVintage(tester, device: barsPortrait, save: almostSolved(3));
      await placeFirstHome(tester);
      await settleFinish(tester);
      useDevice(tester, barsLandscape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      final layout = liveLayout(tester);
      expect(layout.landscape, isTrue);
      expect(boardPainter(tester).matNow, layout.doneMatRect);
      expect(find.text('9 pieces \u00B7 finished'), findsOneWidget);
      await skipToButtons(tester);
      useDevice(tester, barsPortrait);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      for (final label in _buttons) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(_timeLine(), findsOneWidget);
    });
  });
}
