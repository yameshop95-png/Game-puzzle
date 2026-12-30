/// ContinueGameDialog — the OP-3(a) popup surface of
/// contract SAVE-1 (§2.3): shown at mode select when the
/// confirmed grid has a saved in-progress board; it
/// carries the puzzle's title and progress (§2.6) and
/// offers Continue (restore the save) and New game
/// (delete the save, deal a fresh board).
///
/// The widget is only the surface: the shell owns the
/// query, the showing (a dismiss — back or tap outside —
/// deletes nothing and opens no board) and the two
/// outcomes, which arrive here as plain callbacks.
///
/// The progress is a jigsaw piece on the painting's lower
/// right corner that fills up from its foot; a screen
/// reader hears the percent.
///
/// It fits itself to the window (rubric §3: no overflow
/// at 200% text and at 320dp). The picture is drawn as
/// large as the name and the two buttons leave room for,
/// up to 240x160. A name too long even for the smallest
/// picture scrolls in the room it has, so that the
/// picture and the buttons stay in view; in a window too
/// low for one line of it, everything above the buttons
/// scrolls.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'progress_piece.dart';

class ContinueGameDialog extends StatelessWidget {
  /// The puzzle's display title, shown on the popup
  /// (contract SAVE-1 §4, SAV1-T1-10).
  final String puzzleTitle;

  /// The puzzle artwork shown on the popup.
  final ImageProvider image;

  /// Progress percent of the save, per §2.6.
  final int percent;

  /// Continue: enter the restored board at the save's
  /// grid (contract §2.3).
  final VoidCallback onContinue;

  /// New game: delete the save and deal a fresh board
  /// (contract §2.3/§2.4).
  final VoidCallback onNewGame;

  const ContinueGameDialog({
    super.key,
    required this.puzzleTitle,
    required this.image,
    required this.percent,
    required this.onContinue,
    required this.onNewGame,
  });

  /// The picture at its full size, 3:2.
  static const Size _picture = Size(240, 160);

  /// The least height the picture gives way to before
  /// the name scrolls instead.
  static const double _leastPictureHeight = 64;

  /// The piece's side: this share of the picture's
  /// height, or of the height a 3:2 picture has at the
  /// width there is. Never so small that it can't be
  /// read, nor larger than it need be.
  static const double _pieceShare = 0.36;
  static const double _leastPieceSide = 34;
  static const double _pieceSide = 56;

  /// How far the piece lies over the picture's corner,
  /// where the popup leaves twice that beside it.
  static const double _overhang = 8;

  static const _newGame = 'New game';
  static const _continue = 'Continue';
  static const _buttonSize = Size(88, 56);

  /// Between the two buttons (spacing_min_dp).
  static const double _buttonSpacing = 12;

  // Around the parts. Below a button's label the button
  // itself leaves 18, so 12 under it reads like the 24
  // above the name.
  static const _inset = EdgeInsets.symmetric(horizontal: 40, vertical: 24);
  static const _titlePadding = EdgeInsets.fromLTRB(24, 24, 24, 0);
  static const _contentPadding = EdgeInsets.fromLTRB(24, 16, 24, 12);
  static const _actionsPadding = EdgeInsets.fromLTRB(24, 0, 24, 12);

  @override
  Widget build(BuildContext context) {
    // The room is the window inside the system bars:
    // showDialog's SafeArea has already taken them off.
    return LayoutBuilder(
      builder: (context, room) => _dialog(context, room.biggest),
    );
  }

  Widget _dialog(BuildContext context, Size room) {
    final (:oneRow, :nameHeight, :pictureSize, :besidePicture) = _fit(
      context,
      room,
    );
    final picture = Image(
      image: image,
      width: pictureSize.width,
      height: pictureSize.height,
      fit: BoxFit.cover,
      // A missing artwork must never break the
      // popup: render an empty box instead of
      // surfacing the load error (the mode select
      // header precedent).
      errorBuilder: (_, _, _) => SizedBox.fromSize(size: pictureSize),
    );
    // Of a picture narrower than 3:2 the width counts.
    final pictureScale = math.min(
      pictureSize.height,
      pictureSize.width / _picture.aspectRatio,
    );
    final pieceSide = (pictureScale * _pieceShare).clamp(
      _leastPieceSide,
      _pieceSide,
    );
    final overhang = math.min(_overhang, besidePicture / 2);
    return AlertDialog(
      insetPadding: _inset,
      titlePadding: _titlePadding,
      contentPadding: _contentPadding,
      actionsPadding: _actionsPadding,
      // Nothing to scroll unless the window is too low
      // for one line of the name.
      scrollable: true,
      title: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: nameHeight),
        child: SingleChildScrollView(
          child: Text(puzzleTitle, textAlign: TextAlign.center),
        ),
      ),
      content: Center(
        heightFactor: 1,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            picture,
            Positioned(
              right: -overhang,
              bottom: -overhang,
              // The §2.6 percent, computed by the data
              // layer's one definition — this surface
              // only presents it (invariant I5).
              child: ProgressPiece(percent: percent, side: pieceSide),
            ),
          ],
        ),
      ),
      // One child as wide as the popup, so that the two
      // buttons share the width evenly.
      actions: [
        Flex(
          direction: oneRow ? Axis.horizontal : Axis.vertical,
          mainAxisSize: oneRow ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: oneRow
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.stretch,
          spacing: _buttonSpacing,
          children: [
            for (final (label, onPressed) in [
              (_newGame, onNewGame),
              (_continue, onContinue),
            ])
              Flexible(
                flex: oneRow ? 1 : 0,
                fit: oneRow ? FlexFit.tight : FlexFit.loose,
                child: TextButton(
                  style: TextButton.styleFrom(minimumSize: _buttonSize),
                  onPressed: onPressed,
                  child: Text(label, textAlign: TextAlign.center),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// How the popup is laid out in [room]: whether the
  /// buttons stand side by side, how tall the name may be
  /// before it scrolls, how large the picture is drawn,
  /// and the least room there is on each side of it.
  ///
  /// The two buttons never scroll, so a window too low
  /// for them and the space around them overflows. With
  /// text of up to twice the size, and 220 of width or
  /// more, that is a window less than 240 high.
  ({bool oneRow, double nameHeight, Size pictureSize, double besidePicture})
  _fit(BuildContext context, Size room) {
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final textScale = scaler.scale(14) / 14;
    // AlertDialog narrows its side and top padding down
    // to a third as the text grows to twice its size.
    final paddingScale = 1 - (textScale.clamp(1.0, 2.0) - 1) * 2 / 3;

    ({Size size, double line}) measure(
      String text,
      TextStyle? style, [
      double maxWidth = double.infinity,
    ]) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: MediaQuery.boldTextOf(context)
              ? style?.copyWith(fontWeight: FontWeight.bold)
              : style,
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout(maxWidth: math.max(0, maxWidth));
      final measured = (size: painter.size, line: painter.preferredLineHeight);
      painter.dispose();
      return measured;
    }

    final dialogWidth = room.width - _inset.horizontal;
    final sidePadding = _contentPadding.left * paddingScale;
    final innerWidth = math.max(0.0, dialogWidth - 2 * sidePadding);
    final name = measure(puzzleTitle, textTheme.headlineSmall, innerWidth);

    final labelPadding = ButtonStyleButton.scaledPadding(
      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      const EdgeInsets.symmetric(horizontal: 8),
      const EdgeInsets.symmetric(horizontal: 4),
      textScale,
    );
    final actionsWidth = dialogWidth - _actionsPadding.horizontal;
    Size button(String label) {
      final text = labelPadding.inflateSize(
        measure(
          label,
          textTheme.labelLarge,
          actionsWidth - labelPadding.horizontal,
        ).size,
      );
      return Size(
        math.max(_buttonSize.width, text.width),
        math.max(_buttonSize.height, text.height),
      );
    }

    final newGame = button(_newGame);
    final continueGame = button(_continue);
    // Side by side, half the width each, or one under
    // the other where a half is too narrow for its label.
    final oneRow =
        math.max(newGame.width, continueGame.width) * 2 + _buttonSpacing <=
        actionsWidth;
    final buttonsHeight = oneRow
        ? math.max(newGame.height, continueGame.height)
        : newGame.height + _buttonSpacing + continueGame.height;

    // What the name and the picture share. A hair less
    // than there is: rounded up, it would leave the popup
    // something to scroll.
    final left =
        room.height -
        0.01 -
        _inset.vertical -
        _titlePadding.top * paddingScale -
        _contentPadding.vertical -
        buttonsHeight -
        _actionsPadding.vertical;

    var nameHeight = name.size.height;
    final nameRoom = left - _leastPictureHeight;
    if (nameHeight > nameRoom && nameRoom >= name.line) {
      // Cut through the middle of a line where there is
      // room for that, so that the name is seen to go on.
      final lines = (nameRoom / name.line - 0.5).floor();
      nameHeight = lines < 1 ? nameRoom : (lines + 0.5) * name.line;
    }
    final pictureHeight = (left - nameHeight).clamp(
      _leastPictureHeight,
      _picture.height,
    );
    return (
      oneRow: oneRow,
      nameHeight: nameHeight,
      pictureSize: Size(
        math.min(pictureHeight * _picture.aspectRatio, innerWidth),
        pictureHeight,
      ),
      besidePicture: sidePadding,
    );
  }
}
