// Audit A10 (Fable CHỈNH 7961809459 item 2):
// GameConfig gridSizes keeps only int values in
// [2, 64] — the cap matches Board.square's own
// limit, so a larger value can no longer pass the
// loader and then throw when the board is built
// (contract S3-04 SA-PS-4, as amended by the
// audit-A erratum). One case per behaviour.
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/game_config.dart';

void main() {
  test('AUDIT-A10-CFG-01 gridSizes drops values above 64 and keeps 64', () {
    final config = GameConfig.fromJson(const {
      'gridSizes': [3, 64, 65, 1000],
    });
    expect(config.gridSizes, [3, 64]);
  });

  test('AUDIT-A10-CFG-02 gridSizes keeps the lower bound at 2', () {
    final config = GameConfig.fromJson(const {
      'gridSizes': [1, 2],
    });
    expect(config.gridSizes, [2]);
  });
}
