import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'data/app_database.dart';
import 'data/progress_dao.dart';
import 'features/completion/completion_screen.dart';
import 'features/jigsaw_play/jigsaw_play_screen.dart';
import 'features/mode_select/mode_select_screen.dart';
import 'features/privacy/privacy_policy_screen.dart';
import 'features/store/store_screen.dart';
import 'features/word_play/word_play_screen.dart';
import 'features/theme_select/theme_progress.dart';
import 'features/theme_select/theme_select_screen.dart';
import 'services/analytics_service.dart';
import 'services/analytics_store_decorator.dart';
import 'services/asset_loader.dart';
import 'services/entitlement_service.dart';
import 'services/revenuecat_store_service.dart';
import 'services/store_config.dart';
import 'services/store_service.dart';

/// Deterministic tray seed for device flows (contract
/// S1-05 §3, SA-S5-2): set with
/// `--dart-define=GAME_SEED=<n>` (Maestro uses 42).
/// Production builds pass nothing, the seed stays null
/// and puzzles shuffle freely.
const String _seedEnv = String.fromEnvironment('GAME_SEED');
final int? _gameSeed = _seedEnv.isEmpty ? null : int.tryParse(_seedEnv);

Random? _seededRng() => _gameSeed == null ? null : Random(_gameSeed);

/// The app shell (contract S1-04 §5): a [MaterialApp]
/// whose home is the theme select screen, wired so
/// tapping a theme opens the mode select screen for
/// that theme's first level-1 puzzle (S2-01,
/// SA-WP-1) — or an empty screen when the theme has
/// no content yet. Wiring lives here, not in the
/// screens (contract S1-03 SA-UI-4).
///
/// S1-05 (SA-S5-5): the shell owns ONE [ProgressDao]
/// for the app's whole life — the theme provider reads
/// through it and the completion handler writes through
/// the same instance.
///
/// [themeProvider], [assetLoader] and [dao] are
/// test-only overrides; production builds the real
/// provider and DAO over the drift database exactly as
/// S1-02/S1-03 settled.
class MyApp extends StatefulWidget {
  final ThemeProgressProvider? themeProvider;
  final AssetLoader? assetLoader;
  final ProgressDao? dao;

  /// Store overrides (contract S3-02, SA-ST-8):
  /// tests and the debug fake entry point inject
  /// their services/config; production builds the
  /// RevenueCat services from [storeConfig] (or
  /// the config defaults when it is null too).
  final EntitlementService? entitlementService;
  final StoreService? storeService;
  final StoreConfig? storeConfig;

  /// Analytics override (contract S4-01,
  /// SA-AN-4): the real entry point passes the
  /// resolved default service; tests inject a
  /// fake-backed one. When null the shell uses
  /// the NoOp service, so every pre-S4 test and
  /// the debug fake entry point run with
  /// analytics off.
  final AnalyticsService? analytics;

  const MyApp({
    super.key,
    this.themeProvider,
    this.assetLoader,
    this.dao,
    this.entitlementService,
    this.storeService,
    this.storeConfig,
    this.analytics,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  /// The single shared DAO (SA-S5-5); injected in
  /// tests, production drift database otherwise.
  late final ProgressDao _dao =
      widget.dao ?? ProgressDao(AppDatabase.production());

  /// The store wiring (contract S3-02, SA-ST-8):
  /// held as late finals, built once, no listener.
  /// Building them calls no SDK — the RevenueCat
  /// services only touch the SDK when the store
  /// screen actually asks, so the shell stays
  /// lazy until the user opens the store.
  late final StoreConfig _storeConfig =
      widget.storeConfig ?? const StoreConfig();

  late final EntitlementService _entitlementService =
      widget.entitlementService ??
      RevenueCatEntitlementService(
        entitlementId: _storeConfig.basePackEntitlementId,
      );

  /// The analytics wiring (contract S4-01,
  /// SA-AN-5/SA-AN-6): one resolved service for
  /// the app's whole life, NoOp unless the
  /// entry point injected one. The store
  /// service the shell hands out is wrapped in
  /// the analytics decorator, so purchase and
  /// restore conversions are reported without
  /// the store screen knowing (SA-UI-4).
  late final AnalyticsService _analytics =
      widget.analytics ?? const NoOpAnalyticsService();

  late final StoreService _storeService = AnalyticsStoreService(
    inner:
        widget.storeService ??
        RevenueCatStoreService(
          productId: _storeConfig.basePackProductId,
          entitlementId: _storeConfig.basePackEntitlementId,
        ),
    analytics: _analytics,
  );

  @override
  void initState() {
    super.initState();
    // Contract S4-01 (SA-AN-5): the open event
    // fires here, exactly once per cold start —
    // State objects are created once per app
    // run, and nothing re-fires it on resume.
    _analytics.logAppOpen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Puzzle',
      home: Builder(
        builder: (context) {
          final loader = widget.assetLoader ?? AssetLoader();
          final provider =
              widget.themeProvider ??
              AssetThemeProgressProvider(
                assetLoader: loader,
                progressDao: _dao,
              );
          return ThemeSelectScreen(
            provider: provider,
            onThemeSelected: (themeId) {
              _analytics.logThemeSelected(themeId);
              _openPuzzle(context, loader, _dao, themeId, _analytics);
            },
            // S3-02 (SA-ST-4/SA-ST-8): the shell
            // always wires the store entry point.
            onStoreSelected: () => _openStore(context),
            // S4-02 (SA-PP-4): the shell always
            // wires the privacy policy entry point.
            onPrivacySelected: () => _openPrivacyPolicy(context),
          );
        },
      ),
    );
  }

  /// Opens the store screen with the shell's shared
  /// services (contract S3-02, SA-ST-8). This is the
  /// first moment any store/entitlement call can
  /// happen — the shell never touches them earlier.
  void _openStore(BuildContext context) {
    // Contract S4-01 (SA-AN-5): the paywall
    // view event fires ONLY here — every store
    // entry must come through this method or
    // the view is never counted.
    _analytics.logPaywallView();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoreScreen(
          storeService: _storeService,
          entitlementService: _entitlementService,
          productId: _storeConfig.basePackProductId,
          entitlementId: _storeConfig.basePackEntitlementId,
        ),
      ),
    );
  }

  /// Opens the privacy policy screen with the
  /// bundled policy text (contract S4-02, SA-PP-4).
  /// No analytics event fires here — the S4-01
  /// event table is locked and has no policy event.
  void _openPrivacyPolicy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen()),
    );
  }
}

/// Opens the first (theme, level 1) asset, or the empty
/// screen when there is none. Contract §5 words this as
/// `AssetLoader.firstAsset(themeId, level: 1)`; the
/// S1-01 loader has no such helper, so the selection
/// happens here over `load()` (flagged in the contract
/// for Opus to confirm). A manifest that fails to load
/// is treated as "no content" — the empty screen, never
/// a crash.
Future<void> _openPuzzle(
  BuildContext context,
  AssetLoader loader,
  ProgressDao dao,
  String themeId,
  AnalyticsService analytics,
) async {
  PuzzleAsset? found;
  try {
    final assets = await loader.load();
    for (final asset in assets) {
      if (asset.theme == themeId && asset.level == 1) {
        found = asset;
        break;
      }
    }
  } catch (_) {
    found = null;
  }
  final tolerance = await _snapToleranceRatio();
  if (!context.mounted) return;
  final asset = found;
  if (asset == null) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const JigsawEmptyScreen()));
    return;
  }
  // S2-01 (SA-WP-1): a theme tap now lands on the mode
  // select screen; the chosen mode pushes its play
  // screen on top of it.
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ModeSelectScreen(
        asset: asset,
        image: _thumbImage(asset),
        onJigsawSelected: (gs) =>
            _startJigsaw(context, dao, asset, tolerance, gs, analytics),
        onWordsSelected: () {
          // Contract S4-01 (SA-AN-5): the start
          // event fires at the navigation point,
          // not in the route builder.
          analytics.logPuzzleStart(
            imageId: asset.id,
            themeId: asset.theme,
            mode: ProgressModes.word,
          );
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _wordScreen(context, dao, asset, analytics),
            ),
          );
        },
      ),
    ),
  );
}

/// Starts a jigsaw game at the grid size chosen on
/// the mode select screen (contract S2-03 §2,
/// SA-J3-1): pushes a play screen for [asset] at
/// [gridSize] on top of the mode select.
void _startJigsaw(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  double tolerance,
  int gridSize,
  AnalyticsService analytics,
) {
  // Contract S4-01 (SA-AN-5): the start event
  // fires at the navigation point, not in the
  // route builder.
  analytics.logPuzzleStart(
    imageId: asset.id,
    themeId: asset.theme,
    mode: ProgressModes.jigsaw,
    gridSize: gridSize,
  );
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _playScreen(
        context,
        dao,
        asset,
        tolerance,
        analytics,
        gridSize: gridSize,
      ),
    ),
  );
}

/// The thumb provider the mode select header and the
/// word play header share (contract S2-01 §2): the
/// asset's thumb path under the same `content/` prefix
/// as the play image (S1-01 §4).
ImageProvider _thumbImage(PuzzleAsset asset) =>
    ResizeImage(AssetImage('content/${asset.thumbPath}'), width: 600);

/// Builds a play screen for [asset] with the shell's
/// completion wiring (used for the first open and for
/// Play again). The image key prefixes the asset's
/// content-relative play path (S1-01 §4: paths are
/// relative to the `content/` directory). [gridSize]
/// is the size chosen on the mode select screen
/// (S2-03, SA-J3-1); Play again rebuilds with the
/// same size, never a reset to 3.
JigsawPlayScreen _playScreen(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  double tolerance,
  AnalyticsService analytics, {
  int gridSize = 3,
}) {
  return JigsawPlayScreen(
    asset: asset,
    image: ResizeImage(AssetImage('content/${asset.playPath}'), width: 1080),
    rng: _seededRng(),
    snapToleranceRatio: tolerance,
    gridSize: gridSize,
    onCompleted: (elapsed) => _onPuzzleCompleted(
      context,
      dao,
      asset,
      tolerance,
      elapsed,
      analytics,
      gridSize: gridSize,
    ),
  );
}

/// Completion wiring (contract S1-05 §6, SA-S5-5):
/// record the solve first, then show the completion
/// screen — even when the write fails (the failure is
/// only debug-logged, never a crash). Play again pops
/// the completion screen and pushes a fresh play screen
/// for the same asset.
Future<void> _onPuzzleCompleted(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  double tolerance,
  Duration elapsed,
  AnalyticsService analytics, {
  int gridSize = 3,
}) async {
  // Contract S4-01 (SA-AN-5): the completion
  // event carries the very elapsed value this
  // handler records as the solve time below.
  analytics.logPuzzleComplete(
    imageId: asset.id,
    themeId: asset.theme,
    mode: ProgressModes.jigsaw,
    gridSize: gridSize,
    durationSeconds: elapsed.inSeconds,
  );
  try {
    await dao.markSolved(
      asset.id,
      ProgressModes.jigsaw,
      solvedAt: DateTime.now(),
      timeSeconds: elapsed.inSeconds,
    );
  } catch (e) {
    debugPrint('markSolved failed for ${asset.id}: $e');
  }
  if (!context.mounted) return;
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) => CompletionScreen(
        puzzleName: asset.title.isNotEmpty ? asset.title : asset.theme,
        elapsed: elapsed,
        // S1-05: the just-written time is the best;
        // querying the real best is left to S1-06+.
        bestSeconds: elapsed.inSeconds,
        onPlayAgain: () {
          // Contract S4-01 (SA-AN-5): Play again
          // is a fresh entry — the start event
          // fires again at this navigation point.
          analytics.logPuzzleStart(
            imageId: asset.id,
            themeId: asset.theme,
            mode: ProgressModes.jigsaw,
            gridSize: gridSize,
          );
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => _playScreen(
                context,
                dao,
                asset,
                tolerance,
                analytics,
                gridSize: gridSize,
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// Builds a word play screen for [asset] with the
/// shell's completion wiring (contract S2-01 §2/§8).
WordPlayScreen _wordScreen(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  AnalyticsService analytics,
) {
  return WordPlayScreen(
    asset: asset,
    image: _thumbImage(asset),
    rng: _seededRng(),
    onCompleted: (elapsed) =>
        _onWordCompleted(context, dao, asset, elapsed, analytics),
  );
}

/// Word completion wiring (contract S2-01 §8,
/// SA-WP-7): the mirror of the jigsaw handler with
/// mode `word` — record the solve first, then show
/// the completion screen, even when the write fails.
/// Play again pushes a fresh word play screen for
/// the same asset. Best keeps the S1-05 precedent:
/// the just-written time, no real DB query.
Future<void> _onWordCompleted(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  Duration elapsed,
  AnalyticsService analytics,
) async {
  // Contract S4-01 (SA-AN-5): the completion
  // event carries the very elapsed value this
  // handler records as the solve time below;
  // word mode never carries a grid size.
  analytics.logPuzzleComplete(
    imageId: asset.id,
    themeId: asset.theme,
    mode: ProgressModes.word,
    durationSeconds: elapsed.inSeconds,
  );
  try {
    await dao.markSolved(
      asset.id,
      ProgressModes.word,
      solvedAt: DateTime.now(),
      timeSeconds: elapsed.inSeconds,
    );
  } catch (e) {
    debugPrint('markSolved failed for ${asset.id}: $e');
  }
  if (!context.mounted) return;
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) => CompletionScreen(
        puzzleName: asset.title.isNotEmpty ? asset.title : asset.theme,
        elapsed: elapsed,
        bestSeconds: elapsed.inSeconds,
        onPlayAgain: () {
          // Contract S4-01 (SA-AN-5): Play again
          // is a fresh entry — the start event
          // fires again at this navigation point.
          analytics.logPuzzleStart(
            imageId: asset.id,
            themeId: asset.theme,
            mode: ProgressModes.word,
          );
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => _wordScreen(context, dao, asset, analytics),
            ),
          );
        },
      ),
    ),
  );
}

/// The shell's snap tolerance comes from
/// `config/game_config.json` (contract §6); 0.2 is the
/// settled default when the key or the file is absent.
Future<double> _snapToleranceRatio() async {
  try {
    // cache: false — the cached future of a bundled
    // string can outlive the caller (in tests it never
    // completes in a later test's zone; the file is
    // tiny and read once per navigation).
    final raw = await rootBundle.loadString(
      'config/game_config.json',
      cache: false,
    );
    final decoded = jsonDecode(raw);
    if (decoded is Map && decoded['snapToleranceRatio'] is num) {
      return (decoded['snapToleranceRatio'] as num).toDouble();
    }
  } catch (_) {
    // Fall through to the default.
  }
  return 0.2;
}

/// Shown when a theme has no level-1 puzzle yet
/// (contract §5): a plain scaffold, never a crash. The
/// Semantics label is the exact wording the contract
/// pins; the visible text stays English.
class JigsawEmptyScreen extends StatelessWidget {
  const JigsawEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Semantics(
          container: true,
          label: 'Chưa có câu đố',
          child: const ExcludeSemantics(child: Text('No puzzles yet')),
        ),
      ),
    );
  }
}
