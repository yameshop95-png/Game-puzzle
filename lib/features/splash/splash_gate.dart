// Shows the PaperFoxtail logo intro first, then the app, with a short fade.
import 'package:flutter/widgets.dart';

import '../../services/splash_sound.dart';
import 'paperfox_splash.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.child,
    this.sound,
    this.soundEnabled = true,
    this.allowTapToSkip = false,
    this.onSplashFinished,
    this.onPlayedThrough,
  });

  /// The screen shown after the intro (the game's home).
  final Widget child;

  /// Sound A of the intro; without it the intro is silent.
  final SplashSound? sound;

  /// Pass the game's "Sound effects" setting.
  final bool soundEnabled;
  final bool allowTapToSkip;

  /// Called once when the intro ends, e.g. to start the music.
  final VoidCallback? onSplashFinished;

  /// Called once when the intro played to its last frame (not skipped,
  /// not failed to load).
  final VoidCallback? onPlayedThrough;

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
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _done
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
          : PaperFoxSplash(
              key: const ValueKey('splash'),
              sound: widget.sound,
              soundEnabled: widget.soundEnabled,
              allowTapToSkip: widget.allowTapToSkip,
              onPlayedThrough: widget.onPlayedThrough,
              onFinished: _finish,
            ),
    );
  }
}
