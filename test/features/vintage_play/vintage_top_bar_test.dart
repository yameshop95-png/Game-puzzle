// The top bar of the vintage play screen. Round 9 had a
// Back button and a Restart button (chat, 23/12/2026;
// issue #2, comments 7985388092 and 7985480153). Round
// 13 makes it one menu key, three lines, in the top
// left (upright it is top right since the chat of
// 29/12/2026: "Chỉ màn dọc góc phải, màn ngang giữ
// nguyên"), as the players chose in the chat on 24/12/2026
// ("Em draft cho anh 1 bản … Chỉ bỏ mũi tên quay lại và
// nút restart thay bằng nút 3 gạch hoặc 3 chấm / Gồm :
// Back to Home / Keep Playing / Restart / Settings", then
// "Cỡ 17 3 gạch"; chat words, not a §0 of Paul's). The
// menu holds "Back to Home", "Keep Playing", "Restart"
// and "Settings", in that order; "Restart" still asks
// first ("Start this puzzle again?"), so a stray touch
// loses nothing; Settings inside is as before. Once the
// painting is done there is no top bar at all (the same
// chat: "khi bỏ tên chủ đề và 2 icon đi"): the story has
// its own buttons, and Android's Back still leaves.
//
// These tests are written and locked by the same
// session that wrote the code: not independent, and
// they need a code owner's review.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';

import 'vintage_test_harness.dart';

const _home = ValueKey<String>('vintage-menu-home');
const _keep = ValueKey<String>('vintage-menu-keep');
const _restart = ValueKey<String>('vintage-menu-restart');
const _settings = ValueKey<String>('vintage-menu-settings');
const _yes = ValueKey<String>('vintage-menu-restart-yes');
const _no = ValueKey<String>('vintage-menu-restart-no');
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

  group('VTB-01 one menu key in place of Back and Restart', () {
    for (final device in _devices) {
      testWidgets('VTB-01 ${device.name}: where the layout says, the right '
          'size, touched in 48, clear of everything; gone at 100%', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await frames(tester, 600);
        final layout = liveLayout(tester);
        for (final gone in <String>[
          'vintage-back-button',
          'vintage-restart-button',
        ]) {
          expect(find.byKey(ValueKey<String>(gone)), findsNothing);
        }
        final rect = layout.backRect;
        final visible = layout.landscape ? 48.0 : 40.0;
        expect(rect.width, visible);
        expect(rect.height, visible);
        expect(tester.getCenter(find.byKey(menuKey)), rect.center);
        // Touched in a box of at least 48 round the drawn
        // button.
        final touch = tester.getRect(find.byKey(menuKey));
        expect(touch.width, greaterThanOrEqualTo(48));
        expect(touch.height, greaterThanOrEqualTo(48));
        // In the top left corner of the safe area on its
        // side; upright in the top right corner (chat, 29
        // Dec 2026: "Chỉ màn dọc góc phải, màn ngang giữ
        // nguyên"; VMC-01 checks the corner itself).
        if (layout.landscape) {
          expect(rect.left, layout.safeRect.left);
        } else {
          expect(rect.right, layout.safeRect.right);
        }
        expect(
          layout.safeRect.inflate(0.01).contains(rect.topLeft) &&
              layout.safeRect.inflate(0.01).contains(rect.bottomRight),
          isTrue,
          reason: '$rect inside ${layout.safeRect}',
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
          expect(rect.overlaps(other.value), isFalse, reason: other.key);
        }

        // At 100% there is no top bar: the key leaves with
        // the tray, and nothing answers where it was. While
        // it fades it does not answer.
        await placeFirstHome(tester);
        var fading = 0;
        for (var step = 0; step < 40; step++) {
          await tester.pump(const Duration(milliseconds: 25));
          if (find.byKey(menuKey).evaluate().isEmpty) continue;
          fading++;
          expect(
            find.byKey(menuKey).hitTestable(),
            findsNothing,
            reason: 'fading, step $step',
          );
        }
        expect(fading, greaterThan(0), reason: 'the key fades out');
        await settleFinish(tester);
        expect(find.byKey(menuKey).hitTestable(), findsNothing);
        await tester.tapAt(rect.center);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byKey(_sheet), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VTB-02 Back to Home leaves the game, and the game stays saved', () {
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
        await openMenu(tester);
        await tester.tap(find.byKey(_home));
        await tester.pump();
        expect(backs, 1);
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

    Future<FakeDao> pumpBehindTwoScreens(
      WidgetTester tester, {
      InProgressSave? save,
      void Function(Duration)? onSolved,
    }) async {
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
                          initialSave: save ?? saveWith(3, const <int>[0]),
                          progressDao: dao,
                          onSolved: onSolved,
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
      return dao;
    }

    testWidgets('VTB-02 with nothing wired Back to Home goes back to the '
        'first screen, past the screens in between', (tester) async {
      final dao = await pumpBehindTwoScreens(tester);
      await openMenu(tester);
      await tester.tap(find.byKey(_home));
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

    testWidgets('VTB-02 Android Back in play goes back one screen, the game '
        'saved on the way out, nothing deleted', (tester) async {
      final dao = await pumpBehindTwoScreens(tester);
      await tester.binding.handlePopRoute();
      await frames(tester, 800);
      await flushSaves(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
      expect(find.text('mode select'), findsOneWidget);
      expect(dao.deletes, isEmpty);
      expect(
        Map<String, dynamic>.from(dao.saves.last.placed['placed'] as Map),
        hasLength(1),
      );
    });

    testWidgets('VTB-02 at 100%, with no top bar, Android Back still leaves '
        'and the solve is kept', (tester) async {
      final solved = <Duration>[];
      final dao = await pumpBehindTwoScreens(
        tester,
        save: almostSolved(3),
        onSolved: solved.add,
      );
      await placeFirstHome(tester);
      await settleFinish(tester);
      await flushSaves(tester);
      expect(solved, hasLength(1));
      final deletesBefore = dao.deletes.length;
      await tester.binding.handlePopRoute();
      await frames(tester, 800);
      await flushSaves(tester);
      expect(find.byType(VintagePlayScreen), findsNothing);
      expect(find.text('mode select'), findsOneWidget);
      expect(solved, hasLength(1), reason: 'reported once, kept');
      expect(dao.deletes.length, deletesBefore, reason: 'nothing more lost');
      expect(tester.takeException(), isNull);
    });
  });

  group('VTB-03 the menu: Back to Home, Keep Playing, Restart, '
      'Settings', () {
    for (final device in _devices) {
      for (final dark in <bool>[false, true]) {
        testWidgets('VTB-03 ${device.name}${dark ? ' dark' : ''}: the rows in '
            'order, by the menu key, inside the safe area; the box takes the '
            'theme', (tester) async {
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
          await openMenu(tester);
          expect(_sheetRows(tester), <String>[
            'Back to Home',
            'Keep Playing',
            'Restart',
            'Settings',
          ]);
          final sheet = tester.getRect(find.byKey(_sheet));
          if (layout.landscape) {
            // To the right of the key, from the top.
            expect(sheet.left, layout.backRect.right + 8);
            expect(sheet.top, layout.safeRect.top);
          } else {
            // Under the key, against the right edge (the key
            // is top right upright since 29 Dec 2026).
            expect(sheet.top - layout.backRect.bottom, 4);
            expect(sheet.right, closeTo(layout.safeRect.right, 0.01));
          }
          final safe = layout.safeRect.inflate(0.01);
          expect(safe.contains(sheet.topLeft), isTrue, reason: '$sheet');
          expect(safe.contains(sheet.bottomRight), isTrue, reason: '$sheet');
          // Each row is touched in at least 48 and lies
          // wholly inside the box.
          for (final row in <ValueKey<String>>[
            _home,
            _keep,
            _restart,
            _settings,
          ]) {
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
              tester.getRect(find.byKey(_restart)).center.dy,
            ),
          );
          expect(_distance(inside, card), lessThan(12), reason: '$inside');
          final luminance = inside.computeLuminance();
          if (dark) {
            expect(luminance, lessThan(0.1), reason: 'a dark box');
          } else {
            expect(luminance, greaterThan(0.7), reason: 'a light box');
          }
          // "Restart" asks first, in the same box, with
          // "Keep Playing" first, where it stood in the
          // menu (review of the play logic, A.1).
          final keepWas = tester.getRect(find.byKey(_keep));
          await tester.tap(find.byKey(_restart));
          await tester.pump(const Duration(milliseconds: 300));
          expect(_sheetRows(tester), <String>[
            'Start this puzzle again?',
            'Keep Playing',
            'Restart',
          ]);
          expectRectNear(tester.getRect(find.byKey(_no)), keepWas, within: 0.5);
          final asking = tester.getRect(find.byKey(_sheet));
          expect(safe.contains(asking.bottomRight), isTrue, reason: '$asking');
          for (final row in <ValueKey<String>>[_yes, _no]) {
            expect(
              tester.getRect(find.byKey(row)).height,
              greaterThanOrEqualTo(48),
            );
          }
          expect(boardOf(tester).correctlyPlacedCount, 3);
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
      await openMenu(tester);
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

    testWidgets('VTB-03 with no Sound sheet wired the menu has no '
        '"Settings"', (tester) async {
      await pumpVintage(tester, device: barsLandscape);
      await frames(tester, 600);
      await openMenu(tester);
      expect(_sheetRows(tester), <String>[
        'Back to Home',
        'Keep Playing',
        'Restart',
      ]);
    });

    testWidgets('VTB-03 "Restart", then "Restart" again, starts a new game; '
        'nothing is lost before it', (tester) async {
      final dao = FakeDao();
      final playing = <bool>[];
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: saveWith(3, const <int>[0, 1, 2]),
        dao: dao,
        onPlayingChanged: playing.add,
      );
      await frames(tester, 600);
      await openMenu(tester);
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Start this puzzle again?'), findsOneWidget);
      await flushSaves(tester);
      expect(boardOf(tester).correctlyPlacedCount, 3);
      expect(dao.deletes, isEmpty, reason: 'not before the second "Restart"');
      await tester.tap(find.byKey(_yes));
      await frames(tester, 600);
      await flushSaves(tester);
      expect(find.byKey(_sheet), findsNothing);
      expect(boardOf(tester).placedCount, 0);
      expect(trayOf(tester), hasLength(9));
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
      expect(playing, isEmpty, reason: 'the game never stopped');
    });

    testWidgets('VTB-03 "Restart", then "Keep Playing", closes the box and '
        'keeps the game', (tester) async {
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[0, 1, 2]),
        dao: dao,
      );
      await frames(tester, 600);
      await openMenu(tester);
      await tester.tap(find.byKey(_restart));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(_no));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);
      expect(boardOf(tester).correctlyPlacedCount, 3);
      await flushSaves(tester);
      expect(dao.deletes, isEmpty);
      // Opened again, the menu starts from its first rows.
      await openMenu(tester);
      expect(_sheetRows(tester).first, 'Back to Home');
    });

    testWidgets('VTB-03 "Keep Playing" closes the box and keeps the game; '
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
      await openMenu(tester);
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

  group('VTB-04 a stray touch on the menu loses nothing', () {
    testWidgets('VTB-04 opening and closing the box changes no piece, '
        'saves nothing, deletes nothing', (tester) async {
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

      // The key, then the key again (it closes).
      await openMenu(tester);
      expect(find.byKey(_sheet), findsOneWidget);
      await tester.tapAt(layout.backRect.center);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);

      // The key, then a touch on the board: under the
      // box's layer, it only closes the box.
      await openMenu(tester);
      await tester.tapAt(layout.boardRect.center);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_sheet), findsNothing);

      // The key, then the system back key: it closes the
      // box and stays.
      await openMenu(tester);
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
      testWidgets('VTB-05 ${device.name}: "Menu", one button; no "Back" or '
          '"Restart"; nothing of the top bar at 100%', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpVintage(
          tester,
          device: device,
          onSoundAction: () {},
          save: almostSolved(3),
        );
        await frames(tester, 600);
        var labels = spokenLabels(tester);
        expect(labels.where((l) => l == 'Menu'), hasLength(1));
        expect(labels, isNot(contains('Back')));
        expect(labels, isNot(contains('Restart')));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Menu')),
          containsSemantics(label: 'Menu', isButton: true, hasTapAction: true),
        );
        await placeFirstHome(tester);
        // While the key fades out with the tray it is
        // already out of a screen reader's reach and takes
        // no touch (review of the local round 13 build,
        // section 3).
        await tester.pump(const Duration(milliseconds: 120));
        final fading = tester.widget<Opacity>(
          find
              .ancestor(of: find.byKey(menuKey), matching: find.byType(Opacity))
              .first,
        );
        expect(fading.opacity, greaterThan(0));
        expect(spokenLabels(tester), isNot(contains('Menu')));
        await tester.tap(find.byKey(menuKey), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byKey(const ValueKey('vintage-menu-home')), findsNothing);
        await settleFinish(tester);
        labels = spokenLabels(tester);
        expect(labels, isNot(contains('Menu')));
        handle.dispose();
      });
    }

    testWidgets('VTB-05 the box is heard by its name: "Menu", then "Start '
        'this puzzle again?" after Restart, then "Settings"', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpVintage(tester, device: barsPortrait, onSoundAction: () {});
      await frames(tester, 600);
      await openMenu(tester);
      expect(find.bySemanticsLabel('Menu'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-restart')));
      await tester.pump(VintagePlayScreen.menuSwapQuiet);
      expect(find.bySemanticsLabel('Start this puzzle again?'), findsOneWidget);
      expect(spokenLabels(tester), contains('Start this puzzle again?'));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-restart-no')));
      await tester.pump(const Duration(milliseconds: 300));
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-settings')));
      await tester.pump(VintagePlayScreen.menuSwapQuiet);
      expect(spokenLabels(tester), contains('Settings'));
      handle.dispose();
    });
  });

  group('VTB-06 the menu glyph is drawn: three lines', () {
    for (final device in <Device>[a23Portrait, a23Landscape]) {
      for (final dark in <bool>[false, true]) {
        testWidgets('VTB-06 ${device.name}${dark ? ' dark' : ''}: three '
            'strokes across, clear between them', (tester) async {
          await pumpVintage(tester, device: device, dark: dark);
          await frames(tester, 600);
          final layout = liveLayout(tester);
          final face = VintagePalette.of(isDark: dark).card;
          final key = layout.backRect;
          for (final y in <double>[8.4, 15.5, 22.6]) {
            expect(
              await _inkNear(tester, _glyphPoint(layout, key, 12, y), face),
              greaterThan(150),
              reason: 'a line at $y',
            );
          }
          // Halfway between two lines, one pixel: the face.
          for (final y in <double>[11.95, 19.05]) {
            final colour = await colourAt(
              tester,
              _glyphPoint(layout, key, 12, y),
            );
            expect(
              _distance(colour, face),
              lessThan(40),
              reason: 'clear at $y',
            );
          }
        });
      }
    }
  });

  // Review of the local round 13 build, item 1.1: the box
  // changes what it shows in place, and its rows move under
  // the finger. A double tap on "Restart" (the second tap
  // landing on the question's "Restart" when the question
  // runs onto two lines at a large text size) wiped the
  // game, and its save; a double tap on "Settings" changed
  // the theme or Keep screen on. Now the box takes no touch
  // until none has come for a double-tap time after it
  // changed ("Ba dòng, có hỏi lại": Restart always asks).
  group('VTB-07 a double tap in the menu loses nothing', () {
    const devices = <Device>[
      Device('A23 upright', Size(384, 856), top: 24, bottom: 48),
      Device('A23 on its side', Size(856, 384), top: 24, right: 48),
    ];
    for (final device in devices) {
      for (final scale in const <double>[1, 1.2, 1.35, 2]) {
        testWidgets('VTB-07 ${device.name}, text size $scale: a double tap on '
            '"Restart", anywhere along the row, keeps the game and its save; '
            'the question stays; after a quiet spell its "Restart" answers', (
          tester,
        ) async {
          for (final fraction in const <double>[0.1, 0.3, 0.5, 0.7, 0.9]) {
            final dao = FakeDao();
            await pumpVintage(
              tester,
              device: device,
              textScale: scale,
              dao: dao,
            );
            await placeFirstHome(tester);
            await tester.pump(const Duration(milliseconds: 400));
            await flushSaves(tester);
            final placed = boardOf(tester).placedCount;
            expect(placed, greaterThan(0));
            final deletesBefore = dao.deletes.length;
            await openMenu(tester);
            final row = tester.getRect(
              find.byKey(const ValueKey('vintage-menu-restart')),
            );
            final point = Offset(
              row.center.dx,
              row.top + row.height * fraction,
            );
            await tester.tapAt(point);
            await tester.pump(const Duration(milliseconds: 100));
            await tester.tapAt(point);
            await tester.pump(const Duration(milliseconds: 100));
            await flushSaves(tester);
            expect(
              boardOf(tester).placedCount,
              placed,
              reason: 'second tap at $fraction of the row',
            );
            expect(dao.deletes.length, deletesBefore);
            expect(
              find.byKey(const ValueKey('vintage-menu-restart-yes')),
              findsOneWidget,
              reason: 'the question is still asked',
            );
            // A deliberate answer after the quiet spell.
            await tester.pump(VintagePlayScreen.menuSwapQuiet);
            await tester.tap(
              find.byKey(const ValueKey('vintage-menu-restart-yes')),
            );
            await tester.pump(const Duration(milliseconds: 300));
            await flushSaves(tester);
            expect(boardOf(tester).placedCount, 0);
            await leaveScreen(tester);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('VTB-07 ${device.name}, text size $scale: a double tap on '
            '"Settings", anywhere along the row, changes no setting; after a '
            'quiet spell the settings answer', (tester) async {
          for (final (dx, dy) in const <(double, double)>[
            (0.2, 0.5),
            (0.5, 0.5),
            (0.8, 0.5),
            (0.3, 0.9),
            (0.7, 0.1),
          ]) {
            final theme = ValueNotifier<ThemeMode>(ThemeMode.dark);
            final keepOn = ValueNotifier<bool>(false);
            final log = <Object>[];
            await pumpVintage(
              tester,
              device: device,
              textScale: scale,
              onSoundAction: () => log.add('sound'),
              themeSetting: theme,
              keepScreenOnSetting: keepOn,
              settingsLog: log,
            );
            await openMenu(tester);
            final row = tester.getRect(
              find.byKey(const ValueKey('vintage-menu-settings')),
            );
            final point = Offset(
              row.left + row.width * dx,
              row.top + row.height * dy,
            );
            await tester.tapAt(point);
            await tester.pump(const Duration(milliseconds: 100));
            await tester.tapAt(point);
            await tester.pump(const Duration(milliseconds: 100));
            expect(log, isEmpty, reason: 'second tap at ($dx, $dy)');
            expect(theme.value, ThemeMode.dark);
            expect(keepOn.value, isFalse);
            expect(
              find.byKey(const ValueKey('vintage-settings-done')),
              findsOneWidget,
            );
            await tester.pump(VintagePlayScreen.menuSwapQuiet);
            await tester.tap(
              find.byKey(const ValueKey('vintage-settings-theme-light')),
            );
            await tester.pump(const Duration(milliseconds: 300));
            expect(theme.value, ThemeMode.light);
            await leaveScreen(tester);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('VTB-07 the box opens to touch only after a quiet spell: every '
        'touch on it while it is shut starts the wait again', (tester) async {
      final dao = FakeDao();
      await pumpVintage(tester, device: a23Portrait, dao: dao);
      await placeFirstHome(tester);
      await tester.pump(const Duration(milliseconds: 400));
      await flushSaves(tester);
      final placed = boardOf(tester).placedCount;
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-restart')));
      final yes = find.byKey(const ValueKey('vintage-menu-restart-yes'));
      // Touches 200 ms apart: each one is held, and holds
      // the box for a double-tap time again.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(yes, warnIfMissed: false);
      }
      await tester.pump(const Duration(milliseconds: 200));
      await flushSaves(tester);
      expect(boardOf(tester).placedCount, placed);
      expect(yes, findsOneWidget);
      await tester.pump(VintagePlayScreen.menuSwapQuiet);
      await tester.tap(yes);
      await tester.pump(const Duration(milliseconds: 300));
      await flushSaves(tester);
      expect(boardOf(tester).placedCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('VTB-07 a screen reader\'s "Restart" in the question works '
        'once the box has settled; the box is never shut for longer than a '
        'double-tap time after the last touch', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpVintage(
        tester,
        device: a23Portrait,
        accessibleNavigation: true,
      );
      await placeFirstHome(tester);
      await tester.pump(const Duration(milliseconds: 400));
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-restart')));
      await tester.pump(VintagePlayScreen.menuSwapQuiet);
      expect(
        tester
            .widget<AbsorbPointer>(
              find.byKey(const ValueKey('vintage-menu-shield')),
            )
            .absorbing,
        isFalse,
      );
      final node = tester.getSemantics(
        find.byKey(const ValueKey('vintage-menu-restart-yes')),
      );
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id,
        SemanticsAction.tap,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(boardOf(tester).placedCount, 0);
      handle.dispose();
    });
  });

  group('VTB-08 the question and the moments around the box (review of the '
      'play logic of the local round 13 build, A.1 to A.4)', () {
    const devices = <Device>[
      Device('A23 upright', Size(384, 856), top: 24, bottom: 48),
      Device('A23 on its side', Size(856, 384), top: 24, right: 48),
      Device('800x1280', Size(800, 1280), top: 24, bottom: 48),
    ];
    for (final device in devices) {
      for (final scale in const <double>[1, 1.2, 1.35, 2]) {
        testWidgets('VTB-08 ${device.name}, text size $scale: a tap on '
            '"Restart" by mistake, then a tap where "Keep Playing" stood, '
            'soon or seconds later, keeps the game and its save', (
          tester,
        ) async {
          for (final wait in const <Duration>[
            Duration(milliseconds: 100),
            Duration(milliseconds: 500),
            Duration(seconds: 2),
          ]) {
            for (final share in const <double>[0.15, 0.5, 0.85]) {
              final dao = FakeDao();
              await pumpVintage(
                tester,
                device: device,
                textScale: scale,
                dao: dao,
              );
              await placeFirstHome(tester);
              await tester.pump(const Duration(milliseconds: 400));
              await flushSaves(tester);
              final placed = boardOf(tester).placedCount;
              final deletesBefore = dao.deletes.length;
              await openMenu(tester);
              final keep = tester.getRect(find.byKey(_keep));
              await tester.tap(find.byKey(_restart));
              await tester.pump(wait);
              await tester.tapAt(
                Offset(keep.center.dx, keep.top + keep.height * share),
              );
              await tester.pump(const Duration(milliseconds: 300));
              await flushSaves(tester);
              expect(
                boardOf(tester).placedCount,
                placed,
                reason: 'after $wait, at $share of the row',
              );
              expect(dao.deletes.length, deletesBefore);
              await leaveScreen(tester);
            }
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final device in devices.take(2)) {
      testWidgets('VTB-08 ${device.name}: in the question "Keep Playing" '
          'stands where it stood in the menu', (tester) async {
        await pumpVintage(tester, device: device);
        await openMenu(tester);
        final was = tester.getRect(find.byKey(_keep));
        await tester.tap(find.byKey(_restart));
        await tester.pump(const Duration(milliseconds: 300));
        expectRectNear(tester.getRect(find.byKey(_no)), was, within: 0.5);
        expect(tester.takeException(), isNull);
      });

      testWidgets('VTB-08 ${device.name}: a double tap on "Keep Playing", '
          '"Done" or outside the box places no piece; after the quiet spell '
          'the board answers', (tester) async {
        Future<void> close(String how) async {
          switch (how) {
            case 'keep':
              await openMenu(tester);
              final at = tester.getCenter(find.byKey(_keep));
              await tester.tapAt(at);
            case 'done':
              await openMenu(tester);
              await tester.tap(find.byKey(_settings));
              await tester.pump(const Duration(milliseconds: 300));
              await tester.tap(
                find.byKey(const ValueKey('vintage-settings-done')),
              );
            default:
              await openMenu(tester);
              await tester.tapAt(
                liveLayout(tester).safeRect.bottomRight - const Offset(8, 8),
              );
          }
        }

        for (final how in const <String>['keep', 'done', 'outside']) {
          await pumpVintage(
            tester,
            device: device,
            themeSetting: ValueNotifier<ThemeMode>(ThemeMode.light),
          );
          final piece = trayOf(tester).first;
          final home = cellCentre(
            liveLayout(tester),
            boardOf(tester).homeOf(piece),
          );
          await tester.tapAt(slotNow(tester, 0).center);
          await tester.pump();
          await close(how);
          await tester.pump(const Duration(milliseconds: 120));
          expect(find.byKey(_sheet), findsNothing, reason: how);
          await tester.tapAt(home);
          await tester.pump();
          expect(boardOf(tester).placedCount, 0, reason: how);
          // The piece picked before the menu is still
          // picked: after the quiet spell the same tap
          // places it.
          await tester.pump(VintagePlayScreen.menuSwapQuiet);
          await tester.tapAt(home);
          await tester.pump();
          expect(boardOf(tester).placedCount, 1, reason: how);
          await leaveScreen(tester);
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('VTB-08 ${device.name}: a tap on the box just as it opens '
          'does nothing; after the quiet spell its rows answer', (
        tester,
      ) async {
        var left = 0;
        await pumpVintage(tester, device: device, onBack: () => left++);
        await tester.tap(find.byKey(menuKey));
        await tester.pump(const Duration(milliseconds: 120));
        await tester.tap(find.byKey(_home));
        await tester.pump(const Duration(milliseconds: 100));
        expect(left, 0);
        expect(find.byKey(_sheet), findsOneWidget);
        await tester.pump(VintagePlayScreen.menuSwapQuiet);
        await tester.tap(find.byKey(_home));
        await tester.pump(const Duration(milliseconds: 300));
        expect(left, 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('VTB-08 ${device.name}: the menu never opens over a '
          'finished game, even when its key is let go just after the last '
          'piece lands', (tester) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await tester.pump(const Duration(milliseconds: 300));
        final layout = liveLayout(tester);
        final piece = trayOf(tester).first;
        final drag = await liftFromTray(tester, 0);
        await drag.moveTo(
          fingerFor(layout, cellCentre(layout, boardOf(tester).homeOf(piece))),
        );
        final key = await tester.startGesture(
          tester.getCenter(find.byKey(menuKey)),
          pointer: 9,
        );
        await tester.pump();
        await drag.up();
        await tester.pump(const Duration(milliseconds: 100));
        await key.up();
        await tester.pump(const Duration(seconds: 3));
        expect(boardOf(tester).isComplete, isTrue);
        expect(find.byKey(_sheet), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
