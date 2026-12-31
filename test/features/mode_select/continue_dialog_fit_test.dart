// The Continue/New game popup (contract SAVE-1 §2.3,
// OP-3(a): the picture, the progress and the two buttons)
// on every window the game is checked on, opened the way
// the shell opens it: showDialog over a screen, with the
// system bars taken off.
//
// What the player must get (ux_rubric §3, thresholds
// touch_target_dp 56, spacing_min_dp 12 and
// text_scale_test 2.0): nothing overflows; the two
// buttons are whole, 56 tall, 12 apart, inside the safe
// area and half the popup each; the picture stands in
// the middle, in view from the start, with the progress
// piece on its lower right corner, clear of the popup's
// edge, the name and the buttons. On the A23 and the
// iPhone, at the normal text size, every painting's
// whole name is in view too; where the text size or the
// window leaves too little room for it, the name
// scrolls. Only in the tiniest windows does everything
// above the buttons scroll.
//
// The two locked goldens (SAV1-G-01/02) hold the look;
// this file holds the fit, and progress_piece_test.dart
// how the piece shows the percent.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';
import 'package:game_puzzle/features/mode_select/progress_piece.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

const _eps = 0.5;

/// A 1x1 PNG.
final _image = MemoryImage(
  Uri.parse(
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  ).data!.contentAsBytes(),
);

/// A window and the system bars inside it.
class _Window {
  const _Window(this.name, this.width, this.height, [this.bars = _none]);

  static const _none = EdgeInsets.zero;

  final String name;
  final double width;
  final double height;
  final EdgeInsets bars;

  Size get size => Size(width, height);
  Rect get safe => bars.deflateRect(Offset.zero & size);
  bool get onItsSide => width > height;

  @override
  String toString() => '$name ${width}x$height';
}

const _upright = [
  _Window('A23', 384, 808.2, EdgeInsets.only(top: 24.2)),
  _Window('A23 with keys inside', 384, 856, EdgeInsets.fromLTRB(0, 24, 0, 48)),
  _Window('iPhone', 440, 821),
  _Window('iPhone, bars', 440, 956, EdgeInsets.fromLTRB(0, 62, 0, 34)),
  _Window('small', 360, 640, EdgeInsets.only(top: 24)),
  _Window('smallest', 320, 568),
  _Window('smallest, bars', 320, 568, EdgeInsets.fromLTRB(0, 24, 0, 48)),
  _Window('tablet', 834, 1112, EdgeInsets.only(top: 24)),
];

const _onItsSide = [
  _Window('A23', 784.7, 384),
  _Window('A23, status bar', 784.7, 384, EdgeInsets.only(top: 24.2)),
  _Window('A23, keys', 832, 384, EdgeInsets.fromLTRB(0, 24, 48, 0)),
  _Window('iPhone', 894, 440),
  _Window('iPhone, bars', 956, 440, EdgeInsets.fromLTRB(62, 0, 62, 21)),
  _Window('small', 640, 360, EdgeInsets.only(top: 24)),
  _Window('smallest', 568, 320),
  _Window('smallest, bars', 568, 320, EdgeInsets.fromLTRB(0, 24, 48, 0)),
  _Window('tablet', 1112, 834, EdgeInsets.only(top: 24)),
];

/// Split screens and folded phones: no overflow, and
/// everything within reach.
const _split = [
  _Window('split', 384, 400, EdgeInsets.only(top: 24)),
  _Window('split', 384, 300),
  _Window('split', 360, 300),
  _Window('split', 320, 300),
  _Window('split', 280, 260),
  _Window('half folded', 841, 361, EdgeInsets.only(top: 24)),
];

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

/// Every painting's name in the shipped content.
final List<String> _names = [
  for (final record
      in jsonDecode(File('content/manifest.json').readAsStringSync())
          as List<dynamic>)
    (record as Map<String, dynamic>)['title'] as String,
];

const _short = 'Weaning the Calves';

/// The longest name (145 letters), one of 83, one with
/// a very wide word, and a short one.
final List<String> _few = [
  _names.reduce((a, b) => b.length > a.length ? b : a),
  _names.firstWhere((name) => name.startsWith('View from Mount Holyoke')),
  _names.firstWhere((name) => name.startsWith('Haemisphaerium')),
  _names.firstWhere((name) => name == _short),
];

final _dialog = find.byType(ContinueGameDialog);
final _piece = find.descendant(
  of: _dialog,
  matching: find.byType(ProgressPiece),
);
final _card = find
    .descendant(of: _dialog, matching: find.byType(Material))
    .first;
final _picture = find.descendant(of: _dialog, matching: find.byType(Image));
Finder _button(String label) => find.descendant(
  of: _dialog,
  matching: find.widgetWithText(TextButton, label),
);

/// Opens the popup over an empty screen, as the shell
/// does (lib/app.dart, _startJigsaw).
Future<void> _open(
  WidgetTester tester,
  _Window window, {
  required String name,
  double text = 1,
  bool bold = false,
  bool dark = false,
  int percent = 36,
  ImageProvider? image,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window.size
    ..padding = _fake(window.bars)
    ..viewPadding = _fake(window.bars);
  tester.platformDispatcher
    ..textScaleFactorTestValue = text
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      boldText: bold,
    );
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: const Scaffold(),
    ),
  );
  showDialog<bool>(
    context: tester.element(find.byType(Scaffold)),
    builder: (context) => ContinueGameDialog(
      puzzleTitle: name,
      image: image ?? _image,
      percent: percent,
      onContinue: () => Navigator.of(context).pop(true),
      onNewGame: () => Navigator.of(context).pop(false),
    ),
  ).ignore();
  await tester.pumpAndSettle();
}

FakeViewPadding _fake(EdgeInsets e) =>
    FakeViewPadding(left: e.left, top: e.top, right: e.right, bottom: e.bottom);

/// The popup's scroll views: around everything above the
/// buttons, and around the name alone.
final _all = find.descendant(of: _dialog, matching: find.byType(Scrollable));
Finder _nameScroll(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(Scrollable));

double _reach(Element scrollable) =>
    ((scrollable as StatefulElement).state as ScrollableState)
        .position
        .maxScrollExtent;

double _extent(Finder scrollable) =>
    scrollable.evaluate().isEmpty ? 0 : _reach(scrollable.evaluate().first);

bool _holds(Rect outer, Rect inner) =>
    outer.inflate(_eps).contains(inner.topLeft) &&
    outer.inflate(_eps).contains(inner.bottomRight);

/// The popup's parts: the name, the picture, the piece
/// and the two buttons.
List<Rect> _layout(WidgetTester tester) => [
  for (final part in [
    find.descendant(of: _dialog, matching: find.byType(Text)).first,
    _picture,
    _piece,
    _button('New game'),
    _button('Continue'),
  ])
    tester.getRect(part),
];

/// Nothing overflows, and the two buttons are whole and
/// inside the safe area. Gives the top of the upper one.
double _expectButtons(WidgetTester tester, _Window window, String at) {
  expect(tester.takeException(), isNull, reason: '$at: overflow');
  final buttons = [
    tester.getRect(_button('New game')),
    tester.getRect(_button('Continue')),
  ];
  for (final rect in buttons) {
    expect(_holds(window.safe, rect), isTrue, reason: '$at: button $rect');
    expect(rect.height, greaterThanOrEqualTo(56 - _eps), reason: at);
    expect(rect.width, greaterThanOrEqualTo(88 - _eps), reason: at);
  }
  return buttons.map((b) => b.top).reduce((a, b) => a < b ? a : b);
}

/// And the picture and the piece on its corner are whole
/// and clear of the buttons: from the start, or in a
/// [tiny] window at the end of the scroll.
Future<void> _expectSound(
  WidgetTester tester,
  _Window window,
  String at, {
  bool tiny = false,
}) async {
  final top = _expectButtons(tester, window, at);
  final hidden = _extent(_all);
  if (!tiny) expect(hidden, 0, reason: '$at: everything scrolls');
  if (hidden > 0) {
    // One finger, anywhere on it, moves all there is.
    expect(_all.evaluate().where((e) => _reach(e) > 0).length, 1);
    await tester.drag(_all.first, const Offset(0, -3000));
    await tester.pumpAndSettle();
  }
  final picture = tester.getRect(_picture);
  expect(_holds(window.safe, picture), isTrue, reason: '$at: $picture');
  expect(picture.bottom, lessThanOrEqualTo(top - 12 + _eps), reason: at);
  expect(picture.height, greaterThanOrEqualTo(64 - _eps), reason: at);
  expect(picture.width, greaterThanOrEqualTo(64 - _eps), reason: at);
  _expectPiece(tester, at, top);
}

/// The piece lies over the picture's lower right corner,
/// large enough to read, never over most of the picture,
/// and touches neither the popup's edge, nor the name,
/// nor the buttons.
void _expectPiece(WidgetTester tester, String at, double buttonsTop) {
  final card = tester.getRect(_card);
  final picture = tester.getRect(_picture);
  final piece = tester.getRect(_piece);
  final over = piece.right - picture.right;
  expect(over, inInclusiveRange(4 - _eps, 8 + _eps), reason: at);
  expect(piece.bottom - picture.bottom, closeTo(over, _eps), reason: at);
  expect(card.right - piece.right, greaterThanOrEqualTo(4 - _eps), reason: at);
  expect(buttonsTop - piece.bottom, greaterThanOrEqualTo(4 - _eps), reason: at);
  // The name ends above the picture, and the piece starts
  // below the picture's top and right of its middle, or
  // near it where the picture is at its smallest.
  expect(piece.top, greaterThan(picture.top + 16), reason: at);
  expect(piece.left, greaterThan(picture.left + 28), reason: at);
  final side = tester.widget<ProgressPiece>(_piece).side;
  expect(side, inInclusiveRange(34, 56), reason: at);
  if (side > 34) {
    expect(piece.width, lessThan(picture.width * 0.4), reason: at);
  }
  final size = ProgressPiece.sizeFor(side);
  expect(piece.width, closeTo(size.width, _eps), reason: at);
  expect(piece.height, closeTo(size.height, _eps), reason: at);
}

/// Everything is shared out evenly: the name and the
/// picture in the middle, and the two buttons half the
/// width each, or one under the other as wide as the
/// popup is inside, 12 apart.
void _expectEven(WidgetTester tester, String at) {
  final card = tester.getRect(_card);
  final text = find.descendant(of: _dialog, matching: find.byType(Text)).first;
  final name = tester.getRect(text);
  expect(tester.widget<Text>(text).textAlign, TextAlign.center, reason: at);
  final picture = tester.getRect(_picture);
  final newGame = tester.getRect(_button('New game'));
  final goOn = tester.getRect(_button('Continue'));
  expect(name.center.dx, closeTo(card.center.dx, _eps), reason: at);
  expect(picture.center.dx, closeTo(card.center.dx, _eps), reason: at);
  expect(newGame.width, closeTo(goOn.width, _eps), reason: at);
  expect(
    newGame.left - card.left,
    closeTo(card.right - goOn.right, _eps),
    reason: at,
  );
  if (newGame.top == goOn.top) {
    expect(goOn.left - newGame.right, closeTo(12, _eps), reason: at);
  } else {
    expect(goOn.top - newGame.bottom, closeTo(12, _eps), reason: at);
    expect(newGame.left, closeTo(goOn.left, _eps), reason: at);
  }
  for (final label in const ['New game', 'Continue']) {
    expect(
      tester.getRect(find.text(label)).center,
      within<Offset>(
        distance: _eps,
        from: tester.getRect(_button(label)).center,
      ),
      reason: at,
    );
  }
}

void main() {
  setUpAll(() async {
    await _loadFamily('Fraunces', const [
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', const [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });

  for (final window in [..._upright, ..._onItsSide]) {
    testWidgets('CDF-01 nothing overflows, whatever the text: $window', (
      tester,
    ) async {
      for (final name in _few) {
        for (final (text, bold) in const [
          (1.0, false),
          (1.0, true),
          (1.1, false),
          (1.3, false),
          (2.0, false),
          (2.0, true),
        ]) {
          await _open(tester, window, name: name, text: text, bold: bold);
          await _expectSound(tester, window, '$window x$text bold $bold $name');
          // A half is wide enough for its label here.
          if (window.width >= 560 || (window.width >= 360 && text < 2)) {
            expect(
              tester.getRect(_button('New game')).top,
              tester.getRect(_button('Continue')).top,
              reason: '$window x$text bold $bold: stacked',
            );
          }
          _expectEven(tester, '$window x$text bold $bold $name');
        }
        // Past the rubric's 200% the buttons still hold.
        await _open(tester, window, name: name, text: 3, bold: true);
        _expectButtons(tester, window, '$window x3 $name');
      }
    });
  }

  for (final window in [..._upright.take(4), ..._onItsSide.take(5)]) {
    testWidgets('CDF-02 every name whole and in view: $window', (tester) async {
      for (final name in _names) {
        await _open(tester, window, name: name);
        await _expectSound(tester, window, '$window $name');
        if (!window.onItsSide) {
          // The upright look: the picture at its full size.
          expect(tester.getSize(_picture), const Size(240, 160), reason: name);
        }
        // A name longer than any shipped today may scroll.
        if (name.length > 145) continue;
        expect(_extent(_nameScroll(name)), 0, reason: '$window $name');
      }
    });
  }

  testWidgets('CDF-03 a short name never scrolls at the normal text size', (
    tester,
  ) async {
    for (final window in [..._upright, ..._onItsSide]) {
      await _open(tester, window, name: _short);
      await _expectSound(tester, window, '$window');
      expect(_extent(_nameScroll(_short)), 0, reason: '$window');
    }
  });

  testWidgets('CDF-04 upright and on its side the popup is the same: as '
      'large, the picture in the middle, the piece on its corner', (
    tester,
  ) async {
    const card = Size(288, 312);
    var whole = 0;
    for (final window in [
      ..._upright,
      ..._onItsSide,
      const _Window('just enough', 800, 360),
      const _Window('just too low', 800, 359),
    ]) {
      await _open(tester, window, name: _short);
      final at = '$window';
      _expectEven(tester, at);
      final popup = tester.getRect(_card);
      final picture = tester.getRect(_picture).shift(-popup.topLeft);
      if (window.safe.height < card.height + 48) {
        expect(picture.height, lessThan(160), reason: at);
        continue;
      }
      // Narrower, the popup is less than 288 wide.
      if (window.width < 368) continue;
      whole++;
      expect(popup.width, closeTo(card.width, _eps), reason: at);
      expect(popup.height, closeTo(card.height, _eps), reason: at);
      expect(
        picture,
        within<Rect>(
          distance: _eps,
          from: const Rect.fromLTWH(24, 72, 240, 160),
        ),
        reason: at,
      );
      expect(tester.widget<ProgressPiece>(_piece).side, 56, reason: at);
      expect(
        tester.getRect(_piece).shift(-popup.topLeft).bottomRight,
        within<Offset>(distance: _eps, from: const Offset(272, 240)),
        reason: at,
      );
    }
    expect(whole, greaterThanOrEqualTo(10));
  });

  testWidgets(
    'CDF-05 a picture that gives way takes all the room there is, 3:2 '
    'or as wide as a narrow popup; a name that scrolls is cut through a '
    'line',
    (tester) async {
      var gaveWay = 0, scrolled = 0;
      for (final window in [..._upright, ..._onItsSide]) {
        for (final text in const [1.0, 1.3, 2.0]) {
          for (final (name, bold) in [
            for (final name in _few) ...[(name, false), (name, true)],
          ]) {
            await _open(tester, window, name: name, text: text, bold: bold);
            final picture = tester.getSize(_picture);
            final at = '$window x$text bold $bold $name: $picture';
            if (_extent(_nameScroll(name)) > 0) {
              scrolled++;
              final whole = tester.getSize(find.text(name)).height;
              final line = whole / (whole / (32 * text)).round();
              final lines =
                  tester.getSize(_nameScroll(name).first).height / line;
              expect(lines, greaterThanOrEqualTo(1 - 0.02), reason: at);
              if (lines > 1.48) {
                expect(lines - lines.floor(), closeTo(0.5, 0.02), reason: at);
              }
            }
            expect(picture.height, lessThanOrEqualTo(160), reason: at);
            if (picture.height == 160) continue;
            // 3:2, or as wide as a narrow popup is inside.
            final inside = window.safe.width - 80 - 48 * (5 - 2 * text) / 3;
            expect(
              picture.width,
              closeTo(math.min(picture.height * 1.5, inside), _eps),
              reason: at,
            );
            if (picture.height == 64) continue;
            gaveWay++;
            // No empty strip: the popup is as tall as the
            // window lets it be.
            expect(
              tester.getSize(_card).height,
              closeTo(window.safe.height - 48, 1),
              reason: at,
            );
          }
        }
      }
      expect(gaveWay, greaterThan(20));
      expect(scrolled, greaterThan(20));
    },
  );

  testWidgets('CDF-06 light and dark are laid out alike', (tester) async {
    for (final window in [_upright.first, _onItsSide[1]]) {
      final rects = <List<Rect>>[];
      for (final dark in const [false, true]) {
        await _open(tester, window, name: _short, dark: dark);
        rects.add(_layout(tester));
      }
      expect(rects.first, rects.last, reason: '$window');
    }
  });

  testWidgets('CDF-07 where the name scrolls, a finger brings its end in and '
      'everything else stays where it is', (tester) async {
    const window = _Window('smallest', 320, 568);
    final name = _few.first;
    await _open(tester, window, name: name, text: 2);
    final scroll = _nameScroll(name).first;
    expect(_extent(scroll), greaterThan(100));
    final before = _layout(tester).skip(1).toList();
    await tester.drag(scroll, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(_layout(tester).skip(1).toList(), before);
    expect(
      tester.getRect(find.text(name)).bottom,
      closeTo(tester.getRect(scroll).bottom, _eps),
    );
    await tester.tap(_button('Continue'));
    await tester.pumpAndSettle();
    expect(_dialog, findsNothing);
  });

  testWidgets('CDF-08 split screens and folded phones: no overflow, and '
      'everything within reach', (tester) async {
    for (final window in _split) {
      for (final (text, bold) in const [
        (1.0, false),
        (1.3, false),
        (2.0, false),
        (2.0, true),
        (3.0, true),
      ]) {
        // There the two buttons and the space around them
        // are taller than the window.
        if (text > 2 && window.height < 300) continue;
        for (final name in _few) {
          await _open(tester, window, name: name, text: text, bold: bold);
          final at = '$window x$text bold $bold $name';
          _expectEven(tester, at);
          if (text > 2 && window.width < 360) {
            // There is less room above the buttons than
            // the picture is tall: the buttons hold, the
            // rest scrolls past.
            _expectButtons(tester, window, at);
            expect(
              tester.getSize(_picture).width,
              greaterThanOrEqualTo(64 - _eps),
              reason: at,
            );
            continue;
          }
          await _expectSound(tester, window, at, tiny: true);
        }
      }
    }
  });

  testWidgets('CDF-09 a picture that cannot be read leaves its place empty', (
    tester,
  ) async {
    final broken = MemoryImage(Uint8List.fromList(const [1, 2, 3]));
    for (final window in [_upright.first, _onItsSide[1]]) {
      await _open(tester, window, name: _short);
      final whole = _layout(tester);
      await _open(tester, window, name: _short, image: broken);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: _picture, matching: find.byType(RawImage)),
        findsNothing,
        reason: 'the picture did load',
      );
      expect(_layout(tester), whole, reason: '$window');
    }
  });

  testWidgets('CDF-10 no number is drawn; a screen reader reads the name, the '
      'percent once and the two buttons, in that order', (tester) async {
    final handle = tester.ensureSemantics();
    for (final window in [_upright.first, _onItsSide[1]]) {
      await _open(tester, window, name: _short);
      expect(find.textContaining('%'), findsNothing);
      final labels = tester.semantics
          .simulatedAccessibilityTraversal(start: find.text(_short))
          .map((node) => node.label)
          .toList();
      // "Dismiss" is the shade around the popup.
      expect(labels, [
        _short,
        '36%',
        'New game',
        'Continue',
        'Dismiss',
      ], reason: '$window');
    }
    handle.dispose();
  });

  testWidgets('CDF-11 the phone is turned while the popup is open', (
    tester,
  ) async {
    const upright = _Window('A23', 384, 808.2);
    const side = _Window('A23', 784.7, 384);
    await _open(tester, upright, name: _short);
    final before = _layout(tester);
    tester.view.physicalSize = side.size;
    await tester.pumpAndSettle();
    await _expectSound(tester, side, 'turned');
    _expectEven(tester, 'turned');
    tester.view.physicalSize = upright.size;
    await tester.pumpAndSettle();
    expect(_layout(tester), before);
  });

  testWidgets('CDF-12 a button whose label takes two lines in a narrow window '
      'is counted as tall as it is', (tester) async {
    const window = _Window('narrow split', 240, 440);
    await _open(tester, window, name: _short, text: 2);
    expect(tester.getSize(_button('Continue')).height, greaterThan(70));
    await _expectSound(tester, window, '$window');
    _expectEven(tester, '$window');
  });

  testWidgets('CDF-13 at 7% a screen reader reads that percent', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester, _upright.first, name: _short, percent: 7);
    expect(find.textContaining('%'), findsNothing);
    final labels = tester.semantics
        .simulatedAccessibilityTraversal(start: find.text(_short))
        .map((node) => node.label)
        .toList();
    // "Dismiss" is the shade around the popup.
    expect(labels, [_short, '7%', 'New game', 'Continue', 'Dismiss']);
    handle.dispose();
  });
}
