// Contract S3-04a (SA-MP-1) — the masterpiece flag in
// the AssetLoader: an optional boolean record field,
// parsed fail-closed like text.en_word (SA-WP-2).
// Written and hash-locked BEFORE the parser exists
// (stacked-PR process).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/asset_loader.dart';

/// One manifest record with the full key set the
/// S1-01 parser requires; [extra] merges top-level
/// fields into it.
String _manifest({Map<String, dynamic> extra = const {}}) {
  return jsonEncode([
    {
      'image_id': 'a1p1',
      'theme': 'animals',
      'level': 1,
      'title': 'Weaning the Calves',
      'creator': {'name': 'Rosa Bonheur'},
      'creation_year': 1879,
      'source': {'institution': 'the_met'},
      'rights': {'status': 'cc0'},
      'image': {'file': 'images/a1p1.jpg'},
      'text': {'en': 'A sample picture.'},
      'reviewed_by': 'James',
      'reviewed_on': '2026-12-02',
      ...extra,
    },
  ]);
}

AssetLoader _loader(String body) => AssetLoader(loadString: (_) async => body);

void main() {
  test(
    'UNIT-MP-01 a record with masterpiece true parses as a masterpiece',
    () async {
      final assets = await _loader(
        _manifest(extra: {'masterpiece': true}),
      ).load();
      expect(assets, hasLength(1));
      expect(assets.single.masterpiece, isTrue);
    },
  );

  test('UNIT-MP-02 a record without the field is not a masterpiece', () async {
    final assets = await _loader(_manifest()).load();
    expect(assets.single.masterpiece, isFalse);
  });

  test('UNIT-MP-03 a non-boolean masterpiece field fails closed', () async {
    await expectLater(
      _loader(_manifest(extra: {'masterpiece': 'yes'})).load(),
      throwsFormatException,
    );
  });
}
