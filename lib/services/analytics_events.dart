/// The single home of the analytics event
/// names and parameter keys (contract S4-01,
/// SA-AN-1): every event-name string literal
/// and every parameter-key string literal in
/// lib/ lives in this file and nowhere else —
/// a static gate in tool/check_e_step.sh
/// (block S4-01) scans for them. The event
/// table itself is pinned by contract S4-01
/// §3; changing a name or a key set here is a
/// contract change, not a refactor.
///
/// An [AnalyticsEvent] is the immutable
/// (name, parameters) pair the typed layer
/// produces and the sink consumes. Parameter
/// values are only String or num — that is
/// all the FlutterFire sink accepts — and a
/// null parameter map means the event carries
/// no parameters at all.
class AnalyticsEvent {
  final String name;
  final Map<String, Object>? parameters;

  const AnalyticsEvent(this.name, this.parameters);
}

/// Cold start, logged once per process by the
/// shell (SA-AN-5). The provider collects its
/// own first-open and session-start events but
/// not this one, so the shell logs it manually
/// (contract §3). No parameters.
AnalyticsEvent appOpenEvent() => const AnalyticsEvent('app_open', null);

/// A theme card tap, with the theme's id.
AnalyticsEvent themeSelectedEvent(String themeId) =>
    AnalyticsEvent('theme_selected', {'theme_id': themeId});

/// Entering a puzzle (first entry and every
/// Play again, fired at the navigation point —
/// SA-AN-5). The grid size key is present only
/// for the jigsaw mode: word mode omits the
/// key entirely, it is never sent empty.
AnalyticsEvent puzzleStartEvent({
  required String imageId,
  required String themeId,
  required String mode,
  int? gridSize,
}) {
  final parameters = <String, Object>{
    'image_id': imageId,
    'theme_id': themeId,
    'mode': mode,
  };
  if (gridSize != null) parameters['grid_size'] = gridSize;
  return AnalyticsEvent('puzzle_start', parameters);
}

/// Finishing a puzzle: the start parameters
/// plus the solving time in whole seconds —
/// the same value the shell writes to the
/// progress DAO for the solve (SA-AN-5).
AnalyticsEvent puzzleCompleteEvent({
  required String imageId,
  required String themeId,
  required String mode,
  int? gridSize,
  required int durationSeconds,
}) {
  final parameters = <String, Object>{
    'image_id': imageId,
    'theme_id': themeId,
    'mode': mode,
    'duration_seconds': durationSeconds,
  };
  if (gridSize != null) parameters['grid_size'] = gridSize;
  return AnalyticsEvent('puzzle_complete', parameters);
}

/// The store screen was opened (fired only by
/// the shell's store entry point, SA-AN-5).
/// No parameters.
AnalyticsEvent paywallViewEvent() => const AnalyticsEvent('paywall_view', null);

/// A purchase actually completed — the funnel
/// marker for the purchase rate. Deliberately
/// carries only the product id: no value,
/// currency or items, and the price string is
/// never parsed (contract §3); revenue lives
/// in the purchases backend.
AnalyticsEvent purchaseEvent(String productId) =>
    AnalyticsEvent('purchase', {'product_id': productId});

/// A restore actually restored a purchase.
/// No parameters.
AnalyticsEvent restoreEvent() => const AnalyticsEvent('restore', null);
