import 'package:flutter/services.dart' show PlatformException;
import 'package:purchases_flutter/purchases_flutter.dart';

import 'store_service.dart';

/// Injectable sources for [RevenueCatStoreService]
/// (contract S3-02, SA-ST-2, following the
/// SA-ENT-3 pattern of S3-01): each returns null
/// when the SDK is not configured or the data
/// cannot be fetched.
typedef OfferingsProvider = Future<Offerings?> Function();
typedef PurchaseExecutor = Future<PurchaseResult?> Function(Package package);
typedef RestoreExecutor = Future<CustomerInfo?> Function();

/// Default offerings source: asks the real SDK.
/// Not configured → null without touching the
/// SDK further. Kept to a few lines on purpose,
/// as in S3-01, so coverage does not sag.
Future<Offerings?> _defaultOfferings() async {
  if (!await Purchases.isConfigured) return null;
  return Purchases.getOfferings();
}

/// Default purchase executor: buys through the
/// current, non-deprecated purchase entry point.
Future<PurchaseResult?> _defaultPurchase(Package package) async {
  if (!await Purchases.isConfigured) return null;
  return Purchases.purchase(PurchaseParams.package(package));
}

/// Default restore source.
Future<CustomerInfo?> _defaultRestore() async {
  if (!await Purchases.isConfigured) return null;
  return Purchases.restorePurchases();
}

/// The RevenueCat implementation of [StoreService]
/// (contract S3-02, SA-ST-2). Product and
/// entitlement IDs arrive via the constructor —
/// nothing is hardcoded here. Only the CURRENT
/// offering is considered, and within it only
/// the package whose store product identifier
/// matches the requested product id; every other
/// package is ignored. No result is cached here:
/// the SDK owns its caches (SA-ENT-5 precedent).
class RevenueCatStoreService implements StoreService {
  RevenueCatStoreService({
    required String productId,
    required String entitlementId,
    OfferingsProvider? offeringsProvider,
    PurchaseExecutor? purchaseExecutor,
    RestoreExecutor? restoreExecutor,
  }) : _productId = productId,
       _entitlementId = entitlementId,
       _offerings = offeringsProvider ?? _defaultOfferings,
       _purchase = purchaseExecutor ?? _defaultPurchase,
       _restore = restoreExecutor ?? _defaultRestore;

  final String _productId;
  final String _entitlementId;
  final OfferingsProvider _offerings;
  final PurchaseExecutor _purchase;
  final RestoreExecutor _restore;

  /// The product ID this implementation was wired
  /// for (the shell passes it back on every call).
  String get productId => _productId;

  /// The entitlement ID a purchase must activate.
  String get entitlementId => _entitlementId;

  Future<Package?> _matchingPackage(String id) async {
    final offerings = await _offerings();
    final current = offerings?.current;
    if (current == null) return null;
    for (final package in current.availablePackages) {
      if (package.storeProduct.identifier == id) return package;
    }
    return null;
  }

  @override
  Future<StoreItem?> loadProduct(String productId) async {
    try {
      final package = await _matchingPackage(productId);
      if (package == null) return null;
      final product = package.storeProduct;
      return StoreItem(
        id: product.identifier,
        priceString: product.priceString,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    try {
      final package = await _matchingPackage(productId);
      if (package == null) return PurchaseOutcome.failed;
      final result = await _purchase(package);
      if (result == null) return PurchaseOutcome.failed;
      return result.customerInfo.entitlements.active.containsKey(_entitlementId)
          ? PurchaseOutcome.purchased
          : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      // getErrorCode runs inside this catch clause, so an error it
      // threw would escape purchase() entirely and break the
      // "implementations never throw" contract (audit 22/12/2026,
      // goi 4). Guard it on its own.
      PurchasesErrorCode code;
      try {
        code = PurchasesErrorHelper.getErrorCode(e);
      } catch (_) {
        return PurchaseOutcome.failed;
      }
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      if (code == PurchasesErrorCode.paymentPendingError) {
        return PurchaseOutcome.pending;
      }
      return PurchaseOutcome.failed;
    } catch (_) {
      return PurchaseOutcome.failed;
    }
  }

  @override
  Future<RestoreOutcome> restore() async {
    try {
      final info = await _restore();
      if (info == null) return RestoreOutcome.failed;
      return info.entitlements.active.containsKey(_entitlementId)
          ? RestoreOutcome.restored
          : RestoreOutcome.nothingToRestore;
    } catch (_) {
      return RestoreOutcome.failed;
    }
  }
}
