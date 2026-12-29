/// The painting coming up through the pieces whose words
/// have just gone into their places.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// For each place that has just become right, how far the
/// painting has come up through it.
///
/// A place is told of the moment its word is put there, and
/// waits as a plain piece until the word lies in it. It
/// notifies on every change, so the sheet that draws it
/// repaints without the rest of the screen.
class WordsSoak extends ChangeNotifier {
  /// The time the painting takes to come up.
  static const Duration length = Duration(milliseconds: 420);

  static const double _waiting = -1;

  final Map<int, double> _places = <int, double>{};

  /// The places not wholly painting yet, waiting ones
  /// included.
  Set<int> get places => _places.keys.toSet();

  /// The places the painting is coming up through, each
  /// with how far it is (0 to 1).
  Iterable<(int, double)> get rising => [
    for (final MapEntry(key: place, value: at) in _places.entries)
      if (at >= 0) (place, at),
  ];

  bool get moving => _places.values.any((at) => at >= 0);

  void wait(int place) {
    _places[place] = _waiting;
    notifyListeners();
  }

  /// The word lies in [place]: the painting comes up.
  void start(int place) {
    if (_places[place] != _waiting) return;
    _places[place] = 0;
    notifyListeners();
  }

  void clear() {
    if (_places.isEmpty) return;
    _places.clear();
    notifyListeners();
  }

  /// Time passed. Returns whether a place is wholly
  /// painting now (the board then draws it at rest).
  bool advance(Duration step) {
    if (!moving) return false;
    final before = _places.length;
    for (final place in _places.keys.toList()) {
      final at = _places[place]!;
      if (at < 0) continue;
      if (at >= 1) {
        _places.remove(place);
      } else {
        _places[place] = math.min(
          1,
          at + step.inMicroseconds / length.inMicroseconds,
        );
      }
    }
    notifyListeners();
    return _places.length != before;
  }
}
