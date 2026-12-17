import '../data/progress_dao.dart';

/// The settings-table keys of contract MENU-1
/// §2.1.1: the S1-02 key-value settings table
/// gains two keys — no schema change, no
/// migration (the SOUND-1 §2.6.1 precedent).
const String snapFeedbackSettingKey = 'snap_feedback';
const String keepScreenOnSettingKey = 'keep_screen_on';

/// The stored strings of the keep-screen-on
/// switch: 'on' / 'off' (contract MENU-1 §2.1.1).
const String menuSettingOn = 'on';
const String menuSettingOff = 'off';

/// The player's piece-placement feedback choice
/// (contract MENU-1 §0.1.4, the SOUND-1 erratum):
/// the P1 chime, one gentle haptic tap, or
/// nothing. Stored in the settings table as
/// 'chime' / 'haptic' / 'off' (§2.1.1).
enum SnapFeedback { chime, haptic, off }

/// The stored string of a [SnapFeedback] value.
String snapFeedbackStoredValue(SnapFeedback feedback) => switch (feedback) {
  SnapFeedback.chime => 'chime',
  SnapFeedback.haptic => 'haptic',
  SnapFeedback.off => 'off',
};

SnapFeedback? _parseSnapFeedback(String? stored) => switch (stored) {
  'chime' => SnapFeedback.chime,
  'haptic' => SnapFeedback.haptic,
  'off' => SnapFeedback.off,
  _ => null,
};

/// The first-run default of §2.4.3/§2.4.5: Haptic,
/// except on a device with no vibration motor,
/// where the default is Chime (a Haptic default
/// there would be a feedback that never arrives).
SnapFeedback defaultSnapFeedback({required bool hasVibrator}) =>
    hasVibrator ? SnapFeedback.haptic : SnapFeedback.chime;

/// Reads the player's stored menu choices BEFORE
/// the first frame (contract MENU-1 §2.1.2, the
/// loadInitialSoundSettings pattern): the entry
/// point calls this with the app's shared DAO and
/// the haptics capability it asked the platform,
/// and hands the record to the shell.
///
/// The mapping is total and this function never
/// throws and fires no analytics event: a missing
/// or unparsable `snap_feedback` reads as the
/// §2.4.3 default for the device (Haptic, or
/// Chime when [hasVibrator] is false); a missing
/// `keep_screen_on` reads as off; a failing read
/// falls back whole. Reading never writes: a
/// first-run default is NOT persisted by this
/// function (§4.2 MENU-T1-17) — the stored key
/// appears only when the player makes a choice.
Future<({SnapFeedback snapFeedback, bool keepScreenOn})>
loadInitialMenuSettings(
  ProgressDao dao, {
  required bool hasVibrator,
}) async {
  final fallback = defaultSnapFeedback(hasVibrator: hasVibrator);
  try {
    final snap = await dao.getSetting(snapFeedbackSettingKey);
    final keep = await dao.getSetting(keepScreenOnSettingKey);
    return (
      snapFeedback: _parseSnapFeedback(snap) ?? fallback,
      keepScreenOn: keep == menuSettingOn,
    );
  } catch (_) {
    return (snapFeedback: fallback, keepScreenOn: false);
  }
}
