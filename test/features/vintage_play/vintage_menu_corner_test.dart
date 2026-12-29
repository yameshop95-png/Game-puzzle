// VMC — the corner of the play screen's menu key. Until
// now the one menu key (round 13 of PR #205) stood in
// the top left both ways. The final drawing of 22 Dec
// 2026 had it top left on its side and top right
// upright, and the players chose that in the chat on
// 29 Dec 2026: upright the key goes to the top right,
// on its side it stays where it is ("Chỉ màn dọc góc
// phải, màn ngang giữ nguyên"). Chat words, not a §0 of
// Paul's.
//
// The layout decides upright or on its side once
// ([VintageLayout.landscape]); folds, tablets and split
// windows go by the same rule. Nothing else on the
// screen moves: upright the name stays centred between
// the key and the place kept clear on the other side,
// 44 each, and where a long name needs the room of the
// kept place (review of 586b21e, PR205E-01 and 02) it
// takes the side away from the key. The menu box hangs
// under the key, now against the right edge; on its
// side it still stands to the right of the key.
//
// These tests are written and locked by the same
// session that wrote the code: not independent, and
// they need a code owner's review.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import 'vintage_test_harness.dart';

const _sheet = ValueKey<String>('vintage-layer-menu-sheet');
const _nameKey = ValueKey<String>('vintage-portrait-name');

/// Upright windows: phones, the A23 with and without its
/// bars, a phone with a side bar, the A23's halves of a
/// split screen, folds and tablets.
const _upright = <Device>[
  mockPortrait,
  a23Portrait,
  Device('384x856 bars', Size(384, 856), top: 27, bottom: 48),
  Device('440x821', Size(440, 821)),
  Device('412x915 bars', Size(412, 915), top: 24, bottom: 16),
  Device('412x915 side bar', Size(412, 915), top: 24, right: 32),
  Device('320x533', Size(320, 533)),
  Device('A23 split 384x428 bar', Size(384, 428), top: 27),
  Device('A23 split 384x402 nav', Size(384, 402), bottom: 48),
  Device('360x380 nav', Size(360, 380), bottom: 48),
  Device('fold 673x841 bars', Size(673, 841), top: 24, bottom: 16),
  Device('600x960 bars', Size(600, 960), top: 24, bottom: 48),
  Device('768x1024', Size(768, 1024)),
  tabletPortrait,
];

/// Windows on their side, a third of a split screen
/// among them.
const _onItsSide = <Device>[
  mockLandscape,
  a23Landscape,
  Device('915x412 bars', Size(915, 412), top: 24, left: 32, bottom: 16),
  Device('915x412 right bar', Size(915, 412), top: 24, right: 48),
  Device('640x360', Size(640, 360)),
  Device('568x320', Size(568, 320)),
  Device('533x320 bars', Size(533, 320), top: 24, left: 48),
  Device('split 457x412 bars', Size(457, 412), top: 24, bottom: 16),
  Device('third 384x293 bar', Size(384, 293), top: 27),
  Device('fold 841x673', Size(841, 673)),
  tabletLandscape,
];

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

/// Every painting's name in the game, longest first.
List<String> _namesLongestFirst() {
  final entries =
      jsonDecode(File('content/manifest.json').readAsStringSync())
          as List<dynamic>;
  return <String>[
    for (final entry in entries)
      (entry as Map<String, dynamic>)['title'] as String,
  ]..sort((a, b) => b.length.compareTo(a.length));
}

/// Where the key is, and what stays clear around it,
/// checked on the layout itself.
void _expectCorner(VintageLayout l, String why) {
  final safe = l.safeRect;
  final key = l.backRect;
  if (l.landscape) {
    // On its side: as before, top left, 48.
    expect(
      key,
      Rect.fromLTWH(safe.left, safe.top, 48, 48),
      reason: '$why: on its side, top left',
    );
    expect(l.restartRect, Rect.zero, reason: why);
    return;
  }
  // Upright: top right, 40, 6 under the top of the safe
  // area; the place kept clear is now top left.
  expect(
    key,
    Rect.fromLTWH(safe.right - 40, safe.top + 6, 40, 40),
    reason: '$why: upright, top right',
  );
  expect(
    l.restartRect,
    Rect.fromLTWH(safe.left, safe.top + 6, 40, 40),
    reason: '$why: the place kept clear, top left',
  );
  if (l.titleRect.isEmpty) return;
  // The name never reaches the key. Beside it, it keeps
  // 44 clear on the key's side (52, 12 from the key's
  // drawing, where its smallest size allows). Wholly
  // under it, its area starting
  // [VintageLayout.portraitNameUnderKey] down, it keeps
  // [VintageLayout.portraitNameUnderKeyInset] on each
  // side (chat, 29 Dec 2026: the name stood too close to
  // the key).
  final under =
      l.titleRect.top >= safe.top + VintageLayout.portraitNameUnderKey - 0.01;
  expect(
    safe.right - l.titleRect.right,
    greaterThanOrEqualTo(
      (under ? VintageLayout.portraitNameUnderKeyInset : 44) - 0.01,
    ),
    reason: '$why: the name keeps clear of the key',
  );
  if (under) {
    expect(
      l.titleRect.top - key.bottom,
      greaterThanOrEqualTo(6 - 0.01),
      reason: '$why: under the key',
    );
  }
  expect(
    l.titleRect.left - safe.left,
    greaterThanOrEqualTo(4 - 0.01),
    reason: '$why: the name inside the safe area',
  );
  expect(l.titleRect.overlaps(key), isFalse, reason: why);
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

  group('VMC-01 the layout: the key top right upright, top left on its '
      'side', () {
    for (final device in <Device>[..._upright, ..._onItsSide]) {
      for (final grid in const <int>[3, 6]) {
        test('VMC-01 ${device.name}, $grid x $grid', () {
          final l = layoutFor(device, grid);
          expect(l.landscape, device.landscape, reason: device.name);
          _expectCorner(l, device.name);
          // Upright the name is centred between the key and
          // the place kept clear: 44 on each side.
          if (!l.landscape && !l.titleRect.isEmpty) {
            expect(
              l.titleRect.left - l.safeRect.left,
              closeTo(l.safeRect.right - l.titleRect.right, 0.01),
              reason: '${device.name}: centred',
            );
          }
        });
      }
    }
  });

  group('VMC-02 on screen: the key and its box', () {
    for (final device in <Device>[
      a23Portrait,
      const Device('440x821', Size(440, 821)),
      barsPortrait,
      tabletPortrait,
      a23Landscape,
      barsLandscape,
    ]) {
      for (final dark in <bool>[false, true]) {
        testWidgets('VMC-02 ${device.name}${dark ? ' dark' : ''}: the key '
            'where the layout says; the box opens from it and closes on '
            'a second press', (tester) async {
          await pumpVintage(tester, device: device, dark: dark);
          await frames(tester, 600);
          final layout = liveLayout(tester);
          _expectCorner(layout, device.name);
          expect(tester.getCenter(find.byKey(menuKey)), layout.backRect.center);
          final touch = tester.getRect(find.byKey(menuKey));
          expect(touch.width, greaterThanOrEqualTo(48));
          await openMenu(tester);
          final sheet = tester.getRect(find.byKey(_sheet));
          final safe = layout.safeRect;
          if (layout.landscape) {
            // As before: to the right of the key, from the
            // top.
            expect(sheet.left, layout.backRect.right + 8);
            expect(sheet.top, safe.top);
          } else {
            // Under the key, against the right edge.
            expect(sheet.top - layout.backRect.bottom, 4);
            expect(sheet.right, closeTo(safe.right, 0.01));
          }
          expect(safe.inflate(0.01).contains(sheet.topLeft), isTrue);
          expect(safe.inflate(0.01).contains(sheet.bottomRight), isTrue);
          // A second press on the key closes the box.
          await tester.tapAt(layout.backRect.center);
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byKey(_sheet), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('VMC-03 upright, the name never reaches the key', () {
    // The longest names, at the text sizes and in the
    // windows where a name takes the room kept clear
    // (the A23's lower half with bold text; 360 x 380 over
    // a navigation bar), and on the A23 and at 440 x 821.
    final names = _namesLongestFirst().take(6).toList();
    for (final (device, scale, bold) in <(Device, double, bool)>[
      (a23Portrait, 1, false),
      (a23Portrait, 2, false),
      (const Device('440x821', Size(440, 821)), 1, false),
      (const Device('440x821', Size(440, 821)), 1.35, true),
      (
        const Device('A23 split 384x402 nav', Size(384, 402), bottom: 48),
        1,
        true,
      ),
      (const Device('360x380 nav', Size(360, 380), bottom: 48), 1, false),
      (const Device('360x380 nav', Size(360, 380), bottom: 48), 2, false),
    ]) {
      testWidgets('VMC-03 ${device.name} at text size $scale'
          '${bold ? ', bold' : ''}: the name centred in its place, clear of '
          'the key and of where it is touched', (tester) async {
        var tookTheFarSide = 0;
        for (final name in names) {
          await pumpVintage(
            tester,
            device: device,
            asset: _named(name),
            textScale: scale,
            boldText: bold,
          );
          final layout = liveLayout(tester);
          _expectCorner(layout, '${device.name}: $name');
          final finder = find.byKey(_nameKey);
          if (finder.evaluate().isEmpty) {
            await leaveScreen(tester);
            continue;
          }
          final drawn = tester.getRect(finder);
          final key = tester.getRect(find.byKey(menuKey));
          expect(drawn.overlaps(key), isFalse, reason: name);
          expect(drawn.left, greaterThanOrEqualTo(layout.titleRect.left - 0.5));
          expect(drawn.right, lessThanOrEqualTo(layout.titleRect.right + 0.5));
          expect(
            drawn.center.dx,
            closeTo(layout.titleRect.center.dx, 0.5),
            reason: '$name: centred in its place',
          );
          // The last resort: 4 from the safe edge (under
          // the key the name keeps 12, and that is not it).
          if (layout.titleRect.left - layout.safeRect.left < 11.99) {
            tookTheFarSide++;
          }
          expect(tester.takeException(), isNull, reason: name);
          await leaveScreen(tester);
        }
        // Where the name needs the kept place (there, the
        // longest names), it takes the side away from the
        // key.
        if (device.size == const Size(360, 380) ||
            (device.size == const Size(384, 402) && bold)) {
          expect(tookTheFarSide, greaterThan(0), reason: device.name);
        }
      });
    }
  });
}
