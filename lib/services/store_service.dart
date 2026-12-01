// The store in app terms (contract S3-02,
// SA-ST-1): this file never imports the
// purchases SDK, so the rest of the app depends
// only on these types. Implementations never
// throw — every data-source failure is folded
// into the outcome values (fail-closed, the
// same rule as the entitlement service of
// S3-01).

/// One purchasable product, reduced to what the
/// store screen needs: its [id] and the store's
/// own formatted price, used verbatim (the app
/// never formats or hardcodes a price, and never
/// displays the store product's title).
class StoreItem {
  final String id;
  final String priceString;

  const StoreItem({required this.id, required this.priceString});
}

/// How a purchase attempt ended. `purchased` is
/// only reported when the pack's entitlement is
/// active afterwards — an SDK-level success
/// without the entitlement is `failed`.
enum PurchaseOutcome { purchased, cancelled, pending, failed }

/// How a restore attempt ended.
enum RestoreOutcome { restored, nothingToRestore, failed }

/// Loads products, runs purchases and restores
/// them (contract S3-02, SA-ST-1). Restore is
/// part of the interface from S3-02 on; its UI
/// arrives in S3-03 (SA-ST-7).
abstract interface class StoreService {
  /// The item for [productId], or null when no
  /// matching product is available right now.
  Future<StoreItem?> loadProduct(String productId);

  Future<PurchaseOutcome> purchase(String productId);

  Future<RestoreOutcome> restore();
}
