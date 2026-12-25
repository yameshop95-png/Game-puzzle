// P0 tests of the vintage play screen's layout
// (lib/features/vintage_play/vintage_layout.dart).
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), from the P0 test list on
// issue #2 (comment 7964381066): cases VLS-01 and
// VLS-02. The Generator must not edit, skip or loosen
// these tests.
//
// The numbers pinned in VLS-01 are the numbers of the
// approved mock ("Bản chốt · v 22/12 e"): a 48 menu
// button 14 from the left and 8 from the top, a tray a
// quarter of the width (211 on the mock's 844 phone),
// 26 of gaps, a 6 paper mat, a 64 badge between two 48
// buttons, 44 arrow bands, tray pieces of 56 at least
// (landscape) and 48 at least (portrait).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';

import 'vintage_test_harness.dart';

Rect _around(Offset centre, double diameter) =>
    Rect.fromCenter(center: centre, width: diameter, height: diameter);

void _expectRect(Rect actual, Rect expected, String what) {
  expect(actual.left, closeTo(expected.left, 0.01), reason: '$what left');
  expect(actual.top, closeTo(expected.top, 0.01), reason: '$what top');
  expect(actual.right, closeTo(expected.right, 0.01), reason: '$what right');
  expect(actual.bottom, closeTo(expected.bottom, 0.01), reason: '$what bottom');
}

void _expectOffset(Offset actual, Offset expected, String what) {
  expect(actual.dx, closeTo(expected.dx, 0.01), reason: '$what x');
  expect(actual.dy, closeTo(expected.dy, 0.01), reason: '$what y');
}

void main() {
  group('VLS-01 the layout gives the mock\'s numbers', () {
    test('VLS-01 844x390, the phone the mock was drawn for', () {
      final l = layoutFor(mockLandscape, 6);
      expect(l.landscape, isTrue);
      _expectRect(l.safeRect, const Rect.fromLTRB(14, 8, 830, 380), 'safe');
      _expectRect(l.bodyRect, const Rect.fromLTRB(0, 0, 844, 390), 'body');
      // The menu key in the corner (round 13; it was
      // Back, with Restart under it); the name block 12
      // under the key.
      _expectRect(l.backRect, const Rect.fromLTRB(14, 8, 62, 56), 'back');
      // Round 13: the place Restart had under the key is
      // the name's again (review of the local round 13
      // build, item 1.8).
      expect(l.restartRect, Rect.zero);
      _expectRect(l.titleRect, const Rect.fromLTRB(14, 68, 221, 372), 'name');
      _expectRect(l.matRect, const Rect.fromLTRB(234, 8, 606, 380), 'mat');
      _expectRect(l.boardRect, const Rect.fromLTRB(240, 14, 600, 374), 'board');
      expect(l.cell, closeTo(60, 0.01));
      _expectOffset(l.previewCenter, const Offset(652, 40), 'preview');
      _expectOffset(l.badgeCenter, const Offset(724.5, 40), 'badge');
      _expectOffset(l.hintCenter, const Offset(797, 40), 'hint');
      expect(l.labelTop, closeTo(67, 0.01));
      _expectRect(l.trayRect, const Rect.fromLTRB(619, 91, 830, 380), 'tray');
      expect(l.trayRect.width, closeTo(211, 0.01), reason: 'a quarter');
      _expectRect(
        l.wellRect,
        const Rect.fromLTRB(627.5, 99.5, 821.5, 371.5),
        'well',
      );
      expect(l.slotWidth, closeTo(85, 0.01));
      expect(l.slotHeight, closeTo(84, 0.01));
      expect(l.pieceCore, closeTo(56, 0.01));
      expect(l.trayCross, 2);
      expect(l.arrowBackRect.height, closeTo(44, 0.01));
      expect(l.arrowForwardRect.height, closeTo(44, 0.01));
      expect(l.scrollBarRect, isNull, reason: 'arrows only in landscape');
      // 100%: the story as before; the painting, with
      // the keys gone (round 13), takes the whole height
      // of the column left of the story, centred in it.
      _expectRect(
        l.doneMatRect,
        const Rect.fromLTRB(43.5, 8, 415.5, 380),
        'done mat',
      );
      _expectRect(
        l.storyRect,
        const Rect.fromLTRB(458, 8.5, 830, 379.5),
        'story',
      );
      _expectOffset(l.doneBadgeCenter, const Offset(786, 52.5), 'done badge');
      // Three by three on the same phone: the same
      // frame, larger cells.
      final three = layoutFor(mockLandscape, 3);
      _expectRect(three.boardRect, l.boardRect, 'board at 3x3');
      expect(three.cell, closeTo(120, 0.01));
    });

    test('VLS-01 784.7x359.8, the body of Paul\'s A23 on its side', () {
      final l = layoutFor(a23Landscape, 6);
      expect(l.landscape, isTrue);
      _expectRect(l.backRect, const Rect.fromLTRB(14, 8, 62, 56), 'back');
      // Round 13: the place Restart had under the key is
      // the name's again (review of the local round 13
      // build, item 1.8).
      expect(l.restartRect, Rect.zero);
      _expectRect(
        l.titleRect,
        const Rect.fromLTRB(14, 68, 192.7, 341.8),
        'name',
      );
      _expectRect(
        l.matRect,
        const Rect.fromLTRB(205.7, 8.4, 546.7, 349.4),
        'mat',
      );
      _expectRect(
        l.boardRect,
        const Rect.fromLTRB(211.7, 14.4, 540.7, 343.4),
        'board',
      );
      expect(l.boardRect.width, closeTo(329, 0.01));
      expect(l.cell, closeTo(329 / 6, 0.01));
      _expectRect(
        l.trayRect,
        const Rect.fromLTRB(559.7, 91, 770.7, 349.8),
        'tray',
      );
      expect(l.trayRect.width, closeTo(211, 0.01), reason: 'never under 211');
      expect(l.pieceCore, closeTo(56, 0.01));
      _expectRect(
        l.doneMatRect,
        const Rect.fromLTRB(43.6, 8, 385.4, 349.8),
        'done mat',
      );
      _expectRect(
        l.storyRect,
        const Rect.fromLTRB(428, 8.4, 770.7, 349.4),
        'story',
      );
    });

    test('VLS-01 390x844, the same phone upright', () {
      final l = layoutFor(mockPortrait, 6);
      expect(l.landscape, isFalse);
      _expectRect(l.safeRect, const Rect.fromLTRB(8, 10, 382, 834), 'safe');
      // Back top left and Restart top right, the name
      // between them (44 clear on each side).
      _expectRect(l.backRect, const Rect.fromLTRB(8, 16, 48, 56), 'back');
      _expectRect(
        l.restartRect,
        const Rect.fromLTRB(342, 16, 382, 56),
        'restart',
      );
      // The name is 8 lower than the mock (asked for in
      // the chat on 23 Dec 2026: "cho thấp xuống xíu"),
      // out of the room above the board: the mat comes
      // down by half of that and the board keeps its
      // size.
      _expectRect(l.titleRect, const Rect.fromLTRB(52, 18, 338, 70), 'name');
      _expectRect(l.matRect, const Rect.fromLTRB(8, 129, 382, 503), 'mat');
      _expectRect(l.boardRect, const Rect.fromLTRB(14, 135, 376, 497), 'board');
      expect(l.cell, closeTo(362 / 6, 0.01));
      _expectOffset(l.previewCenter, const Offset(59, 594), 'preview');
      _expectOffset(l.badgeCenter, const Offset(195, 594), 'badge');
      _expectOffset(l.hintCenter, const Offset(331, 594), 'hint');
      _expectRect(l.trayRect, const Rect.fromLTRB(8, 645, 382, 834), 'tray');
      _expectRect(
        l.wellRect,
        const Rect.fromLTRB(16.5, 653.5, 373.5, 773.5),
        'well',
      );
      expect(l.slotWidth, closeTo(109, 0.01), reason: 'three across');
      expect(l.pieceCore, closeTo(70, 0.01));
      expect(l.trayCross, 1);
      _expectRect(
        l.arrowBackRect,
        const Rect.fromLTRB(24.5, 779.5, 76.5, 817.5),
        'back key',
      );
      _expectRect(
        l.arrowForwardRect,
        const Rect.fromLTRB(313.5, 779.5, 365.5, 817.5),
        'forward key',
      );
      _expectRect(
        l.scrollBarRect!,
        const Rect.fromLTRB(88.5, 795.5, 301.5, 801.5),
        'scroll bar',
      );
      _expectRect(
        l.doneMatRect,
        // Round 12: no name at the top once done (chat,
        // 24 Dec 2026). Round 13: no top bar either, so
        // the painting rises to the top of the safe area
        // and takes the full width.
        const Rect.fromLTRB(8, 10, 382, 384),
        'done mat',
      );
      _expectRect(l.storyRect, const Rect.fromLTRB(8, 396, 382, 834), 'story');
    });

    test('VLS-01 1280x800, a tablet on its side', () {
      final l = layoutFor(tabletLandscape, 6);
      _expectRect(l.backRect, const Rect.fromLTRB(14, 8, 62, 56), 'back');
      // Round 13: the place Restart had under the key is
      // the name's again (review of the local round 13
      // build, item 1.8).
      expect(l.restartRect, Rect.zero);
      _expectRect(l.matRect, const Rect.fromLTRB(158, 8, 940, 790), 'mat');
      _expectRect(l.trayRect, const Rect.fromLTRB(953, 91, 1266, 790), 'tray');
      expect(
        l.trayRect.width,
        closeTo(313, 0.01),
        reason: 'a quarter, 340 at most',
      );
      expect(l.pieceCore, closeTo(90, 0.01));
      // Round 20 (issue #2 8080221222, change 3; the
      // painting kept large, chat of 26 Dec 2026): on a
      // tablet on its side the finished painting is as
      // large as the mat was in play (it was 649, from 14
      // and 74.5), and the story takes the rest (it was
      // 590 wide, from 676).
      _expectRect(
        l.doneMatRect,
        const Rect.fromLTRB(44, 8, 826, 790),
        'done mat',
      );
      // Round 13 (chat, 24 Dec 2026, 10:40 PM: "21 cho
      // tablet lớn"): a large tablet's story runs the whole
      // safe height on its side; it stood at 104.5 to
      // 693.5.
      _expectRect(l.storyRect, const Rect.fromLTRB(869, 8, 1266, 790), 'story');
      expect(l.largeTablet, isTrue);
    });

    // Round 13: which screens count as a large tablet. The
    // window's short side is 700 or more and its long side
    // 1000 or more, upright and on its side alike (see
    // [VintageLayout.largeTablet]; one rule for PR #205 and
    // PR #208, set after the second look at the local
    // round 13 build).
    for (final (device, large) in <(Device, bool)>[
      (tabletPortrait, true),
      (tabletLandscape, true),
      (
        const Device('800x1280 bars', Size(800, 1280), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('1280x800 bars', Size(1280, 800), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('1366x1024 bars', Size(1366, 1024), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('1024x1366 bars', Size(1024, 1366), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('600x960 bars', Size(600, 960), top: 24, bottom: 48),
        false,
      ),
      (
        const Device('960x600 bars', Size(960, 600), top: 24, bottom: 48),
        false,
      ),
      (const Device('960x600', Size(960, 600)), false),
      // Opened foldables (review of the local round 13
      // build, item 2.2, and the second look): upright
      // their story would stay small in a panel cut to
      // 40%; on its side 21 would stand in a narrow panel.
      (
        const Device('673x841 bars', Size(673, 841), top: 24, bottom: 48),
        false,
      ),
      (
        const Device('841x673 bars', Size(841, 673), top: 24, bottom: 48),
        false,
      ),
      (
        const Device('852x883 bars', Size(852, 883), top: 24, bottom: 48),
        false,
      ),
      (
        const Device('883x852 bars', Size(883, 852), top: 24, bottom: 48),
        false,
      ),
      (
        const Device('699x1100 bars', Size(699, 1100), top: 24, bottom: 48),
        false,
      ),
      (
        const Device('1100x699 bars', Size(1100, 699), top: 24, bottom: 48),
        false,
      ),
      // Large tablets either way up: 4:3 and the 753 by
      // 1205 that the earlier rule took as a phone upright
      // and a large tablet on its side.
      (
        const Device('700x1100 bars', Size(700, 1100), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('768x1024 bars', Size(768, 1024), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('1024x768 bars', Size(1024, 768), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('753x1205 bars', Size(753, 1205), top: 24, bottom: 48),
        true,
      ),
      (
        const Device('1205x753 bars', Size(1205, 753), top: 24, bottom: 48),
        true,
      ),
      (mockPortrait, false),
      (mockLandscape, false),
      (barsPortrait, false),
      (barsLandscape, false),
      (a23Landscape, false),
    ]) {
      test('VLS-01 ${device.name}: ${large ? '' : 'not '}a large tablet', () {
        expect(layoutFor(device, 4, wholeAspect: 1).largeTablet, large);
      });
    }

    // The same rule upright and on its side: a device
    // never changes kind when it is turned, with or
    // without its system bars.
    test('VLS-01 a large tablet exactly where the short side is 700 or more '
        'and the long side 1000 or more, the same either way up', () {
      var large = 0;
      for (var short = 560.0; short <= 1100; short += 9) {
        for (var long = short; long <= 1500; long += 23) {
          final want = short >= 700 && long >= 1000;
          for (final (w, h) in <(double, double)>[
            (short, long),
            (long, short),
          ]) {
            for (final bars in <bool>[false, true]) {
              final device = Device(
                '${w}x$h${bars ? ' bars' : ''}',
                Size(w, h),
                top: bars ? 24 : 0,
                bottom: bars && h > w ? 48 : 0,
                right: bars && w > h ? 48 : 0,
              );
              final l = layoutFor(device, 4, wholeAspect: 1);
              expect(l.largeTablet, want, reason: device.name);
            }
          }
          if (want) large++;
        }
      }
      expect(large, greaterThan(20));
    });

    // Round 13 (chat, 24 Dec 2026, 7:28 PM: "Làm cả hai"):
    // on a large tablet held upright the finished story
    // takes 40% of the height, not 52%, and the painting
    // the rest; phones and the small tablet keep 52%.
    // Round 20 (issue #2 8080221222, change 4; 8081170422,
    // B and D): on folds and tablets (shortest side 600 or
    // more) neither share holds: the painting is as large
    // as the mat was in play, and the story takes the
    // rest, never under 300; phones keep 52%. A window
    // with a lot of height left over (600 x 1400) shows
    // that the story is not held to a share any more.
    for (final (device, share) in <(Device, double)>[
      (tabletPortrait, 0.40),
      (
        const Device('800x1280 bars', Size(800, 1280), top: 24, bottom: 48),
        0.40,
      ),
      (const Device('600x960 bars', Size(600, 960), top: 24, bottom: 48), 0.52),
      (
        const Device('768x1024 bars', Size(768, 1024), top: 24, bottom: 48),
        0.40,
      ),
      (
        const Device('753x1205 bars', Size(753, 1205), top: 24, bottom: 48),
        0.40,
      ),
      (const Device('600x1400 bars', Size(600, 1400), top: 24, bottom: 48), 0),
      (mockPortrait, 0.52),
      (barsPortrait, 0.52),
    ]) {
      final tablet = device.size.shortestSide >= 600;
      test('VLS-01 ${device.name}: the finished story keeps '
          '${tablet ? 'what the painting leaves at the board\'s size, '
                    'never under 300' : '${(share * 100).round()}% of the height'}, '
          'the painting the rest', () {
        final l = layoutFor(device, 4, wholeAspect: 1);
        final h = l.safeRect.height;
        final shared = (h * share).roundToDouble();
        if (tablet) {
          final least = (h - 12 - l.matRect.height).clamp(300.0, h);
          expect(l.storyRect.height, closeTo(least, 0.5));
          expect(
            l.doneMatRect.height,
            greaterThanOrEqualTo(l.matRect.height - 0.5),
            reason: 'as large as the mat in play',
          );
          expect(l.storyRect.bottom, closeTo(l.safeRect.bottom, 0.5));
          return;
        }
        final least = shared.clamp(300.0, h);
        expect(l.storyRect.height, greaterThanOrEqualTo(least - 0.5));
        expect(l.storyRect.bottom, closeTo(l.safeRect.bottom, 0.5));
        if (share < 0.5) {
          // The square painting is held by the height:
          // the story has exactly its share.
          expect(l.storyRect.height, closeTo(least, 0.5));
          expect(l.doneMatRect.width, closeTo(l.doneMatRect.height, 0.5));
          expect(
            l.doneMatRect.height,
            greaterThan(h * 0.55),
            reason: 'the painting takes the larger part',
          );
        }
      });
    }

    for (final device in <Device>[
      ...pinnedDevices,
      barsPortrait,
      barsLandscape,
    ]) {
      for (final grid in const <int>[3, 4, 6]) {
        for (final scale in const <double>[1.0, 1.35]) {
          test('VLS-01 nothing overlaps, nothing leaves the safe area: '
              '${device.name} grid $grid labels x$scale', () {
            final l = layoutFor(device, grid, labelScale: scale);
            final safe = l.safeRect.inflate(0.01);
            bool inside(Rect r) =>
                r.left >= safe.left &&
                r.top >= safe.top &&
                r.right <= safe.right &&
                r.bottom <= safe.bottom;
            expect(l.landscape, device.landscape);
            // The safe area keeps the mock's margins or
            // the device's own insets, whichever is more.
            expect(l.safeRect.left, greaterThanOrEqualTo(device.left));
            expect(l.safeRect.top, greaterThanOrEqualTo(device.top));
            expect(
              l.safeRect.right,
              lessThanOrEqualTo(device.size.width - device.right),
            );
            expect(
              l.safeRect.bottom,
              lessThanOrEqualTo(device.size.height - device.bottom),
            );
            // The body is the screen minus the device's
            // insets, nothing else.
            _expectRect(
              l.bodyRect,
              Rect.fromLTRB(
                device.left,
                device.top,
                device.size.width - device.right,
                device.size.height - device.bottom,
              ),
              'body',
            );
            // A square board on its mat.
            expect(l.boardRect.width, greaterThan(0));
            expect(l.boardRect.width, closeTo(l.boardRect.height, 0.01));
            expect(l.cell * grid, closeTo(l.boardRect.width, 0.01));
            _expectRect(
              l.matRect,
              l.boardRect.inflate(VintageLayout.matPadding),
              'mat around board',
            );
            final preview = _around(l.previewCenter, 48);
            final hint = _around(l.hintCenter, 48);
            final count = _around(l.badgeCenter, 64);
            final labels = Rect.fromLTRB(
              preview.left,
              l.labelTop,
              hint.right,
              l.labelTop + l.labelHeight,
            );
            final parts = <String, Rect>{
              'mat': l.matRect,
              'tray': l.trayRect,
              'back': l.backRect,
              if (!l.landscape) 'restart': l.restartRect,
              'preview': preview,
              'hint': hint,
              'badge': count,
            };
            for (final entry in parts.entries) {
              expect(
                inside(entry.value),
                isTrue,
                reason: '${entry.key} ${entry.value} in ${l.safeRect}',
              );
            }
            final names = parts.keys.toList();
            for (var i = 0; i < names.length; i++) {
              for (var j = i + 1; j < names.length; j++) {
                expect(
                  parts[names[i]]!.overlaps(parts[names[j]]!),
                  isFalse,
                  reason: '${names[i]} on ${names[j]}',
                );
              }
            }
            expect(
              labels.overlaps(l.trayRect),
              isFalse,
              reason: 'labels on tray',
            );
            expect(
              labels.overlaps(l.matRect),
              isFalse,
              reason: 'labels on mat',
            );
            if (l.titleRect.width > 0) {
              expect(inside(l.titleRect), isTrue, reason: 'name');
              expect(
                l.titleRect.overlaps(l.matRect),
                isFalse,
                reason: 'name on mat',
              );
              for (final button in [l.backRect, l.restartRect]) {
                expect(
                  l.titleRect.overlaps(button),
                  isFalse,
                  reason: 'name on $button',
                );
              }
            }
            // The finished state (round 13, chat 24 Dec
            // 2026: "bỏ tên chủ đề và 2 icon đi"): no top
            // bar, so the painting rises to the top of the
            // safe area and may lie where the menu key was;
            // on its side it is centred in the column left
            // of the story, which takes the keys' place.
            expect(inside(l.doneMatRect), isTrue, reason: 'done mat');
            expect(inside(l.storyRect), isTrue, reason: 'story');
            expect(l.doneMatRect.overlaps(l.storyRect), isFalse);
            if (l.landscape) {
              final room = Rect.fromLTRB(
                l.safeRect.left,
                l.safeRect.top,
                l.storyRect.left - 13,
                l.safeRect.bottom,
              );
              expect(
                l.doneMatRect.center.dx,
                closeTo(room.center.dx, 0.01),
                reason: 'centred in the free column',
              );
              expect(
                l.doneMatRect.center.dy,
                closeTo(room.center.dy, 0.01),
                reason: 'centred in the free column',
              );
              expect(
                (l.doneMatRect.width - room.width).abs() < 0.01 ||
                    (l.doneMatRect.height - room.height).abs() < 0.01,
                isTrue,
                reason: 'as large as the column lets it be',
              );
            } else {
              expect(
                l.doneMatRect.top,
                closeTo(l.safeRect.top, 0.01),
                reason: 'the painting starts at the top of the safe area',
              );
            }
            expect(l.storyRect.contains(l.doneBadgeCenter), isTrue);
          });
        }
      }
    }
  });

  group('VLS-02 tray slots, piece size, scroll bounds, arrows', () {
    for (final device in <Device>[
      ...pinnedDevices,
      barsPortrait,
      barsLandscape,
      const Device('568x320', Size(568, 320)),
      const Device('320x568', Size(320, 568)),
    ]) {
      for (final grid in const <int>[3, 4, 6]) {
        test('VLS-02 ${device.name} grid $grid', () {
          final l = layoutFor(device, grid);
          final count = grid * grid;
          // A piece body in the tray is never under 56
          // (landscape) or 48 (portrait).
          expect(l.pieceCore, greaterThanOrEqualTo(l.landscape ? 56 : 48));
          // The body with its tabs — one and a half
          // bodies at the widest — stays inside its slot.
          expect(l.pieceCore * 1.5, lessThanOrEqualTo(l.slotWidth + 0.01));
          expect(l.pieceCore * 1.5, lessThanOrEqualTo(l.slotHeight + 0.01));
          // Slots do not overlap each other.
          for (var i = 0; i + 1 < count; i++) {
            expect(
              l.slotRect(i, 0).overlaps(l.slotRect(i + 1, 0)),
              isFalse,
              reason: 'slot $i on slot ${i + 1}',
            );
          }
          // Two columns across in landscape, one row in
          // portrait; the first slot starts in the well.
          final first = l.slotRect(0, 0);
          expect(l.wellRect.contains(first.center), isTrue);
          if (l.landscape) {
            expect(l.slotRect(1, 0).top, first.top);
            expect(l.slotRect(1, 0).left, greaterThan(first.right));
            expect(l.slotRect(2, 0).left, first.left);
            expect(l.slotRect(2, 0).top, greaterThan(first.bottom));
          } else {
            expect(l.slotRect(1, 0).top, first.top);
            expect(l.slotRect(1, 0).left, greaterThan(first.right));
          }
          // Scrolling by s moves every slot by exactly s
          // along the tray.
          final moved = l.slotRect(0, 30);
          if (l.landscape) {
            expect(moved.top, closeTo(first.top - 30, 0.001));
            expect(moved.left, first.left);
          } else {
            expect(moved.left, closeTo(first.left - 30, 0.001));
            expect(moved.top, first.top);
          }
          // Scroll bounds: never negative, nothing to
          // scroll with nothing in the tray, and at the
          // far end the last slot is wholly in the well
          // (and, in landscape, clear of the arrow band).
          final max = l.maxTrayScroll(count);
          expect(max, greaterThanOrEqualTo(0));
          expect(l.maxTrayScroll(0), 0);
          expect(
            l.maxTrayScroll(count),
            greaterThanOrEqualTo(l.maxTrayScroll(1)),
          );
          final last = l.slotRect(count - 1, max);
          if (l.landscape) {
            expect(last.top, greaterThanOrEqualTo(l.wellRect.top - 0.01));
            expect(
              last.bottom,
              lessThanOrEqualTo(l.arrowForwardRect.top + 0.01),
              reason: 'the last row clears the lower arrow band',
            );
            // At the start the first row clears the upper
            // band.
            expect(
              first.top,
              greaterThanOrEqualTo(l.arrowBackRect.bottom - 0.01),
            );
          } else {
            expect(last.left, greaterThanOrEqualTo(l.wellRect.left - 0.01));
            expect(last.right, lessThanOrEqualTo(l.wellRect.right + 0.01));
          }
          // One press of an arrow moves seven tenths of
          // what is visible.
          expect(
            l.arrowStep,
            closeTo(
              (l.landscape ? l.wellRect.height : l.wellRect.width) * 0.7,
              0.001,
            ),
          );
          // The arrows answer to at least 48 x 48, around
          // what is drawn, inside the tray.
          for (final drawn in <Rect>[l.arrowBackRect, l.arrowForwardRect]) {
            final touch = l.arrowTouchRect(drawn);
            expect(touch.width, greaterThanOrEqualTo(48));
            expect(touch.height, greaterThanOrEqualTo(48));
            expect(touch.width, greaterThanOrEqualTo(drawn.width - 0.01));
            expect(touch.height, greaterThanOrEqualTo(drawn.height - 0.01));
            expect(touch.left, greaterThanOrEqualTo(l.trayRect.left - 0.01));
            expect(touch.top, greaterThanOrEqualTo(l.trayRect.top - 0.01));
            expect(touch.right, lessThanOrEqualTo(l.trayRect.right + 0.01));
            expect(touch.bottom, lessThanOrEqualTo(l.trayRect.bottom + 0.01));
            expect(touch.overlaps(drawn), isTrue);
          }
          expect(
            l
                .arrowTouchRect(l.arrowBackRect)
                .overlaps(l.arrowTouchRect(l.arrowForwardRect)),
            isFalse,
            reason: 'the two arrows never share a touch',
          );
        });
      }
    }
  });

  // Round 20: the board's geometry reviewed at 4c83326
  // (H-01 and H-02) and the user's choices recorded in
  // issue #2 8080221222 (chat words, not §0): on its side
  // the name column is 100 and a board of any shape grows
  // without a jump as the window grows; upright, where
  // the height holds the board back, tray pieces give way
  // (to 80 on folds and tablets, by a quarter at most and
  // never under 48 on phones); finished, the painting is
  // as large as the board was (on its side while the
  // story keeps 360; upright on folds and tablets).
  group('VLS-03 boards grow with the window, pieces and the finished '
      'painting give way to them', () {
    VintageLayout at(
      double w,
      double h, {
      double t = 0,
      double b = 0,
      double l = 0,
      double r = 0,
      double aspect = 1,
    }) => vintageLayoutFor(
      size: Size(w, h),
      gridSize: 3,
      insetTop: t,
      insetBottom: b,
      insetLeft: l,
      insetRight: r,
      aspect: aspect,
      wholeAspect: aspect,
    );

    // Upright, the tray's pieces follow the width, so a
    // board may get smaller as the window gets wider
    // (issue #2 8081170422, A), but never smaller than it
    // was at 4c83326: every upright window pinned in these
    // tests, and a few more, in three shapes, against the
    // board it had there (width and height, measured on
    // 4c83326; 8081170422 and 8081429069).
    test('VLS-03 upright, no pinned window has a board smaller than at '
        '4c83326', () {
      // (width, height, top, bottom, left, right, shape,
      // board width and height at 4c83326)
      const before =
          <
            (
              double,
              double,
              double,
              double,
              double,
              double,
              double,
              double,
              double,
            )
          >[
            (320, 533, 0, 0, 0, 0, 0.78, 137, 176),
            (320, 533, 0, 0, 0, 0, 1, 176, 176),
            (320, 533, 0, 0, 0, 0, 1.5, 264, 176),
            (320, 568, 0, 0, 0, 0, 0.78, 164, 211),
            (320, 568, 0, 0, 0, 0, 1, 211, 211),
            (320, 568, 0, 0, 0, 0, 1.5, 292, 194),
            (320, 568, 24, 48, 0, 0, 0.78, 124, 159),
            (320, 568, 24, 48, 0, 0, 1, 159, 159),
            (320, 568, 24, 48, 0, 0, 1.5, 238, 159),
            (320, 569, 24, 48, 0, 0, 0.78, 124, 160),
            (320, 569, 24, 48, 0, 0, 1, 160, 160),
            (320, 569, 24, 48, 0, 0, 1.5, 240, 160),
            (337, 412, 24, 0, 0, 48, 0.78, 38, 49),
            (337, 412, 24, 0, 0, 48, 1, 49, 49),
            (337, 412, 24, 0, 0, 48, 1.5, 73, 49),
            (360, 375, 0, 0, 0, 0, 0.78, 3, 4),
            (360, 375, 0, 0, 0, 0, 1, 4, 4),
            (360, 375, 0, 0, 0, 0, 1.5, 6, 4),
            (360, 375, 0, 48, 0, 0, 0.78, 0, 0),
            (360, 375, 0, 48, 0, 0, 1, 0, 0),
            (360, 375, 0, 48, 0, 0, 1.5, 0, 0),
            (360, 375, 24, 0, 0, 0, 0.78, 0, 0),
            (360, 375, 24, 0, 0, 0, 1, 0, 0),
            (360, 375, 24, 0, 0, 0, 1.5, 0, 0),
            (360, 380, 0, 48, 0, 0, 0.78, 0, 0),
            (360, 380, 0, 48, 0, 0, 1, 0, 0),
            (360, 380, 0, 48, 0, 0, 1.5, 0, 0),
            (360, 390, 0, 48, 0, 0, 0.78, 0, 0),
            (360, 390, 0, 48, 0, 0, 1, 0, 0),
            (360, 390, 0, 48, 0, 0, 1.5, 0, 0),
            (360, 390, 24, 0, 0, 0, 0.78, 3, 5),
            (360, 390, 24, 0, 0, 0, 1, 5, 5),
            (360, 390, 24, 0, 0, 0, 1.5, 7, 5),
            (360, 400, 0, 48, 0, 0, 0.78, 0, 0),
            (360, 400, 0, 48, 0, 0, 1, 0, 0),
            (360, 400, 0, 48, 0, 0, 1.5, 0, 0),
            (360, 400, 24, 0, 0, 0, 0.78, 11, 15),
            (360, 400, 24, 0, 0, 0, 1, 15, 15),
            (360, 400, 24, 0, 0, 0, 1.5, 22, 15),
            (360, 640, 0, 0, 0, 0, 0.78, 209, 269),
            (360, 640, 0, 0, 0, 0, 1, 269, 269),
            (360, 640, 0, 0, 0, 0, 1.5, 332, 221),
            (360, 640, 24, 48, 0, 0, 0.78, 169, 217),
            (360, 640, 24, 48, 0, 0, 1, 217, 217),
            (360, 640, 24, 48, 0, 0, 1.5, 325, 217),
            (360, 740, 24, 48, 0, 0, 0.78, 247, 317),
            (360, 740, 24, 48, 0, 0, 1, 317, 317),
            (360, 740, 24, 48, 0, 0, 1.5, 332, 221),
            (360, 800, 24, 48, 0, 0, 0.78, 287, 369),
            (360, 800, 24, 48, 0, 0, 1, 332, 332),
            (360, 800, 24, 48, 0, 0, 1.5, 332, 221),
            (384, 400, 0, 48, 0, 0, 0.78, 0, 0),
            (384, 400, 0, 48, 0, 0, 1, 0, 0),
            (384, 400, 0, 48, 0, 0, 1.5, 0, 0),
            (384, 402, 0, 48, 0, 0, 0.78, 0, 0),
            (384, 402, 0, 48, 0, 0, 1, 0, 0),
            (384, 402, 0, 48, 0, 0, 1.5, 0, 0),
            (384, 411, 0, 48, 0, 0, 0.78, 0, 0),
            (384, 411, 0, 48, 0, 0, 1, 0, 0),
            (384, 411, 0, 48, 0, 0, 1.5, 0, 0),
            (384, 412, 0, 0, 0, 0, 0.78, 25, 33),
            (384, 412, 0, 0, 0, 0, 1, 33, 33),
            (384, 412, 0, 0, 0, 0, 1.5, 49, 33),
            (384, 412, 27, 0, 0, 0, 0.78, 12, 16),
            (384, 412, 27, 0, 0, 0, 1, 16, 16),
            (384, 412, 27, 0, 0, 0, 1.5, 24, 16),
            (384, 423, 0, 48, 0, 0, 0.78, 4, 6),
            (384, 423, 0, 48, 0, 0, 1, 6, 6),
            (384, 423, 0, 48, 0, 0, 1.5, 9, 6),
            (384, 428, 0, 0, 0, 0, 0.78, 38, 49),
            (384, 428, 0, 0, 0, 0, 1, 49, 49),
            (384, 428, 0, 0, 0, 0, 1.5, 73, 49),
            (384, 428, 0, 48, 0, 0, 0.78, 8, 11),
            (384, 428, 0, 48, 0, 0, 1, 11, 11),
            (384, 428, 0, 48, 0, 0, 1.5, 16, 11),
            (384, 428, 27, 0, 0, 0, 0.78, 24, 32),
            (384, 428, 27, 0, 0, 0, 1, 32, 32),
            (384, 428, 27, 0, 0, 0, 1.5, 48, 32),
            (384, 559, 0, 48, 0, 0, 0.78, 110, 142),
            (384, 559, 0, 48, 0, 0, 1, 142, 142),
            (384, 559, 0, 48, 0, 0, 1.5, 213, 142),
            (384, 559, 27, 0, 0, 0, 0.78, 127, 163),
            (384, 559, 27, 0, 0, 0, 1, 163, 163),
            (384, 559, 27, 0, 0, 0, 1.5, 244, 163),
            (384, 729, 0, 0, 0, 0, 0.78, 273, 350),
            (384, 729, 0, 0, 0, 0, 1, 350, 350),
            (384, 729, 0, 0, 0, 0, 1.5, 356, 237),
            (384, 856, 24, 48, 0, 0, 0.78, 325, 417),
            (384, 856, 24, 48, 0, 0, 1, 356, 356),
            (384, 856, 24, 48, 0, 0, 1.5, 356, 237),
            (384, 856, 27, 48, 0, 0, 0.78, 322, 414),
            (384, 856, 27, 48, 0, 0, 1, 356, 356),
            (384, 856, 27, 48, 0, 0, 1.5, 356, 237),
            (390, 422, 0, 34, 0, 0, 0.78, 14, 18),
            (390, 422, 0, 34, 0, 0, 1, 18, 18),
            (390, 422, 0, 34, 0, 0, 1.5, 27, 18),
            (390, 422, 24, 0, 0, 0, 0.78, 21, 28),
            (390, 422, 24, 0, 0, 0, 1, 28, 28),
            (390, 422, 24, 0, 0, 0, 1.5, 42, 28),
            (390, 844, 0, 0, 0, 0, 0.78, 355, 456),
            (390, 844, 0, 0, 0, 0, 1, 362, 362),
            (390, 844, 0, 0, 0, 0, 1.5, 362, 241),
            (393, 426, 0, 24, 0, 0, 0.78, 23, 30),
            (393, 426, 0, 24, 0, 0, 1, 30, 30),
            (393, 426, 0, 24, 0, 0, 1.5, 45, 30),
            (393, 426, 0, 48, 0, 0, 0.78, 4, 6),
            (393, 426, 0, 48, 0, 0, 1, 6, 6),
            (393, 426, 0, 48, 0, 0, 1.5, 9, 6),
            (393, 426, 24, 0, 0, 0, 0.78, 23, 30),
            (393, 426, 24, 0, 0, 0, 1, 30, 30),
            (393, 426, 24, 0, 0, 0, 1.5, 45, 30),
            (411, 731, 24, 48, 0, 0, 0.78, 226, 291),
            (411, 731, 24, 48, 0, 0, 1, 291, 291),
            (411, 731, 24, 48, 0, 0, 1.5, 383, 255),
            (412, 457, 0, 48, 0, 0, 0.78, 24, 31),
            (412, 457, 0, 48, 0, 0, 1, 31, 31),
            (412, 457, 0, 48, 0, 0, 1.5, 46, 31),
            (412, 457, 24, 0, 0, 0, 0.78, 42, 55),
            (412, 457, 24, 0, 0, 0, 1, 55, 55),
            (412, 457, 24, 0, 0, 0, 1.5, 82, 55),
            (412, 598, 0, 48, 0, 0, 0.78, 134, 172),
            (412, 598, 0, 48, 0, 0, 1, 172, 172),
            (412, 598, 0, 48, 0, 0, 1.5, 258, 172),
            (412, 598, 24, 0, 0, 0, 0.78, 152, 196),
            (412, 598, 24, 0, 0, 0, 1, 196, 196),
            (412, 598, 24, 0, 0, 0, 1.5, 294, 196),
            (412, 915, 0, 0, 0, 0, 0.78, 384, 492),
            (412, 915, 0, 0, 0, 0, 1, 384, 384),
            (412, 915, 0, 0, 0, 0, 1.5, 384, 256),
            (412, 915, 24, 16, 0, 0, 0.78, 384, 492),
            (412, 915, 24, 16, 0, 0, 1, 384, 384),
            (412, 915, 24, 16, 0, 0, 1.5, 384, 256),
            (427, 640, 0, 0, 0, 0, 0.78, 191, 246),
            (427, 640, 0, 0, 0, 0, 1, 246, 246),
            (427, 640, 0, 0, 0, 0, 1.5, 369, 246),
            (599, 960, 0, 0, 0, 0, 0.78, 397, 509),
            (599, 960, 0, 0, 0, 0, 1, 509, 509),
            (599, 960, 0, 0, 0, 0, 1.5, 571, 380),
            (599, 960, 24, 48, 0, 0, 0.78, 356, 457),
            (599, 960, 24, 48, 0, 0, 1, 457, 457),
            (599, 960, 24, 48, 0, 0, 1.5, 571, 380),
            (600, 960, 0, 0, 0, 0, 0.78, 397, 509),
            (600, 960, 0, 0, 0, 0, 1, 509, 509),
            (600, 960, 0, 0, 0, 0, 1.5, 572, 381),
            (600, 960, 24, 48, 0, 0, 0.78, 356, 457),
            (600, 960, 24, 48, 0, 0, 1, 457, 457),
            (600, 960, 24, 48, 0, 0, 1.5, 572, 381),
            (600, 1400, 24, 48, 0, 0, 0.78, 572, 733),
            (600, 1400, 24, 48, 0, 0, 1, 572, 572),
            (600, 1400, 24, 48, 0, 0, 1.5, 572, 381),
            (673, 841, 0, 0, 0, 0, 0.78, 299, 384),
            (673, 841, 0, 0, 0, 0, 1, 384, 384),
            (673, 841, 0, 0, 0, 0, 1.5, 576, 384),
            (673, 841, 24, 48, 0, 0, 0.78, 258, 332),
            (673, 841, 24, 48, 0, 0, 1, 332, 332),
            (673, 841, 24, 48, 0, 0, 1.5, 498, 332),
            (699, 1100, 24, 48, 0, 0, 0.78, 460, 591),
            (699, 1100, 24, 48, 0, 0, 1, 591, 591),
            (699, 1100, 24, 48, 0, 0, 1.5, 671, 447),
            (700, 1100, 24, 48, 0, 0, 0.78, 460, 591),
            (700, 1100, 24, 48, 0, 0, 1, 591, 591),
            (700, 1100, 24, 48, 0, 0, 1.5, 672, 448),
            (753, 1205, 24, 48, 0, 0, 0.78, 542, 696),
            (753, 1205, 24, 48, 0, 0, 1, 696, 696),
            (753, 1205, 24, 48, 0, 0, 1.5, 725, 483),
            (768, 1024, 0, 0, 0, 0, 0.78, 442, 567),
            (768, 1024, 0, 0, 0, 0, 1, 567, 567),
            (768, 1024, 0, 0, 0, 0, 1.5, 740, 493),
            (768, 1024, 24, 48, 0, 0, 0.78, 401, 515),
            (768, 1024, 24, 48, 0, 0, 1, 515, 515),
            (768, 1024, 24, 48, 0, 0, 1.5, 740, 493),
            (800, 1280, 0, 0, 0, 0, 0.78, 635, 815),
            (800, 1280, 0, 0, 0, 0, 1, 772, 772),
            (800, 1280, 0, 0, 0, 0, 1.5, 772, 514),
            (800, 1280, 24, 48, 0, 0, 0.78, 601, 771),
            (800, 1280, 24, 48, 0, 0, 1, 771, 771),
            (800, 1280, 24, 48, 0, 0, 1.5, 772, 514),
            (852, 883, 0, 0, 0, 0, 0.78, 332, 426),
            (852, 883, 0, 0, 0, 0, 1, 426, 426),
            (852, 883, 0, 0, 0, 0, 1.5, 639, 426),
            (852, 883, 24, 48, 0, 0, 0.78, 291, 374),
            (852, 883, 24, 48, 0, 0, 1, 374, 374),
            (852, 883, 24, 48, 0, 0, 1.5, 561, 374),
            (1024, 1366, 0, 0, 0, 0, 0.78, 709, 909),
            (1024, 1366, 0, 0, 0, 0, 1, 909, 909),
            (1024, 1366, 0, 0, 0, 0, 1.5, 996, 664),
            (1024, 1366, 24, 48, 0, 0, 0.78, 668, 857),
            (1024, 1366, 24, 48, 0, 0, 1, 857, 857),
            (1024, 1366, 24, 48, 0, 0, 1.5, 996, 664),
            (1200, 1920, 24, 48, 0, 0, 0.78, 1094, 1403),
            (1200, 1920, 24, 48, 0, 0, 1, 1172, 1172),
            (1200, 1920, 24, 48, 0, 0, 1.5, 1172, 781),
          ];
      expect(before, hasLength(192));
      for (final (w, h, t, b, l, r, a, bw, bh) in before) {
        final board = at(w, h, t: t, b: b, l: l, r: r, aspect: a).boardRect;
        final where = '$w x $h, bars $t $b $l $r, shape $a';
        expect(board.width, greaterThanOrEqualTo(bw - 0.01), reason: where);
        expect(board.height, greaterThanOrEqualTo(bh - 0.01), reason: where);
      }
    });

    // Upright, 960 high, from 556 wide (where the floor of
    // 80 first holds for the pieces) up to 960: the board
    // never gets smaller as the window gets wider, across
    // the line of 600 too, where the pieces stop at 80 on
    // both sides (issue #2 8081429069). From 961 wide the
    // window is wider than tall and is laid out on its side,
    // under the rule of the first test of this group.
    test('VLS-03 upright, 960 high, 556 to 960 wide: no board gets '
        'smaller as the window gets wider; 564 at 599 and 600 without '
        'bars, 512 with bars of 24 and 48', () {
      for (final (t, b) in <(double, double)>[(0, 0), (24, 48)]) {
        for (final aspect in <double>[0.78, 1, 1.5]) {
          var before = 0.0;
          for (var w = 556.0; w <= 960; w++) {
            final board = at(w, 960, t: t, b: b, aspect: aspect).boardRect;
            expect(
              board.width,
              greaterThanOrEqualTo(before - 0.01),
              reason: 'shape $aspect, $w wide, bars $t $b',
            );
            before = board.width;
          }
        }
      }
      for (final w in <double>[599, 600]) {
        final bare = at(w, 960);
        expect(bare.boardRect.width, closeTo(564, 0.01), reason: '$w');
        expect(bare.pieceCore, closeTo(80, 0.01), reason: '$w');
        final bars = at(w, 960, t: 24, b: 48);
        expect(bars.boardRect.width, closeTo(512, 0.01), reason: '$w bars');
        expect(bars.pieceCore, closeTo(80, 0.01), reason: '$w bars');
      }
    });

    test('VLS-03 on its side, no board gets smaller as the window gets '
        'wider or taller', () {
      for (final aspect in <double>[0.667, 0.78, 1, 1.29, 1.5, 1.82]) {
        for (final (t, l, r) in <(double, double, double)>[
          (0, 0, 0),
          (24, 0, 48),
          (24, 48, 0),
        ]) {
          for (final h in <double>[320, 360, 390, 412, 600, 800]) {
            var before = 0.0;
            for (var w = h + 1; w <= 1400; w++) {
              final board = at(
                w,
                h,
                t: t,
                l: l,
                r: r,
                aspect: aspect,
              ).boardRect.width;
              expect(
                board,
                greaterThanOrEqualTo(before - 0.01),
                reason: 'aspect $aspect, $w x $h, bars $t $l $r',
              );
              before = board;
            }
          }
          for (final w in <double>[568, 640, 731, 800, 915, 1280]) {
            var before = 0.0;
            for (var h = 300.0; h < w; h++) {
              final board = at(
                w,
                h,
                t: t,
                l: l,
                r: r,
                aspect: aspect,
              ).boardRect.width;
              expect(
                board,
                greaterThanOrEqualTo(before - 0.01),
                reason: 'aspect $aspect, $w x $h, bars $t $l $r',
              );
              before = board;
            }
          }
        }
      }
    });

    test('VLS-03 on its side, a tall board takes the free height and a '
        'wide one leaves the name column 100', () {
      // Tall: as tall as the safe height less the mat.
      for (final (w, h, t, r) in <(double, double, double, double)>[
        (640, 360, 24, 48),
        (667, 375, 0, 0),
      ]) {
        final layout = at(w, h, t: t, r: r, aspect: 0.78);
        final safeHeight = h - (t > 8 ? t : 8) - 10;
        expect(
          layout.boardRect.height,
          closeTo(safeHeight - 2 * VintageLayout.matPadding, 1),
          reason: '$w x $h',
        );
      }
      // Wide, on the A23 on its side: 100 left for the
      // name, so the board is 407 wide (it was 379 with
      // 128).
      final a23 = at(784.7, 359.8, aspect: 1.5);
      expect(a23.boardRect.width, closeTo(407, 1));
      expect(a23.matRect.left - a23.safeRect.left - 13, closeTo(100, 1));
      // The square on the A23 is held by the height, as
      // before.
      expect(at(784.7, 359.8).boardRect.width, closeTo(329, 1));
    });

    test('VLS-03 upright, pieces give way where the height holds the '
        'board back', () {
      // Opened folds and tablets: pieces down to 80, the
      // board to the numbers the review measured.
      for (final (w, h, board) in <(double, double, double)>[
        (673, 841, 417),
        (852, 883, 459),
        (600, 960, 512),
        (768, 1024, 576),
      ]) {
        final layout = at(w, h, t: 24, b: h == 960 || h == 1024 ? 48 : 24);
        expect(layout.pieceCore, 80, reason: '$w x $h');
        expect(layout.boardRect.width, closeTo(board, 0.5), reason: '$w x $h');
      }
      // Where the board takes the width, pieces keep
      // their size (800 x 1280: 119, the board at the
      // width).
      final wide = at(800, 1280, t: 24, b: 48);
      expect(wide.pieceCore, greaterThan(110));
      expect(wide.boardRect.width, closeTo(800 - 16 - 12, 0.5));
      // Phones that take the width keep their pieces.
      expect(at(384, 856, t: 27, b: 48).pieceCore, 69);
      expect(at(384, 856, t: 27, b: 48).boardRect.width, 356);
      expect(at(412, 915, t: 24, b: 48).pieceCore, 75);
      // Short phones: a quarter smaller at most, 48 at
      // least; the board grows (360 x 640: 217 to 242,
      // 24% more area).
      final short = at(360, 640, t: 24, b: 48);
      expect(short.pieceCore, 48);
      expect(short.boardRect.width, 242);
      final low = at(411, 731, t: 24, b: 48);
      expect(low.pieceCore, 57);
      expect(low.boardRect.width, 319);
      for (var h = 520.0; h <= 1400; h += 3) {
        for (final w in <double>[320, 360, 384, 411, 480, 600, 673, 800]) {
          if (w >= h) continue;
          final layout = at(w, h, t: 24, b: 48);
          final widest =
              ((((w - 16 - 14 - 3 - 16) - 12) / 3).floorToDouble() / 1.54)
                  .floorToDouble()
                  .clamp(48.0, 120.0);
          expect(layout.pieceCore, greaterThanOrEqualTo(48), reason: '$w x $h');
          expect(
            layout.pieceCore,
            greaterThanOrEqualTo(
              (widest * 0.75).ceilToDouble().clamp(48.0, 80.0) - 0.01,
            ),
            reason: '$w x $h',
          );
          expect(
            layout.pieceCore,
            lessThanOrEqualTo(widest + 0.01),
            reason: '$w x $h',
          );
        }
      }
      // Upright, a taller window never gives a smaller
      // board.
      for (final w in <double>[360, 411, 600, 673, 768, 852]) {
        for (final aspect in <double>[0.78, 1, 1.5]) {
          var before = 0.0;
          for (var h = w + 1; h <= 1400; h++) {
            final board = at(
              w,
              h,
              t: 24,
              b: 48,
              aspect: aspect,
            ).boardRect.width;
            expect(
              board,
              greaterThanOrEqualTo(before - 0.01),
              reason: 'aspect $aspect, $w x $h',
            );
            before = board;
          }
        }
      }
    });

    test('VLS-03 finished, the painting as large as the board was', () {
      // On its side: never smaller than the mat in play
      // while the story keeps 360.
      for (final (w, h, aspect, story) in <(double, double, double, double)>[
        (1280, 800, 1, 451),
        (1280, 800, 1.5, 366),
        (1024, 768, 1, 360),
        (960, 600, 1, 360),
        (1366, 1024, 1, 388),
      ]) {
        final layout = at(w, h, t: 24, b: h == 1024 ? 24 : 48, aspect: aspect);
        expect(layout.storyRect.width, closeTo(story, 1), reason: '$w x $h');
        expect(
          layout.doneMatRect.width,
          greaterThanOrEqualTo(layout.matRect.width - 0.5),
          reason: '$w x $h',
        );
      }
      // Elsewhere on its side the story keeps 360, or
      // what the half split gave it where that was less.
      for (var w = 560.0; w <= 1400; w += 7) {
        for (final h in <double>[320, 412, 600, 800]) {
          if (w <= h) continue;
          final layout = at(w, h, t: 24, r: 48);
          final safeWidth = w - 14 - 48;
          final half = ((safeWidth - 60 - 13) / 2).floorToDouble();
          final p = half < h - 24 - 10 ? half : h - 24 - 10;
          expect(
            layout.storyRect.width,
            greaterThanOrEqualTo((p < 360 ? p : 360) - 1),
            reason: '$w x $h',
          );
        }
      }
      // Upright, on folds and tablets: the painting as
      // tall as the mat was; the story takes the rest.
      for (final (w, h, b, story) in <(double, double, double, double)>[
        (673, 841, 24, 352),
        (852, 883, 24, 352),
        (600, 960, 48, 352),
        (768, 1024, 48, 352),
        (800, 1280, 48, 412),
      ]) {
        final layout = at(w, h, t: 24, b: b);
        expect(layout.storyRect.height, closeTo(story, 1), reason: '$w x $h');
        expect(
          layout.doneMatRect.height,
          greaterThanOrEqualTo(layout.matRect.height - 0.5),
          reason: '$w x $h',
        );
      }
      // Phones keep 52% (the A23: 406).
      expect(at(384, 856, t: 27, b: 48).storyRect.height, closeTo(406, 1));
      expect(at(360, 800, t: 24, b: 48).storyRect.height, closeTo(379, 1));
    });
  });
}
