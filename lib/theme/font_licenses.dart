import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool _registered = false;

/// Registers the SIL Open Font License texts of
/// the two bundled font families with the
/// license registry (contract UI-1 §2 D3), so
/// they appear on the app's license page. ONE
/// shared function: both entrypoints
/// (lib/main.dart and lib/main_fake_store.dart)
/// call this — no duplicated registration.
///
/// Each entry's text opens with the family name
/// before the verbatim OFL body: the Atkinson
/// OFL text itself never names the font (its
/// copyright line names the Braille Institute
/// only), and the registry must identify which
/// font each license covers.
void registerFontLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    final fraunces = await rootBundle.loadString(
      'assets/fonts/OFL-Fraunces.txt',
    );
    yield LicenseEntryWithLineBreaks(const ['Fraunces'], 'Fraunces\n$fraunces');
    final atkinson = await rootBundle.loadString(
      'assets/fonts/OFL-AtkinsonHyperlegible.txt',
    );
    yield LicenseEntryWithLineBreaks(const [
      'Atkinson Hyperlegible',
    ], 'Atkinson Hyperlegible\n$atkinson');
  });
}
