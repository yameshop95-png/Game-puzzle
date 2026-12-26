import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'features/piece_feel/feel_lab_screen.dart';
import 'services/audioplayers_sound_service.dart';
import 'services/haptics_service.dart';
import 'services/menu_settings_store.dart';
import 'theme/font_licenses.dart';
import 'theme/paper_fox_theme.dart';
import 'theme/paper_fox_tokens.dart';

/// FEEL-1 DRAFT — debug-only entry point for the
/// piece feel sandbox (docs/proposals/FEEL-1.md).
///
/// Run on a phone with:
///   flutter run -t lib/main_feel_lab.dart
///
/// It never touches the game's database, progress or
/// settings: music is off, the snap feedback choice
/// lives only in memory, and the guard below refuses
/// to start outside debug mode, so this file can never
/// ship in a release build.
Future<void> main() async {
  if (!kDebugMode) {
    throw StateError(
      'The feel lab entry point is debug-only and must never run in a release build.',
    );
  }
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  const haptics = PlatformHapticsService();
  final hasMotor = await haptics.hasVibrator();
  final snapFeedback = ValueNotifier<SnapFeedback>(
    hasMotor ? SnapFeedback.haptic : SnapFeedback.chime,
  );
  final sound = AudioplayersSoundService(
    musicEnabled: false,
    soundEnabled: true,
    snapFeedbackSource: snapFeedback,
    hapticsService: haptics,
  );
  await sound.start();
  runApp(_FeelLabApp(sound: sound, snapFeedback: snapFeedback));
}

class _FeelLabApp extends StatelessWidget {
  const _FeelLabApp({required this.sound, required this.snapFeedback});

  final AudioplayersSoundService sound;
  final ValueNotifier<SnapFeedback> snapFeedback;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      home: FeelLabScreen(
        image: const AssetImage('content/packs/animals/1/a1p1/play.webp'),
        soundService: sound,
        snapFeedback: snapFeedback,
      ),
    );
  }
}
