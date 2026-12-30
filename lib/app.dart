import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show AssetBundle, SystemUiOverlayStyle, rootBundle;

import 'data/app_database.dart';
import 'data/progress_dao.dart';
import 'features/completion/completion_screen.dart';
import 'features/gallery_wall/gallery_wall_screen.dart';
import 'features/home/home_screen.dart';
import 'features/jigsaw_play/jigsaw_play_screen.dart';
import 'features/menu/menu_screen.dart';
import 'features/menu/menu_store_screen.dart';
import 'features/menu/sound_screen.dart';
import 'features/mode_select/continue_game_dialog.dart';
import 'features/mode_select/mode_select_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/splash/splash_gate.dart';
import 'features/puzzle_select/puzzle_progress.dart';
import 'features/store/store_screen.dart';
import 'features/word_play/word_play_screen.dart';
import 'features/theme_select/theme_progress.dart';
import 'features/vintage_play/vintage_colour_order.dart';
import 'features/vintage_play/vintage_flag.dart';
import 'features/vintage_play/vintage_hint_count.dart';
import 'features/vintage_play/vintage_play_screen.dart';
import 'services/accessible_puzzles.dart';
import 'services/app_info_service.dart';
import 'services/asset_loader.dart';
import 'services/entitlement_service.dart';
import 'services/external_link_service.dart';
import 'services/game_config.dart';
import 'services/haptics_service.dart';
import 'services/menu_settings_store.dart';
import 'services/revenuecat_store_service.dart';
import 'services/sound_service.dart';
import 'services/sound_settings_store.dart';
import 'services/splash_settings_store.dart';
import 'services/splash_sound.dart';
import 'services/store_config.dart';
import 'services/store_service.dart';
import 'services/wakelock_service.dart';
import 'theme/paper_fox_theme.dart';
import 'theme/paper_fox_tokens.dart';
import 'theme/theme_mode_store.dart';

/// Deterministic tray seed for device flows (contract
/// S1-05 §3, SA-S5-2): set with
/// `--dart-define=GAME_SEED=<n>` (Maestro uses 42).
/// Production builds pass nothing, the seed stays null
/// and puzzles shuffle freely.
const String _seedEnv = String.fromEnvironment('GAME_SEED');
final int? _gameSeed = _seedEnv.isEmpty ? null : int.tryParse(_seedEnv);

Random? _seededRng() => _gameSeed == null ? null : Random(_gameSeed);

/// One root lifetime, as seen by the navigation
/// guard (contract S3-09/S3-09b, carried to the
/// folio drawers by UI-5 §2.7 and to the Gallery
/// wall by ALBUM-1): the shell creates one
/// session per root screen and flips [alive] to
/// false the moment that screen is replaced (a
/// reload) or the wall's room changes.
/// _openPuzzleFromWall checks the session after
/// every await — the root's context stays
/// mounted across those changes, so
/// context.mounted alone cannot stand a late
/// guard down.
class _PuzzleSelectSession {
  bool alive = true;
}

/// The app shell (contract S1-04 §5): a [MaterialApp]
/// whose root is Home (contract ALBUM-1 §1: the
/// Continue card and the Collection Archive line),
/// with the Gallery wall one tap past it; a tap on
/// a wall painting runs the shell's guard. The
/// Shelf (theme select screen) it replaces is
/// gone — Home took the root role, the wall took
/// browsing and picking. Wiring lives here, not
/// in the screens (contract S1-03 SA-UI-4).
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

  /// Game config override (contract S3-04,
  /// SA-PS-4): the entry points pass the loaded
  /// config; tests inject a custom one to drive
  /// the shell with non-default values. When
  /// null the shell uses the const defaults,
  /// which mirror the shipped file.
  final GameConfig? gameConfig;

  /// The theme mode in effect from the first
  /// frame (contract UI-2 §1/§2 D2): the entry
  /// points read the stored choice before
  /// runApp (loadInitialThemeMode) and pass it
  /// here; tests that pass nothing get the P7
  /// default, Light.
  final ThemeMode initialThemeMode;

  /// The stored sound choices in effect from the
  /// first frame (contract SOUND-1 §2.2.4/§2.6.1):
  /// the entry point reads them before runApp
  /// (loadInitialSoundSettings) and passes them
  /// here; tests that pass nothing get Paul's Q4
  /// defaults — both toggles on, track index 0.
  final bool initialMusicEnabled;
  final bool initialSoundEnabled;
  final int initialMusicTrackIndex;

  /// Sound service override (contract SOUND-1
  /// §2.2.4): tests inject a service over a
  /// recording fake backend; the entry points
  /// inject the real AudioplayersSoundService
  /// built from the initial values above; when
  /// null the shell falls back to the silent
  /// NoOp service.
  final SoundService? soundService;

  /// The stored menu choices in effect from the
  /// first frame (contract MENU-1 §2.1.2): the
  /// entry point reads them before runApp
  /// (loadInitialMenuSettings) and passes them
  /// here; tests that pass nothing get the
  /// §2.4.3 defaults for a device with a vibration
  /// motor.
  ///
  /// [snapFeedbackSource] is the one notifier the
  /// entry point seeds from the loader, hands to
  /// the sound service's constructor (§2.10) and
  /// to the shell, which owns its live value.
  final ValueNotifier<SnapFeedback>? snapFeedbackSource;
  final bool initialKeepScreenOn;

  /// The MENU-1 seam overrides (contract §2.1.4):
  /// the entry points build the real services and
  /// pass them here; tests inject recording
  /// fakes; when null the shell falls back to the
  /// no-op service of each seam.
  final HapticsService? hapticsService;
  final WakelockService? wakelockService;
  final ExternalLinkService? externalLinkService;
  final AppInfoService? appInfoService;

  /// Shows the PaperFoxtail logo intro before the
  /// first screen (Opus CHỈNH-3 on the SPLASH
  /// draft). Off by default, so the locked shell
  /// tests that pump a bare `MyApp()` land on the
  /// Shelf at once; only the two entry points
  /// (the real one and the debug fake-store one)
  /// turn it on.
  final bool showSplash;

  /// The intro's one-shot sound, handed in by the
  /// entry points with [showSplash]; null keeps
  /// the intro silent.
  final SplashSound? splashSound;

  /// The whole intro has played through on an
  /// earlier open (read before runApp by the entry
  /// points). Contract SPLASH §0.1: the first open
  /// plays the whole intro with no skip; every
  /// later open shows the still logo (~1.2 s, no
  /// sound) and a tap skips it.
  final bool splashSeenBefore;

  /// Where the intro reads its assets; null reads
  /// the app bundle. Tests pass a bundle that
  /// fails or holds its answer back.
  final AssetBundle? splashBundle;

  /// Continue-card provider override (contract UI-4
  /// §2.1), following the [themeProvider] precedent:
  /// tests inject a fake; when null the shell builds
  /// the production provider from the same loader +
  /// DAO + entitlement/config inputs as the theme
  /// provider.
  final ContinueProgressProvider? continueProvider;

  /// Home totals provider override (contract
  /// ALBUM-1 §1), following the [continueProvider]
  /// precedent: tests inject a fake; when null the
  /// shell builds the production provider from the
  /// same loader + DAO.
  final HomeProgressProvider? homeProvider;

  /// Gallery wall provider override (contract
  /// ALBUM-1 §1), following the same precedent:
  /// tests inject a fake; when null the shell
  /// builds the production provider from the same
  /// loader + DAO + entitlement/config inputs as
  /// the providers above. ([themeProvider] stays
  /// as a field for its existing callers; ALBUM-1
  /// retired the screen it fed.)
  final GalleryWallProvider? wallProvider;

  /// The vintage play screen switch (design draft
  /// "Ban chot v 22/12 e"): when true, a jigsaw game
  /// opens the vintage play screen, which also shows
  /// the finish itself, in place of the current play
  /// screen and completion screen. Off by default —
  /// see `vintage_flag.dart` — so the app, the locked
  /// tests and the CI build behave exactly as before.
  final bool vintagePlay;

  const MyApp({
    super.key,
    this.themeProvider,
    this.continueProvider,
    this.homeProvider,
    this.wallProvider,
    this.assetLoader,
    this.dao,
    this.entitlementService,
    this.storeService,
    this.storeConfig,
    this.gameConfig,
    this.initialThemeMode = ThemeMode.light,
    this.initialMusicEnabled = true,
    this.initialSoundEnabled = true,
    this.initialMusicTrackIndex = 0,
    this.soundService,
    this.snapFeedbackSource,
    this.initialKeepScreenOn = false,
    this.hapticsService,
    this.wakelockService,
    this.externalLinkService,
    this.appInfoService,
    this.showSplash = false,
    this.splashSound,
    this.splashSeenBefore = false,
    this.splashBundle,
    this.vintagePlay = kVintagePlayDefault,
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
  /// Building them calls no SDK. The SA-ST-8
  /// laziness now covers only the StoreService
  /// operations (loadProduct, purchase, restore),
  /// which run solely when the store opens
  /// (contract S3-04, SA-PS-5); entitlement reads
  /// are asked earlier — at theme load, drawer
  /// load and the tile guard —
  /// and are never cached (SA-ENT-5).
  late final StoreConfig _storeConfig =
      widget.storeConfig ?? const StoreConfig();

  late final EntitlementService _entitlementService =
      widget.entitlementService ??
      RevenueCatEntitlementService(
        entitlementId: _storeConfig.basePackEntitlementId,
      );

  /// The store service the shell hands out
  /// (contract NA1 §2.1): the injected
  /// service, or RevenueCat directly — no wrapper.
  late final StoreService _storeService =
      widget.storeService ??
      RevenueCatStoreService(
        productId: _storeConfig.basePackProductId,
        entitlementId: _storeConfig.basePackEntitlementId,
      );

  /// The sound wiring (contract SOUND-1 §2.2.4):
  /// the shell owns the one service for the app's
  /// whole life. The entry points build the real
  /// audioplayers service from the stored initial
  /// values — with the rotation callback that
  /// persists the track index through the shared
  /// DAO — and hand it over here; a shell built
  /// without one (unit/widget tests, where no
  /// audio plugin exists) falls back to the
  /// silent NoOp service, so merely pumping the
  /// shell never touches a real player.
  late final SoundService _soundService =
      widget.soundService ?? const NoOpSoundService();

  /// The two toggle states in effect (§2.6.2):
  /// the shell is their source of truth, starting
  /// from the values the entry point read before
  /// runApp, mirrored into the service and the
  /// settings table on every change.
  late bool _musicEnabled = widget.initialMusicEnabled;
  late bool _soundEnabled = widget.initialSoundEnabled;

  /// The MENU-1 seams (contract §2.1.4): the
  /// injected service, or the no-op fallback of
  /// the seam — the shell never holds a null seam.
  late final HapticsService _hapticsService =
      widget.hapticsService ?? const NoOpHapticsService();
  late final WakelockService _wakelockService =
      widget.wakelockService ?? const NoOpWakelockService();
  late final ExternalLinkService _externalLinkService =
      widget.externalLinkService ?? const NoOpExternalLinkService();
  late final AppInfoService _appInfoService =
      widget.appInfoService ?? const NoOpAppInfoService();

  /// The one live Piece Snap Feedback source
  /// (contract MENU-1 §2.1.2/§2.10): the notifier
  /// the entry point seeded and handed to the
  /// sound service, or the shell's own, seeded
  /// with the §2.4.3 default (Haptic). The shell
  /// writes it beside the DAO on every change, so
  /// the service reads the new mode from the very
  /// next placement.
  late final ValueNotifier<SnapFeedback> _snapFeedbackSource =
      widget.snapFeedbackSource ??
      ValueNotifier<SnapFeedback>(SnapFeedback.haptic);

  /// Whether the keep-screen-on hold stands while
  /// a puzzle is being played (contract MENU-1
  /// §2.7.4): starts from the entry point's read,
  /// written back to the settings table on every
  /// change, like the sound toggles.
  late bool _keepScreenOn = widget.initialKeepScreenOn;

  /// Whether the device has a vibration motor, as
  /// the haptics seam answers (§2.9.1): asked once
  /// at start-up; until the answer lands the Sound
  /// page treats the device as motor-equipped, the
  /// loader's own fail direction for a stored
  /// choice.
  bool _hasVibrator = true;

  /// The version the Menu footer and the About
  /// row show (§2.9.3): asked of the app-info seam
  /// once at start-up; empty until (and unless)
  /// the seam answers, and the surfaces drop the
  /// version segment while it is empty.
  String _appVersion = '';

  /// Whether the Level 1 pack stands owned, for
  /// the Menu's Store summary (§2.3.2): asked of
  /// the entitlement service when the shell starts
  /// and again whenever a store surface pops, so
  /// the summary never shows a stale state.
  bool _level1Owned = false;

  @override
  void initState() {
    super.initState();
    // Contract MENU-1 §2.9.1/§2.9.3/§2.3.2: the
    // three slow answers the Menu surfaces read —
    // the vibration capability, the app version
    // and the Level 1 ownership — are asked once
    // here and land by setState when they arrive;
    // a failed ask keeps the standing default.
    () async {
      try {
        final has = await _hapticsService.hasVibrator();
        if (mounted) setState(() => _hasVibrator = has);
      } catch (_) {
        // The standing default (motor) stands.
      }
    }();
    () async {
      try {
        final version = await _appInfoService.version();
        if (mounted) setState(() => _appVersion = version);
      } catch (_) {
        // The version segment stays dropped.
      }
    }();
    // Level 1 ownership is NOT asked here: the
    // shell never calls the store services before
    // the store opens (WID-ST-12). _openMenu asks
    // on the way in, and the store surfaces ask
    // for themselves.
    // Contract MENU-1 §2.1.3 (MENU-T1-35): the
    // shell also re-reads the settings table at
    // start-up and adopts any value actually
    // stored there over its initial values — the
    // database is the persistence of record, so a
    // shell built without an entry point's reads
    // still opens on the player's choices. Absent
    // keys adopt nothing: the initial values
    // stand, and a value equal to the standing
    // one touches nothing (the service included).
    () async {
      try {
        final music = await _dao.getSetting(musicEnabledSettingKey);
        final sound = await _dao.getSetting(soundEnabledSettingKey);
        final snap = await _dao.getSetting(snapFeedbackSettingKey);
        final keep = await _dao.getSetting(keepScreenOnSettingKey);
        if (!mounted) return;
        if (music != null) {
          final enabled = music == soundSettingOn;
          if (enabled != _musicEnabled) {
            setState(() => _musicEnabled = enabled);
            _soundService.setMusicEnabled(enabled);
          }
        }
        if (sound != null) {
          final enabled = sound == soundSettingOn;
          if (enabled != _soundEnabled) {
            setState(() => _soundEnabled = enabled);
            _soundService.setSoundEnabled(enabled);
          }
        }
        if (snap != null) {
          final mode = switch (snap) {
            'chime' => SnapFeedback.chime,
            'haptic' => SnapFeedback.haptic,
            'off' => SnapFeedback.off,
            _ => null,
          };
          if (mode != null && mode != _snapFeedbackSource.value) {
            setState(() => _snapFeedbackSource.value = mode);
          }
        }
        if (keep != null) {
          final enabled = keep == soundSettingOn;
          if (enabled != _keepScreenOn) {
            setState(() => _keepScreenOn = enabled);
          }
        }
      } catch (_) {
        // The initial values stand.
      }
    }();
    // Contract SOUND-1 §2.2.4: the sound service
    // starts in a post-frame callback beside the
    // open event — preloads the effects and, when
    // Music is on, starts the rotation. Contract
    // SPLASH §0.1 (erratum to SOUND-1 §2.4.1):
    // with the logo intro on, the service starts
    // only when the intro ends (_withSplash), so
    // the music never plays over sound A.
    if (!widget.showSplash) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _soundService.start();
      });
    }
  }

  @override
  void dispose() {
    // Only the shell's own snap source is the
    // shell's to dispose; an injected one belongs
    // to its builder (the entry point shares it
    // with the sound service).
    if (widget.snapFeedbackSource == null) {
      _snapFeedbackSource.dispose();
    }
    _soundService.dispose();
    super.dispose();
  }

  /// Applies a Music toggle change (§2.6.2): the
  /// state flips at once, the service is told,
  /// and the choice is written back so the next
  /// cold start opens in it. A failed write never
  /// crashes and never blocks the change.
  void _onMusicEnabledChanged(bool enabled) {
    setState(() => _musicEnabled = enabled);
    _soundService.setMusicEnabled(enabled);
    () async {
      try {
        await _dao.setSetting(
          musicEnabledSettingKey,
          enabled ? soundSettingOn : soundSettingOff,
        );
      } catch (_) {
        // The choice still applies for this run.
      }
    }();
  }

  /// Applies a Sound effects toggle change; the
  /// mirror of [_onMusicEnabledChanged].
  void _onSoundEnabledChanged(bool enabled) {
    setState(() => _soundEnabled = enabled);
    _soundService.setSoundEnabled(enabled);
    () async {
      try {
        await _dao.setSetting(
          soundEnabledSettingKey,
          enabled ? soundSettingOn : soundSettingOff,
        );
      } catch (_) {
        // The choice still applies for this run.
      }
    }();
  }

  /// Applies a Piece Snap Feedback change
  /// (contract MENU-1 §2.4.3): the mode flips at
  /// once — the live source is written first, so
  /// the sound service's next playPlace already
  /// reads it — and the choice is written back
  /// under its own key so the next cold start
  /// opens in it. A failed write never crashes
  /// and never blocks the change.
  void _onSnapFeedbackChanged(SnapFeedback mode) {
    setState(() => _snapFeedbackSource.value = mode);
    () async {
      try {
        await _dao.setSetting(
          snapFeedbackSettingKey,
          snapFeedbackStoredValue(mode),
        );
      } catch (_) {
        // The choice still applies for this run.
      }
    }();
  }

  /// Applies a Keep-screen-on change (contract
  /// MENU-1 §2.7.4): the mirror of the sound
  /// toggles — state at once, written back under
  /// its own key. The hold itself is taken by the
  /// play screens' scope, which reads the value
  /// when a game opens.
  void _onKeepScreenOnChanged(bool enabled) {
    setState(() => _keepScreenOn = enabled);
    () async {
      try {
        await _dao.setSetting(
          keepScreenOnSettingKey,
          enabled ? soundSettingOn : soundSettingOff,
        );
      } catch (_) {
        // The choice still applies for this run.
      }
    }();
  }

  /// Re-asks the Level 1 ownership for the Menu's
  /// Store summary (contract MENU-1 §2.3.2): a
  /// failed ask keeps the standing value.
  Future<void> _refreshLevel1Owned() async {
    try {
      final owned = await _entitlementService.hasEntitlement(
        _storeConfig.basePackEntitlementId,
      );
      if (mounted && owned != _level1Owned) {
        setState(() => _level1Owned = owned);
      }
    } catch (_) {
      // The standing summary stands.
    }
  }

  /// The game tuning values (contract S3-04,
  /// SA-PS-4): the injected config, or the const
  /// defaults that mirror the shipped file.
  late final GameConfig _gameConfig = widget.gameConfig ?? const GameConfig();

  /// Bumped to rebuild the root screen so it
  /// reloads its data (contract S3-04, SA-PS-5):
  /// the screens keep their futures in their own
  /// state, so a fresh key is how the shell asks
  /// for a reload without the screen files
  /// changing at all.
  int _rootVersion = 0;

  /// The Gallery wall's light-turn pick per room,
  /// remembered across root reloads (review round
  /// 4, item 7): a reload builds a fresh wall
  /// State, and without this memory its fresh
  /// controller dealt a new pick — under Reduce
  /// Motion the turn is supposed never to change,
  /// so the painting lit when the player stepped
  /// into the Menu, the Store or a game is the
  /// painting still lit when they come back. The
  /// wall reports its standing pick through
  /// onGlowPickChanged; the shell hands it back
  /// as the next wall's initialGlowPick.
  final Map<String, int> _wallGlowPicks = {};

  /// Which root surface stands (contract ALBUM-1
  /// §1): Home is the root; the Gallery wall is
  /// one tap past it and Back from the wall
  /// returns here. The deep returns (E5/E7) set
  /// the wall standing with the returned puzzle's
  /// theme before the reload below.
  bool _showingWall = false;

  /// The opening theatre's one arming (item 4 of
  /// 8166379728): the first Home that stands
  /// behind the splash plays it; every later
  /// Home of the session — each return from the
  /// wall or a game rebuilds Home by key — stands
  /// unarmed.
  bool _homeIntroConsumed = false;

  /// The room the wall stands in. On a cold start
  /// it is only a placeholder — entering the wall
  /// from Home resolves the real first room by
  /// the rule (the in-progress painting's theme
  /// wins, then the last room seen, then I
  /// Animals); the wall keeps it in sync through
  /// onThemeChanged as the player moves rooms.
  String _wallThemeId = 'animals';

  /// Whether the game now standing named its own
  /// exit (contract ALBUM-1 §1, review fix): "Back
  /// to themes" and "Back to Home" are different
  /// destinations, and which one applies depends
  /// on the button, not on the road that opened
  /// the game — a game opened from Continue still
  /// owes "Back to themes" the wall of its theme,
  /// and a game opened from the wall still owes
  /// "Back to Home" Home. The play and completion
  /// screens report the named exit through
  /// [_noteExitIntent] before their routes fold;
  /// the entry's own post-route code then stands
  /// down. An exit nobody named (a system back)
  /// keeps the entry's default.
  bool _exitHandled = false;

  /// Applies a named exit at once (the root
  /// surface swaps under the folding routes) and
  /// marks it handled, so the awaiting entry does
  /// not overwrite it with its own default.
  void _noteExitIntent({required bool toWall, String? themeId}) {
    _exitHandled = true;
    if (!mounted) return;
    setState(() {
      _showingWall = toWall;
      if (toWall && themeId != null) _wallThemeId = themeId;
    });
    _reloadRoot();
  }

  /// The live root session (see [_PuzzleSelectSession]):
  /// rotated at every reload and every
  /// player-driven room change, so a guard that
  /// outlives either stands down.
  _PuzzleSelectSession _wallSession = _PuzzleSelectSession();

  void _rotateWallSession() {
    _wallSession.alive = false;
    _wallSession = _PuzzleSelectSession();
  }

  /// The shell navigation guard (contract S3-09,
  /// S3-09b): true while a navigation entry is in
  /// its guard phase (the awaits before its route
  /// is pushed). A tap landing in that window is
  /// dropped, never queued — without it, a fast
  /// second tap re-enters the guard and pushes a
  /// second route. The flag covers only the guard
  /// phase: it is released before the pushed route
  /// is awaited.
  bool _navInFlight = false;

  void _reloadRoot() {
    if (mounted) {
      _rotateWallSession();
      setState(() => _rootVersion++);
    }
  }

  /// F8 (verdict 8175943450): the Home rotation
  /// may advance only until the first rotation
  /// painting of THIS app open has stood. The
  /// root rebuilds on every return to Home, and
  /// each rebuild loads Home again — without
  /// this flag every return dealt the next
  /// painting, though the contract deals one per
  /// open. The flag is spent by the wrapped
  /// onRotationPaintingShown below, the moment a
  /// rotation painting actually stands.
  bool _rotationAdvancePending = true;

  /// The settings-table key for the last room the
  /// wall stood in (contract ALBUM-1 §1: the
  /// first-room rule reads it when no game is in
  /// progress).
  static const String _lastWallThemeSettingKey = 'gallery_last_theme';

  void _persistLastWallTheme(String themeId) {
    () async {
      try {
        await _dao.setSetting(_lastWallThemeSettingKey, themeId);
      } catch (_) {
        // The next entry just falls back a step.
      }
    }();
  }

  /// The Continue provider the shell wires, built
  /// once per call site from the same inputs (a
  /// test override wins, by the themeProvider
  /// precedent).
  ContinueProgressProvider _buildContinueProvider(AssetLoader loader) {
    return widget.continueProvider ??
        AssetContinueProgressProvider(
          assetLoader: loader,
          progressDao: _dao,
          entitlementService: _entitlementService,
          entitlementId: _storeConfig.basePackEntitlementId,
          freeCount: _gameConfig.freePuzzlesPerTheme,
        );
  }

  /// Enters the Gallery wall from Home (contract
  /// ALBUM-1 §1): the first room is the theme of
  /// the game in progress when there is one (the
  /// Continue card's own pick — the accessible
  /// set's newest save, so a locked T10 save never
  /// names the room); else the room last seen;
  /// else the first room of the bar, I Animals.
  Future<void> _openWall(BuildContext context, AssetLoader loader) async {
    var themeId = 'animals';
    try {
      final card = await _buildContinueProvider(loader).loadContinueCard();
      if (card != null) {
        themeId = card.themeId;
      } else {
        final last = await _dao.getSetting(_lastWallThemeSettingKey);
        if (last != null && themeCatalog.any((info) => info.id == last)) {
          themeId = last;
        }
      }
    } catch (_) {
      // A failed read falls back to the default
      // room; the wall itself still opens.
    }
    if (!mounted) return;
    setState(() {
      _showingWall = true;
      _wallThemeId = themeId;
    });
    _rotateWallSession();
  }

  /// Back from the wall lands on Home (contract
  /// ALBUM-1 §1), reloaded so its counts and card
  /// are fresh.
  void _backToHome() {
    if (!mounted) return;
    setState(() => _showingWall = false);
    _reloadRoot();
  }

  /// The theme mode currently in effect
  /// (contract UI-2 §2 D5): starts at the mode
  /// the entry point read from the settings
  /// table, changes the moment the player picks
  /// another in Settings.
  late ThemeMode _themeMode = widget.initialThemeMode;

  /// Applies a Settings choice (contract UI-2 §2
  /// D2/D5): the whole app re-themes at once and
  /// the choice is written back through the same
  /// shared DAO, so the next cold start opens in
  /// it. A failed write never crashes and never
  /// blocks the visual change.
  void _onThemeModeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
    () async {
      try {
        await _dao.setSetting(themeModeSettingKey, themeModeSettingValue(mode));
      } catch (_) {
        // The choice still applies for this run.
      }
    }();
  }

  /// Wraps the first screen in the logo intro when
  /// [MyApp.showSplash] is on (CHỈNH-3); otherwise
  /// returns it unchanged. Contract SPLASH §0.1:
  /// the first open plays the whole intro (sound
  /// A, no skip) and records `splash_seen` when it
  /// plays through; later opens show the still
  /// logo (no sound, tap to skip). The music
  /// starts when the intro ends, however it ends.
  Widget _withSplash(Widget first) {
    if (!widget.showSplash) return first;
    final seen = widget.splashSeenBefore;
    return SplashGate(
      fullIntro: !seen,
      sound: seen ? null : widget.splashSound,
      soundEnabled: _soundEnabled,
      onPlayedThrough: seen ? null : () => markSplashSeen(_dao),
      onSplashFinished: () {
        _soundService.start();
      },
      bundle: widget.splashBundle,
      child: first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PaperFox',
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      themeMode: _themeMode,
      // The Gallery wall's RouteAware observer
      // (contract ALBUM-1 §2.2: the light turn
      // waits while a route covers the wall).
      navigatorObservers: [galleryWallRouteObserver],
      // Contract UI-2 §2 D4: ONE AnnotatedRegion
      // around the whole app (an ancestor of the
      // Navigator), carrying the effective
      // theme's overlay style, so the navigation
      // bar follows the same brightness as the
      // AppBar's own region does at the top.
      builder: (context, child) {
        final overlay = Theme.of(context).appBarTheme.systemOverlayStyle;
        if (overlay == null || child == null) {
          return child ?? const SizedBox.shrink();
        }
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: child,
        );
      },
      home: _withSplash(
        Builder(
          builder: (context) {
            final loader = widget.assetLoader ?? AssetLoader();
            // Contract ALBUM-1 §1: Home is the root;
            // the Gallery wall stands one tap past
            // it. Both surfaces reload by key (the
            // SA-PS-5 mechanism), exactly as the
            // Shelf did.
            if (_showingWall) {
              return GalleryWallScreen(
                key: ValueKey('wall-$_wallThemeId-$_rootVersion'),
                provider:
                    widget.wallProvider ??
                    AssetGalleryWallProvider(
                      assetLoader: loader,
                      progressDao: _dao,
                      entitlementService: _entitlementService,
                      entitlementId: _storeConfig.basePackEntitlementId,
                      freeCount: _gameConfig.freePuzzlesPerTheme,
                      threshold: _gameConfig.gateThreshold,
                    ),
                initialThemeId: _wallThemeId,
                // The light turn's pick survives
                // this reload (review round 4,
                // item 7): the remembered pick for
                // the room seeds the new wall, and
                // the wall keeps the memory current.
                initialGlowPick: _wallGlowPicks[_wallThemeId],
                onGlowPickChanged: (themeId, pick) {
                  if (pick == null) {
                    _wallGlowPicks.remove(themeId);
                  } else {
                    _wallGlowPicks[themeId] = pick;
                  }
                },
                // A tap on a painting runs the one
                // guard (SA-PS-2), as the tiles did.
                onPuzzleSelected: (asset) =>
                    _openPuzzleFromWall(context, loader, asset, _wallSession),
                // Back from the wall lands on Home.
                onBack: _backToHome,
                // MENU-1 (§2.2): the wall's header
                // carries the same Menu entry as
                // Home's masthead.
                onMenuSelected: () => _openMenu(context),
                // The wall keeps the shell's room in
                // sync as the player moves rooms; a
                // room change also retires the live
                // session (the INT-NG-03 pattern) and
                // is remembered for the first-room
                // rule.
                onThemeChanged: (themeId) {
                  // The room is remembered on EVERY
                  // report — written when the room is
                  // SEEN, not only on a tab tap (the
                  // in-progress-rule case: the wall
                  // can open already standing in the
                  // room _openWall resolved, and that
                  // sighting is what the first-room
                  // rule reads back). But the session
                  // rotates only on a REAL room change
                  // (verdict 8222260268, blocker 1):
                  // a remount's report of the SAME
                  // room — the wall rebuilt behind a
                  // returning game, on the "Next
                  // painting" road — used to kill the
                  // session a slow entitlement answer
                  // was still out for, so the guard
                  // stood down and the painting never
                  // opened. Reloads keep their own
                  // rotation in _reloadRoot.
                  final changed = themeId != _wallThemeId;
                  _wallThemeId = themeId;
                  _persistLastWallTheme(themeId);
                  if (changed) _rotateWallSession();
                },
                // The lock banner opens the Store;
                // the wall reloads on return, still
                // in the same room (the E7 pattern).
                onLockedBannerSelected: () async {
                  await _openStore(context);
                  _reloadRoot();
                },
              );
            }
            final homeProvider =
                widget.homeProvider ??
                AssetHomeProgressProvider(
                  assetLoader: loader,
                  progressDao: _dao,
                  entitlementService: _entitlementService,
                  entitlementId: _storeConfig.basePackEntitlementId,
                  freeCount: _gameConfig.freePuzzlesPerTheme,
                  rotationAdvance: () => _rotationAdvancePending,
                );
            // The theatre arms only for the first
            // Home behind the splash (item 4 of
            // 8166379728); the arming is spent as
            // soon as that Home has stood a frame.
            final armIntro = widget.showSplash && !_homeIntroConsumed;
            if (armIntro) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _homeIntroConsumed = true;
              });
            }
            return HomeScreen(
              key: ValueKey('home-$_rootVersion'),
              playIntro: armIntro,
              // UI-4 (§2.1): the Continue card's data
              // source, built from the same inputs as
              // ever (a test override wins, by the
              // themeProvider precedent).
              continueProvider: _buildContinueProvider(loader),
              homeProvider: homeProvider,
              // ALBUM-1 (review round 3, item 5):
              // Home reports the painting it stands
              // on — Swaps included — to the asset
              // provider's rotation memory.
              onRotationPaintingShown: homeProvider is AssetHomeProgressProvider
                  ? (id) {
                      // A rotation painting has stood:
                      // this open's advance is spent
                      // (F8) — and the standing
                      // painting is the one the
                      // rotation memory keeps.
                      _rotationAdvancePending = false;
                      homeProvider.noteRotationPaintingShown(id);
                    }
                  : null,
              // MENU-1 (§2.2, as errata'd for Home by
              // the ruling of 28/12/2026): the shell
              // always wires the one home entry — the
              // hamburger at the hero's top-right
              // opens the Menu page.
              onMenuSelected: () => _openMenu(context),
              // UI-4 (§2.1): one tap on the card goes
              // straight into the restored board.
              onContinueSelected: (card) =>
                  _openContinue(context, loader, card),
              // ALBUM-1 (§1): the Collection Archive
              // line opens the Gallery wall.
              onOpenWall: () => _openWall(context, loader),
              // The rotating painting opens through
              // the one guard, like a wall tap, but
              // its return lands back on Home.
              onPaintingSelected: (asset) => _openPuzzleFromWall(
                context,
                loader,
                asset,
                _wallSession,
                fromHomePainting: true,
              ),
              // The rotation hero's board is dealt
              // at the RAMP-1 grid of the standing
              // painting, from the game's own grid
              // list.
              gridSizes: _gameConfig.gridSizes,
            );
          },
        ),
      ),
    );
  }

  /// Opens the Continue card's board (contract UI-4
  /// §2.1): the asset is looked up in the same
  /// manifest the home Builder loads from, the save
  /// is RE-READ at tap time (never the snapshot the
  /// card was computed from — the board may have
  /// been played on through puzzle select since),
  /// and the play screen is pushed straight away:
  /// no mode select, no second Continue popup (the
  /// card IS the Continue surface; rhythm 1, I4).
  /// A re-read that returns null (the save was
  /// deleted or filtered in between) deals a fresh
  /// board at the card's grid; a save that cannot
  /// even be read follows the _startJigsaw §2.5
  /// path (deleted, then dealt fresh), and a
  /// corrupt save that reads fine is the play
  /// screen's own §2.5 business, exactly as on the
  /// popup path. The mode select → popup path of
  /// SAVE-1 §2.3 stays as it is for entries through
  /// puzzle select. When the play route pops, the
  /// theme list reloads (the SA-PS-5 mechanism), so
  /// the card comes back with the fresh percent.
  Future<void> _openContinue(
    BuildContext context,
    AssetLoader loader,
    ContinueCardViewModel card,
  ) async {
    // Contract S3-09 (S3-09b): the Continue card is
    // a navigation entry like a theme or puzzle tap,
    // so it shares the shell guard — a second tap
    // (or a theme tap) landing in the awaits below
    // is dropped, never queued. The flag is released
    // on every early exit and before the pushed
    // route is awaited.
    if (_navInFlight) return;
    _navInFlight = true;
    _exitHandled = false;
    PuzzleAsset? found;
    try {
      final assets = await loader.load();
      for (final candidate in assets) {
        if (candidate.id == card.imageId) {
          found = candidate;
          break;
        }
      }
    } catch (_) {
      found = null;
    }
    if (!context.mounted || found == null) {
      _navInFlight = false;
      return;
    }
    final asset = found;
    InProgressSave? save;
    var newGame = false;
    try {
      save = await _dao.inProgressFor(card.imageId, card.gridSize);
    } catch (e) {
      debugPrint('inProgressFor failed for ${card.imageId}: $e');
      try {
        // The vintage game's hints used end with it
        // (round 23).
        if (widget.vintagePlay) {
          await endVintageGame(_dao, card.imageId, card.gridSize);
        } else {
          await _dao.deleteInProgress(card.imageId, card.gridSize);
        }
      } catch (_) {
        // The fresh deal below stands either way.
      }
      save = null;
      newGame = true;
    }
    // The vintage screen's hints go with the game
    // (PLAY-1 §2.12; round 22), saved or with nothing
    // placed yet (round 23). The old screen keeps no
    // count, so nothing is read for it.
    final hintsUsed = newGame || !widget.vintagePlay
        ? 0
        : await readVintageHintsUsed(
            _dao,
            card.imageId,
            card.gridSize,
            perGame: VintagePlayScreen.hintsPerGame,
          );
    final tolerance = await _snapToleranceRatio();
    if (!context.mounted) {
      _navInFlight = false;
      return;
    }
    final route = Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _playScreen(
          context,
          _dao,
          asset,
          tolerance,
          gridSize: card.gridSize,
          initialSave: save,
          initialHintsUsed: hintsUsed,
          soundService: _soundService,
          soundOverlayBuilder: _soundOverlaySurface,
          wakelockService: _wakelockService,
          keepScreenOn: _keepScreenOn,
          vintage: _vintageShell(context, loader),
          onExitIntent: _noteExitIntent,
        ),
      ),
    );
    _navInFlight = false;
    await route;
    // Contract ALBUM-1 §1: a game opened from
    // Home's Continue card returns to Home (its
    // "Back to Home"), reloaded so the card comes
    // back with the fresh percent — UNLESS the
    // game named its own exit ("Back to themes"
    // on the completion surface owes the wall of
    // the puzzle's theme), which _noteExitIntent
    // has already applied. (The Shelf-era E6
    // drawer return died with the Desk.)
    if (!_exitHandled) {
      _showingWall = false;
      _reloadRoot();
    }
  }

  /// Opens the Menu page (contract MENU-1 §2.2.3):
  /// a pushed route over home. The page is built
  /// from the shell's live values inside a
  /// StatefulBuilder, and every child surface
  /// (Store, Sound, Setting) refreshes it when it
  /// pops — the summaries read the values in
  /// effect at that moment (§2.3.2), never a
  /// snapshot from when the page opened. When the
  /// Menu itself pops, the Shelf reloads with its
  /// drawer kept (§2.2.4): a purchase inside may
  /// have lifted a tile's lock.
  Future<void> _openMenu(BuildContext context) async {
    await _refreshLevel1Owned();
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setMenuState) => MenuScreen(
            level1Owned: _level1Owned,
            musicEnabled: _musicEnabled,
            soundEnabled: _soundEnabled,
            snapFeedback: _snapFeedbackSource.value,
            themeMode: _themeMode,
            keepScreenOn: _keepScreenOn,
            version: _appVersion,
            onStoreSelected: () async {
              await _openStore(context, menuStore: true);
              await _refreshLevel1Owned();
              if (context.mounted) setMenuState(() {});
            },
            onSoundSelected: () async {
              await _openSoundPage(context);
              if (context.mounted) setMenuState(() {});
            },
            onSettingSelected: () async {
              await _openSettings(context);
              if (context.mounted) setMenuState(() {});
            },
            onPrivacySelected: () => _openPrivacyLink(context),
          ),
        ),
      ),
    );
    _reloadRoot();
  }

  /// Opens the Sound page (contract MENU-1 §2.4):
  /// a pushed route over the Menu, built from the
  /// shell's live values like the Menu itself, so
  /// a flip rebuilds the page in place.
  Future<void> _openSoundPage(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setRouteState) => SoundScreen(
            musicEnabled: _musicEnabled,
            soundEnabled: _soundEnabled,
            snapFeedback: _snapFeedbackSource.value,
            hasVibrator: _hasVibrator,
            onMusicEnabledChanged: (enabled) {
              _onMusicEnabledChanged(enabled);
              setRouteState(() {});
            },
            onSoundEnabledChanged: (enabled) {
              _onSoundEnabledChanged(enabled);
              setRouteState(() {});
            },
            onSnapFeedbackChanged: (mode) {
              _onSnapFeedbackChanged(mode);
              setRouteState(() {});
            },
          ),
        ),
      ),
    );
  }

  /// Builds the in-game Sound overlay surface
  /// (contract MENU-1 §2.5): the Sound surface
  /// itself (§2.4.1), standing in a centred frame
  /// over a scrim. The play screens' scope
  /// (§2.5.2) layers it over the live game inside
  /// the game's own route — the game beneath is
  /// neither left nor rebuilt, its clock keeps
  /// running (§0.4(c)) — and a change lands on
  /// the service at once through the same shell
  /// callbacks as the page form. The surface's
  /// back disc runs [onClose], which folds the
  /// overlay away back onto the same game.
  Widget _soundOverlaySurface(VoidCallback onClose) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560, maxHeight: 560),
            child: SoundScreen(
              musicEnabled: _musicEnabled,
              soundEnabled: _soundEnabled,
              snapFeedback: _snapFeedbackSource.value,
              hasVibrator: _hasVibrator,
              onMusicEnabledChanged: _onMusicEnabledChanged,
              onSoundEnabledChanged: _onSoundEnabledChanged,
              onSnapFeedbackChanged: _onSnapFeedbackChanged,
              onBack: onClose,
            ),
          ),
        ),
      ),
    );
  }

  /// The Privacy row's one road (contract MENU-1
  /// §2.8.1): the official policy URL, opened once
  /// through the link seam; no in-app route is
  /// pushed. A refusal shows the short in-app
  /// fallback line (§2.8.2) and the player stays
  /// on the Menu.
  Future<void> _openPrivacyLink(BuildContext context) async {
    final opened = await _externalLinkService.open(privacyPolicyUrl);
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open the Privacy Policy in your browser.'),
      ),
    );
  }

  /// Opens the store screen with the shell's shared
  /// services (contract S3-02, SA-ST-8). This is the
  /// first moment any StoreService operation
  /// (loadProduct, purchase, restore) can happen;
  /// entitlement reads may already have happened
  /// (theme load, the tile guard — SA-PS-5).
  /// Returns when the store route pops, so callers
  /// can refresh what sits underneath (SA-PS-5).
  ///
  /// Contract MENU-1 §2.6.1: [menuStore] picks the
  /// destination surface — the Menu's own store
  /// (every level pack, its own copy) instead of
  /// the S3-02 paywall screen.
  Future<void> _openStore(
    BuildContext context, {
    bool menuStore = false,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => menuStore
            ? MenuStoreScreen(
                storeService: _storeService,
                entitlementService: _entitlementService,
                productId: _storeConfig.basePackProductId,
                entitlementId: _storeConfig.basePackEntitlementId,
              )
            : StoreScreen(
                storeService: _storeService,
                entitlementService: _entitlementService,
                productId: _storeConfig.basePackProductId,
                entitlementId: _storeConfig.basePackEntitlementId,
              ),
      ),
    );
  }

  /// Runs a restore and reports its outcome with
  /// the SA-SR message set (contract MENU-1
  /// §2.6.3/§2.7.3): the one restore road the Menu
  /// store screen and the Settings row share the
  /// messages of. The store surfaces run their own
  /// copy of the road (their busy state is
  /// theirs); this is the Settings row's.
  Future<void> _restorePurchases(BuildContext context) async {
    final outcome = await _storeService.restore();
    if (!context.mounted) return;
    final message = switch (outcome) {
      RestoreOutcome.restored => 'Purchase restored.',
      RestoreOutcome.nothingToRestore => 'No purchases to restore.',
      RestoreOutcome.failed =>
        'Restore failed. Check your connection and try again.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Replays the whole logo intro (contract
  /// MENU-1 §2.7.5): the full intro stands in a
  /// route of its own over Settings, with the
  /// entry point's intro sound and the Sound
  /// effects choice in effect. The music pauses
  /// for the length of the replay — the service
  /// is told directly, so no setting changes and
  /// nothing is written — and resumes with the
  /// Music choice in effect when the route pops.
  /// The recorded splash_seen flag is neither
  /// written nor cleared: the replay is a
  /// viewing, not a first open.
  Future<void> _replayIntro(BuildContext context) async {
    _soundService.setMusicEnabled(false);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SplashGate(
          fullIntro: true,
          sound: widget.splashSound,
          soundEnabled: _soundEnabled,
          bundle: widget.splashBundle,
          onSplashFinished: () => Navigator.of(routeContext).pop(),
          child: const SizedBox.shrink(),
        ),
      ),
    );
    _soundService.setMusicEnabled(_musicEnabled);
  }

  /// The single guard (contract S3-04, SA-PS-2,
  /// carried to the Gallery wall by ALBUM-1 §1):
  /// every wall painting tap comes through here,
  /// and the entitlement is asked at tap time —
  /// never trusted from what the wall happens to
  /// display. An accessible asset opens the mode
  /// select screen; anything else opens the store
  /// (through [_openStore], so the paywall view
  /// fires exactly once). Whichever route was
  /// pushed, when it pops the wall reloads in the
  /// tapped puzzle's room (E5 for the mode select,
  /// E7 for the store), so the player lands back
  /// on the very wall they left.
  Future<void> _openPuzzleFromWall(
    BuildContext context,
    AssetLoader loader,
    PuzzleAsset asset,
    _PuzzleSelectSession session, {
    bool fromHomePainting = false,
  }) async {
    if (_navInFlight) return;
    _navInFlight = true;
    _exitHandled = false;
    var accessible = false;
    var themeAssets = <PuzzleAsset>[];
    try {
      final assets = await loader.load();
      themeAssets = [
        for (final candidate in assets)
          if (candidate.theme == asset.theme) candidate,
      ];
      final owns = await _entitlementService.hasEntitlement(
        _storeConfig.basePackEntitlementId,
      );
      accessible = accessiblePuzzleIds(
        themeAssets: themeAssets,
        ownsBasePack: owns,
        freeCount: _gameConfig.freePuzzlesPerTheme,
      ).contains(asset.id);
    } catch (_) {
      accessible = false;
    }
    // Contract S3-09 (S3-09b): context.mounted
    // cannot see a wall whose room has changed
    // underneath the guard (the context belongs
    // to the app root), so the session is checked
    // alongside it. A dead session stands the
    // guard down: no push — and the flag is still
    // released.
    if (!context.mounted || !session.alive) {
      _navInFlight = false;
      return;
    }
    if (!accessible) {
      _navInFlight = false;
      await _openStore(context);
      if (!context.mounted) return;
      // E7: back from the store, the wall still
      // stands in the locked painting's room —
      // unless the tap came from Home's rotating
      // painting, whose return is Home itself.
      if (fromHomePainting) {
        _showingWall = false;
      } else {
        _showingWall = true;
        _wallThemeId = asset.theme;
      }
      _reloadRoot();
      return;
    }
    final tolerance = await _snapToleranceRatio();
    if (!context.mounted || !session.alive) {
      _navInFlight = false;
      return;
    }
    // Contract RAMP-1 §2.5: the position ramp
    // default for THIS puzzle, computed fresh on
    // every open from the manifest order — the
    // screen only receives the resolved size,
    // never the position. A masterpiece asset
    // gets the value too; the screen's SA-MP-4
    // branch ignores it (§2.2).
    final position = positionInLevel(themeAssets, asset.id, asset.level);
    final resolved = rampDefaultGridSize(
      level: asset.level,
      position: position,
      gridSizes: _gameConfig.gridSizes,
    );
    final route = Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ModeSelectScreen(
          asset: asset,
          image: _thumbImage(asset),
          gridSizes: _gameConfig.gridSizes,
          isMasterpiece: asset.masterpiece,
          defaultGridSize: resolved,
          // Contract ALBUM-1 §2.5: opened from the
          // wall, the mode select prints the
          // painting's catalogue number and the
          // full-name treatment.
          catalogueNumber: position,
          onJigsawSelected: (gs) => _startJigsaw(
            context,
            _dao,
            asset,
            tolerance,
            gs,
            soundService: _soundService,
            soundOverlayBuilder: _soundOverlaySurface,
            wakelockService: _wakelockService,
            keepScreenOn: _keepScreenOn,
            vintage: _vintageShell(context, loader),
            onExitIntent: _noteExitIntent,
          ),
          onWordsSelected: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => _wordScreen(
                  context,
                  _dao,
                  asset,
                  _soundService,
                  soundOverlayBuilder: _soundOverlaySurface,
                  wakelockService: _wakelockService,
                  keepScreenOn: _keepScreenOn,
                  onExitIntent: _noteExitIntent,
                ),
              ),
            );
          },
        ),
      ),
    );
    _navInFlight = false;
    await route;
    if (!context.mounted) return;
    // A named exit ("Back to Home" in the game's
    // menu, "Back to themes" on its completion
    // surface) has already landed where it named;
    // the entry's default below must not
    // overwrite it (review fix).
    if (_exitHandled) return;
    if (fromHomePainting) {
      // Opened from Home's rotating painting: the
      // unnamed return is Home.
      _showingWall = false;
      _reloadRoot();
      return;
    }
    // E5: back on the wall, in this painting's
    // room, with its counts fresh.
    _showingWall = true;
    _wallThemeId = asset.theme;
    _reloadRoot();
  }

  /// What the shell hands a vintage play screen, or
  /// null when the vintage switch is off — and with
  /// null every caller below builds the current play
  /// screen exactly as before.
  _VintageShell? _vintageShell(BuildContext context, AssetLoader loader) {
    if (!widget.vintagePlay) return null;
    return _VintageShell(
      onNextPainting: (current) => _openNextPainting(context, loader, current),
      // The vintage screen's two named exits
      // (contract ALBUM-1 §1, review fix): each
      // reports its destination, then the game's
      // routes fold to the root, which already
      // stands where the exit named.
      onExit: (current, {required toWall}) {
        _noteExitIntent(toWall: toWall, themeId: current.theme);
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      // The Restart box's Settings show and change the
      // shell's own values, read when the screen is
      // built (each change rebuilds the routes).
      themeMode: () => _themeMode,
      onThemeModeChanged: _onThemeModeChanged,
      keepScreenOn: () => _keepScreenOn,
      onKeepScreenOnChanged: _onKeepScreenOnChanged,
    );
  }

  /// Vintage play, "Next painting": back to the wall,
  /// then the next painting of the same theme (in
  /// manifest order) opens the way a tap on its
  /// painting would — through [_openPuzzleFromWall],
  /// so the entitlement guard and the mode select
  /// screen are the usual ones. After the last
  /// painting of a theme it is simply "back to the
  /// wall".
  Future<void> _openNextPainting(
    BuildContext context,
    AssetLoader loader,
    PuzzleAsset current,
  ) async {
    PuzzleAsset? next;
    try {
      final assets = await loader.load();
      var seen = false;
      for (final candidate in assets) {
        if (candidate.theme != current.theme) continue;
        if (seen) {
          next = candidate;
          break;
        }
        if (candidate.id == current.id) seen = true;
      }
    } catch (_) {
      next = null;
    }
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    final target = next;
    if (target == null) return;
    // The entry that opened this game is still waiting
    // on its route. The pop above completes it, and it
    // reloads the wall with a new session. Let that
    // happen first, then open the next painting on the
    // fresh wall.
    await Future<void>.delayed(Duration.zero);
    if (!context.mounted) return;
    await _openPuzzleFromWall(context, loader, target, _wallSession);
  }

  /// Opens the settings screen (contract UI-2 §2
  /// D5): a pushed route, from the Menu now
  /// (MENU-1 §2.3.1). The route content rebuilds
  /// itself on every pick (StatefulBuilder), so
  /// the radio check follows the choice even
  /// though the screen itself is stateless.
  ///
  /// Contract MENU-1 §2.7: the shell wires the
  /// MENU-1 rows — Keep screen on, Restore
  /// Purchases, Support, About, Rate the App and,
  /// only when the splash_seen flag already
  /// stands, Show Intro Again. The flag is read
  /// before the push, so the row set is settled
  /// when the route lands. Music and Sound
  /// effects are NOT wired: they live on the
  /// Sound page alone (§2.7.1).
  Future<void> _openSettings(BuildContext context) async {
    var seenIntro = false;
    try {
      seenIntro = await _dao.getSetting(splashSeenSettingKey) != null;
    } catch (_) {
      seenIntro = false;
    }
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setRouteState) => SettingsScreen(
            themeMode: _themeMode,
            onThemeModeChanged: (mode) {
              _onThemeModeChanged(mode);
              setRouteState(() {});
            },
            keepScreenOn: _keepScreenOn,
            onKeepScreenOnChanged: (enabled) {
              _onKeepScreenOnChanged(enabled);
              setRouteState(() {});
            },
            onRestorePurchases: () => _restorePurchases(context),
            onSupportSelected: () =>
                _externalLinkService.open(supportMailtoUrl),
            appVersion: _appVersion,
            onRateAppSelected: () => _externalLinkService.open(rateAppStoreUrl),
            showIntroAgain: seenIntro,
            onShowIntroAgain: () => _replayIntro(context),
          ),
        ),
      ),
    );
  }
}

/// Guards [_startJigsaw] across its async gap (the
/// save query and the popup): a second grid confirm
/// while one start is in flight is ignored, so a
/// double tap never raises two popups or pushes two
/// boards.
bool _jigsawStartInFlight = false;

/// Starts a jigsaw game at the grid size chosen on
/// the mode select screen (contract S2-03 §2,
/// SA-J3-1): pushes a play screen for [asset] at
/// [gridSize] on top of the mode select.
///
/// Contract SAVE-1 §2.3 (OP-3(a)): before the push,
/// the save of exactly (asset.id, gridSize) is asked
/// — the grid the player just confirmed. A save
/// there raises the Continue/New game popup: Continue
/// enters the restored board, New game deletes that
/// one save and deals fresh, and dismissing the popup
/// (back or tap outside) deletes nothing and opens
/// no board. No save — or a save that cannot even be
/// read (§2.5: deleted, then dealt fresh) — goes
/// straight to the board, exactly as before SAVE-1.
/// A restored board is an ordinary start (§2.8).
Future<void> _startJigsaw(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  double tolerance,
  int gridSize, {
  SoundService? soundService,
  Widget Function(VoidCallback onClose)? soundOverlayBuilder,
  WakelockService? wakelockService,
  bool keepScreenOn = false,
  _VintageShell? vintage,
  void Function({required bool toWall, String? themeId})? onExitIntent,
}) async {
  if (_jigsawStartInFlight) return;
  _jigsawStartInFlight = true;
  try {
    InProgressSave? save;
    // A new game: the vintage game's hints used end
    // with its save (round 23).
    var newGame = false;
    Future<void> endGame() => vintage == null
        ? dao.deleteInProgress(asset.id, gridSize)
        : endVintageGame(dao, asset.id, gridSize);
    try {
      save = await dao.inProgressFor(asset.id, gridSize);
    } catch (e) {
      debugPrint('inProgressFor failed for ${asset.id}: $e');
      try {
        await endGame();
      } catch (_) {
        // The fresh deal below stands either way.
      }
      save = null;
      newGame = true;
    }
    if (save != null) {
      if (!context.mounted) return;
      final restore = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => ContinueGameDialog(
          puzzleTitle: asset.title.isNotEmpty ? asset.title : asset.theme,
          image: _thumbImage(asset),
          percent: inProgressPercent(save!.placed),
          onContinue: () => Navigator.of(dialogContext).pop(true),
          onNewGame: () => Navigator.of(dialogContext).pop(false),
        ),
      );
      if (restore == null) return;
      if (!restore) {
        try {
          await endGame();
        } catch (e) {
          debugPrint('deleteInProgress failed for ${asset.id}: $e');
        }
        save = null;
        newGame = true;
      }
    }
    // The vintage screen's hints go with the game
    // (PLAY-1 §2.12; round 22), saved or with nothing
    // placed yet (round 23): with no save and no "New
    // game", the count read is the game's. The old
    // screen keeps no count, so nothing is read for it.
    final hintsUsed = newGame || vintage == null
        ? 0
        : await readVintageHintsUsed(
            dao,
            asset.id,
            gridSize,
            perGame: VintagePlayScreen.hintsPerGame,
          );
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _playScreen(
          context,
          dao,
          asset,
          tolerance,
          gridSize: gridSize,
          initialSave: save,
          initialHintsUsed: hintsUsed,
          soundService: soundService,
          soundOverlayBuilder: soundOverlayBuilder,
          wakelockService: wakelockService,
          keepScreenOn: keepScreenOn,
          vintage: vintage,
          onExitIntent: onExitIntent,
        ),
      ),
    );
  } finally {
    _jigsawStartInFlight = false;
  }
}

/// The thumb provider the mode select header uses
/// (contract S2-01 §2): the asset's thumb path under
/// the same `content/` prefix as the play image
/// (S1-01 §4). The word play screen no longer shares
/// it — WORDS-1 §2.4 gives Words the play image at
/// the 1080 decode cap, like the jigsaw screen.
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
///
/// Contract MENU-1: the shell also hands down the
/// Sound overlay builder (the in-game overlay,
/// §2.5) and, when a wakelock seam rides along,
/// wraps the screen in the keep-screen-on scope
/// (§2.9.2) — the hold is taken and released with
/// the game's route, Play again included (the
/// completion handlers receive the same pair and
/// pass it on).
Widget _playScreen(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  double tolerance, {
  int gridSize = 3,
  InProgressSave? initialSave,
  int initialHintsUsed = 0,
  SoundService? soundService,
  Widget Function(VoidCallback onClose)? soundOverlayBuilder,
  WakelockService? wakelockService,
  bool keepScreenOn = false,
  _VintageShell? vintage,
  void Function({required bool toWall, String? themeId})? onExitIntent,
}) {
  if (vintage != null) {
    return _vintagePlayScreen(
      dao,
      asset,
      vintage,
      gridSize: gridSize,
      initialSave: initialSave,
      initialHintsUsed: initialHintsUsed,
      soundService: soundService,
      soundOverlayBuilder: soundOverlayBuilder,
      wakelockService: wakelockService,
      keepScreenOn: keepScreenOn,
    );
  }
  JigsawPlayScreen screen(ValueNotifier<bool>? overlayOpen) => JigsawPlayScreen(
    asset: asset,
    image: ResizeImage(AssetImage('content/${asset.playPath}'), width: 1080),
    rng: _seededRng(),
    snapToleranceRatio: tolerance,
    gridSize: gridSize,
    // Contract SAVE-1 §2.2/§2.3: the screen always
    // gets the shell's DAO (its save points persist
    // the board) and, on the Continue path only, the
    // save to restore. Play again passes no save —
    // always a fresh board (§1.3).
    progressDao: dao,
    initialSave: initialSave,
    // Contract SOUND-1 §2.3.1: the shell's sound
    // service rides down so a home landing sounds.
    soundService: soundService,
    onSoundAction: overlayOpen == null ? null : () => overlayOpen.value = true,
    soundOverlayOpen: overlayOpen,
    onCompleted: (elapsed) => _onPuzzleCompleted(
      context,
      dao,
      asset,
      tolerance,
      elapsed,
      gridSize: gridSize,
      soundService: soundService,
      soundOverlayBuilder: soundOverlayBuilder,
      wakelockService: wakelockService,
      keepScreenOn: keepScreenOn,
      onExitIntent: onExitIntent,
    ),
  );
  Widget result = soundOverlayBuilder == null
      ? screen(null)
      : _InGameSoundScope(
          childBuilder: screen,
          overlayBuilder: soundOverlayBuilder,
        );
  if (wakelockService == null) return result;
  return _KeepScreenOnScope(
    service: wakelockService,
    enabled: keepScreenOn,
    child: result,
  );
}

/// What the shell hands a vintage play screen (design
/// draft "Ban chot v 22/12 e"). Its presence is the
/// switch: [_playScreen] builds the vintage screen
/// when it is given one, and the current screen when
/// it is not.
class _VintageShell {
  const _VintageShell({
    required this.onNextPainting,
    required this.onExit,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.keepScreenOn,
    required this.onKeepScreenOnChanged,
  });

  /// "Next painting", with the painting just solved.
  final void Function(PuzzleAsset current) onNextPainting;

  /// A named exit from the game, with the painting
  /// being left: [toWall] is "Back to themes" (the
  /// wall of the painting's theme), false is "Back
  /// to Home". The shell applies the destination
  /// and folds the routes.
  final void Function(PuzzleAsset current, {required bool toWall}) onExit;

  /// The shell's theme choice and Keep screen on, as
  /// they stand now, and how to change them: the
  /// Settings of the vintage screen's Restart box
  /// (chat, 24 Dec 2026, "Dựng cả ba mục"). Read as
  /// functions, because a game's route keeps the
  /// shell it was opened with while these change.
  final ThemeMode Function() themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool Function() keepScreenOn;
  final ValueChanged<bool> onKeepScreenOnChanged;
}

/// The display name of a theme ("Landmarks"), from
/// the theme catalogue; the id itself when the
/// catalogue does not know it.
String _themeDisplayName(String themeId) {
  for (final info in themeCatalog) {
    if (info.id == themeId) return info.displayName;
  }
  return themeId;
}

/// Builds the vintage play screen for [asset] with
/// the same shell wiring as the current play screen:
/// the DAO and the save to continue, the sound
/// service, the in-game Sound sheet and the
/// keep-screen-on hold. The vintage screen shows the
/// finish itself, so there is no completion route:
/// [_onVintageSolved] records the solve and the
/// screen stays. "Play again" is a new game on the
/// same screen.
Widget _vintagePlayScreen(
  ProgressDao dao,
  PuzzleAsset asset,
  _VintageShell vintage, {
  int gridSize = 3,
  InProgressSave? initialSave,
  int initialHintsUsed = 0,
  SoundService? soundService,
  Widget Function(VoidCallback onClose)? soundOverlayBuilder,
  WakelockService? wakelockService,
  bool keepScreenOn = false,
}) {
  VintagePlayScreen screen(
    ValueNotifier<bool>? overlayOpen,
  ) => VintagePlayScreen(
    asset: asset,
    image: ResizeImage(AssetImage('content/${asset.playPath}'), width: 1080),
    themeName: _themeDisplayName(asset.theme),
    rng: _seededRng(),
    // A new game deals the tray grouped by colour
    // (PLAY-1 §2.13(A)), measured on the painting's
    // own file at its own size.
    trayOrderSource: () => loadVintageColourOrder(
      loadBytes: () => rootBundle.load('content/${asset.playPath}'),
      gridSize: gridSize,
      focalX: asset.focalX,
      focalY: asset.focalY,
      framing: asset.jigsawFraming,
    ),
    gridSize: gridSize,
    progressDao: dao,
    initialSave: initialSave,
    initialHintsUsed: initialHintsUsed,
    soundService: soundService,
    onSoundAction: overlayOpen == null ? null : () => overlayOpen.value = true,
    soundOverlayOpen: overlayOpen,
    onSolved: (elapsed) =>
        _onVintageSolved(dao, asset, elapsed, gridSize: gridSize),
    // The display is kept awake for a game, not for
    // the story after it: the hold is given back when
    // the last piece lands and taken again by "Play
    // again". Keep screen on is read as it stands
    // now: the box's Settings can change it mid-game.
    onPlayingChanged: wakelockService == null
        ? null
        : (playing) => wakelockService.setKeepScreenOn(
            playing && vintage.keepScreenOn(),
          ),
    onNextPainting: () => vintage.onNextPainting(asset),
    onBackToThemes: () => vintage.onExit(asset, toWall: true),
    onBackToHome: () => vintage.onExit(asset, toWall: false),
    themeMode: vintage.themeMode(),
    onThemeModeChanged: vintage.onThemeModeChanged,
    keepScreenOn: vintage.keepScreenOn(),
    onKeepScreenOnChanged: vintage.onKeepScreenOnChanged,
  );
  Widget result = soundOverlayBuilder == null
      ? screen(null)
      : _InGameSoundScope(
          childBuilder: screen,
          overlayBuilder: soundOverlayBuilder,
        );
  if (wakelockService == null) return result;
  return _KeepScreenOnScope(
    service: wakelockService,
    enabled: keepScreenOn,
    child: result,
  );
}

/// Vintage completion wiring: the same two writes as
/// [_onPuzzleCompleted] — record the solve, then end
/// the in-progress save, each in its own try, a
/// failure only debug-logged — and no navigation: the
/// vintage screen is already showing the story. The
/// save ends with its hints used, in one transaction,
/// so the next game of this painting and grid has
/// three, saved or not (round 23).
Future<void> _onVintageSolved(
  ProgressDao dao,
  PuzzleAsset asset,
  Duration elapsed, {
  int gridSize = 3,
}) async {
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
  try {
    await endVintageGame(dao, asset.id, gridSize);
  } catch (e) {
    debugPrint('deleteInProgress failed for ${asset.id}: $e');
  }
}

/// The in-game Sound overlay's layer (contract
/// MENU-1 §2.5.2): the overlay stands over the
/// game in the game's own route, so the game's
/// state (and its running clock) is untouched.
/// While it stands, the scope holds the route's
/// pop (PopScope, canPop false): the play
/// screen's AppBar back button folds away — so
/// the surface's own back disc is the one "Back"
/// on screen — and a system back press lands on
/// the scope instead, which folds the overlay
/// away (§2.5.2: back closes the overlay, never
/// the game). Closing restores the pop and the
/// back button with it.
class _InGameSoundScope extends StatefulWidget {
  /// Builds the game itself around the scope's
  /// own open flag: the screen's Sound action
  /// raises it, its AppBar reads it.
  final Widget Function(ValueNotifier<bool> open) childBuilder;

  /// Builds the overlay surface; the callback
  /// handed over folds it away.
  final Widget Function(VoidCallback onClose) overlayBuilder;

  const _InGameSoundScope({
    required this.childBuilder,
    required this.overlayBuilder,
  });

  @override
  State<_InGameSoundScope> createState() => _InGameSoundScopeState();
}

class _InGameSoundScopeState extends State<_InGameSoundScope> {
  // The flag lives in this State, never in the
  // route builder's locals: a shell rebuild (a
  // settings change landing from the overlay
  // itself) re-runs the route builder, and a
  // flag re-created there would read closed and
  // fold the overlay away mid-edit. The State —
  // and with it the game screen's own State —
  // survives the rebuild.
  final ValueNotifier<bool> _open = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _open,
      builder: (context, isOpen, _) {
        return PopScope(
          canPop: !isOpen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && isOpen) _open.value = false;
          },
          child: Stack(
            children: [
              widget.childBuilder(_open),
              if (isOpen)
                Positioned.fill(
                  child: widget.overlayBuilder(() => _open.value = false),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The keep-screen-on hold (contract MENU-1
/// §2.9.2): wraps a play screen for the length of
/// a game. Entering with the setting on takes the
/// hold at once; leaving the play screen — by
/// back, by the completion route replacing it, by
/// any pop — releases it. With the setting off
/// the hold is never taken (the release still
/// stands; releasing a hold never taken is the
/// seam's no-op).
class _KeepScreenOnScope extends StatefulWidget {
  final WakelockService service;
  final bool enabled;
  final Widget child;

  const _KeepScreenOnScope({
    required this.service,
    required this.enabled,
    required this.child,
  });

  @override
  State<_KeepScreenOnScope> createState() => _KeepScreenOnScopeState();
}

class _KeepScreenOnScopeState extends State<_KeepScreenOnScope> {
  @override
  void initState() {
    super.initState();
    if (widget.enabled) widget.service.setKeepScreenOn(true);
  }

  @override
  void dispose() {
    widget.service.setKeepScreenOn(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
  Duration elapsed, {
  int gridSize = 3,
  SoundService? soundService,
  Widget Function(VoidCallback onClose)? soundOverlayBuilder,
  WakelockService? wakelockService,
  bool keepScreenOn = false,
  void Function({required bool toWall, String? themeId})? onExitIntent,
}) async {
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
  // Contract SAVE-1 §2.4(1): solved ends the save —
  // the (asset.id, gridSize) in-progress row is
  // deleted in its OWN try, independent of the
  // markSolved outcome above in both directions; a
  // failed delete is only debug-logged and never
  // blocks the completion screen.
  try {
    await dao.deleteInProgress(asset.id, gridSize);
  } catch (e) {
    debugPrint('deleteInProgress failed for ${asset.id}: $e');
  }
  if (!context.mounted) return;
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) => CompletionScreen(
        puzzleName: asset.title.isNotEmpty ? asset.title : asset.theme,
        elapsed: elapsed,
        // S1-05: the just-written time is the best;
        // querying the real best is left to S1-06+.
        // Contract S4-05 §6: the completion reward —
        // the play image itself (the same 1080-wide
        // expression the play screen uses) and the
        // asset's full story.
        image: ResizeImage(
          AssetImage('content/${asset.playPath}'),
          width: 1080,
        ),
        story: asset.textEn,
        isMasterpiece: asset.masterpiece,
        // Contract SOUND-1 §2.3.2: the shell's
        // sound service rides down so the chime
        // sounds at the ritual's first frame.
        soundService: soundService,
        // Contract ALBUM-1 §1: "Back to themes"
        // names the wall of this puzzle's theme —
        // report it, then fold the routes (review
        // fix: the entry's default no longer
        // decides this exit).
        onBackToThemes: onExitIntent == null
            ? null
            : () {
                onExitIntent(toWall: true, themeId: asset.theme);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
        onPlayAgain: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => _playScreen(
                context,
                dao,
                asset,
                tolerance,
                gridSize: gridSize,
                soundService: soundService,
                soundOverlayBuilder: soundOverlayBuilder,
                wakelockService: wakelockService,
                keepScreenOn: keepScreenOn,
                onExitIntent: onExitIntent,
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
/// Contract MENU-1 hands it the same Sound overlay
/// and keep-screen-on scope as the jigsaw screen
/// (§2.5/§2.9.2).
Widget _wordScreen(
  BuildContext context,
  ProgressDao dao,
  PuzzleAsset asset,
  SoundService? soundService, {
  Widget Function(VoidCallback onClose)? soundOverlayBuilder,
  WakelockService? wakelockService,
  bool keepScreenOn = false,
  void Function({required bool toWall, String? themeId})? onExitIntent,
}) {
  WordPlayScreen screen(ValueNotifier<bool>? overlayOpen) => WordPlayScreen(
    asset: asset,
    // Contract WORDS-1 §2.4: the Words screen shows
    // the play image at the shared 1080 decode cap —
    // the same expression as the jigsaw screen, so
    // both share one cache entry per puzzle.
    image: ResizeImage(AssetImage('content/${asset.playPath}'), width: 1080),
    rng: _seededRng(),
    onSoundAction: overlayOpen == null ? null : () => overlayOpen.value = true,
    soundOverlayOpen: overlayOpen,
    onCompleted: (elapsed) => _onWordCompleted(
      context,
      dao,
      asset,
      elapsed,
      soundService,
      soundOverlayBuilder: soundOverlayBuilder,
      wakelockService: wakelockService,
      keepScreenOn: keepScreenOn,
      onExitIntent: onExitIntent,
    ),
  );
  Widget result = soundOverlayBuilder == null
      ? screen(null)
      : _InGameSoundScope(
          childBuilder: screen,
          overlayBuilder: soundOverlayBuilder,
        );
  if (wakelockService == null) return result;
  return _KeepScreenOnScope(
    service: wakelockService,
    enabled: keepScreenOn,
    child: result,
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
  SoundService? soundService, {
  Widget Function(VoidCallback onClose)? soundOverlayBuilder,
  WakelockService? wakelockService,
  bool keepScreenOn = false,
  void Function({required bool toWall, String? themeId})? onExitIntent,
}) async {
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
        // Contract S4-05 §6 as amended by WORDS-1
        // §0.5(a)/§2.4: the completion reward — on the
        // word path the artwork is the same 1080 play
        // expression the word screen itself uses, plus
        // the asset's full story.
        image: ResizeImage(
          AssetImage('content/${asset.playPath}'),
          width: 1080,
        ),
        story: asset.textEn,
        isMasterpiece: asset.masterpiece,
        // Contract SOUND-1 §2.3.2: the chime
        // sounds on the word path too, through
        // this same completion screen.
        soundService: soundService,
        onBackToThemes: onExitIntent == null
            ? null
            : () {
                onExitIntent(toWall: true, themeId: asset.theme);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
        onPlayAgain: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => _wordScreen(
                context,
                dao,
                asset,
                soundService,
                soundOverlayBuilder: soundOverlayBuilder,
                wakelockService: wakelockService,
                keepScreenOn: keepScreenOn,
                onExitIntent: onExitIntent,
              ),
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
///
/// Contract UI-5 §0.5.1: the class is KEPT (the
/// §0.5.1 deletion condition does not hold — the
/// locked WID-JP-12 case still names the type), but
/// nothing pushes it any more: an empty theme now
/// opens its folio drawer with no tiles instead of
/// a separate route.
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
