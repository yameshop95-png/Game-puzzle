import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../engine/jigsaw/board.dart';
import '../../engine/jigsaw/commands.dart';
import '../../engine/jigsaw/tray_order.dart';
import '../../services/menu_settings_store.dart';
import '../../services/sound_service.dart';
import '../../theme/paper_fox_tokens.dart';
import 'piece_feel.dart';

/// FEEL-1 DRAFT: a small sandbox to feel the proposed
/// pick-up / glide / settle motion on a real phone,
/// side by side with today's instant behaviour.
///
/// Debug only, started from lib/main_feel_lab.dart;
/// the real game never shows this screen. It reuses
/// the real engine (Board, PlacePiece, UnplacePiece,
/// TrayOrder) and the real snap feedback (the sound
/// service's playPlace, which plays the chime or the
/// 60 ms haptic per the Chime/Haptic/Off choice), so
/// the rules and the feedback are the game's own.
///
/// What is simplified on purpose: square tiles (no
/// tab shapes), a fixed 3x3 grid, a tray that never
/// scrolls (so a tray piece is picked up on touch,
/// without the game's long-press), and the target
/// cell is the cell holding the piece centre (the
/// PLAY-1 rule).
class FeelLabScreen extends StatefulWidget {
  const FeelLabScreen({
    super.key,
    required this.image,
    required this.soundService,
    required this.snapFeedback,
    this.gridSize = 3,
  });

  final ImageProvider image;
  final SoundService soundService;

  /// The Chime/Haptic/Off choice the sound service
  /// reads on every playPlace.
  final ValueNotifier<SnapFeedback> snapFeedback;
  final int gridSize;

  @override
  State<FeelLabScreen> createState() => _FeelLabScreenState();
}

class _LabLayout {
  _LabLayout(Size body, int grid)
    : boardRect = Rect.fromLTWH(
        16,
        16,
        min(body.width - 32, body.height * 0.55),
        min(body.width - 32, body.height * 0.55),
      ),
      columns = grid * grid > 5 ? 5 : grid * grid,
      grid = grid {
    cell = boardRect.width / grid;
    slot = (body.width - 32) / columns;
    trayTop = boardRect.bottom + 16;
  }

  final Rect boardRect;
  final int columns;
  final int grid;
  late final double cell;
  late final double slot;
  late final double trayTop;

  /// Tray pieces are drawn a little inside their slot.
  double get traySize => slot * 0.86;

  Offset cellCentre(CellPos pos) => Offset(
    boardRect.left + cell * (pos.col + 0.5),
    boardRect.top + cell * (pos.row + 0.5),
  );

  Offset slotCentre(int index) => Offset(
    16 + slot * (index % columns + 0.5),
    trayTop + slot * (index ~/ columns + 0.5),
  );

  Rect get trayRect => Rect.fromLTWH(
    16,
    trayTop,
    slot * columns,
    slot * ((grid * grid + columns - 1) ~/ columns),
  );
}

class _FeelLabScreenState extends State<FeelLabScreen>
    with SingleTickerProviderStateMixin {
  late Board _board;
  late TrayOrder _tray;
  late final PieceFeelController _feel;
  _LabLayout? _layout;
  ui.Image? _image;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  bool _smooth = true;
  int? _pointer;
  CellPos? _heldFromCell;

  @override
  void initState() {
    super.initState();
    _feel = PieceFeelController(vsync: this);
    _deal();
  }

  void _deal() {
    _board = Board.square(widget.gridSize);
    _tray = TrayOrder.shuffled(pieceCount: _board.totalPieces, rng: Random());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "remove animations" setting
    // (WCAG 2.3.3): motion off, feedback unchanged.
    _applySpec();
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    if (stream.key != _stream?.key) {
      final old = _listener;
      if (old != null) _stream?.removeListener(old);
      final listener = ImageStreamListener((info, _) {
        if (mounted) setState(() => _image = info.image);
      });
      stream.addListener(listener);
      _stream = stream;
      _listener = listener;
    }
  }

  void _applySpec() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    _feel.spec = (_smooth && !reduce)
        ? PieceFeelSpec.calm
        : PieceFeelSpec.instant;
  }

  @override
  void dispose() {
    final old = _listener;
    if (old != null) _stream?.removeListener(old);
    _feel.dispose();
    super.dispose();
  }

  _LabLayout get _geo => _layout!;

  /// Resting centre and size of a piece: its cell if
  /// placed, else its stable tray slot.
  (Offset, double) _restOf(int id) {
    final pos = _board.positionOf(id);
    if (pos != null) return (_geo.cellCentre(pos), _geo.cell);
    return (_geo.slotCentre(_tray.indexOf(id)), _geo.traySize);
  }

  int? _hit(Offset p) {
    final g = _geo;
    if (g.boardRect.contains(p)) {
      final col = ((p.dx - g.boardRect.left) / g.cell).floor();
      final row = ((p.dy - g.boardRect.top) / g.cell).floor();
      return _board.pieceAt(CellPos(row, col));
    }
    for (final id in _tray.order) {
      if (_board.isPlaced(id)) continue;
      final c = _geo.slotCentre(_tray.indexOf(id));
      if (Rect.fromCenter(
        center: c,
        width: g.slot,
        height: g.slot,
      ).contains(p)) {
        return id;
      }
    }
    return null;
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null || _board.isComplete) return;
    final id = _hit(e.localPosition);
    if (id == null) return;
    _pointer = e.pointer;
    final (centre, size) = _restOf(id);
    _heldFromCell = _board.positionOf(id);
    _feel.pickUp(
      pieceId: id,
      finger: e.localPosition,
      pieceCentre: centre,
      pieceSize: size,
    );
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    _feel.moveFinger(e.localPosition);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    final id = _feel.heldPieceId;
    if (id == null) return;
    final g = _geo;
    if (e is PointerCancelEvent) {
      _feel.cancelHold();
      return;
    }
    // Where the piece IS (above the finger), not where
    // the finger is: the player aims with the piece.
    final centre = _feel.heldLook(g.cell)!.centre;
    if (g.boardRect.contains(centre)) {
      final target = CellPos(
        ((centre.dy - g.boardRect.top) / g.cell).floor(),
        ((centre.dx - g.boardRect.left) / g.cell).floor(),
      );
      final result = PlacePiece(id, target).apply(_board);
      var fed = false;
      void feedbackOnce() {
        // One snap feedback per drop (SOUND-1 rule),
        // fired when the piece touches down.
        if (fed) return;
        fed = true;
        widget.soundService.playPlace();
      }

      _feel.release(
        to: g.cellCentre(target),
        toSize: g.cell,
        cellSize: g.cell,
        correct: result.isCorrect,
        onLanded: result.isCorrect ? feedbackOnce : null,
      );
      final displaced = result.displacedId;
      if (result.outcome == PlaceOutcome.swapped && displaced != null) {
        // The pushed-out piece slides calmly to where
        // the swap put it, so nothing teleports.
        final (to, toSize) = _restOf(displaced);
        final home = _board.isHome(displaced);
        _feel.send(
          pieceId: displaced,
          from: g.cellCentre(target),
          fromSize: g.cell,
          to: to,
          toSize: toSize,
          correct: home,
          onLanded: home ? feedbackOnce : null,
        );
      }
    } else if (_heldFromCell != null &&
        g.trayRect.inflate(g.slot).contains(centre)) {
      // A board piece dropped on the tray goes back to
      // the tray (S3-07 safety net), gliding to its slot.
      UnplacePiece(id).apply(_board);
      final (to, toSize) = _restOf(id);
      _feel.release(to: to, toSize: toSize, cellSize: g.cell, correct: false);
    } else {
      // Anywhere else: nothing changes on the board and
      // the piece travels back to where it came from.
      final (to, toSize) = _restOf(id);
      _feel.release(to: to, toSize: toSize, cellSize: g.cell, correct: false);
    }
    _heldFromCell = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Scaffold(
      backgroundColor: tokens.surface,
      appBar: AppBar(
        title: const Text('Feel lab (draft)'),
        actions: [
          IconButton(
            tooltip: 'New deal',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_deal),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Smooth')),
                      ButtonSegment(value: false, label: Text('Current')),
                    ],
                    selected: {_smooth},
                    onSelectionChanged: (s) => setState(() {
                      _smooth = s.first;
                      _applySpec();
                    }),
                  ),
                  _FeedbackPicker(source: widget.snapFeedback),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _layout = _LabLayout(constraints.biggest, widget.gridSize);
                  return Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: _down,
                    onPointerMove: _move,
                    onPointerUp: _up,
                    onPointerCancel: _up,
                    child: CustomPaint(
                      size: constraints.biggest,
                      painter: _LabPainter(
                        repaint: _feel,
                        state: this,
                        tokens: tokens,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks the snap feedback the sound service plays
/// on a correct placement.
class _FeedbackPicker extends StatelessWidget {
  const _FeedbackPicker({required this.source});

  final ValueNotifier<SnapFeedback> source;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SnapFeedback>(
      valueListenable: source,
      builder: (context, value, _) => SegmentedButton<SnapFeedback>(
        segments: const [
          ButtonSegment(value: SnapFeedback.chime, label: Text('Chime')),
          ButtonSegment(value: SnapFeedback.haptic, label: Text('Haptic')),
          ButtonSegment(value: SnapFeedback.off, label: Text('Off')),
        ],
        selected: {value},
        onSelectionChanged: (s) => source.value = s.first,
      ),
    );
  }
}

class _LabPainter extends CustomPainter {
  _LabPainter({
    required Listenable repaint,
    required this.state,
    required this.tokens,
  }) : super(repaint: repaint);

  final _FeelLabScreenState state;
  final PaperFoxTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final g = state._geo;
    final feel = state._feel;
    final board = state._board;

    // Tray bed and board slots.
    canvas.drawRRect(
      RRect.fromRectAndRadius(g.trayRect.inflate(6), const Radius.circular(8)),
      Paint()..color = tokens.tray,
    );
    final slotPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tokens.slotBorder;
    for (var r = 0; r < g.grid; r++) {
      for (var c = 0; c < g.grid; c++) {
        canvas.drawRect(
          Rect.fromCenter(
            center: g.cellCentre(CellPos(r, c)),
            width: g.cell,
            height: g.cell,
          ),
          slotPaint,
        );
      }
    }

    // Soft outline on the cell the held piece would
    // land in, so the player sees the target before
    // letting go (the PLAY-1 "target cell" idea).
    final held = feel.heldLook(g.cell);
    if (held != null && g.boardRect.contains(held.centre)) {
      final col = ((held.centre.dx - g.boardRect.left) / g.cell).floor();
      final row = ((held.centre.dy - g.boardRect.top) / g.cell).floor();
      canvas.drawRect(
        Rect.fromCenter(
          center: g.cellCentre(CellPos(row, col)),
          width: g.cell,
          height: g.cell,
        ).deflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = tokens.primary,
      );
    }

    final image = state._image;
    if (image == null) return;
    final heldId = feel.heldPieceId;

    // Resting pieces first (board, then tray).
    for (var id = 0; id < board.totalPieces; id++) {
      if (id == heldId || feel.isMoving(id)) continue;
      final (centre, side) = state._restOf(id);
      _drawPiece(canvas, image, id, centre, side, feel.spec.restElevation);
    }
    // Moving pieces above them, the held piece on top.
    for (final id in feel.movingPieces) {
      final look = feel.lookOf(id);
      if (look == null) continue;
      _drawPiece(canvas, image, id, look.centre, look.size, look.elevation);
    }
    if (heldId != null && held != null) {
      _drawPiece(canvas, image, heldId, held.centre, held.size, held.elevation);
    }
  }

  void _drawPiece(
    Canvas canvas,
    ui.Image image,
    int id,
    Offset centre,
    double side,
    double elevation,
  ) {
    final g = state._geo;
    final dst = Rect.fromCenter(center: centre, width: side, height: side);
    if (elevation > 0) {
      canvas.drawShadow(
        Path()..addRect(dst),
        PaperFoxTokens.dragShadow,
        elevation,
        false,
      );
    }
    // Centre-square crop of the painting, cut into the
    // grid; piece id = row * grid + col (its home).
    final crop = min(image.width, image.height).toDouble();
    final left = (image.width - crop) / 2;
    final top = (image.height - crop) / 2;
    final unit = crop / g.grid;
    final src = Rect.fromLTWH(
      left + unit * (id % g.grid),
      top + unit * (id ~/ g.grid),
      unit,
      unit,
    );
    canvas.drawImageRect(
      image,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_LabPainter old) => true;
}
