import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'features/progress_badge/badge_lab_screen.dart';
import 'theme/font_licenses.dart';
import 'theme/paper_fox_theme.dart';
import 'theme/paper_fox_tokens.dart';

/// BADGE-1 DRAFT — debug-only entry point for the
/// progress badge sandbox (docs/proposals/BADGE-1.md).
///
/// Run on a phone with:
///   flutter run -t lib/main_badge_lab.dart
///
/// It touches no database, progress, settings or
/// sound, and the guard below refuses to start outside
/// debug mode, so this file can never ship in a
/// release build.
void main() {
  if (!kDebugMode) {
    throw StateError(
      'The badge lab entry point is debug-only and must never run in a release build.',
    );
  }
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      home: const BadgeLabScreen(),
    ),
  );
}
