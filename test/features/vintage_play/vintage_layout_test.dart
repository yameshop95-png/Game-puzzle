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
      _expectRect(
        l.doneMatRect,
        const Rect.fromLTRB(14, 74.5, 663, 723.5),
        'done mat',
      );
      // Round 13 (chat, 24 Dec 2026, 10:40 PM: "21 cho
      // tablet lớn"): a large tablet's story runs the whole
      // safe height on its side; it stood at 104.5 to
      // 693.5. Its width and the painting stay.
      _expectRect(l.storyRect, const Rect.fromLTRB(676, 8, 1266, 790), 'story');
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
      (mockPortrait, 0.52),
      (barsPortrait, 0.52),
    ]) {
      test('VLS-01 ${device.name}: the finished story keeps '
          '${(share * 100).round()}% of the height, the painting the rest', () {
        final l = layoutFor(device, 4, wholeAspect: 1);
        final h = l.safeRect.height;
        final least = (h * share).roundToDouble().clamp(300.0, h);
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
}
