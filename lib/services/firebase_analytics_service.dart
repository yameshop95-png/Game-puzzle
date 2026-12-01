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
    return SinkAnalyticsService(FirebaseAnalyticsSink());
  }
  return const NoOpAnalyticsService();
}
