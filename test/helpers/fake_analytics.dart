// Fake analytics sink for tests (contract S4-01,
// SA-AN-8). Records every (name, parameters) pair
// the typed AnalyticsService mapping pushes into
// the sink, in call order, so tests compare event
// names and exact parameter sets against string
// literals. Can be armed with an error — thrown
// synchronously or delivered as a failed future —
// to prove sink errors never escape the service
// (SA-AN-3). No test talks to the real Firebase
// SDK.
import 'package:game_puzzle/services/analytics_service.dart';

/// One recorded sink call: the event name and the
/// exact parameter map (null = no parameters).
class RecordedAnalyticsEvent {
  final String name;
  final Map<String, Object>? parameters;

  const RecordedAnalyticsEvent(this.name, this.parameters);

  @override
  String toString() => 'RecordedAnalyticsEvent($name, $parameters)';
}

class FakeAnalyticsSink implements AnalyticsSink {
  FakeAnalyticsSink({this.error, this.asyncError = false});

  /// When non-null, [logEvent] fails with this
  /// error instead of recording: thrown
  /// synchronously, or as a failed future when
  /// [asyncError] is set.
  Object? error;
  bool asyncError;

  final List<RecordedAnalyticsEvent> events = [];

  /// Just the event names, in order — the shape
  /// most sequence assertions need.
  List<String> get names => [for (final event in events) event.name];

  @override
  Future<void> logEvent(String name, Map<String, Object>? parameters) {
    final failure = error;
    if (failure != null) {
      if (asyncError) return Future<void>.error(failure);
      throw failure;
    }
    events.add(
      RecordedAnalyticsEvent(
        name,
        parameters == null
            ? null
            : Map<String, Object>.unmodifiable(parameters),
      ),
    );
    return Future<void>.value();
  }
}
