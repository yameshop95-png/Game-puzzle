// Contract SPLASH §0.1 / §4 tests — the logo intro gate on its own:
// the first open plays the whole intro with sound A and no tap to skip;
// every later open shows the still logo with no sound and a tap skips
// it; an asset failure lets the app in at once.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/splash/paperfox_splash.dart';
import 'package:game_puzzle/features/splash/splash_gate.dart';
import 'package:game_puzzle/services/splash_sound.dart';

/// A [SplashSound] that never touches a real player: it records what
/// the splash asked of it.
class _FakeSplashSound extends SplashSound {
  int prepareCount = 0;
  int playCount = 0;

  @override
  Stream<Duration> get onPosition => const Stream<Duration>.empty();

  @override
  Future<bool> prepare() async {
    prepareCount++;
    return true;
  }

  @override
  Future<void> play() async {
    playCount++;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

/// An asset bundle whose every load fails, the way a missing or broken
/// asset would.
class _FailingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      throw FlutterError('asset missing: $key');
}

/// Lets the real splash assets load and decode: image decoding runs on
/// real time, so each round gives it real time and then flushes the
/// test zone (the pattern of the completion tests' _letDecode).
Future<void> _letSplashLoad(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    final loaded = find
        .descendant(
          of: find.byType(PaperFoxSplash),
          matching: find.byType(CustomPaint),
        )
        .evaluate()
        .isNotEmpty;
    if (loaded) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  fail('the splash assets never finished loading');
}

Widget _home() => const Directionality(
  textDirection: TextDirection.ltr,
  child: Text('home'),
);

void main() {
  // rootBundle caches the splash JSON per key; a cached load from an
  // earlier test belongs to that test's fake-async zone and never
  // resolves in the next one, so every test starts from a clean cache.
  setUp(() => rootBundle.clear());

  testWidgets(
    'SPLASH-T1-02 the first open plays the whole intro with sound A, '
    'ignores taps, and reports a play-through at the end',
    (tester) async {
      final sound = _FakeSplashSound();
      var playedThrough = 0;
      var finished = 0;
      await tester.pumpWidget(
        SplashGate(
          fullIntro: true,
          sound: sound,
          onPlayedThrough: () => playedThrough++,
          onSplashFinished: () => finished++,
          child: _home(),
        ),
      );
      await _letSplashLoad(tester);
      await tester.pump();
      expect(sound.prepareCount, 1);
      expect(sound.playCount, 1);

      // A tap in the middle of the first open does not skip.
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byType(PaperFoxSplash));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(PaperFoxSplash), findsOneWidget);
      expect(finished, 0);
      expect(find.text('home'), findsNothing);

      // Run past the 7.9 s end.
      for (var i = 0; i < 70; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 500));
      expect(playedThrough, 1);
      expect(finished, 1);
      expect(find.text('home'), findsOneWidget);
      expect(find.byType(PaperFoxSplash), findsNothing);
    },
  );

  testWidgets(
    'SPLASH-T1-03 every later open shows the still logo with no sound '
    'and a tap skips it',
    (tester) async {
      final sound = _FakeSplashSound();
      var playedThrough = 0;
      var finished = 0;
      await tester.pumpWidget(
        SplashGate(
          fullIntro: false,
          sound: sound,
          onPlayedThrough: () => playedThrough++,
          onSplashFinished: () => finished++,
          child: _home(),
        ),
      );
      await _letSplashLoad(tester);
      await tester.pump();
      expect(
        tester.widget<PaperFoxSplash>(find.byType(PaperFoxSplash)).mode,
        SplashMode.still,
      );
      expect(sound.prepareCount, 0);
      expect(sound.playCount, 0);

      await tester.tap(find.byType(PaperFoxSplash));
      await tester.pump(const Duration(milliseconds: 500));
      expect(finished, 1);
      expect(playedThrough, 0);
      expect(find.text('home'), findsOneWidget);
      expect(sound.playCount, 0);
    },
  );

  testWidgets(
    'SPLASH-T1-04 the still logo ends on its own after about 1.2 s and '
    'never counts as a play-through',
    (tester) async {
      var playedThrough = 0;
      var finished = 0;
      await tester.pumpWidget(
        SplashGate(
          fullIntro: false,
          onPlayedThrough: () => playedThrough++,
          onSplashFinished: () => finished++,
          child: _home(),
        ),
      );
      await _letSplashLoad(tester);
      // The ticker's first tick (elapsed 0) lands on this frame.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      expect(finished, 0);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(finished, 1);
      expect(playedThrough, 0);
      expect(find.text('home'), findsOneWidget);
    },
  );

  testWidgets(
    'SPLASH-T1-05 an asset failure lets the app in at once, with no '
    'play-through and no sound',
    (tester) async {
      final sound = _FakeSplashSound();
      var playedThrough = 0;
      var finished = 0;
      await tester.pumpWidget(
        SplashGate(
          fullIntro: true,
          sound: sound,
          bundle: _FailingBundle(),
          onPlayedThrough: () => playedThrough++,
          onSplashFinished: () => finished++,
          child: _home(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(finished, 1);
      expect(playedThrough, 0);
      expect(sound.playCount, 0);
      expect(find.text('home'), findsOneWidget);
    },
  );
}
