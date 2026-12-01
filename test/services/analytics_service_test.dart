// Contract S4-01 unit tests (UNIT-AN-01..07) for
// the typed analytics mapping over a sink.
// Written and hash-locked BEFORE the implementation
// (stacked-PR process). The Generator must not edit,
// skip, or loosen these tests.
//
// The mapping is exercised through the real
// SinkAnalyticsService with the recording
// FakeAnalyticsSink: every case compares the event
// name AND the exact parameter set against literals
// — an extra or a missing key fails the case
// (contract S4-01 §3, SA-AN-8).
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/analytics_service.dart';

import '../helpers/fake_analytics.dart';

void main() {
  group('typed mapping over the fake sink', () {
    test('UNIT-AN-01 app open maps to its event name with no parameters', () {
      final sink = FakeAnalyticsSink();
      final service = SinkAnalyticsService(sink);

      service.logAppOpen();

      expect(sink.events, hasLength(1));
      expect(sink.events.single.name, 'app_open');
      expect(sink.events.single.parameters, isNull);
    });

    test(
      'UNIT-AN-02 theme selected maps with exactly the theme_id parameter',
      () {
        final sink = FakeAnalyticsSink();
        final service = SinkAnalyticsService(sink);

        service.logThemeSelected('animals');

        expect(sink.events, hasLength(1));
        expect(sink.events.single.name, 'theme_selected');
        expect(sink.events.single.parameters, {'theme_id': 'animals'});
      },
    );

    test(
      'UNIT-AN-03 jigsaw puzzle start maps with image, theme, mode and grid size',
      () {
        final sink = FakeAnalyticsSink();
        final service = SinkAnalyticsService(sink);

        service.logPuzzleStart(
          imageId: 'a1p1',
          themeId: 'animals',
          mode: 'jigsaw',
          gridSize: 4,
        );

        expect(sink.events, hasLength(1));
        expect(sink.events.single.name, 'puzzle_start');
        expect(sink.events.single.parameters, {
          'image_id': 'a1p1',
          'theme_id': 'animals',
          'mode': 'jigsaw',
          'grid_size': 4,
        });
      },
    );

    test('UNIT-AN-04 word puzzle start omits the grid_size key entirely', () {
      final sink = FakeAnalyticsSink();
      final service = SinkAnalyticsService(sink);

      service.logPuzzleStart(imageId: 'a1p1', themeId: 'animals', mode: 'word');

      expect(sink.events, hasLength(1));
      expect(sink.events.single.name, 'puzzle_start');
      final parameters = sink.events.single.parameters;
      expect(parameters, {
        'image_id': 'a1p1',
        'theme_id': 'animals',
        'mode': 'word',
      });
      expect(parameters!.containsKey('grid_size'), isFalse);
    });

    test(
      'UNIT-AN-05 completion, paywall, purchase and restore map with exact parameter sets',
      () {
        final sink = FakeAnalyticsSink();
        final service = SinkAnalyticsService(sink);

        service.logPuzzleComplete(
          imageId: 'a1p1',
          themeId: 'animals',
          mode: 'jigsaw',
          gridSize: 3,
          durationSeconds: 87,
        );
        service.logPuzzleComplete(
          imageId: 'a1p1',
          themeId: 'animals',
          mode: 'word',
          durationSeconds: 42,
        );
        service.logPaywallView();
        service.logPurchase('level1_pack');
        service.logRestore();

        expect(sink.names, [
          'puzzle_complete',
          'puzzle_complete',
          'paywall_view',
          'purchase',
          'restore',
        ]);
        expect(sink.events[0].parameters, {
          'image_id': 'a1p1',
          'theme_id': 'animals',
          'mode': 'jigsaw',
          'grid_size': 3,
          'duration_seconds': 87,
        });
        final wordParameters = sink.events[1].parameters;
        expect(wordParameters, {
          'image_id': 'a1p1',
          'theme_id': 'animals',
          'mode': 'word',
          'duration_seconds': 42,
        });
        expect(wordParameters!.containsKey('grid_size'), isFalse);
        expect(sink.events[2].parameters, isNull);
        expect(sink.events[3].parameters, {'product_id': 'level1_pack'});
        expect(sink.events[4].parameters, isNull);
      },
    );
  });

  group('sink failures never escape (SA-AN-3)', () {
    test(
      'UNIT-AN-06 a throwing sink (sync and async) leaves every typed call silent',
      () async {
        for (final asyncError in [false, true]) {
          final sink = FakeAnalyticsSink(
            error: StateError('sink unavailable'),
            asyncError: asyncError,
          );
          final service = SinkAnalyticsService(sink);

          expect(() {
            service.logAppOpen();
            service.logThemeSelected('animals');
            service.logPuzzleStart(
              imageId: 'a1p1',
              themeId: 'animals',
              mode: 'jigsaw',
              gridSize: 3,
            );
            service.logPuzzleComplete(
              imageId: 'a1p1',
              themeId: 'animals',
              mode: 'word',
              durationSeconds: 5,
            );
            service.logPaywallView();
            service.logPurchase('level1_pack');
            service.logRestore();
          }, returnsNormally);
          // Let any failed future land: an unhandled
          // async error would fail this test by itself.
          await Future<void>.delayed(Duration.zero);
          await Future<void>.delayed(Duration.zero);
          expect(sink.events, isEmpty);
        }
      },
    );

    test('UNIT-AN-07 the NoOp service accepts every typed call silently', () {
      const service = NoOpAnalyticsService();

      expect(() {
        service.logAppOpen();
        service.logThemeSelected('animals');
        service.logPuzzleStart(
          imageId: 'a1p1',
          themeId: 'animals',
          mode: 'jigsaw',
          gridSize: 6,
        );
        service.logPuzzleStart(
          imageId: 'a1p1',
          themeId: 'animals',
          mode: 'word',
        );
        service.logPuzzleComplete(
          imageId: 'a1p1',
          themeId: 'animals',
          mode: 'jigsaw',
          gridSize: 6,
          durationSeconds: 1,
        );
        service.logPaywallView();
        service.logPurchase('level1_pack');
        service.logRestore();
      }, returnsNormally);
    });
  });
}
