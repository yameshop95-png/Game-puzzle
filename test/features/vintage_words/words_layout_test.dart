// Where things stand on the Words screen, for every
// painting of the game's own data, on phones, folded
// phones and tablets, both ways, at the phone's own text
// size and at large ones
// (lib/features/vintage_words/words_layout.dart).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/word/sentence.dart';
import 'package:game_puzzle/features/vintage_play/vintage_chrome.dart';
import 'package:game_puzzle/features/vintage_play/vintage_geometry.dart';
import 'package:game_puzzle/features/vintage_play/vintage_name.dart';
import 'package:game_puzzle/features/vintage_words/words_layout.dart';
import 'package:game_puzzle/features/vintage_words/words_type.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import 'words_test_harness.dart';

const _base = wordsTestBase;
const _type = WordsType(base: _base);
final Map<String, double> _ems = <String, double>{};
double _em(String word) => _ems.putIfAbsent(word, () => _type.em(word));

const _devices = <Device>[
  a23Up,
  a23Side,
  a23Portrait,
  a23Landscape,
  mockPortrait,
  mockLandscape,
  barsPortrait,
  barsLandscape,
  tabletPortrait,
  tabletLandscape,
  Device('320x568', Size(320, 568)),
  Device('568x320', Size(568, 320)),
  Device('360x640', Size(360, 640), top: 24),
  Device('fold 673x841', Size(673, 841), top: 24),
  Device('fold 841x673', Size(841, 673), top: 24),
  // The two tablet widths of harness/thresholds.yaml.
  Device('834x1112', Size(834, 1112), top: 24),
  Device('1112x834', Size(1112, 834), top: 24),
  Device('600x960', Size(600, 960), top: 24),
  Device('960x600', Size(960, 600), top: 24),
];

WordsLayout _layout(
  PuzzleAsset painting,
  double aspect,
  double? whole,
  Device device, {
  double text = 1,
}) {
  final sentence = Sentence.parse(painting.textEnWord!);
  final widths = [for (final token in sentence.tokens) _em(token.text)];
  final widest = widths.reduce((a, b) => a > b ? a : b);
  final grid = wordsGridFor(
    count: widths.length,
    widest: widest,
    aspect: aspect,
  );
  final tablet = device.size.shortestSide >= 600;
  final scaler = TextScaler.linear(
    text,
  ).clamp(maxScaleFactor: vintageChromeTextCap);
  return wordsLayoutFor(
    WordsScreen(
      size: device.size,
      insets: (
        left: device.left,
        top: device.top,
        right: device.right,
        bottom: device.bottom,
      ),
      rows: grid.rows,
      columns: grid.columns,
      widths: widths,
      aspect: aspect,
      wholeAspect: whole,
      textScale: text,
      labelScale: text.clamp(1.0, vintageChromeTextCap),
    ),
    nameHeight: (width) => VintagePortraitName.oneLineHeight(
      title: painting.title,
      kicker: VintagePortraitName.kickerFor(
        'Landmarks',
        widths.length,
        unit: 'words',
      ),
      width: width,
      base: _base,
      scaler: scaler,
      largest: tablet ? 26 : 21,
    ),
    nameWidth: (height) => math.max(
      VintageLandscapeName.neededWidth(
        painting.title,
        scaler,
        height,
        base: _base,
      ),
      VintageLandscapeName.themeWidth(
            painting.theme,
            scaler,
            base: _base,
          ).ceilToDouble() +
          1,
    ),
  );
}

/// Half a screen, or a small window. The board is as small
/// as that leaves it, too small to play on under a long
/// name, as on the Jigsaw's screen; still nothing lies on
/// anything else.
const _windows = <Device>[
  Device('384x400', Size(384, 400), top: 24),
  Device('360x380', Size(360, 380)),
  Device('412x440', Size(412, 440), bottom: 16),
  Device('500x360', Size(500, 360)),
  Device('420x400', Size(420, 400)),
  Device('800x620', Size(800, 620)),
];

void main() {
  late List<PuzzleAsset> paintings;

  /// The shape of every painting's picture.
  late Map<String, double> shapes;

  setUpAll(() async {
    await loadGameFonts();
    paintings = await gamePaintings();
    shapes = await paintingShapes(paintings);
  });

  /// The shapes a painting's board can take: the square of
  /// a cut painting, and for the others both ends of what
  /// is allowed, so that no picture has to be read here.
  List<double> shapesOf(PuzzleAsset painting) =>
      painting.jigsawFraming == JigsawFraming.focalCrop
      ? const [1]
      : const [1 / kVintageMaxBoardRatio, 1, kVintageMaxBoardRatio];

  for (final text in const [1.0, 1.3, 2.0]) {
    for (final device in [..._devices, ..._windows]) {
      final window = _windows.contains(device);
      test('UNIT-WJA-14 ${device.name}, text x$text: every painting', () {
        final screen = Offset.zero & device.size;
        for (final painting in paintings) {
          for (final aspect in shapesOf(painting)) {
            final layout = _layout(
              painting,
              aspect,
              aspect,
              device,
              text: text,
            );
            final why = '${painting.id} at $aspect';
            final safe = layout.safeRect.inflate(0.01);

            // Nothing leaves the screen, and nothing lies on
            // anything else.
            final parts = <String, Rect>{
              'menu': layout.menuRect,
              'name': layout.nameRect,
              'mat': layout.matRect,
              'tray': layout.trayRect,
              'preview': Rect.fromCenter(
                center: layout.previewCenter,
                width: 48,
                height: 48,
              ),
              'badge': Rect.fromCenter(
                center: layout.badgeCenter,
                width: 64,
                height: 64,
              ),
              'hint': Rect.fromCenter(
                center: layout.hintCenter,
                width: 48,
                height: 48,
              ),
            };
            for (final MapEntry(key: name, value: rect) in parts.entries) {
              expect(
                rect.left,
                greaterThanOrEqualTo(safe.left),
                reason: '$why $name',
              );
              expect(
                rect.right,
                lessThanOrEqualTo(safe.right),
                reason: '$why $name',
              );
              expect(
                rect.top,
                greaterThanOrEqualTo(safe.top),
                reason: '$why $name',
              );
              expect(
                rect.bottom,
                lessThanOrEqualTo(safe.bottom),
                reason: '$why $name',
              );
            }
            final names = parts.keys.toList();
            for (var i = 0; i < names.length; i++) {
              for (var j = i + 1; j < names.length; j++) {
                final a = parts[names[i]]!.deflate(0.01);
                final b = parts[names[j]]!.deflate(0.01);
                expect(
                  a.overlaps(b),
                  isFalse,
                  reason: '$why ${names[i]} $a on ${names[j]} $b',
                );
              }
            }

            // The board: its shape, and a place for every
            // word, the first at the top left.
            if (window && layout.boardRect.width < 40) continue;
            expect(
              layout.boardRect.width,
              greaterThanOrEqualTo(window ? 40 : 100),
              reason: why,
            );
            expect(
              layout.boardRect.width / layout.boardRect.height,
              closeTo(aspect, 0.001),
              reason: why,
            );
            expect(
              layout.rows * layout.columns,
              greaterThanOrEqualTo(layout.count),
            );
            expect(
              (layout.rows - 1) * layout.columns,
              lessThan(layout.count),
              reason: '$why: no empty row',
            );
            for (var place = 0; place < layout.count; place++) {
              expect(layout.placeAt(layout.placeRect(place).center), place);
            }
            if (layout.count < layout.rows * layout.columns) {
              expect(
                layout.placeAt(layout.placeRect(layout.count).center),
                isNull,
                reason: '$why: what is left over is no place',
              );
            }

            // Every word fits its place and its piece whole.
            final ems = layout.screen.widths;
            for (final em in ems) {
              final board = layout.boardFontOf(em);
              final tray = layout.trayFontOf(em);
              expect(
                (em + WordsType.stripPad) * board,
                lessThanOrEqualTo(layout.cell.width - 9.99),
                reason: why,
              );
              expect(
                board * WordsType.stripTall,
                lessThanOrEqualTo(layout.cell.height),
              );
              expect(
                (em + WordsType.trayStripPad) * tray,
                lessThanOrEqualTo(layout.piece.width - 7.99),
                reason: why,
              );
              expect(
                tray * WordsType.stripTall,
                lessThanOrEqualTo(layout.piece.height - 5.99),
              );
            }

            // The tray: a piece and its knob stand clear of
            // the keys under the row, and the arrows are
            // touched on 48 at least, inside the tray.
            final well = layout.wellRect;
            final slots = layout.slots(ems.length, 0);
            // One size for every word, and 48 at least for a
            // finger, no two on the same spot.
            for (final slot in slots) {
              expect(slot.width, closeTo(layout.piece.width, 1e-6));
              expect(slot.height, closeTo(layout.piece.height, 1e-6));
              final touch = layout.touchOf(slot);
              expect(touch.width, greaterThanOrEqualTo(47.99));
              expect(touch.height, greaterThanOrEqualTo(47.99));
            }
            for (var i = 1; i < slots.length; i++) {
              expect(
                layout
                    .touchOf(slots[i - 1])
                    .deflate(0.01)
                    .overlaps(layout.touchOf(slots[i]).deflate(0.01)),
                isFalse,
                reason: why,
              );
            }
            if (!layout.landscape) {
              expect(slots.first.top, greaterThanOrEqualTo(well.top));
              expect(
                slots.first.bottom + layout.trayKnob * 0.2,
                lessThanOrEqualTo(well.bottom + 0.01),
                reason: why,
              );
              expect(
                layout.arrowBackRect.top,
                greaterThanOrEqualTo(well.bottom),
              );
            }
            for (final arrow in [
              layout.arrowBackRect,
              layout.arrowForwardRect,
            ]) {
              final touch = layout.arrowTouchRect(arrow);
              expect(touch.width, greaterThanOrEqualTo(48));
              expect(touch.height, greaterThanOrEqualTo(48));
              expect(
                layout.trayRect.inflate(0.01).contains(touch.topLeft),
                isTrue,
              );
              expect(
                layout.trayRect.inflate(0.01).contains(touch.bottomRight),
                isTrue,
                reason: '$why $touch in ${layout.trayRect}',
              );
            }
            // Scrolled to its end, the last piece is in full
            // view.
            final end = layout
                .slots(ems.length, layout.maxTrayScroll(ems.length))
                .last;
            if (layout.landscape) {
              expect(end.bottom, lessThanOrEqualTo(well.bottom - 43.99));
            } else {
              expect(end.right, lessThanOrEqualTo(well.right));
            }

            // The finish: the painting and its story, on the
            // screen and apart.
            final done = layout.done;
            expect(done.matRect.overlaps(done.storyRect), isFalse, reason: why);
            for (final rect in [done.matRect, done.storyRect]) {
              expect(
                screen.inflate(0.01).contains(rect.topLeft),
                isTrue,
                reason: why,
              );
              expect(
                screen.inflate(0.01).contains(rect.bottomRight),
                isTrue,
                reason: '$why $rect',
              );
            }
          }
        }
      });
    }
  }

  // How large the smallest word is drawn, with every
  // painting at the shape its picture has: what the layout
  // gives today, rounded down to a tenth. First at the
  // phone's own text size, then at larger ones.
  for (final (device, plain, larger) in const [
    (a23Up, (15.3, 13.0), (15.3, 16.3)),
    (a23Side, (13.6, 13.0), (13.6, 13.5)),
    (a23Portrait, (15.0, 13.0), (14.0, 14.9)),
    (a23Landscape, (13.3, 13.0), (13.3, 13.5)),
    (mockPortrait, (15.6, 13.0), (15.6, 16.6)),
    (mockLandscape, (14.6, 13.0), (14.6, 14.0)),
    (tabletPortrait, (27.0, 20.8), (35.0, 27.1)),
    (tabletLandscape, (27.0, 16.2), (32.8, 21.1)),
    (Device('360x640', Size(360, 640), top: 24), (10.4, 13.0), (10.2, 13.0)),
    (
      Device('360x640 bars', Size(360, 640), top: 24, bottom: 48),
      (10.1, 13.0),
      (10.0, 13.0),
    ),
    (Device('640x360', Size(640, 360)), (9.5, 10.7), (9.5, 10.6)),
    (Device('568x320', Size(568, 320)), (6.0, 9.8), (6.0, 9.2)),
    (
      Device('fold 841x673', Size(841, 673), top: 24),
      (17.4, 11.9),
      (17.4, 11.9),
    ),
  ]) {
    test('UNIT-WJA-15 ${device.name}: no word is drawn smaller than '
        '${plain.$1} on the board or ${plain.$2} in the tray; ${larger.$1} '
        'and ${larger.$2} at a larger text size', () async {
      for (final (text, (onBoard, inTray)) in [
        (1.0, plain),
        (1.3, larger),
        (2.0, larger),
      ]) {
        for (final painting in paintings) {
          final whole = shapes[painting.id]!;
          final layout = _layout(
            painting,
            painting.jigsawFraming == JigsawFraming.focalCrop
                ? 1
                : whole.clamp(1 / kVintageMaxBoardRatio, kVintageMaxBoardRatio),
            whole,
            device,
            text: text,
          );
          final ems = layout.screen.widths;
          expect(
            ems.map(layout.boardFontOf).reduce(math.min),
            greaterThanOrEqualTo(onBoard - 0.001),
            reason: '${painting.id} x$text, on the board',
          );
          expect(
            ems.map(layout.trayFontOf).reduce(math.min),
            greaterThanOrEqualTo(inTray - 0.001),
            reason: '${painting.id} x$text, in the tray',
          );
        }
      }
    });
  }

  /// The layout of [painting] at the shape its picture has,
  /// or, with [short], of the same grid with words that all
  /// fit the plainest tray.
  WordsLayout realLayout(
    PuzzleAsset painting,
    Device device, {
    double text = 1,
    bool short = false,
  }) {
    final whole = shapes[painting.id]!;
    final layout = _layout(
      painting,
      painting.jigsawFraming == JigsawFraming.focalCrop
          ? 1
          : whole.clamp(1 / kVintageMaxBoardRatio, kVintageMaxBoardRatio),
      whole,
      device,
      text: text,
    );
    if (!short) return layout;
    final screen = layout.screen;
    return wordsLayoutFor(
      WordsScreen(
        size: screen.size,
        insets: screen.insets,
        rows: screen.rows,
        columns: screen.columns,
        widths: [for (final _ in screen.widths) 1],
        aspect: screen.aspect,
        wholeAspect: screen.wholeAspect,
        textScale: screen.textScale,
        labelScale: screen.labelScale,
      ),
      nameHeight: (_) => layout.nameRect.height,
      nameWidth: (_) => layout.nameRect.width,
    );
  }

  for (final (device, wide, most) in const [
    (a23Up, 96.0, 110),
    (a23Side, 79.0, 80),
    (mockPortrait, 96.0, 110),
    (mockLandscape, 79.0, 80),
    (Device('440x821', Size(440, 821)), 96.0, 110),
  ]) {
    test('UNIT-WJA-37 ${device.name}: the pieces in the tray are one size, '
        '$wide wide and never larger than a place, so that a piece only '
        'grows in the hand; other than that only under a place too small, or '
        'for a word that would be set under 13', () {
      var plain = 0;
      for (final painting in paintings) {
        final layout = realLayout(painting, device);
        final piece = layout.piece;
        final cell = layout.cell;
        final why = '${painting.id}: $piece in $cell';
        expect(piece.width, lessThanOrEqualTo(cell.width), reason: why);
        expect(piece.height, lessThanOrEqualTo(cell.height), reason: why);
        expect(piece.height, inInclusiveRange(32, 48), reason: why);
        if (piece.width == wide) plain++;
        if (piece.width < wide) {
          expect(cell.width * 0.84, lessThan(wide), reason: why);
        }
        if (piece.width > wide) {
          final longest = layout.screen.widths.reduce(math.max);
          expect(
            (wide - 8) / (longest + WordsType.trayStripPad),
            lessThan(13),
            reason: why,
          );
          expect(piece.width, lessThanOrEqualTo(112), reason: why);
        }
      }
      expect(plain, greaterThanOrEqualTo(most));
    });
  }

  test('UNIT-WJA-39 on every phone, at every text size: a piece of the tray '
      'is wider than a place only as far as sets its longest word at 13, and '
      'a text size never makes it so', () {
    for (final device in const [
      a23Up,
      a23Side,
      Device('360x640', Size(360, 640), top: 24),
      Device('640x360', Size(640, 360)),
      Device('320x568', Size(320, 568)),
      Device('568x320', Size(568, 320)),
    ]) {
      for (final text in const [1.0, 1.3, 2.0]) {
        for (final painting in paintings) {
          final layout = realLayout(painting, device, text: text);
          final piece = layout.piece.width;
          if (piece <= layout.cell.width) continue;
          final longest = layout.screen.widths.reduce(math.max);
          expect(
            // Less the part of a pixel the width is rounded by.
            WordsPieceSize.longestIn(piece - 1, longest),
            lessThanOrEqualTo(13),
            reason: '${device.name} x$text ${painting.id}',
          );
        }
      }
    }
  });

  for (final device in const [
    a23Side,
    mockLandscape,
    tabletLandscape,
    Device('640x360', Size(640, 360)),
    Device('568x320', Size(568, 320)),
    Device('fold 841x673', Size(841, 673), top: 24),
  ]) {
    for (final text in const [1.0, 1.3, 2.0]) {
      test('UNIT-WJA-38 ${device.name}, text x$text: a long word costs the '
          'board a tenth of its width at most, and only as long as it is set '
          'smaller in the tray than on the board', () {
        for (final painting in paintings) {
          final layout = realLayout(painting, device, text: text);
          final plain = realLayout(painting, device, text: text, short: true);
          final board = layout.boardRect.width;
          final most = plain.boardRect.width;
          final why = '${painting.id}: $board of $most';
          expect(board, greaterThanOrEqualTo(most * 0.9 - 0.5), reason: why);
          if (board < most - 1) {
            final longest = layout.screen.widths.reduce(math.max);
            expect(
              layout.trayFontOf(longest),
              lessThanOrEqualTo(layout.boardFontOf(longest) + 0.5),
              reason: why,
            );
          }
        }
      });
    }
  }

  test(
    'UNIT-WJA-16 the name goes beside the menu key only where the words on '
    'the board would be too small under it: never on the A23 or a usual phone',
    () async {
      for (final (device, most) in const [
        (a23Up, 0),
        (mockPortrait, 0),
        (barsPortrait, 0),
        (Device('360x640', Size(360, 640), top: 24), 5),
      ]) {
        for (final text in const [1.0, 1.3, 2.0]) {
          var beside = 0;
          for (final painting in paintings) {
            final whole = shapes[painting.id]!;
            final layout = _layout(
              painting,
              painting.jigsawFraming == JigsawFraming.focalCrop
                  ? 1
                  : whole.clamp(
                      1 / kVintageMaxBoardRatio,
                      kVintageMaxBoardRatio,
                    ),
              whole,
              device,
              text: text,
            );
            if (layout.nameRect.top < layout.menuRect.bottom) beside++;
          }
          expect(
            beside,
            lessThanOrEqualTo(most),
            reason: '${device.name} x$text',
          );
        }
      }
    },
  );
}
