import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'analytics_service.dart';

/// The Firebase sink (contract S4-01,
/// SA-AN-4): forwards the (name, parameters)
/// pair to the FlutterFire logEvent call
/// exactly as received — nothing added,
/// nothing dropped, and no user id or user
/// property is ever set anywhere (SA-AN-7).
class FirebaseAnalyticsSink implements AnalyticsSink {
  FirebaseAnalyticsSink([FirebaseAnalytics? analytics])
    : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  /// Turns collection back on for a configured
  /// release run (contract S4-01, SA-AN-7): the
  /// manifest starts collection disabled and the
  /// SDK does NOT re-enable it by itself, so the
  /// provider calls this explicitly when it picks
  /// the Firebase implementation. Fire-and-forget
  /// by design (SA-AN-5): never awaited on a UI
  /// path, and every failure is swallowed —
  /// analytics must never break the app.
  void enableCollection() {
    try {
      _analytics.setAnalyticsCollectionEnabled(true).catchError((_) {});
    } catch (_) {
      // Swallowed on purpose: a failed analytics
      // call degrades to no collection, never to
      // a broken app.
    }
  }

  @override
  Future<void> logEvent(String name, Map<String, Object>? parameters) =>
      _analytics.logEvent(name: name, parameters: parameters);
}

/// The default analytics provider (contract
/// S4-01, SA-AN-4), resolved once by the real
/// entry point and passed into the shell. The
/// Firebase-backed service is used ONLY for a
/// release build whose Firebase initialization
/// succeeded (a default app exists); debug and
/// profile builds, and any run where
/// initialization failed or never happened,
/// get the NoOp service — so an unconfigured
/// build (no provider config file yet, a
/// separate later step) simply runs without
/// analytics.
AnalyticsService defaultAnalyticsService() {
  if (kReleaseMode && Firebase.apps.isNotEmpty) {
    final sink = FirebaseAnalyticsSink();
    sink.enableCollection();
    return SinkAnalyticsService(sink);
  }
  return const NoOpAnalyticsService();
}
