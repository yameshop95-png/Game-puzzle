/// The keep-screen-on seam (contract MENU-1
/// §2.9.2, mechanism §0.4(d)): one window flag
/// while the player is on a play screen. No
/// wakelock package: the platform implementation
/// sets/clears FLAG_KEEP_SCREEN_ON through the
/// app's own MethodChannel and is built at the
/// entry points (§2.1.4); tests use recording
/// fakes.
///
/// STUB for the MENU-1 test PR (contract §7.2):
/// the interface and the no-op fallback only; the
/// platform body lands with the feat PR.
abstract interface class WakelockService {
  /// Holds the screen on (true) or releases the
  /// hold (false). A platform with no such flag
  /// treats both as a no-op.
  void setKeepScreenOn(bool on);
}

/// A [WakelockService] that holds nothing: the
/// safe default for tests and any surface that
/// never wires the real seam.
class NoOpWakelockService implements WakelockService {
  const NoOpWakelockService();

  @override
  void setKeepScreenOn(bool on) {}
}
