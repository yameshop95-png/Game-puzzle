// Contract SOUND-1 §4.2 Nhóm 5/6/7 tests — the
// real service (AudioplayersSoundService) driven
// against a recording FakeSoundBackend: lifecycle,
// rotation and duck rules (§2.4/§2.5/§2.6, §2.3.2).
// Written and hash-locked BEFORE the feat exists
// (stacked-PR process): on the test branch the
// service is an inert stub, so every case here is
// RED by design; the loader cases live in
// sound_settings_store_test.dart. The Generator
// must not edit, skip, or loosen these tests.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/audioplayers_sound_service.dart';
import 'package:game_puzzle/services/sound_backend.dart';
import 'package:game_puzzle/services/sound_service.dart';

import 'fake_sound_service.dart';

AudioplayersSoundService _service(
  FakeSoundBackend backend, {
  bool musicEnabled = true,
  bool soundEnabled = true,
  int initialTrackIndex = 0,
  List<int>? indexCalls,
}) {
  return AudioplayersSoundService(
    backend: backend,
    musicEnabled: musicEnabled,
    soundEnabled: soundEnabled,
    initialTrackIndex: initialTrackIndex,
    onTrackIndexChanged: indexCalls?.add,
  );
}

/// Lets the broadcast-stream events a test fired
/// reach the service's listeners.
Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

void main() {
  group('SOUND-1 lifecycle (Nhóm 5)', () {
    testWidgets(
      'SOUND-T1-25 paused pauses the music, resumed resumes it',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend);
        await service.start();
        // Positive anchor: the music is playing.
        expect(backend.playMusicCalls, [0]);

        service.handleLifecycle(AppLifecycleState.paused);
        expect(backend.pauseMusicCount, 1);
        expect(backend.resumeMusicCount, 0);

        service.handleLifecycle(AppLifecycleState.resumed);
        expect(backend.resumeMusicCount, 1);
        // A resume is not a fresh play and not a stop.
        expect(backend.playMusicCalls, [0]);
        expect(backend.stopMusicCount, 0);
      },
    );

    testWidgets(
      'SOUND-T1-26 resumed with Music off by hand resumes nothing',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend);
        await service.start();
        expect(backend.playMusicCalls, [0]);

        service.setMusicEnabled(false);
        expect(backend.stopMusicCount, 1);

        service.handleLifecycle(AppLifecycleState.paused);
        service.handleLifecycle(AppLifecycleState.resumed);
        expect(backend.resumeMusicCount, 0);
        expect(backend.playMusicCalls, [0]);
      },
    );

    testWidgets(
      'SOUND-T1-27 Music off while lifecycle-paused stops; resumed stays silent',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend);
        await service.start();
        expect(backend.playMusicCalls, [0]);

        service.handleLifecycle(AppLifecycleState.paused);
        expect(backend.pauseMusicCount, 1);

        service.setMusicEnabled(false);
        expect(backend.stopMusicCount, 1);

        service.handleLifecycle(AppLifecycleState.resumed);
        expect(backend.resumeMusicCount, 0);
        expect(backend.playMusicCalls, [0]);
      },
    );

    testWidgets(
      'SOUND-T1-28 Music switched on in the background plays once at resumed',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend);
        await service.start();
        expect(backend.playMusicCalls, [0]);

        service.handleLifecycle(AppLifecycleState.paused);
        service.setMusicEnabled(false);
        expect(backend.stopMusicCount, 1);

        // Back on while still backgrounded: no play
        // command yet (§2.6.2).
        service.setMusicEnabled(true);
        expect(backend.playMusicCalls, [0]);

        service.handleLifecycle(AppLifecycleState.resumed);
        // Exactly one fresh play of the current
        // track from its start — not a resume.
        expect(backend.playMusicCalls, [0, 0]);
        expect(backend.resumeMusicCount, 0);
      },
    );

    testWidgets(
      'SOUND-T1-29 the pinned focus contexts reach the backend; backgrounding makes no SFX command',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend);
        await service.start();

        expect(backend.contexts, isNotNull);
        expect(backend.contexts!.sfxFocus, SoundAudioFocus.none);
        expect(backend.contexts!.musicFocus, SoundAudioFocus.gain);

        service.handleLifecycle(AppLifecycleState.paused);
        expect(backend.playSfxCalls, isEmpty);
        expect(backend.stopAllSfxCount, 0);
      },
    );
  });

  group('SOUND-1 rotation (Nhóm 6)', () {
    testWidgets('SOUND-T1-30 a finished track advances to the next', (
      tester,
    ) async {
      for (var i = 0; i < 9; i++) {
        final backend = FakeSoundBackend();
        final indexCalls = <int>[];
        final service = _service(
          backend,
          initialTrackIndex: i,
          indexCalls: indexCalls,
        );
        await service.start();
        expect(backend.playMusicCalls, [i], reason: 'start at track $i');

        backend.emitMusicComplete();
        await _flush(tester);

        expect(
          backend.playMusicCalls,
          [i, i + 1],
          reason: 'track $i is followed by track ${i + 1}',
        );
        expect(indexCalls, [i + 1], reason: 'the shell is told index ${i + 1}');
        expect(
          musicTrackAssetPaths[i + 1],
          musicTrackAssetPaths[(i + 1) % musicTrackCount],
        );
      }
    });

    testWidgets('SOUND-T1-31 the last track wraps to track 0', (tester) async {
      final backend = FakeSoundBackend();
      final indexCalls = <int>[];
      final service = _service(
        backend,
        initialTrackIndex: 9,
        indexCalls: indexCalls,
      );
      await service.start();
      expect(backend.playMusicCalls, [9]);

      backend.emitMusicComplete();
      await _flush(tester);

      expect(backend.playMusicCalls, [9, 0]);
      expect(indexCalls, [0]);
    });

    testWidgets(
      'SOUND-T1-32 a cold start plays the stored track index first',
      (tester) async {
        for (var k = 0; k < musicTrackCount; k++) {
          final backend = FakeSoundBackend();
          final service = _service(backend, initialTrackIndex: k);
          await service.start();
          expect(
            backend.playMusicCalls,
            [k],
            reason: 'stored index $k is the first track played',
          );
        }
      },
    );
  });

  group('SOUND-1 duck (Nhóm 7)', () {
    testWidgets(
      'SOUND-T1-34 the chime ducks the music to 0.21 and its end restores 0.7 once',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend);
        await service.start();
        expect(backend.playMusicCalls, [0]);

        service.playCompletion(masterpiece: false);
        expect(backend.playSfxCalls, [SoundEffect.complete]);
        expect(backend.setMusicVolumeCalls, hasLength(1));
        expect(backend.setMusicVolumeCalls.single, closeTo(0.21, 1e-9));
        // The duck lands before or with the chime
        // command, never after it (§2.3.2).
        expect(
          backend.log.indexOf('setMusicVolume'),
          lessThanOrEqualTo(backend.log.indexOf('playSfx')),
        );

        backend.emitSfxComplete(SoundEffect.complete);
        await _flush(tester);
        expect(backend.setMusicVolumeCalls, hasLength(2));
        expect(backend.setMusicVolumeCalls[1], closeTo(0.7, 1e-9));

        // A duplicate completion event does not
        // restore a second time.
        backend.emitSfxComplete(SoundEffect.complete);
        await _flush(tester);
        expect(backend.setMusicVolumeCalls, hasLength(2));
      },
    );

    testWidgets(
      'SOUND-T1-35 the chime with Music off makes no volume command',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend, musicEnabled: false);
        await service.start();
        expect(backend.playMusicCalls, isEmpty);

        service.playCompletion(masterpiece: false);
        // The chime itself is still commanded
        // (Sound is on); only the duck is absent.
        expect(backend.playSfxCalls, [SoundEffect.complete]);
        expect(backend.setMusicVolumeCalls, isEmpty);

        backend.emitSfxComplete(SoundEffect.complete);
        await _flush(tester);
        expect(backend.setMusicVolumeCalls, isEmpty);
      },
    );

    testWidgets(
      'SOUND-T1-36 leaving the completion screen early never wedges the duck',
      (tester) async {
        final backend = FakeSoundBackend();
        final service = _service(backend);
        await service.start();
        expect(backend.playMusicCalls, [0]);

        service.playCompletion(masterpiece: false);
        expect(backend.setMusicVolumeCalls, hasLength(1));
        expect(backend.setMusicVolumeCalls[0], closeTo(0.21, 1e-9));
        // No stop command reaches the service when
        // the player leaves — the chime plays out
        // (§2.3.2) — and its end still restores the
        // level exactly once.
        backend.emitSfxComplete(SoundEffect.complete);
        await _flush(tester);
        expect(backend.setMusicVolumeCalls, hasLength(2));
        expect(backend.setMusicVolumeCalls[1], closeTo(0.7, 1e-9));

        // A later chime ducks again from the top.
        service.playCompletion(masterpiece: true);
        expect(backend.playSfxCalls, [
          SoundEffect.complete,
          SoundEffect.masterpiece,
        ]);
        expect(backend.setMusicVolumeCalls, hasLength(3));
        expect(backend.setMusicVolumeCalls[2], closeTo(0.21, 1e-9));
        backend.emitSfxComplete(SoundEffect.masterpiece);
        await _flush(tester);
        expect(backend.setMusicVolumeCalls, hasLength(4));
        expect(backend.setMusicVolumeCalls[3], closeTo(0.7, 1e-9));
      },
    );
  });
}
