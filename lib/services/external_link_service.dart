/// The external-link seam (contract MENU-1
/// §2.8.2): the one place the app hands a URL to
/// the platform — the Privacy Policy in the
/// browser, the Support mailto, the store page
/// for Rate the App. Only this seam's
/// implementation imports url_launcher (pinned
/// 6.3.3, §0.4(a)); the implementation is built at
/// the entry points (§2.1.4) and tests use
/// recording fakes.
///
/// STUB for the MENU-1 test PR (contract §7.2):
/// the interface and the no-op fallback only; the
/// url_launcher body lands with the feat PR.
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
