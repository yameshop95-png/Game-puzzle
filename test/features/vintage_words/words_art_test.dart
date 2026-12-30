// The shadow under a word's strip of paper: soft, and
// without a blur (docs/proposals/WORDS-JIGSAW-APP.md,
// row 29).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_words/words_art.dart';
import 'package:game_puzzle/theme/vintage_words_palette.dart';

const double _dpr = 2.5;
const Size _size = Size(120, 60);
const Color _wood = Color(0xFFC79A62);

/// What [paint] draws on a wooden ground, as pixels.
Future<Uint8List> _pixels(void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(_dpr)
    ..drawColor(_wood, BlendMode.src);
  paint(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (_size.width * _dpr).round(),
    (_size.height * _dpr).round(),
  );
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

int _furthest(Uint8List a, Uint8List b) {
  var most = 0;
  for (var i = 0; i < a.length; i++) {
    final apart = (a[i] - b[i]).abs();
    if (apart > most) most = apart;
  }
  return most;
}

void main() {
  // What a painter fills a shape with is no filter: the
  // screen does use gradients, one of them to fade a layer
  // while the painting soaks in, and the grain of its paper
  // (`ImageShader`). Nor is the soft shadow of a box
  // (`BoxShadow`), as the document's row 29 says.
  test('UNIT-WJA-34 no filter that blurs, no ShaderMask and no program for '
      'the graphics chip in the code of the screen', () {
    final filters = RegExp(
      'MaskFilter|ImageFilter|ImageFiltered|BackdropFilter|ShaderMask|'
      'FragmentShader|FragmentProgram|BlurStyle',
    );
    final files = Directory('lib/features/vintage_words')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();
    expect(files.length, greaterThan(5));
    for (final file in files) {
      expect(
        filters.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('UNIT-WJA-35 the shadow of a word looks like the blurred one it '
      'stands in for, lying still and in flight', () async {
    const shadow = VintageWordsPalette.stripShadow;
    final strip = RRect.fromRectAndRadius(
      const Rect.fromLTWH(25, 18, 70, 22),
      const Radius.circular(6),
    );
    // How far a word is lifted: not at all, half way, and at
    // the top of its flight.
    for (final spread in [1.5, 3.0, 4.5]) {
      final stepped = await _pixels(
        (canvas) => WordsArt.paintSoftShadow(canvas, strip, shadow, spread),
      );
      final blurred = await _pixels(
        (canvas) => canvas.drawRRect(
          strip,
          Paint()
            ..color = shadow
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, spread),
        ),
      );
      final bare = await _pixels((_) {});
      expect(_furthest(stepped, bare), greaterThan(30), reason: 'it shows');
      expect(
        _furthest(stepped, blurred),
        lessThanOrEqualTo(12),
        reason: 'spread $spread, of 255',
      );
    }
  });
}
