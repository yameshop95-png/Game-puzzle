// Shows the PaperFoxtail logo intro first, then the app, with a short fade.
//
// Contract SPLASH §0.1 (Paul's ruling, 16 Dec 2026): the first open plays
// the whole intro with sound A and no tap to skip; every later open shows
// the still logo for about 1.2 s, with no sound, and a tap skips it.
import 'package:flutter/widgets.dart';

import '../../services/splash_sound.dart';
import 'paperfox_splash.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.child,
    required this.fullIntro,
    this.sound,
    this.soundEnabled = true,
    this.onSplashFinished,
    this.onPlayedThrough,
    this.bundle,
  });

  /// The screen shown after the intro (the game's home).
  final Widget child;

  /// True on the first open (the long version has not been seen to the
  /// end yet): the whole animation with sound A, no tap to skip. False
  /// on every later open: the still logo, silent, a tap skips it.
  final bool fullIntro;

  /// Sound A of the intro; without it the intro is silent. Used only
  /// with [fullIntro].
  final SplashSound? sound;

  /// Pass the game's "Sound effects" setting.
  final bool soundEnabled;

  /// Called once when the intro ends, however it ends (played through,
  /// skipped, or failed to load). The shell starts the music here.
  final VoidCallback? onSplashFinished;

  /// Called once when the whole intro played to its last frame (not
  /// skipped, not failed to load, never for the still logo).
  final VoidCallback? onPlayedThrough;

  /// Where the splash assets are read from; null reads the app bundle.
  final AssetBundle? bundle;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _done = false;

  void _finish() {
    if (_done || !mounted) return;
    setState(() => _done = true);
    widget.onSplashFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    final full = widget.fullIntro;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _done
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
          : PaperFoxSplash(
              key: const ValueKey('splash'),
              mode: full ? SplashMode.full : SplashMode.still,
              sound: full ? widget.sound : null,
              soundEnabled: widget.soundEnabled,
              allowTapToSkip: !full,
              onPlayedThrough: full ? widget.onPlayedThrough : null,
              onFinished: _finish,
              bundle: widget.bundle,
            ),
    );
  }
}
