// Fake EntitlementService for tests (contract S3-01,
// SA-ENT-6). Per the §1 tree the fake lives in
// test/helpers: every test uses this fake (or a fake
// provider) — no test talks to the real RevenueCat SDK.
import 'package:game_puzzle/services/entitlement_service.dart';

/// In-memory [EntitlementService]: answers from a fixed
/// set of granted entitlement IDs.
///
/// When [error] is provided, the internal lookup throws
/// it and [hasEntitlement] fails closed to false,
/// mirroring the real implementation's contract
/// (SA-ENT-1/SA-ENT-5: hasEntitlement never throws,
/// every data-source error becomes false).
class FakeEntitlementService implements EntitlementService {
  FakeEntitlementService(Set<String> grantedIds, {Object? error})
    : _grantedIds = Set<String>.unmodifiable(grantedIds),
      _error = error;

  final Set<String> _grantedIds;
  final Object? _error;

  @override
  Future<bool> hasEntitlement(String id) async {
    try {
      final error = _error;
      if (error != null) throw error;
      return _grantedIds.contains(id);
    } catch (_) {
      return false;
    }
  }
}
