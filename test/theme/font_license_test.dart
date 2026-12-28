// Contract UI-1 §2 D3 / §5 — the shared font
// license registration must put the OFL texts
// (Fraunces, Atkinson Hyperlegible — and, since
// Paul's ruling of 29/12/2026 brought the logo
// face into the game, Berkshire Swash) into the
// license registry; both entrypoints
// (lib/main.dart and lib/main_fake_store.dart)
// call the one shared function. Written and
// hash-locked BEFORE the implementation exists
// (stacked-PR process): on the test branch this
// test is RED because lib/theme/font_licenses.dart
// does not exist yet — the accepted red form for
// this step. The Generator must not edit, skip,
// or loosen this test.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/theme/font_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'UI1-LIC-01 registerFontLicenses registers both OFL licenses',
    () async {
      registerFontLicenses();
      final texts = <String>[];
      await for (final entry in LicenseRegistry.licenses) {
        for (final paragraph in entry.paragraphs) {
          texts.add(paragraph.text);
        }
      }
      final joined = texts.join('\n');
      expect(
        joined,
        contains('Fraunces'),
        reason: 'the Fraunces OFL must be in the registry',
      );
      expect(
        joined,
        contains('Atkinson Hyperlegible'),
        reason: 'the Atkinson Hyperlegible OFL must be in the registry',
      );
      expect(
        joined,
        contains('Berkshire Swash'),
        reason: 'the Berkshire Swash OFL must be in the registry',
      );
      expect(
        joined.toUpperCase(),
        contains('OPEN FONT LICENSE'),
        reason: 'the registered texts must be the OFL licenses',
      );
    },
  );
}
