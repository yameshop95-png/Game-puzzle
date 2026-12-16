import 'package:url_launcher/url_launcher.dart';

/// The official Privacy Policy URL (contract
/// MENU-1 §2.8.1): the Menu's Privacy row opens
/// exactly this, in the player's browser. The
/// string stands exactly once in lib/ — the
/// S4-02 gate counts it.
const privacyPolicyUrl =
    'https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy';

/// The external-link seam (contract MENU-1
/// §2.8.2): the one place the app hands a URL to
/// the platform — the Privacy Policy in the
/// browser, the Support mailto, the store page
/// for Rate the App. Only this seam's
/// implementation imports url_launcher (pinned
/// 6.3.3, §0.4(a)); the implementation is built at
/// the entry points (§2.1.4) and tests use
/// recording fakes.
abstract interface class ExternalLinkService {
  /// Asks the platform to open [url] outside the
  /// app. Returns whether a handler took it; a
  /// false answer never throws — the caller shows
  /// the in-app fallback message (§2.8.2).
  Future<bool> open(String url);
}

/// An [ExternalLinkService] that opens nothing
/// and reports so: the safe default for tests and
/// any surface that never wires the real seam.
class NoOpExternalLinkService implements ExternalLinkService {
  const NoOpExternalLinkService();

  @override
  Future<bool> open(String url) async => false;
}

/// The platform [ExternalLinkService] (contract
/// MENU-1 §2.8.2): hands the URL to url_launcher
/// in external-application mode — the browser for
/// the policy page, the mail app for the Support
/// mailto, the store app for Rate the App. A URL
/// that does not parse, or a launch the platform
/// refuses, answers false; opening never throws,
/// so the caller can show its fallback message.
class UrlLauncherExternalLinkService implements ExternalLinkService {
  const UrlLauncherExternalLinkService();

  @override
  Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
