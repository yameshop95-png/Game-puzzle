// Contract SNAP-1 §4 — Piece Snap Feedback
// erratum: the native haptic channel call and the
// repeatable P1 chime, written and hash-locked
// BEFORE the feat (stacked-PR process). No stub is
// needed: both surfaces already exist on main
// (PlatformHapticsService.lightImpact,
// AudioplayersSoundBackend), so these cases compile
// against main and fail on behaviour alone.
//
// RED by design on main, exactly the two cases of
// contract §4.3:
//   SNAP-T1-01 — the `snapHaptic` channel call with
//     the locked duration (main still calls Flutter
//     HapticFeedback.lightImpact, which Samsung
//     swallows on the A23, §1.1);
//   SNAP-T1-04 — ReleaseMode.stop at preload plus
//     the sequential stop->play cycle per placement
//     (main plays P1 bare, so SoundPool sounds it
//     once per player lifetime, §1.2).
// Every other case is green on main and must stay
// green under the feat.
//
// Locked duration: 60 ms. Probe §5 on Paul's A23,
// 17/12/2026: the filtered vibrator records of the
// app uid showed 29 finished TOUCH pulses
// (30 ms x2, 45 ms x3, 60 ms x24) at 22:30:43–
// 22:30:53 AEDT, and Paul chose directly at 22:31
// AEDT 17/12/2026: "60ms nhé".
//
// What a fake does NOT prove (contract §4.4, the
// SHELF-VIS-1 / Haptic / Chime lesson): no case in
// this file proves a motor vibrates or a speaker
// sounds. The fakes record commands at the channel
// and at the plugin's platform interface; only the
// §6.2 real-device acceptance (vibrator records +
// Paul's hand, SoundPool startOutput + Paul's ear)
// decides the result.
//
// Wrong drops and Words (contract §4.1 "sai/Words
// 0 lần") are not re-driven here: the locked
// MENU-T1-44 (wrong drop silent in all three modes)
// and MENU-T1-45 (Words never taps, any mode) prove
// playPlace is never reached there, playPlace holds
// the only lightImpact call in lib/, and SNAP-T1-02
// pins that the channel stays silent outside the
// Haptic branch. The feat gate (§7) keeps the
// playPlace call point at exactly one.
//
// The Generator must not edit, skip, or loosen
// these tests.
import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/audioplayers_sound_service.dart';
import 'package:game_puzzle/services/haptics_service.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/services/sound_backend.dart';
import 'package:game_puzzle/services/sound_service.dart';

import 'fake_sound_service.dart';

/// The §5 duration Paul chose (see the header).
const int _lockedMs = 60;

/// Lets queued channel replies and unawaited futures
/// land before a case reads its recordings.
Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// One recorded app-channel call.
typedef _ChannelCall = ({String method, Object? arguments});

/// Installs a recording handler on the app channel
/// and returns its log. [onCall] may answer or throw
/// per call; the default answer is null, exactly
/// what the native `snapHaptic` returns (§2.1).
List<_ChannelCall> _recordAppChannel({
  Object? Function(MethodCall call)? onCall,
}) {
  final log = <_ChannelCall>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(appPlatformChannel, (call) async {
        log.add((method: call.method, arguments: call.arguments));
        return onCall?.call(call);
      });
  addTearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(appPlatformChannel, null);
  });
  return log;
}

/// The real service over the fake backend, the real
/// platform haptics (so the channel is the surface
/// under test), and a preset snap mode.
({AudioplayersSoundService service, FakeSoundBackend backend}) _service(
  SnapFeedback mode,
) {
  final backend = FakeSoundBackend();
  return (
    service: AudioplayersSoundService(
      backend: backend,
      snapFeedbackSource: ValueNotifier<SnapFeedback>(mode),
      hapticsService: const PlatformHapticsService(),
    ),
    backend: backend,
  );
}

/// One command the plugin sent to its platform.
typedef _PlatformCall = ({String playerId, String method, Object? detail});

/// A recording [AudioplayersPlatformInterface]
/// (contract §4.3: the chime case records at the
/// plugin's platform layer — no new seam in lib/).
/// It answers every command at once and, like the
/// real Android player, reports a source prepared
/// after setSourceUrl, so AudioPlayer.play can
/// finish. It makes no sound and proves none (§4.4).
class _FakeAudioplayersPlatform extends AudioplayersPlatformInterface {
  final List<_PlatformCall> log = [];
  final Map<String, StreamController<AudioEvent>> _events = {};

  void _record(String playerId, String method, [Object? detail]) =>
      log.add((playerId: playerId, method: method, detail: detail));

  List<_PlatformCall> callsFor(String playerId) =>
      log.where((c) => c.playerId == playerId).toList();

  /// The P1 player: the only one put in low-latency
  /// mode at preload (SOUND-1 §2.1.4).
  String get placePlayerId => log
      .firstWhere(
        (c) => c.method == 'setPlayerMode' && c.detail == PlayerMode.lowLatency,
      )
      .playerId;

  @override
  Stream<AudioEvent> getEventStream(String playerId) => _events
      .putIfAbsent(playerId, () => StreamController<AudioEvent>.broadcast())
      .stream;

  @override
  Future<void> create(String playerId) async => _record(playerId, 'create');

  @override
  Future<void> dispose(String playerId) async => _record(playerId, 'dispose');

  @override
  Future<void> pause(String playerId) async => _record(playerId, 'pause');

  @override
  Future<void> stop(String playerId) async => _record(playerId, 'stop');

  @override
  Future<void> resume(String playerId) async => _record(playerId, 'resume');

  @override
  Future<void> release(String playerId) async => _record(playerId, 'release');

  @override
  Future<void> seek(String playerId, Duration position) async =>
      _record(playerId, 'seek', position);

  @override
  Future<void> setBalance(String playerId, double balance) async =>
      _record(playerId, 'setBalance', balance);

  @override
  Future<void> setVolume(String playerId, double volume) async =>
      _record(playerId, 'setVolume', volume);

  @override
  Future<void> setReleaseMode(String playerId, ReleaseMode releaseMode) async =>
      _record(playerId, 'setReleaseMode', releaseMode);

  @override
  Future<void> setPlaybackRate(String playerId, double playbackRate) async =>
      _record(playerId, 'setPlaybackRate', playbackRate);

  @override
  Future<void> setSourceUrl(
    String playerId,
    String url, {
    bool? isLocal,
    String? mimeType,
  }) async {
    _record(playerId, 'setSourceUrl', url);
    // The real player prepares asynchronously; the
    // event must not beat AudioPlayer's own prepared
    // subscription, which stands before this call.
    scheduleMicrotask(() {
      _events[playerId]?.add(
        const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true),
      );
    });
  }

  @override
  Future<void> setSourceBytes(
    String playerId,
    Uint8List bytes, {
    String? mimeType,
  }) async => _record(playerId, 'setSourceBytes');

  @override
  Future<void> setAudioContext(String playerId, AudioContext context) async =>
      _record(playerId, 'setAudioContext');

  @override
  Future<void> setPlayerMode(String playerId, PlayerMode playerMode) async =>
      _record(playerId, 'setPlayerMode', playerMode);

  @override
  Future<int?> getDuration(String playerId) async => 278;

  @override
  Future<int?> getCurrentPosition(String playerId) async => 0;

  @override
  Future<void> emitLog(String playerId, String message) async {}

  @override
  Future<void> emitError(String playerId, String code, String message) async {}
}

class _FakeGlobalAudioplayersPlatform
    implements GlobalAudioplayersPlatformInterface {
  @override
  Future<void> init() async {}

  @override
  Future<void> setGlobalAudioContext(AudioContext ctx) async {}

  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() =>
      const Stream<GlobalAudioEvent>.empty();

  @override
  Future<void> emitGlobalLog(String message) async {}

  @override
  Future<void> emitGlobalError(String code, String message) async {}
}

/// Seeds the plugin's asset cache with real (empty)
/// temp files, so preload and every AssetSource play
/// resolve a path without path_provider or the asset
/// bundle. The basenames stay the pinned ones, so a
/// case can still read which asset a source named.
void _seedAudioCache() {
  final dir = Directory.systemTemp.createTempSync('snap1_audio_');
  addTearDown(() => dir.deleteSync(recursive: true));
  for (final asset in [
    soundPlaceAssetPath,
    soundCompleteAssetPath,
    soundMasterpieceAssetPath,
  ]) {
    final file = File('${dir.path}/${asset.split('/').last}')
      ..writeAsBytesSync(const []);
    AudioCache.instance.loadedFiles[asset] = file.uri;
    addTearDown(() => AudioCache.instance.loadedFiles.remove(asset));
  }
}

/// Installs the recording platform fakes and builds
/// the production backend over them.
({AudioplayersSoundBackend backend, _FakeAudioplayersPlatform platform})
_backendRig() {
  _seedAudioCache();
  final platform = _FakeAudioplayersPlatform();
  final oldPlatform = AudioplayersPlatformInterface.instance;
  final oldGlobal = GlobalAudioplayersPlatformInterface.instance;
  AudioplayersPlatformInterface.instance = platform;
  GlobalAudioplayersPlatformInterface.instance =
      _FakeGlobalAudioplayersPlatform();
  addTearDown(() {
    AudioplayersPlatformInterface.instance = oldPlatform;
    GlobalAudioplayersPlatformInterface.instance = oldGlobal;
  });
  return (backend: AudioplayersSoundBackend(), platform: platform);
}

/// Waits (real time, bounded) until [ready] holds —
/// the backend's place chain is fire-and-forget by
/// design, so a case reads it only once it lands.
Future<void> _waitUntil(bool Function() ready, String what) async {
  final deadline = DateTime.now().add(const Duration(seconds: 10));
  while (!ready()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('timed out waiting for $what');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  await _settle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'SNAP-T1-01 Haptic sends exactly one snapHaptic of the locked 60 ms per correct placement, effects switch notwithstanding, and never sounds P1',
    () async {
      final channel = _recordAppChannel();
      final rig = _service(SnapFeedback.haptic);

      rig.service.playPlace();
      await _settle();
      expect(
        channel,
        [(method: 'snapHaptic', arguments: _lockedMs)],
        reason:
            'one correct placement, one native pulse: the method '
            'of §2.1 with the bare integer ms Paul chose at §5',
      );
      expect(channel.single.arguments, isA<int>());

      // Effects off never silences the tap (§2.1: the
      // Haptic branch stands before the effects gate),
      // and a second placement is a second pulse, not
      // a swallowed one.
      rig.service.setSoundEnabled(false);
      rig.service.playPlace();
      await _settle();
      expect(channel, [
        (method: 'snapHaptic', arguments: _lockedMs),
        (method: 'snapHaptic', arguments: _lockedMs),
      ]);
      expect(
        rig.backend.playSfxCalls,
        isEmpty,
        reason: 'Haptic feels; it never sounds P1',
      );
    },
  );

  test('SNAP-T1-02 Off and Chime never touch the haptic channel', () async {
    final channel = _recordAppChannel();

    final off = _service(SnapFeedback.off);
    off.service.playPlace();
    await _settle();
    expect(channel, isEmpty, reason: 'Off is silent in every sense');
    expect(off.backend.playSfxCalls, isEmpty);

    final chime = _service(SnapFeedback.chime);
    chime.service.playPlace();
    await _settle();
    expect(channel, isEmpty, reason: 'Chime sounds; it never vibrates');
    expect(chime.backend.playSfxCalls, [SoundEffect.place]);

    // Chime behind the effects gate stays exactly as
    // SOUND-1 left it, and still no channel call.
    chime.service.setSoundEnabled(false);
    chime.service.playPlace();
    await _settle();
    expect(channel, isEmpty);
    expect(chime.backend.playSfxCalls, [SoundEffect.place]);
  });

  test(
    'SNAP-T1-03 a haptic channel that throws or is absent is a no-op, never a crash',
    () async {
      // PlatformException: the native side answers with
      // an error. An unswallowed unawaited future would
      // surface here as an unhandled async error and
      // fail the case (§2.1 fail-soft).
      _recordAppChannel(
        onCall: (_) => throw PlatformException(code: 'snap-test'),
      );
      const PlatformHapticsService().lightImpact();
      await _settle();

      // MissingPluginException: no handler at all (a
      // platform without the native side, §2.1 no-op).
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appPlatformChannel, null);
      const PlatformHapticsService().lightImpact();
      await _settle();
    },
  );

  test(
    'SNAP-T1-04 P1 is ReleaseMode.stop from preload and every placement runs one sequential stop-then-play cycle, five fast placements and five more after stopAllSfx',
    () async {
      final rig = _backendRig();
      await rig.backend.preloadSfx();
      await _settle();
      final platform = rig.platform;
      final place = platform.placePlayerId;

      // Preload, §2.2: lowLatency kept, ReleaseMode.stop
      // set once, after the mode, on the P1 player alone;
      // the pinned volume stands.
      final preload = platform.callsFor(place);
      final modeAt = preload.indexWhere(
        (c) => c.method == 'setPlayerMode' && c.detail == PlayerMode.lowLatency,
      );
      final releaseModes = [
        for (final c in platform.log)
          if (c.method == 'setReleaseMode') c,
      ];
      expect(releaseModes, [
        (playerId: place, method: 'setReleaseMode', detail: ReleaseMode.stop),
      ], reason: 'exactly one release mode in the backend: P1, stop');
      expect(
        preload.indexWhere((c) => c.method == 'setReleaseMode'),
        greaterThan(modeAt),
        reason: 'ReleaseMode.stop lands after lowLatency (§2.2)',
      );
      expect(
        preload.where((c) => c.method == 'setVolume').map((c) => c.detail),
        [sfxVolume],
      );

      int resumes() =>
          platform.callsFor(place).where((c) => c.method == 'resume').length;

      // Five placements commanded back to back, none
      // awaited — the fast-placement road of §2.2. The
      // cycles must queue in the backend's one Future
      // chain: no command dropped for state, no two
      // cycles interleaved.
      final before = platform.log.length;
      for (var i = 0; i < 5; i++) {
        rig.backend.playSfx(SoundEffect.place);
      }
      await _waitUntil(() => resumes() == 5, 'five P1 resumes');

      List<_PlatformCall> placeSince(int from) =>
          platform.log.skip(from).where((c) => c.playerId == place).toList();

      void expectCycles(List<_PlatformCall> calls, int cycles) {
        expect(
          calls.map((c) => c.method).toList(),
          [
            for (var i = 0; i < cycles; i++) ...[
              'stop',
              'setSourceUrl',
              'resume',
            ],
          ],
          reason:
              'each placement cuts the old ting and plays a fresh '
              'one (§2.2 chosen behaviour), strictly in turn',
        );
        for (final c in calls.where((c) => c.method == 'setSourceUrl')) {
          expect(
            c.detail,
            endsWith('p1_place.ogg'),
            reason: 'the asset is still P1 (§0.4)',
          );
        }
      }

      expectCycles(placeSince(before), 5);

      // Effects off then on (§2.2, §6.2(b)): stopAllSfx
      // stops the player, and the next five placements
      // each sound again — not the single ting the old
      // bug allowed after a toggle.
      rig.backend.stopAllSfx();
      await _settle();
      final afterStop = platform.log.length;
      for (var i = 0; i < 5; i++) {
        rig.backend.playSfx(SoundEffect.place);
      }
      await _waitUntil(() => resumes() == 10, 'ten P1 resumes');
      expectCycles(placeSince(afterStop), 5);
    },
  );

  test(
    'SNAP-T1-05 the P1 road never seeks, pauses, releases, or builds a new player per placement',
    () async {
      final rig = _backendRig();
      await rig.backend.preloadSfx();
      await _settle();
      final platform = rig.platform;
      final place = platform.placePlayerId;
      final createdAtPreload = platform.log
          .where((c) => c.method == 'create')
          .length;

      for (var i = 0; i < 5; i++) {
        rig.backend.playSfx(SoundEffect.place);
      }
      await _waitUntil(
        () =>
            platform
                .callsFor(place)
                .where((c) => c.method == 'resume')
                .length ==
            5,
        'five P1 resumes',
      );

      // §2.2 bans: seek(0) and pause+resume resume the
      // dead SoundPool stream and stay silent; release
      // reloads the sample every placement; a fresh
      // player per placement is its own leak.
      final methods = platform.callsFor(place).map((c) => c.method).toSet();
      expect(methods.intersection({'seek', 'pause', 'release'}), isEmpty);
      expect(
        platform.log.where((c) => c.method == 'create').length,
        createdAtPreload,
      );
      expect(createdAtPreload, 3, reason: 'P1, chime, music — no more');
    },
  );

  test(
    'SNAP-T1-06 hasVibrator stays fail-closed: a true answer passes, an error or silence counts as no motor',
    () async {
      _recordAppChannel(onCall: (_) => true);
      expect(await const PlatformHapticsService().hasVibrator(), isTrue);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appPlatformChannel, (call) async {
            throw PlatformException(code: 'snap-test');
          });
      expect(await const PlatformHapticsService().hasVibrator(), isFalse);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appPlatformChannel, null);
      expect(await const PlatformHapticsService().hasVibrator(), isFalse);
    },
  );

  test(
    'SNAP-T1-07 the completion chime still plays its pinned asset on the chime player, untouched by the P1 erratum',
    () async {
      final rig = _backendRig();
      await rig.backend.preloadSfx();
      await _settle();
      final platform = rig.platform;
      final place = platform.placePlayerId;
      final before = platform.log.length;

      rig.backend.playSfx(SoundEffect.complete);
      await _waitUntil(
        () => platform.log
            .skip(before)
            .any((c) => c.method == 'resume' && c.playerId != place),
        'the C2 resume',
      );
      final sources = platform.log
          .skip(before)
          .where((c) => c.method == 'setSourceUrl')
          .toList();
      expect(sources, hasLength(1));
      expect(sources.single.detail, endsWith('c2_complete.ogg'));
      expect(sources.single.playerId, isNot(place));
    },
  );
}
