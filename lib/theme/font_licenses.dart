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
///
/// The bundled Atkinson Hyperlegible is a
/// MODIFIED version of the upstream font (owner
/// decision recorded on issue #2, comment
/// 8249676609): the digit zero glyph was redrawn
/// as a plain oval without its slash in both
/// Regular and Bold, keeping the original
/// advance widths (648 and 652 units) so no
/// text layout shifts; zero.tf is a composite
/// of zero and follows automatically. Every
/// other glyph is unchanged. The bundled TTF
/// files and the OFL text otherwise match the
/// Google Fonts copies, and the OFL text
/// declares no Reserved Font Name. The same
/// notice is appended to the Atkinson license
/// entry below so it appears on the app's
/// license page.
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
    ], 'Atkinson Hyperlegible\n$atkinson\n\n$_atkinsonModifiedNotice');
    // The logo face of the Home plaque (the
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

const _atkinsonModifiedNotice =
    'Modified version notice: this app bundles a modified version of '
    'Atkinson Hyperlegible. The digit zero glyph was redrawn as a '
    'plain oval without its slash in the Regular and Bold fonts; '
    'advance widths are unchanged and all other glyphs match the '
    'original font.';
