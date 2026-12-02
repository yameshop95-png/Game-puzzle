// Contract S3-04 (SA-PS-4) — the GameConfig loader:
// the single place in lib that reads gridSizes,
// gateThreshold and freePuzzlesPerTheme from
// config/game_config.json. Written and hash-locked
// BEFORE the loader exists (stacked-PR process).
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/game_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('UNIT-CFG-01 GameConfig.load reads the shipped config file', () async {
    final config = await GameConfig.load();
    expect(config.gridSizes, [3, 4, 6]);
    expect(config.gateThreshold, 0.75);
    expect(config.freePuzzlesPerTheme, 2);
  });

  test('UNIT-CFG-02 fromJson keeps non-default values exactly', () {
    final config = GameConfig.fromJson(const {
      'gridSizes': [3, 4],
      'gateThreshold': 0.5,
      'freePuzzlesPerTheme': 3,
    });
    expect(config.gridSizes, [3, 4]);
    expect(config.gateThreshold, 0.5);
    expect(config.freePuzzlesPerTheme, 3);
  });

  test('UNIT-CFG-03 invalid values fail closed per key', () {
    // Threshold outside (0, 1] closes the gate for good:
    // requiredSolved becomes total + 1.
    expect(
      GameConfig.fromJson(const {'gateThreshold': 1.5}).gateThreshold,
      1.0,
    );
    expect(GameConfig.fromJson(const {'gateThreshold': 0}).gateThreshold, 1.0);
    expect(
      GameConfig.fromJson(const {'gateThreshold': 'high'}).gateThreshold,
      1.0,
    );
    // A negative free count means no free puzzles.
    expect(
      GameConfig.fromJson(const {
        'freePuzzlesPerTheme': -1,
      }).freePuzzlesPerTheme,
      0,
    );
    // Grid sizes: not a list, or nothing valid left, is empty.
    expect(GameConfig.fromJson(const {'gridSizes': 'big'}).gridSizes, isEmpty);
    expect(
      GameConfig.fromJson(const {
        'gridSizes': [3, 0, 'a'],
      }).gridSizes,
      [3],
    );
    // A wholly empty map fails closed on every key.
    final empty = GameConfig.fromJson(const {});
    expect(empty.gridSizes, isEmpty);
    expect(empty.gateThreshold, 1.0);
    expect(empty.freePuzzlesPerTheme, 0);
  });

  test(
    'UNIT-CFG-04 the const defaults mirror the shipped config file',
    () async {
      final loaded = await GameConfig.load();
      const defaults = GameConfig();
      expect(defaults.gridSizes, loaded.gridSizes);
      expect(defaults.gateThreshold, loaded.gateThreshold);
      expect(defaults.freePuzzlesPerTheme, loaded.freePuzzlesPerTheme);
    },
  );
}
