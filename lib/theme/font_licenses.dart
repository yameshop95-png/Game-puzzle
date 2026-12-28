import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool _registered = false;

/// Registers the SIL Open Font License texts of
/// the bundled font families with the
/// license registry (contract UI-1 §2 D3), so
/// they appear on the app's license page. ONE
/// shared function: both app entrypoints call
/// this — no duplicated registration.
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
    // The logo face of the Home plaque (Paul's
    // ruling, chat 29/12/2026): Berkshire Swash,
    // OFL 1.1 with the reserved name "Berkshire
    // Swash" — the license text is bundled
    // verbatim, unmodified, as the OFL requires.
    final berkshire = await rootBundle.loadString(
      'assets/fonts/OFL-BerkshireSwash.txt',
    );
    yield LicenseEntryWithLineBreaks(const [
      'Berkshire Swash',
    ], 'Berkshire Swash\n$berkshire');
  });
}
