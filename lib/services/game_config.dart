import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// The game's tuning values (contract S3-04,
/// SA-PS-4): the single place in lib that reads
/// `gridSizes`, `gateThreshold` and
/// `freePuzzlesPerTheme` from
/// `config/game_config.json`. No other lib file
/// hardcodes them; the defaults of the const
/// constructor mirror the shipped file (locked
/// against drift by UNIT-CFG-04), while parsing
/// a malformed file fails closed per key — an
/// invalid threshold closes the gate for good,
/// an invalid free count frees nothing, and an
/// invalid grid list offers no grid. Loading
/// never throws (the StoreConfig precedent).
class GameConfig {
  final List<int> gridSizes;
  final double gateThreshold;
  final int freePuzzlesPerTheme;

  const GameConfig({
    this.gridSizes = const [3, 4, 6],
    this.gateThreshold = 0.75,
    this.freePuzzlesPerTheme = 2,
  });

  /// The all-fail-closed value [load] falls back
  /// to when the file cannot be read or decoded.
  static const GameConfig failClosed = GameConfig(
    gridSizes: [],
    gateThreshold: 1.0,
    freePuzzlesPerTheme: 0,
  );

  /// Parses one decoded config map, validating
  /// each key on its own (SA-PS-4): a bad key
  /// takes its fail-closed value, good keys keep
  /// their exact values.
  factory GameConfig.fromJson(Map<String, dynamic> json) {
    final rawGrids = json['gridSizes'];
    final grids = <int>[];
    if (rawGrids is List) {
      for (final value in rawGrids) {
        // Upper bound matches Board.square's own limit (64): a larger
        // value would pass validation here and then throw ArgumentError
        // when the board is built (audit 22/12/2026, goi 1A).
        if (value is int && value >= 2 && value <= 64) grids.add(value);
      }
    }
    final rawThreshold = json['gateThreshold'];
    final threshold =
        (rawThreshold is num && rawThreshold > 0 && rawThreshold <= 1)
        ? rawThreshold.toDouble()
        : 1.0;
    final rawFree = json['freePuzzlesPerTheme'];
    final free = (rawFree is int && rawFree >= 0) ? rawFree : 0;
    return GameConfig(
      gridSizes: List<int>.unmodifiable(grids),
      gateThreshold: threshold,
      freePuzzlesPerTheme: free,
    );
  }

  /// Reads the bundled config asset; any failure
  /// yields [failClosed].
  static Future<GameConfig> load() async {
    try {
      // cache: false, for the same reason as the
      // shell's snap tolerance read in app.dart:
      // a cached future can outlive its caller.
      final raw = await rootBundle.loadString(
        'config/game_config.json',
        cache: false,
      );
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GameConfig.fromJson(decoded);
      }
      if (decoded is Map) {
        return GameConfig.fromJson(decoded.cast<String, dynamic>());
      }
    } catch (_) {
      // Fall through to the fail-closed value.
    }
    return failClosed;
  }
}
