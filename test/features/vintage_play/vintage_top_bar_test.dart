// The top bar of the vintage play screen, as the
// players chose it in the chat on 23/12/2026 (issue #2,
// comments 7985388092 and 7985480153; chat words, not
// a §0 of Paul's): a Back button, and a Restart button.
// Restart opens one box, the same as the one chosen for
// the album draft that night ("Giữ như cũ", "Chỉ thêm
// nút setting", "Đổi thứ tự keep playing , restart và
// setting"; and "cả 2 bản dọc ngang sáng tối"): the line
// "Start this puzzle again?", then "Keep playing",
// "Restart" and "Settings" (Sound sits in Settings). The
// box is the question, so a stray touch on Restart loses
// nothing. There is no "Back to themes" row: Back does
// that, and the game stays saved on the way out.
//
// These tests are written and locked by the same
// session that wrote the code: not independent, and
// they need a code owner's review.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';

import 'vintage_test_harness.dart';

const _back = ValueKey<String>('vintage-back-button');
const _restart = ValueKey<String>('vintage-restart-button');
const _keep = ValueKey<String>('vintage-menu-restart-no');
const _yes = ValueKey<String>('vintage-menu-restart-yes');
const _settings = ValueKey<String>('vintage-menu-settings');
const _sheet = ValueKey<String>('vintage-layer-menu-sheet');

/// Screens of every shape the layout takes: the pinned
/// phones and tablets, phones with system bars, and two
/// small phones on their side, where the name column
/// gives way (96) or the name is left out (62).
const _devices = <Device>[
  ...pinnedDevices,
  barsPortrait,
  barsLandscape,
  Device('640x360', Size(640, 360)),
  Device('568x320', Size(568, 320)),
];

Rect _around(Offset centre, double side) =>
    Rect.fromCenter(center: centre, width: side, height: side);

/// Where a glyph point (in the 30 x 30 drawing box of
/// the icons) lands on a button of [rect].
Offset _glyphPoint(VintageLayout layout, Rect rect, double x, double y) {
  final glyph = layout.landscape ? 26.0 : 24.0;
  return rect.center + Offset(x - 15, y - 15) * (glyph / 30);
}

double _distance(Color a, Color b) =>
    ((a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs()) * 255;

/// The pixel in the 3 x 3 window round [point] that is
/// furthest from [face]: a stroke of the glyph, if one
/// passes there.
Future<double> _inkNear(WidgetTester tester, Offset point, Color face) async {
  final spots = <Offset>[
    for (var dx = -1; dx <= 1; dx++)
      for (var dy = -1; dy <= 1; dy++) point + Offset(dx * 1.0, dy * 1.0),
  ];
  final colours = await coloursAt(tester, spots);
  return colours.map((c) => _distance(c, face)).reduce(math.max);
}

List<String> _sheetRows(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(of: find.byKey(_sheet), matching: find.byType(Text)),
    )
    .map((t) => t.data ?? '')
    .toList();

void main() {
  setUpAll(loadTestPicture);

  group('VTB-01 Back and Restart in place of the menu button', () {
    for (final device in _devices) {
      testWidgets('VTB-01 ${device.name}: where the layout says, the right '
          'size, touched in 48, clear of everything, also at 100%', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await frames(tester, 600);
        final layout = liveLayout(tester);
        expect(
          find.byKey(const ValueKey('vintage-menu-button')),
          findsNothing,
          reason: 'no menu button any more',
        );
        final visible = layout.landscape ? 48.0 : 40.0;
        for (final entry in {
          _back: layout.backRect,
          _restart: layout.restartRect,
        }.entries) {
          final rect = entry.value;
          expect(rect.width, visible, reason: '${entry.key} visible');
          expect(rect.height, visible, reason: '${entry.key} visible');
          expect(
            tester.getCenter(find.byKey(entry.key)),
            rect.center,
            reason: '${entry.key} where the layout says',
          );
          // Touched in a box of at least 48 round the
          // drawn button.
          final touch = tester.getRect(find.byKey(entry.key));
          expect(touch.width, greaterThanOrEqualTo(48), reason: '${entry.key}');
          expect(
            touch.height,
            greaterThanOrEqualTo(48),
            reason: '${entry.key}',
          );
          expect(
            layout.safeRect.inflate(0.01).contains(rect.topLeft) &&
                layout.safeRect.inflate(0.01).contains(rect.bottomRight),
            isTrue,
            reason: '${entry.key} $rect inside ${layout.safeRect}',
          );
          final others = <String, Rect>{
            'mat': layout.matRect,
            'tray': layout.trayRect,
            'preview': _around(layout.previewCenter, 48),
            'badge': _around(layout.badgeCenter, 64),
            'hint': _around(layout.hintCenter, 48),
            if (!layout.titleRect.isEmpty) 'name': layout.titleRect,
          };
          for (final other in others.entries) {
            expect(
              rect.overlaps(other.value),
              isFalse,
              reason: '${entry.key} on ${other.key}',
            );
          }
        }
        expect(layout.backRect.overlaps(layout.restartRect), isFalse);
        if (layout.landscape) {
          // Back in the corner, Restart under it, 8 apart.
          expect(layout.backRect.topLeft, layout.safeRect.topLeft);
          expect(layout.restartRect.left, layout.backRect.left);
          expect(layout.restartRect.top - layout.backRect.bottom, 8);
          if (!layout.titleRect.isEmpty) {
            expect(layout.titleRect.top - layout.restartRect.bottom, 12);
          }
        } else {
          // Back top left, Restart top right, one row; the
          // name between them, as far from each.
          expect(layout.backRect.left, layout.safeRect.left);
          expect(layout.restartRect.right, layout.safeRect.right);
          expect(layout.backRect.center.dy, layout.restartRect.center.dy);
          expect(
            layout.titleRect.left - layout.backRect.right,
            closeTo(layout.restartRect.left - layout.titleRect.right, 0.01),
          );
        }

        // At 100% both stay where they were, clear of the
        // painting and the story.
        await placeFirstHome(tester);
        await settleFinish(tester);
        for (final entry in {
          _back: layout.backRect,
          _restart: layout.restartRect,
        }.entries) {
          expect(tester.getCenter(find.byKey(entry.key)), entry.value.center);
          expect(entry.value.overlaps(layout.doneMatRect), isFalse);
          expect(entry.value.overlaps(layout.storyRect), isFalse);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VTB-02 Back leaves the game, and the game stays saved', () {
    for (final device in <Device>[barsPortrait, barsLandscape]) {
      testWidgets('VTB-02 ${device.name}: one press, one leave; the board '
          'as it was is saved, nothing deleted', (tester) async {
        final dao = FakeDao();
        var backs = 0;
        await pumpVintage(
          tester,
          device: device,
          save: saveWith(3, const <int>[0, 1]),
          dao: dao,
          onBack: () => backs++,
        );
        await frames(tester, 600);
        await placeFirstHome(tester);
        await flushSaves(tester);
        final placedBefore = boardOf(tester).correctlyPlacedCount;
        expect(placedBefore, 3);
        await tester.tap(find.byKey(_back));
        await tester.pump();
        expect(backs, 1);
        expect(find.byKey(_sheet), findsNothing, reason: 'Back opens nothing');
        // The shell takes the screen away: the game is
        // saved on the way out, as it was.
        await leaveScreen(tester);
        await flushSaves(tester);
        expect(dao.deletes, isEmpty);
        final last = dao.saves.last;
        expect(last.imageId, testAsset.id);
        final placed = Map<String, dynamic>.from(last.placed['placed'] as Map);
        expect(placed, hasLength(placedBefore));
      });
    }

    testWidgets('VTB-02 with nothing wired Back goes back to the first '
        'screen, past the screens in between', (tester) async {
      useDevice(tester, barsPortrait);
      final dao = FakeDao();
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
                          initialSave: saveWith(3, const <int>[0]),
                          progressDao: dao,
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
      await tester.tap(find.byKey(_back));
      await frames(tester, 800);
      await flushSaves(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
      expect(find.text('mode select'), findsNothing);
      expect(find.text('the shelf'), findsOneWidget);
      expect(dao.deletes, isEmpty);
      expect(dao.saves, isNotEmpty, reason: 'saved on the way out');
      expect(
        Map<String, dynamic>.from(dao.saves.last.placed['placed'] as Map),
        hasLength(1),
      );
    });
  });

  group('VTB-03 the Restart box: the question, then Keep playing, '
      'Restart, Settings', () {
    for (final device in _devices) {
      for (final dark in <bool>[false, true]) {
        testWidgets('VTB-03 ${device.name}${dark ? ' dark' : ''}: the rows in '
            'order, by the Restart button, inside the safe area; the box '
            'takes the theme', (tester) async {
          var asked = 0;
          await pumpVintage(
            tester,
            device: device,
            dark: dark,
            save: saveWith(3, const <int>[0, 1, 2]),
            onSoundAction: () => asked++,
          );
          await frames(tester, 600);
          final layout = liveLayout(tester);
          expect(find.byKey(_sheet), findsNothing, reason: 'closed at first');
          await tester.tap(find.byKey(_restart));
          await tester.pump(const Duration(milliseconds: 300));
          expect(_sheetRows(tester), <String>[
            'Start this puzzle again?',
            'Keep playing',
            'Restart',
            'Settings',
          ]);
          for (final gone in <String>[
            'Back to themes',
            'Sound',
            'Play again',
          ]) {
            expect(
              find.descendant(
                of: find.byKey(_sheet),
                matching: find.text(gone),
              ),
              findsNothing,
              reason: gone,
            );
          }
          final sheet = tester.getRect(find.byKey(_sheet));
          if (layout.landscape) {
            // To the right of the two buttons, from the top.
            expect(sheet.left, layout.restartRect.right + 8);
            expect(sheet.top, layout.safeRect.top);
          } else {
            // Under Restart, against the right edge.
            expect(sheet.top - layout.restartRect.bottom, 4);
            expect(sheet.right, closeTo(layout.restartRect.right, 0.01));
          }
          final safe = layout.safeRect.inflate(0.01);
          expect(safe.contains(sheet.topLeft), isTrue, reason: '$sheet');
          expect(safe.contains(sheet.bottomRight), isTrue, reason: '$sheet');
          // Each row is touched in at least 48 and lies
          // wholly inside the box.
          for (final row in <ValueKey<String>>[_keep, _yes, _settings]) {
            final rect = tester.getRect(find.byKey(row));
            expect(rect.height, greaterThanOrEqualTo(48), reason: '$row');
            expect(sheet.inflate(0.01).contains(rect.bottomRight), isTrue);
          }
          // The box is the theme's card: light in light,
          // dark in dark.
          final card = VintagePalette.of(isDark: dark).card;
          final inside = await colourAt(
            tester,
            Offset(
              sheet.right - 12,
              tester.getRect(find.byKey(_yes)).center.dy,
            ),
          );
          expect(_distance(inside, card), lessThan(12), reason: '$inside');
          final luminance = inside.computeLuminance();
          if (dark) {
            expect(luminance, lessThan(0.1), reason: 'a dark box');
          } else {
            expect(luminance, greaterThan(0.7), reason: 'a light box');
          }
          expect(asked, 0);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('VTB-03 "Settings", then "Sound", opens the Sound sheet once '
        'and closes the box; the game is untouched', (tester) async {
      var asked = 0;
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: saveWith(3, const <int>[0, 1, 2]),
        dao: dao,
        onSoundAction: () => asked++,
      );
      await frames(tester, 600);
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      // Round 11 (chat, 24 Dec 2026, "Dựng cả ba mục"):
      // Settings shows the box's Settings first; the
      // Sound sheet is one of them.
      await tester.tap(find.byKey(_settings));
      await tester.pump(const Duration(milliseconds: 300));
      expect(asked, 0, reason: 'Settings first');
      await tester.tap(find.byKey(const ValueKey('vintage-settings-sound')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(asked, 1);
      expect(find.byKey(_sheet), findsNothing);
      expect(boardOf(tester).correctlyPlacedCount, 3);
      await flushSaves(tester);
      expect(dao.deletes, isEmpty);
    });

    testWidgets('VTB-03 with no Sound sheet wired the box has no '
        '"Settings"', (tester) async {
      await pumpVintage(tester, device: barsLandscape);
      await frames(tester, 600);
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_sheetRows(tester), <String>[
        'Start this puzzle again?',
        'Keep playing',
        'Restart',
      ]);
    });

    for (final finished in <bool>[false, true]) {
      testWidgets('VTB-03 "Restart" in the box starts a new game at once'
          '${finished ? ' (at 100%, the same box)' : ''}; nothing is lost '
          'before it', (tester) async {
        final dao = FakeDao();
        final playing = <bool>[];
        await pumpVintage(
          tester,
          device: barsPortrait,
          save: finished ? almostSolved(3) : saveWith(3, const <int>[0, 1, 2]),
          dao: dao,
          onPlayingChanged: playing.add,
        );
        await frames(tester, 600);
        if (finished) {
          await placeFirstHome(tester);
          await settleFinish(tester);
          expect(boardOf(tester).isComplete, isTrue);
        }
        await tester.tap(find.byKey(_restart));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Start this puzzle again?'), findsOneWidget);
        await flushSaves(tester);
        if (!finished) {
          expect(boardOf(tester).correctlyPlacedCount, 3);
          expect(dao.deletes, isEmpty, reason: 'not before "Restart"');
        }
        await tester.tap(find.byKey(_yes));
        await frames(tester, 600);
        await flushSaves(tester);
        expect(find.byKey(_sheet), findsNothing);
        expect(boardOf(tester).placedCount, 0);
        expect(trayOf(tester), hasLength(9));
        expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
        if (finished) {
          expect(playing, <bool>[false, true]);
        } else {
          expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
          expect(playing, isEmpty, reason: 'the game never stopped');
        }
      });
    }

    testWidgets('VTB-03 "Keep playing" closes the box and keeps the game; '
        'the clock is held while the box is open', (tester) async {
      final dao = FakeDao();
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3),
        dao: dao,
        clock: () => now,
        onSolved: solved.add,
      );
      await frames(tester, 600);
      now += const Duration(seconds: 2);
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      now += const Duration(seconds: 100);
      await tester.tap(find.byKey(_keep));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);
      expect(boardOf(tester).correctlyPlacedCount, 8);
      await flushSaves(tester);
      expect(dao.deletes, isEmpty);
      now += const Duration(seconds: 3);
      await placeFirstHome(tester);
      expect(solved, <Duration>[const Duration(seconds: 5)]);
    });
  });

  group('VTB-04 a stray touch on Restart loses nothing', () {
    testWidgets('VTB-04 opening and closing the box changes no piece, '
        'saves nothing, deletes nothing; a touch on Back meanwhile only '
        'closes the sheet', (tester) async {
      final dao = FakeDao();
      var backs = 0;
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[0, 1, 2]),
        dao: dao,
        onBack: () => backs++,
      );
      await frames(tester, 600);
      final layout = liveLayout(tester);
      final trayBefore = trayOf(tester).toList();
      await flushSaves(tester);
      final savesBefore = dao.saves.length;

      // Restart, then Restart again (it closes).
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsOneWidget);
      await tester.tapAt(layout.restartRect.center);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);

      // Restart, then a touch on Back: under the sheet's
      // layer, it only closes the sheet.
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tapAt(layout.backRect.center);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);
      expect(backs, 0);

      // Restart, then the system back key: it closes the
      // sheet and stays.
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);
      expect(find.byType(VintagePlayScreen), findsOneWidget);

      await flushSaves(tester);
      expect(boardOf(tester).correctlyPlacedCount, 3);
      expect(trayOf(tester), trayBefore);
      expect(dao.deletes, isEmpty);
      expect(dao.saves.length, savesBefore);
      expect(backs, 0);
    });
  });

  group('VTB-05 what a screen reader finds', () {
    for (final device in <Device>[barsPortrait, barsLandscape]) {
      testWidgets('VTB-05 ${device.name}: "Back" and "Restart", one button '
          'each; no "Menu"', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpVintage(tester, device: device, onSoundAction: () {});
        await frames(tester, 600);
        final labels = spokenLabels(tester);
        expect(labels.where((l) => l == 'Back'), hasLength(1));
        expect(labels.where((l) => l == 'Restart'), hasLength(1));
        expect(labels, isNot(contains('Menu')));
        for (final label in <String>['Back', 'Restart']) {
          expect(
            tester.getSemantics(find.bySemanticsLabel(label)),
            containsSemantics(label: label, isButton: true, hasTapAction: true),
            reason: label,
          );
        }
        // Back comes before Restart.
        expect(labels.indexOf('Back'), lessThan(labels.indexOf('Restart')));
        handle.dispose();
      });
    }
  });

  group('VTB-06 the two glyphs are drawn, and tell apart', () {
    for (final device in <Device>[a23Portrait, a23Landscape]) {
      for (final dark in <bool>[false, true]) {
        testWidgets('VTB-06 ${device.name}${dark ? ' dark' : ''}: Back is an '
            'arrow through the middle, Restart a ring round an empty '
            'middle', (tester) async {
          await pumpVintage(tester, device: device, dark: dark);
          await frames(tester, 600);
          final layout = liveLayout(tester);
          final face = VintagePalette.of(isDark: dark).card;
          // The shaft of the arrow runs through the middle
          // of Back.
          final backMiddle = await _inkNear(
            tester,
            _glyphPoint(layout, layout.backRect, 15, 15),
            face,
          );
          // The middle of the ring is empty; its bottom and
          // its head at the top are drawn.
          final ringMiddle = await _inkNear(
            tester,
            _glyphPoint(layout, layout.restartRect, 15, 15.5),
            face,
          );
          final ringBottom = await _inkNear(
            tester,
            _glyphPoint(layout, layout.restartRect, 15, 15.5 + 7.6),
            face,
          );
          final ringLeft = await _inkNear(
            tester,
            _glyphPoint(layout, layout.restartRect, 15 - 7.6, 15.5),
            face,
          );
          expect(backMiddle, greaterThan(150), reason: 'arrow shaft');
          expect(ringMiddle, lessThan(30), reason: 'ring middle empty');
          expect(ringBottom, greaterThan(150), reason: 'ring bottom');
          expect(ringLeft, greaterThan(150), reason: 'ring left');
        });
      }
    }
  });
}
