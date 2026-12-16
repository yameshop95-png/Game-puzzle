import 'haptics_service.dart';

/// The keep-screen-on seam (contract MENU-1
/// §2.9.2, mechanism §0.4(d)): one window flag
/// while the player is on a play screen. No
/// wakelock package: the platform implementation
/// sets/clears FLAG_KEEP_SCREEN_ON through the
/// app's own MethodChannel and is built at the
/// entry points (§2.1.4); tests use recording
/// fakes.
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

/// The platform [WakelockService] (contract
/// MENU-1 §2.9.2): forwards the hold to
/// MainActivity on the app channel, which sets or
/// clears FLAG_KEEP_SCREEN_ON on the activity
/// window. Fire-and-forget — a platform with no
/// such flag simply never answers, and nothing in
/// the app waits on the call.
class PlatformWakelockService implements WakelockService {
  const PlatformWakelockService();

  @override
  void setKeepScreenOn(bool on) {
    appPlatformChannel.invokeMethod<void>('setKeepScreenOn', on);
  }
}
