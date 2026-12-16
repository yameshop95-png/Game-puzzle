import 'package:flutter/material.dart';

import '../../theme/paper_fox_tokens.dart';

/// The disc button of contract MENU-1 §0.1.2/
/// §0.1.5: one visual language for the home
/// hamburger and the child screens' back button —
/// a 40 dp disc (token `tray` fill, token `edge`
/// rim) carrying an `ink` glyph, inside a 48×48
/// dp touch target. The semantics label is the
/// button's name ("Menu" on home, "Back" on the
/// child screens); no text is printed on screen.
///
/// The state lives on a dedicated Semantics node
/// (label + a tap action wired to the same
/// callback), so assistive tech and the tests
/// read it unmixed with the disc's own tap/paint
/// semantics — the SettingsScreen radio pattern.
/// An AppBar wrapper for the disc screens
/// (contract MENU-1 §5.4): the bar's discs honour
/// the system gesture insets — a gesture strip on
/// either side of the screen pushes the whole bar
/// in by that much, so the back disc never stands
/// under the player's swipe zone. With no gesture
/// insets the bar stands exactly as given.
class DiscAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DiscAppBar({super.key, required this.appBar});

  final AppBar appBar;

  @override
  Size get preferredSize => appBar.preferredSize;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.systemGestureInsetsOf(context);
    if (insets.left == 0 && insets.right == 0) return appBar;
    return Padding(
      padding: EdgeInsets.only(left: insets.left, right: insets.right),
      child: appBar,
    );
  }
}

class MenuDiscButton extends StatelessWidget {
  const MenuDiscButton({
    super.key,
    required this.icon,
    required this.semanticsLabel,
    required this.onPressed,
    this.discKey,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback? onPressed;

  /// Test key on the painted disc itself (the
  /// MENU-T1-01 position/pixel cases read the
  /// disc, not the touch target).
  final Key? discKey;

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    // The tooltip carries the same name as the
    // semantics label: a plain Material back
    // button answers to 'Back' both ways, and
    // the platform back helpers (and players
    // hovering) look the disc up by its tooltip.
    return Tooltip(
      message: semanticsLabel,
      child: Semantics(
        container: true,
        label: semanticsLabel,
        button: true,
        onTap: onPressed,
        child: ExcludeSemantics(
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: GestureDetector(
              onTap: onPressed,
              child: Container(
                key: discKey,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tokens.tray,
                  shape: BoxShape.circle,
                  border: Border.all(color: tokens.edge, width: 1.5),
                ),
                child: Icon(icon, size: 22, color: tokens.ink),
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }
}
