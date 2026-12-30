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

const _type = WordsType();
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

/// The type of everything that names none of its own, as
/// the app sets it.
const _base = TextStyle(fontFamily: 'Atkinson Hyperlegible');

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

  setUpAll(() async {
    await loadGameFonts();
    paintings = await gamePaintings();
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
                (em + WordsType.stripPad) * tray,
                lessThanOrEqualTo(layout.pieceWidth(em) - 9.99),
                reason: why,
              );
              expect(layout.pieceWidth(em), greaterThanOrEqualTo(48));
            }
            expect(layout.pieceHeight, greaterThanOrEqualTo(48));

            // The tray: a piece and its knob stand clear of
            // the keys under the row, and the arrows are
            // touched on 48 at least, inside the tray.
            final well = layout.wellRect;
            final slots = layout.slots(ems, 0);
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
            final end = layout.slots(ems, layout.maxTrayScroll(ems)).last;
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
    (a23Up, (15.4, 17.5), (15.4, 22.7)),
    (a23Side, (13.7, 13.4), (13.7, 12.9)),
    (a23Portrait, (14.8, 17.5), (14.0, 22.7)),
    (a23Landscape, (13.3, 13.4), (13.3, 12.9)),
    (mockPortrait, (15.7, 17.5), (15.7, 22.7)),
    (mockLandscape, (14.7, 15.7), (14.7, 15.7)),
    (tabletPortrait, (27.0, 24.8), (35.1, 32.2)),
    (tabletLandscape, (27.0, 14.7), (33.0, 14.7)),
    (Device('360x640', Size(360, 640), top: 24), (10.2, 17.5), (10.5, 17.5)),
    (
      Device('360x640 bars', Size(360, 640), top: 24, bottom: 48),
      (10.2, 18.5),
      (10.0, 18.5),
    ),
    (Device('640x360', Size(640, 360)), (9.4, 10.7), (9.8, 9.2)),
    (Device('568x320', Size(568, 320)), (6.0, 7.9), (6.0, 7.9)),
  ]) {
    test('UNIT-WJA-15 ${device.name}: no word is drawn smaller than '
        '${plain.$1} on the board or ${plain.$2} in the tray; ${larger.$1} '
        'and ${larger.$2} at a larger text size', () async {
      final shapes = await paintingShapes(paintings);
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

  test(
    'UNIT-WJA-16 the name goes beside the menu key only where the words on '
    'the board would be too small under it: never on the A23 or a usual phone',
    () async {
      final shapes = await paintingShapes(paintings);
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
