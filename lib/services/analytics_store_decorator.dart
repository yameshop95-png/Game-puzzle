import 'analytics_service.dart';
import 'store_service.dart';

/// A [StoreService] decorator that reports the
/// store outcomes to analytics (contract
/// S4-01, SA-AN-6). The shell wraps the
/// resolved store service with this, so the
/// store screen keeps receiving a plain
/// StoreService and stays untouched (SA-UI-4):
/// the decorator is transparent to it.
///
/// Only real conversions are reported: a
/// purchase event fires only when the wrapped
/// service returns
/// [PurchaseOutcome.purchased], a restore
/// event only on [RestoreOutcome.restored].
/// Every other outcome — and product loads —
/// fire nothing. Outcomes pass through
/// unchanged.
class AnalyticsStoreService implements StoreService {
  AnalyticsStoreService({
    required StoreService inner,
    required AnalyticsService analytics,
  }) : _inner = inner,
       _analytics = analytics;

  final StoreService _inner;
  final AnalyticsService _analytics;

  @override
  Future<StoreItem?> loadProduct(String productId) =>
      _inner.loadProduct(productId);

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    final outcome = await _inner.purchase(productId);
    if (outcome == PurchaseOutcome.purchased) {
      _analytics.logPurchase(productId);
    }
    return outcome;
  }

  @override
  Future<RestoreOutcome> restore() async {
    final outcome = await _inner.restore();
    if (outcome == RestoreOutcome.restored) {
      _analytics.logRestore();
    }
    return outcome;
  }
}
