import 'asset_loader.dart';

/// Tập hình mở được trong một chủ đề ở S3-01
/// (contract S3-01, SA-ENT-2 và §8 — ngữ nghĩa
/// khóa của verdict 7289957091).
///
/// Chỉ xét hình level 1 của [themeAssets], giữ
/// thứ tự manifest (manifest chỉ được append —
/// §8). Hình level 2 trở lên không bao giờ có
/// trong kết quả ở S3-01, kể cả khi đã có quyền,
/// và không chiếm suất free khi nằm xen kẽ.
///
/// [ownsBasePack] là bool đã giải sẵn ở tầng gọi
/// (tầng gọi tự hỏi EntitlementService — hàm này
/// không nhận service). Đã có quyền: toàn bộ
/// hình level 1. Chưa có quyền: [freeCount] hình
/// level 1 đầu tiên (ít hơn thì trả hết, chủ đề
/// rỗng thì tập rỗng). [freeCount] do tầng gọi
/// lấy từ `freePuzzlesPerTheme` trong config —
/// không viết cứng trong lib (SA-ENT-7).
///
/// Kết quả không phụ thuộc trạng thái đã giải;
/// tập free không chạy cổng 75%. [freeCount] âm
/// ném [ArgumentError]; 0 là hợp lệ.
Set<String> accessiblePuzzleIds({
  required List<PuzzleAsset> themeAssets,
  required bool ownsBasePack,
  required int freeCount,
}) {
  if (freeCount < 0) {
    throw ArgumentError.value(freeCount, 'freeCount', 'must not be negative');
  }
  final result = <String>{};
  var freeLeft = freeCount;
  for (final asset in themeAssets) {
    if (asset.level != 1) continue;
    if (ownsBasePack) {
      result.add(asset.id);
    } else if (freeLeft > 0) {
      result.add(asset.id);
      freeLeft--;
    }
  }
  return result;
}
