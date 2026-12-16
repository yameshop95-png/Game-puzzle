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
    return Semantics(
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
    );
  }
}
