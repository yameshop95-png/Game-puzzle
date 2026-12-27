// VINTAGE-PLAY P0 tests — the assembly clock (CLS-01, CLS-02).
//
// The vintage play screen never shows a clock while playing; the time
// it reports at the end is assembly time only. These cases pin the
// pure clock: it counts only while started, not stopped and not held;
// the two reasons to hold it (menu, app lifecycle) are independent;
// a resumed save adds to the carried time; restart() starts from zero.
//
// Source of the list: issue #2, comment 7964381066 (31 P0 cases for
// PR #205). The Generator must not edit, skip or loosen these tests.
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_clock.dart';

void main() {
  group(
    'CLS-01 AssemblyClock counts only while started, not stopped, not held',
    () {
      test('CLS-01 nothing is counted before start()', () {
        var now = Duration.zero;
        final clock = AssemblyClock(now: () => now);
        now = const Duration(seconds: 5);
        expect(clock.isStarted, isFalse);
        expect(clock.isRunning, isFalse);
        expect(clock.elapsed, Duration.zero);
      });

      test(
        'CLS-01 counts from start(), freezes while held, goes on after release',
        () {
          var now = const Duration(seconds: 5);
          final clock = AssemblyClock(now: () => now)..start();
          expect(clock.isStarted, isTrue);
          expect(clock.isRunning, isTrue);
          now = const Duration(seconds: 15);
          expect(clock.elapsed, const Duration(seconds: 10));

          clock.hold(ClockHold.menu);
          expect(clock.isRunning, isFalse);
          now = const Duration(seconds: 100);
          expect(clock.elapsed, const Duration(seconds: 10));

          clock.release(ClockHold.menu);
          expect(clock.isRunning, isTrue);
          now = const Duration(seconds: 103);
          expect(clock.elapsed, const Duration(seconds: 13));
        },
      );

      test(
        'CLS-01 the two holds are independent: one released, the other still holds',
        () {
          var now = Duration.zero;
          final clock = AssemblyClock(now: () => now)..start();
          now = const Duration(seconds: 2);
          clock.hold(ClockHold.menu);
          clock.hold(ClockHold.lifecycle);
          now = const Duration(seconds: 50);
          clock.release(ClockHold.menu);
          expect(clock.isRunning, isFalse, reason: 'lifecycle still holds');
          now = const Duration(seconds: 90);
          expect(clock.elapsed, const Duration(seconds: 2));
          clock.release(ClockHold.lifecycle);
          expect(clock.isRunning, isTrue);
          now = const Duration(seconds: 91);
          expect(clock.elapsed, const Duration(seconds: 3));

          // And the other way round.
          clock.hold(ClockHold.lifecycle);
          clock.hold(ClockHold.menu);
          now = const Duration(seconds: 200);
          clock.release(ClockHold.lifecycle);
          expect(clock.isRunning, isFalse, reason: 'menu still holds');
          clock.release(ClockHold.menu);
          now = const Duration(seconds: 204);
          expect(clock.elapsed, const Duration(seconds: 7));
        },
      );

      test('CLS-01 repeated start, hold, release and stop change nothing', () {
        var now = Duration.zero;
        final clock = AssemblyClock(now: () => now)..start();
        now = const Duration(seconds: 4);
        clock.start();
        clock.start();
        now = const Duration(seconds: 6);
        expect(
          clock.elapsed,
          const Duration(seconds: 6),
          reason: 'start twice',
        );

        clock.hold(ClockHold.menu);
        now = const Duration(seconds: 10);
        clock.hold(ClockHold.menu);
        now = const Duration(seconds: 20);
        clock.release(ClockHold.menu);
        clock.release(ClockHold.menu);
        clock.release(ClockHold.lifecycle);
        now = const Duration(seconds: 21);
        expect(clock.elapsed, const Duration(seconds: 7), reason: 'hold twice');

        clock.stop();
        now = const Duration(seconds: 30);
        clock.stop();
        expect(clock.elapsed, const Duration(seconds: 7), reason: 'stop twice');
      });

      test('CLS-01 after stop() nothing makes it run again', () {
        var now = Duration.zero;
        final clock = AssemblyClock(now: () => now)..start();
        now = const Duration(seconds: 9);
        clock.stop();
        expect(clock.isStopped, isTrue);
        expect(clock.isRunning, isFalse);
        now = const Duration(seconds: 100);
        clock.start();
        clock.hold(ClockHold.menu);
        clock.release(ClockHold.menu);
        clock.hold(ClockHold.lifecycle);
        clock.release(ClockHold.lifecycle);
        now = const Duration(seconds: 500);
        expect(clock.isRunning, isFalse);
        expect(clock.elapsed, const Duration(seconds: 9));
      });

      test(
        'CLS-01 a hold taken before start() keeps the clock at zero until released',
        () {
          var now = Duration.zero;
          final clock = AssemblyClock(now: () => now)
            ..hold(ClockHold.lifecycle);
          clock.start();
          expect(clock.isStarted, isTrue);
          expect(clock.isRunning, isFalse);
          now = const Duration(seconds: 9);
          expect(clock.elapsed, Duration.zero);
          clock.release(ClockHold.lifecycle);
          now = const Duration(seconds: 12);
          expect(clock.elapsed, const Duration(seconds: 3));
        },
      );

      test('CLS-01 a stop while held counts nothing of the held stretch', () {
        var now = Duration.zero;
        final clock = AssemblyClock(now: () => now)..start();
        now = const Duration(seconds: 3);
        clock.hold(ClockHold.menu);
        now = const Duration(seconds: 60);
        clock.stop();
        clock.release(ClockHold.menu);
        now = const Duration(seconds: 90);
        expect(clock.elapsed, const Duration(seconds: 3));
      });
    },
  );

  group('CLS-02 AssemblyClock carries a saved time and restarts from zero', () {
    test('CLS-02 the carried time of a resumed save is added', () {
      var now = Duration.zero;
      final clock = AssemblyClock(
        carried: const Duration(minutes: 3),
        now: () => now,
      );
      expect(clock.elapsed, const Duration(minutes: 3), reason: 'before start');
      clock.start();
      now = const Duration(seconds: 20);
      expect(clock.elapsed, const Duration(minutes: 3, seconds: 20));
      clock.stop();
      now = const Duration(seconds: 99);
      expect(clock.elapsed, const Duration(minutes: 3, seconds: 20));
    });

    test(
      'CLS-02 restart() drops the carried and counted time and runs at once',
      () {
        var now = Duration.zero;
        final clock = AssemblyClock(
          carried: const Duration(minutes: 3),
          now: () => now,
        )..start();
        now = const Duration(seconds: 20);
        clock.restart();
        expect(clock.elapsed, Duration.zero);
        expect(clock.isRunning, isTrue);
        now = const Duration(seconds: 25);
        expect(clock.elapsed, const Duration(seconds: 5));
      },
    );

    test('CLS-02 restart() clears the stopped state', () {
      var now = Duration.zero;
      final clock = AssemblyClock(now: () => now)..start();
      now = const Duration(seconds: 7);
      clock.stop();
      now = const Duration(seconds: 50);
      clock.restart();
      expect(clock.isStopped, isFalse);
      expect(clock.isRunning, isTrue);
      now = const Duration(seconds: 52);
      expect(clock.elapsed, const Duration(seconds: 2));
    });

    test('CLS-02 restart() keeps the holds that are in force', () {
      var now = Duration.zero;
      final clock = AssemblyClock(now: () => now)..start();
      now = const Duration(seconds: 7);
      clock.hold(ClockHold.menu);
      clock.restart();
      expect(clock.isStarted, isTrue);
      expect(clock.isRunning, isFalse, reason: 'the menu is still open');
      now = const Duration(seconds: 40);
      expect(clock.elapsed, Duration.zero);
      clock.release(ClockHold.menu);
      now = const Duration(seconds: 43);
      expect(clock.elapsed, const Duration(seconds: 3));
    });

    test('CLS-02 restart() before any start() starts the clock', () {
      var now = const Duration(seconds: 100);
      final clock = AssemblyClock(now: () => now);
      clock.restart();
      expect(clock.isStarted, isTrue);
      now = const Duration(seconds: 104);
      expect(clock.elapsed, const Duration(seconds: 4));
    });
  });

  group('formatPlayTime', () {
    test('CLS-02 the time reads m:ss, and h:mm:ss from an hour on', () {
      expect(formatPlayTime(Duration.zero), '0:00');
      expect(formatPlayTime(const Duration(milliseconds: 999)), '0:00');
      expect(formatPlayTime(const Duration(seconds: 59)), '0:59');
      expect(formatPlayTime(const Duration(seconds: 60)), '1:00');
      expect(formatPlayTime(const Duration(seconds: 754)), '12:34');
      expect(formatPlayTime(const Duration(seconds: 3599)), '59:59');
      expect(formatPlayTime(const Duration(seconds: 3600)), '1:00:00');
      expect(formatPlayTime(const Duration(seconds: 3725)), '1:02:05');
      expect(formatPlayTime(const Duration(seconds: -4)), '0:00');
    });
  });
}
