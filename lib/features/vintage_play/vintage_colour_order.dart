/// The tray order of a new game: pieces grouped by
/// colour, the one warm/cool rule of PLAY-1 §2.13(A).
///
/// In the contract's words: take the part of the
/// painting each piece shows (its body, without the
/// tabs) and average its red, green and blue. Sort all
/// pieces from bright to dark, cut that list into rows
/// of one grid side each, and inside every row sort
/// from warm to cool. The same painting, grid and crop
/// always give the same order; nothing is shuffled.
///
/// The order is worked out once, when a new game is
/// dealt. A saved game keeps the order it was saved
/// with. When the picture cannot be read the screen
/// falls back to the shuffled order.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;

import '../../services/asset_loader.dart' show JigsawFraming;
import 'vintage_geometry.dart';

/// The warm/cool order of the pieces of a
/// [gridSize] x [gridSize] board cut out of a picture
/// of [width] x [height] pixels at the focal point
/// ([focalX], [focalY]). The board is the square of the
/// mock, or for a [framing] of [JigsawFraming.full] the
/// painting's own shape (see `vintageBoardAspect`).
///
/// [rgba] is the decoded picture at its own size, four
/// bytes a pixel, red first, alpha not multiplied in.
///
/// Returns every piece id exactly once, or null when
/// the picture cannot be measured (wrong byte count,
/// or a piece that covers no pixel centre) — the caller
/// then deals a shuffled tray.
List<int>? vintageColourOrder({
  required Uint8List rgba,
  required int width,
  required int height,
  required int gridSize,
  required double focalX,
  required double focalY,
  JigsawFraming framing = JigsawFraming.focalCrop,
}) {
  if (gridSize <= 0 || width <= 0 || height <= 0) return null;
  if (rgba.length != width * height * 4) return null;
  final source = vintageSourceRect(
    width: width.toDouble(),
    height: height.toDouble(),
    focalX: focalX,
    focalY: focalY,
    aspect: vintageBoardAspect(
      framing: framing,
      width: width.toDouble(),
      height: height.toDouble(),
    ),
  );
  final count = gridSize * gridSize;
  final luma = List<double>.filled(count, 0);
  final warm = List<double>.filled(count, 0);
  for (var id = 0; id < count; id++) {
    final row = id ~/ gridSize;
    final col = id % gridSize;
    // The body, half-open: a pixel belongs to it when
    // its centre does.
    final left = source.left + col * source.width / gridSize;
    final right = source.left + (col + 1) * source.width / gridSize;
    final top = source.top + row * source.height / gridSize;
    final bottom = source.top + (row + 1) * source.height / gridSize;
    final x0 = _firstCentreAtOrAfter(left, width);
    final x1 = _firstCentreAtOrAfter(right, width);
    final y0 = _firstCentreAtOrAfter(top, height);
    final y1 = _firstCentreAtOrAfter(bottom, height);
    final pixels = (x1 - x0) * (y1 - y0);
    if (x1 <= x0 || y1 <= y0) return null;
    var red = 0;
    var green = 0;
    var blue = 0;
    for (var y = y0; y < y1; y++) {
      var at = (y * width + x0) * 4;
      for (var x = x0; x < x1; x++) {
        red += rgba[at];
        green += rgba[at + 1];
        blue += rgba[at + 2];
        at += 4;
      }
    }
    final r = red / pixels;
    final g = green / pixels;
    final b = blue / pixels;
    luma[id] = 0.2126 * r + 0.7152 * g + 0.0722 * b;
    warm[id] = r - b;
  }
  // Bright to dark; equal brightness keeps the lower
  // piece id first.
  final byLuma = List<int>.generate(count, (id) => id)
    ..sort((a, b) {
      final order = luma[b].compareTo(luma[a]);
      return order != 0 ? order : a.compareTo(b);
    });
  final result = <int>[];
  for (var start = 0; start < count; start += gridSize) {
    // One row of the tray: warm to cool.
    final band = byLuma.sublist(start, start + gridSize)
      ..sort((a, b) {
        final order = warm[b].compareTo(warm[a]);
        return order != 0 ? order : a.compareTo(b);
      });
    result.addAll(band);
  }
  return result;
}

/// The index of the first pixel whose centre is at or
/// after [edge], kept inside 0..[limit].
int _firstCentreAtOrAfter(double edge, int limit) {
  // Pixel i has its centre at i + 0.5.
  final index = (edge - 0.5).ceil();
  if (index < 0) return 0;
  if (index > limit) return limit;
  return index;
}

class _OrderRequest {
  const _OrderRequest(
    this.rgba,
    this.width,
    this.height,
    this.gridSize,
    this.focalX,
    this.focalY,
    this.framing,
  );

  final Uint8List rgba;
  final int width;
  final int height;
  final int gridSize;
  final double focalX;
  final double focalY;
  final JigsawFraming framing;
}

List<int>? _orderOf(_OrderRequest request) => vintageColourOrder(
  rgba: request.rgba,
  width: request.width,
  height: request.height,
  gridSize: request.gridSize,
  focalX: request.focalX,
  focalY: request.focalY,
  framing: request.framing,
);

/// Reads the painting's own file ([loadBytes]), decodes
/// it at its own size and works out the warm/cool
/// order away from the UI isolate.
///
/// Never throws: a file that cannot be read or decoded
/// gives null, and the caller deals a shuffled tray.
Future<List<int>?> loadVintageColourOrder({
  required Future<ByteData> Function() loadBytes,
  required int gridSize,
  required double focalX,
  required double focalY,
  JigsawFraming framing = JigsawFraming.focalCrop,
}) async {
  try {
    final data = await loadBytes();
    // The picture's own size: no target width or
    // height, so every device measures the same pixels.
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final width = image.width;
    final height = image.height;
    final pixels = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    image.dispose();
    codec.dispose();
    if (pixels == null) return null;
    final rgba = pixels.buffer.asUint8List(
      pixels.offsetInBytes,
      pixels.lengthInBytes,
    );
    return await compute(
      _orderOf,
      _OrderRequest(rgba, width, height, gridSize, focalX, focalY, framing),
    );
  } catch (_) {
    return null;
  }
}
