import 'package:purchases_flutter/purchases_flutter.dart';

/// Nguồn CustomerInfo tiêm được cho
/// [RevenueCatEntitlementService] (contract S3-01,
/// SA-ENT-3): trả null khi SDK chưa cấu hình hoặc
/// không lấy được thông tin — bản cài hiểu là
/// không có quyền.
typedef CustomerInfoProvider = Future<CustomerInfo?> Function();

/// Provider mặc định: hỏi SDK RevenueCat thật.
/// Chưa configure thì trả null ngay, không gọi
/// getCustomerInfo (SA-ENT-3). Viết ít dòng có
/// chủ đích để coverage không tụt.
Future<CustomerInfo?> _defaultCustomerInfoProvider() async {
  if (!await Purchases.isConfigured) return null;
  return Purchases.getCustomerInfo();
}

/// Kiểm tra quyền sử dụng (contract S3-01,
/// SA-ENT-1). Mọi bản cài đều fail-closed:
/// [hasEntitlement] không bao giờ ném lỗi ra
/// ngoài — mọi lỗi của nguồn dữ liệu đều thành
/// false (SA-ENT-5), nơi gọi không cần try/catch.
abstract interface class EntitlementService {
  Future<bool> hasEntitlement(String id);
}

/// Bản cài RevenueCat của [EntitlementService].
///
/// Entitlement ID đến qua constructor — không
/// hardcode ID nào trong lib, không đọc config
/// ở S3-01 (SA-ENT-1); S3-02 truyền ID thật tại
/// điểm nối. Không tự cache: mỗi lần hỏi gọi
/// provider một lần, cache nội bộ là việc của
/// SDK (SA-ENT-5). Bước này KHÔNG nối bản cài
/// vào app.dart (SA-ENT-3).
class RevenueCatEntitlementService implements EntitlementService {
  RevenueCatEntitlementService({
    required String entitlementId,
    CustomerInfoProvider? provider,
  }) : _entitlementId = entitlementId,
       _provider = provider ?? _defaultCustomerInfoProvider;

  final String _entitlementId;
  final CustomerInfoProvider _provider;

  /// Entitlement ID mà bản cài này được nối cho.
  String get entitlementId => _entitlementId;

  @override
  Future<bool> hasEntitlement(String id) async {
    try {
      final info = await _provider();
      if (info == null) return false;
      return info.entitlements.active.containsKey(id);
    } catch (_) {
      return false;
    }
  }
}
