// Analytics in app terms (contract S4-01,
// SA-AN-2): this file never imports a provider
// SDK, so the rest of the app depends only on
// these types. Callers use the typed methods
// and never await them (SA-AN-3): the sink
// implementation folds every sink failure into
// silence, the same fail-closed rule as the
// entitlement and store services of S3.
import 'dart:async';

import 'analytics_events.dart';

/// The one output of the analytics layer: a
/// sink receives the (name, parameters) pair
/// the typed mapping produced. The Firebase
/// implementation lives in
/// firebase_analytics_service.dart; tests use
/// a recording fake (SA-AN-8).
abstract interface class AnalyticsSink {
  Future<void> logEvent(String name, Map<String, Object>? parameters);
}

/// Typed analytics calls (contract S4-01 §3).
/// The mode values are the data layer's mode
/// constants; [gridSize] is passed only for
/// the jigsaw mode — word mode omits it and
/// the event then carries no grid key at all.
abstract interface class AnalyticsService {
  /// Once per cold start, from the shell.
  void logAppOpen();

  void logThemeSelected(String themeId);

  void logPuzzleStart({
    required String imageId,
    required String themeId,
    required String mode,
    int? gridSize,
  });

  void logPuzzleComplete({
    required String imageId,
    required String themeId,
    required String mode,
    int? gridSize,
    required int durationSeconds,
  });

  void logPaywallView();

  void logPurchase(String productId);

  void logRestore();
}

/// The sink-backed [AnalyticsService]: each
/// typed call is mapped by analytics_events.dart
/// and pushed into the sink, fire-and-forget.
/// Every sink failure — a synchronous throw or
/// a failed future — is swallowed here
/// (SA-AN-3): analytics can never break the
/// play flow, the purchase flow or the restore
/// flow, and no caller needs a try/catch.
class SinkAnalyticsService implements AnalyticsService {
  SinkAnalyticsService(this._sink);

  final AnalyticsSink _sink;

  void _send(AnalyticsEvent event) {
    try {
      unawaited(
        _sink.logEvent(event.name, event.parameters).catchError((_) {}),
      );
    } catch (_) {
      // A sink that throws synchronously is
      // just as silent as a failed future.
    }
  }

  @override
  void logAppOpen() => _send(appOpenEvent());

  @override
  void logThemeSelected(String themeId) => _send(themeSelectedEvent(themeId));

  @override
  void logPuzzleStart({
    required String imageId,
    required String themeId,
    required String mode,
    int? gridSize,
  }) => _send(
    puzzleStartEvent(
      imageId: imageId,
      themeId: themeId,
      mode: mode,
      gridSize: gridSize,
    ),
  );

  @override
  void logPuzzleComplete({
    required String imageId,
    required String themeId,
    required String mode,
    int? gridSize,
    required int durationSeconds,
  }) => _send(
    puzzleCompleteEvent(
      imageId: imageId,
      themeId: themeId,
      mode: mode,
      gridSize: gridSize,
      durationSeconds: durationSeconds,
    ),
  );

  @override
  void logPaywallView() => _send(paywallViewEvent());

  @override
  void logPurchase(String productId) => _send(purchaseEvent(productId));

  @override
  void logRestore() => _send(restoreEvent());
}

/// An [AnalyticsService] that records nothing
/// (contract S4-01, SA-AN-4): the safe default
/// for tests, debug/profile builds and any run
/// where the provider backend is not
/// configured.
class NoOpAnalyticsService implements AnalyticsService {
  const NoOpAnalyticsService();

  @override
  void logAppOpen() {}

  @override
  void logThemeSelected(String themeId) {}

  @override
  void logPuzzleStart({
    required String imageId,
    required String themeId,
    required String mode,
    int? gridSize,
  }) {}

  @override
  void logPuzzleComplete({
    required String imageId,
    required String themeId,
    required String mode,
    int? gridSize,
    required int durationSeconds,
  }) {}

  @override
  void logPaywallView() {}

  @override
  void logPurchase(String productId) {}

  @override
  void logRestore() {}
}
