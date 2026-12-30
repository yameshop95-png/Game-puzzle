/// The menu box of the vintage play screens (Jigsaw and
/// Words): "Back to Home", "Keep Playing", "Restart" and
/// "Settings", under the round key with three lines.
///
/// It was part of the Jigsaw screen's own state until
/// Words came. The code moved here as it stood; what it
/// asks of the screen it stands on (its clock, its
/// settings, what Restart does) is named at the top of
/// [VintageMenuHost].
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';

import '../../theme/vintage_palette.dart';
import 'vintage_buttons.dart';
import 'vintage_chrome.dart';
import 'vintage_icons.dart';
import 'vintage_play_clock.dart';
import 'vintage_text_measure.dart';

/// How long the menu's box stays shut after it has
/// opened, changed what it shows or closed, counted
/// from the last touch on it: a double-tap time, as
/// for the spot where Skip was.
const Duration vintageMenuSwapQuiet = kDoubleTapTimeout;

/// The menu box of a play screen: its state, its clock
/// hold and its layers.
mixin VintageMenuHost<W extends StatefulWidget> on State<W> {
  // ---------------------------------------------------
  // What the box asks of its screen.

  /// The clock held while the box, or the Sound sheet
  /// opened from it, is on screen.
  AssemblyClock get menuClock;

  /// True while the Sound sheet stands over the game.
  ValueListenable<bool>? get menuSoundSheetOpen;

  /// Whether the box may not open: the game is over.
  bool get menuBarred;

  /// The box is about to open: a finger still on a
  /// piece lets go of it, and nothing glides on.
  void menuLetsGo();

  /// Called inside the state change that opens the box:
  /// the screen drops the tracked pointer and Preview.
  void menuOpened();

  void menuBackToHome();
  void menuRestart();

  /// What the box's Settings show; a null callback
  /// leaves its row out.
  VoidCallback? get menuSoundAction;
  ThemeMode? get menuThemeMode;
  ValueChanged<ThemeMode>? get menuThemeModeChanged;
  bool get menuKeepScreenOn;
  ValueChanged<bool>? get menuKeepScreenOnChanged;

  // ---------------------------------------------------
  // Its state.

  /// True while the menu box is open (until round 13
  /// the Restart box).
  bool menuOpen = false;

  /// True while the menu box shows its Settings in
  /// place of its question. The box opens on the
  /// question every time.
  bool menuSettings = false;

  /// Restart was pressed in the menu, and the box asks
  /// "Start this puzzle again?".
  bool menuConfirm = false;

  /// The box has just changed what it shows in place
  /// (the menu became the question, or the Settings):
  /// its rows moved under the finger, so a second tap
  /// of a double tap would land on whatever row is now
  /// there, and "Restart" in the question would wipe
  /// the game (review of the local round 13 build,
  /// item 1.1). The box takes no touch until none has
  /// come for [vintageMenuSwapQuiet].
  bool menuShielded = false;
  Timer? _menuShieldTimer;

  // ---------------------------------------------------
  // The menu box (until round 13 the Restart box).

  /// The clock is held while the menu box, or the
  /// Sound sheet opened from it, is on screen.
  void applyMenuHold() {
    final sheetOpen = menuSoundSheetOpen?.value ?? false;
    if (menuOpen || sheetOpen) {
      menuClock.hold(ClockHold.menu);
    } else {
      menuClock.release(ClockHold.menu);
    }
  }

  void syncMenuHold() {
    applyMenuHold();
    // Build again with the sheets' new state.
    if (mounted) setState(() {});
  }

  void openMenu() {
    // Never over a finished game: a finger held on the
    // key while another places the last piece would
    // otherwise open the box over the story (review of
    // the play logic of the local round 13 build, A.3).
    if (menuOpen || menuBarred) return;
    // A finger still on a piece lets go of it.
    menuLetsGo();
    setState(() {
      menuOpen = true;
      menuSettings = false;
      menuConfirm = false;
      menuOpened();
      menuShielded = true;
    });
    quietMenuShield();
    syncMenuHold();
  }

  /// Closes the box. For a double-tap time after, until
  /// no touch has come for [vintageMenuSwapQuiet],
  /// the screen takes no touch: the second tap of a
  /// double tap on "Keep Playing" or "Done" would
  /// otherwise land on the board and place the piece
  /// picked before (review of the play logic, A.4).
  void closeMenu() {
    if (!menuOpen) return;
    setState(() {
      menuOpen = false;
      menuSettings = false;
      menuConfirm = false;
      menuShielded = true;
    });
    quietMenuShield();
    syncMenuHold();
  }

  /// The box changes what it shows: [change] makes the
  /// new state, and the box stays shut to touches
  /// until none has come for [vintageMenuSwapQuiet].
  void swapMenu(VoidCallback change) {
    setState(() {
      change();
      menuShielded = true;
    });
    quietMenuShield();
  }

  /// A touch came on the shut box (or it has just
  /// shut): it opens again only after a quiet spell.
  void quietMenuShield() {
    _menuShieldTimer?.cancel();
    _menuShieldTimer = Timer(vintageMenuSwapQuiet, () {
      if (mounted) setState(() => menuShielded = false);
    });
  }

  void endMenuShield() {
    _menuShieldTimer?.cancel();
    _menuShieldTimer = null;
    menuShielded = false;
  }

  /// Whether the box has a Settings to show.
  bool get menuHasSettings =>
      menuSoundAction != null ||
      (menuThemeMode != null && menuThemeModeChanged != null) ||
      menuKeepScreenOnChanged != null;

  /// The box as it is before anyone has opened it (a new
  /// game). Call inside the screen's own state change.
  void resetMenu() {
    menuOpen = false;
    menuSettings = false;
    menuConfirm = false;
    endMenuShield();
  }

  /// The screen goes away.
  void disposeMenu() => _menuShieldTimer?.cancel();

  /// The box's layers, on top of the screen's stack:
  /// the open box, or the quiet spell after it. [key] is
  /// the menu key's place, [safe] the screen without the
  /// insets it keeps clear.
  List<Widget> menuLayers({
    required Rect key,
    required Rect safe,
    required bool landscape,
    required VintagePalette palette,
  }) => [
    if (menuOpen)
      ..._menuLayer(
        key: key,
        safe: safe,
        landscape: landscape,
        palette: palette,
      ),
    // Just after the box has closed: touches wait for
    // the quiet spell ([closeMenu]).
    if (!menuOpen && menuShielded)
      Positioned.fill(
        key: const ValueKey('vintage-layer-menu-after'),
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => quietMenuShield(),
          child: const AbsorbPointer(child: SizedBox.expand()),
        ),
      ),
  ];

  /// The menu: a small box under the menu key (beside
  /// it on a screen on its side), over a layer that
  /// closes it on a touch outside. Round 13 (chat, 24
  /// Dec 2026: "Back to Home / Keep Playing / Restart /
  /// Settings", "settings bên trong vẫn như cũ"):
  /// "Back to Home" leaves the game, saved; "Keep
  /// Playing" only closes the box; "Restart" asks
  /// "Start this puzzle again?" with "Keep Playing"
  /// (where it stood) and "Restart", so a stray touch
  /// loses nothing;
  /// "Settings" shows, in the same box, Sound, Theme
  /// and Keep screen on, as in round 11. The finished
  /// screen has no menu. While the box is open the
  /// clock is held.
  List<Widget> _menuLayer({
    required Rect key,
    required Rect safe,
    required bool landscape,
    required VintagePalette palette,
  }) {
    final settingsShown = menuSettings && menuHasSettings;
    final label = settingsShown
        ? 'Settings'
        : menuConfirm
        ? 'Start this puzzle again?'
        : 'Menu';
    // The box opens from the menu key. Upright the key
    // is top right (since 29 Dec 2026) and the box hangs
    // under it, against the right edge; on its side the
    // key is top left and the box stands to the right of
    // it, from the top, so that it does not run off a
    // short screen.
    final top = landscape ? safe.top : key.bottom + 4;
    // The Settings are wider than the question, as in
    // the draft of PR #208, and never run off the
    // screen: a box taller than the room scrolls.
    final width = settingsShown ? 260.0 : 210.0;
    final room = max(48.0, safe.bottom - top);
    // A screen reader hears the box by its name (the
    // question, or "Settings"), then its rows; the line
    // itself is not read twice.
    final sheet = vintageChromeText(
      Semantics(
        container: true,
        label: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.matLine, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: palette.softShadow,
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: room),
            // Shut for a double-tap time after the box has
            // changed what it shows ([menuShielded]); a
            // screen reader's actions wait the same short
            // spell.
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) {
                if (menuShielded) quietMenuShield();
              },
              child: AbsorbPointer(
                key: const ValueKey('vintage-menu-shield'),
                absorbing: menuShielded,
                child: SingleChildScrollView(
                  key: const ValueKey('vintage-menu-scroll'),
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    key: ValueKey(
                      settingsShown
                          ? 'vintage-menu-settings-view'
                          : 'vintage-menu-ask',
                    ),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: settingsShown
                        ? _settingsRows(palette)
                        : _menuRows(palette),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return [
      Positioned.fill(
        key: const ValueKey('vintage-layer-menu-barrier'),
        // Everything under the box is out of a screen
        // reader's reach too, as under any dialog.
        child: BlockSemantics(
          child: GestureDetector(
            key: const ValueKey('vintage-menu-barrier'),
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: closeMenu,
            child: const SizedBox.expand(),
          ),
        ),
      ),
      // The button stays reachable above the layer, so
      // a second press closes the box.
      vintageCentred(
        'menu-close',
        key.center,
        VintageRoundButton(
          palette: palette,
          glyph: VintageGlyph.menuLines,
          glyphSize: landscape ? 26 : 24,
          diameter: key.width,
          semanticsLabel: 'Close',
          onPressed: closeMenu,
        ),
      ),
      Positioned(
        key: const ValueKey('vintage-layer-menu-sheet'),
        // Upright the key is top right and the box hangs
        // under it, against the right edge; on its side
        // the key is top left and the box stands beside it.
        left: landscape ? key.right + 8 : safe.right - width,
        top: top,
        width: width,
        child: sheet,
      ),
    ];
  }

  /// The menu: "Back to Home", "Keep Playing",
  /// "Restart", "Settings", in the order of the chat
  /// (24 Dec 2026, "Em draft cho anh 1 bản", then "Cỡ
  /// 17 3 gạch"). Restart still asks first. Back to
  /// Home leaves for the home shelf, the game saved on
  /// the way out, as Back did.
  List<Widget> _menuRows(VintagePalette palette) {
    if (menuConfirm) {
      // "Keep Playing" first, where it stood in the menu:
      // the question takes the place of "Back to Home",
      // exactly as tall (measured as that row is laid
      // out, at the same width and text size), so the
      // rows under it stay where they were. A
      // mistaken tap on Restart, then a tap where "Keep
      // Playing" was, keeps the game; with "Restart"
      // first that spot was the new "Restart" and wiped
      // it, at every text size (review of the play logic
      // of the local round 13 build, A.1). The order is
      // ours: the chat sets none for the question's rows,
      // and at 5bc1fc4 "Keep playing" came first too.
      final rows = <Widget>[
        LayoutBuilder(
          builder: (context, box) => SizedBox(
            height: VintageMenuRow.heightFor(
              context,
              'Back to Home',
              box.maxWidth,
            ),
            child: VintageMenuNote(
              palette: palette,
              text: 'Start this puzzle again?',
              oneLine: true,
            ),
          ),
        ),
        VintageMenuRow(
          key: const ValueKey('vintage-menu-restart-no'),
          palette: palette,
          label: 'Keep Playing',
          onPressed: closeMenu,
        ),
        VintageMenuRow(
          key: const ValueKey('vintage-menu-restart-yes'),
          palette: palette,
          label: 'Restart',
          onPressed: menuRestart,
        ),
      ];
      return [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Container(height: 1, color: palette.line),
          rows[i],
        ],
      ];
    }
    final rows = <Widget>[
      VintageMenuRow(
        key: const ValueKey('vintage-menu-home'),
        palette: palette,
        label: 'Back to Home',
        onPressed: () {
          closeMenu();
          menuBackToHome();
        },
      ),
      VintageMenuRow(
        key: const ValueKey('vintage-menu-keep'),
        palette: palette,
        label: 'Keep Playing',
        onPressed: closeMenu,
      ),
      VintageMenuRow(
        key: const ValueKey('vintage-menu-restart'),
        palette: palette,
        label: 'Restart',
        onPressed: () => swapMenu(() => menuConfirm = true),
      ),
      if (menuHasSettings)
        VintageMenuRow(
          key: const ValueKey('vintage-menu-settings'),
          palette: palette,
          label: 'Settings',
          onPressed: () => swapMenu(() => menuSettings = true),
        ),
    ];
    return [
      for (var i = 0; i < rows.length; i++) ...[
        if (i > 0) Container(height: 1, color: palette.line),
        rows[i],
      ],
    ];
  }

  /// The box's Settings (chat, 24 Dec 2026: "Dựng cả
  /// ba mục"): Sound, Theme and Keep screen on, the
  /// same settings as the main menu's, then "Done".
  /// The game waits behind the box as it does behind
  /// the question: nothing moves and the clock is
  /// held. Theme and Keep screen on take effect at
  /// once and stay chosen for the whole app; Sound
  /// opens the shell's Sound sheet. Restore Purchases,
  /// Support and About stay in the main menu.
  List<Widget> _settingsRows(VintagePalette palette) {
    final rows = <Widget>[];
    if (menuSoundAction != null) {
      rows.add(
        VintageMenuRow(
          key: const ValueKey('vintage-settings-sound'),
          palette: palette,
          label: 'Sound',
          trailing: '\u203A',
          onPressed: () {
            closeMenu();
            menuSoundAction?.call();
          },
        ),
      );
    }
    final mode = menuThemeMode;
    final onMode = menuThemeModeChanged;
    if (mode != null && onMode != null) {
      rows.add(
        VintageThemeChoice(palette: palette, mode: mode, onChanged: onMode),
      );
    }
    final onKeep = menuKeepScreenOnChanged;
    if (onKeep != null) {
      rows.add(
        VintageSwitchRow(
          key: const ValueKey('vintage-settings-keep-screen-on'),
          palette: palette,
          label: 'Keep screen on',
          value: menuKeepScreenOn,
          onChanged: onKeep,
        ),
      );
    }
    return [
      VintageMenuNote(palette: palette, text: 'Settings', title: true),
      for (final row in rows) ...[
        Container(height: 1, color: palette.line),
        row,
      ],
      Container(height: 1.5, color: palette.matLine),
      VintageMenuRow(
        key: const ValueKey('vintage-settings-done'),
        palette: palette,
        label: 'Done',
        onPressed: closeMenu,
      ),
    ];
  }
}

class VintageMenuRow extends StatelessWidget {
  const VintageMenuRow({
    super.key,
    required this.palette,
    required this.label,
    required this.onPressed,
    this.trailing,
  });

  final VintagePalette palette;
  final String label;
  final VoidCallback onPressed;

  /// A small mark at the row's end ("›" for a row
  /// that opens something else).
  final String? trailing;

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 15,
    height: 1.25,
    fontWeight: FontWeight.w700,
  );

  /// How tall a row with [label] (and no mark) is in a
  /// box [width] wide, as [build] lays it out: at least
  /// 48, the words wrapped inside its 10 on each side
  /// and 8 above and below.
  static double heightFor(BuildContext context, String label, double width) {
    final text = VintageTextMeasure.of(
      label,
      VintageTextMeasure.drawn(
        DefaultTextStyle.of(context).style,
        _labelStyle,
        bold: MediaQuery.boldTextOf(context),
      ),
      scaler: MediaQuery.textScalerOf(context),
      maxWidth: max(0.0, width - 20),
    );
    return max(48.0, text.height + 16);
  }

  @override
  Widget build(BuildContext context) {
    final style = _labelStyle.copyWith(color: palette.ink);
    final mark = trailing;
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text(label, style: style)),
                if (mark != null)
                  Text(mark, style: style.copyWith(color: palette.sub)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VintageMenuNote extends StatelessWidget {
  const VintageMenuNote({
    super.key,
    required this.palette,
    required this.text,
    this.title = false,
    this.oneLine = false,
  });

  final VintagePalette palette;
  final String text;

  /// On one line, smaller where it would not fit: the
  /// question stands in a row's place.
  final bool oneLine;

  /// The Settings' own name, set like the painting's
  /// name rather than as a question.
  final bool title;

  @override
  Widget build(BuildContext context) {
    final style = title
        ? TextStyle(
            fontFamily: 'Fraunces',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            height: 1.2,
            color: palette.ink,
          )
        : TextStyle(fontSize: 14, height: 1.3, color: palette.sub);
    if (oneLine) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: ExcludeSemantics(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(text, maxLines: 1, softWrap: false, style: style),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: ExcludeSemantics(
        child: Text(
          text,
          style: title
              ? TextStyle(
                  fontFamily: 'Fraunces',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  height: 1.2,
                  color: palette.ink,
                )
              : TextStyle(fontSize: 14, height: 1.3, color: palette.sub),
        ),
      ),
    );
  }
}

/// "Theme" in the box's Settings: the main menu's
/// three choices side by side, the one in force
/// filled. Each is its own button for a screen reader,
/// with its selected state.
class VintageThemeChoice extends StatelessWidget {
  const VintageThemeChoice({
    super.key,
    required this.palette,
    required this.mode,
    required this.onChanged,
  });

  final VintagePalette palette;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  /// The labels: the main menu says "Light mode",
  /// "Dark mode" and "Default"; the box is narrow, so
  /// the first two lose "mode" on screen, and keep it
  /// for a screen reader.
  static const List<({ThemeMode mode, String text, String spoken})> choices = [
    (mode: ThemeMode.light, text: 'Light', spoken: 'Light mode'),
    (mode: ThemeMode.dark, text: 'Dark', spoken: 'Dark mode'),
    (mode: ThemeMode.system, text: 'Default', spoken: 'Default'),
  ];

  static String keyFor(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'vintage-settings-theme-light',
    ThemeMode.dark => 'vintage-settings-theme-dark',
    ThemeMode.system => 'vintage-settings-theme-default',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              'Theme',
              style: TextStyle(
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < choices.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _ChoiceKey(
                    key: ValueKey(keyFor(choices[i].mode)),
                    palette: palette,
                    text: choices[i].text,
                    semanticsLabel: 'Theme: ${choices[i].spoken}',
                    selected: mode == choices[i].mode,
                    onPressed: () {
                      if (mode != choices[i].mode) onChanged(choices[i].mode);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoiceKey extends StatelessWidget {
  const _ChoiceKey({
    super.key,
    required this.palette,
    required this.text,
    required this.semanticsLabel,
    required this.selected,
    required this.onPressed,
  });

  final VintagePalette palette;
  final String text;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: semanticsLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        // At least 48 tall, the touch size of every other
        // key here; the chosen key is filled with the deep
        // brass, on which the cream words read at 6.3 to
        // 1 (on the lighter brass they read at 3.6 to 1,
        // under the 4.5 that words of this size need:
        // review of the local round 13 build, section 3).
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? VintagePalette.brassDeep : null,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? VintagePalette.brass : palette.matLine,
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Center(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: selected ? VintagePalette.onBrass : palette.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row that turns a setting on and off: its name and
/// a small brass switch; a tap anywhere on the row
/// turns it.
class VintageSwitchRow extends StatelessWidget {
  const VintageSwitchRow({
    super.key,
    required this.palette,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final VintagePalette palette;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    void toggle() => onChanged(!value);
    return Semantics(
      toggled: value,
      label: label,
      onTap: toggle,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CustomPaint(
                  key: const ValueKey('vintage-settings-switch'),
                  size: const Size(44, 26),
                  painter: _SwitchPainter(on: value, palette: palette),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter({required this.on, required this.palette});

  final bool on;
  final VintagePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(
      track,
      Paint()..color = on ? VintagePalette.brass : palette.line,
    );
    canvas.drawRRect(
      track.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = on ? VintagePalette.brassDeep : palette.matLine,
    );
    final r = size.height / 2 - 3;
    final cx = on ? size.width - 3 - r : 3 + r;
    canvas.drawCircle(
      Offset(cx, size.height / 2),
      r,
      Paint()..color = on ? VintagePalette.onBrass : palette.card,
    );
    canvas.drawCircle(
      Offset(cx, size.height / 2),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = palette.matLine,
    );
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.on != on || old.palette != palette;
}
