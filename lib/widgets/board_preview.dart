import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Small static drawing of a board, in the same ink style as the game
/// (ADR-0007). For previews only; not interactive.
class BoardPreview extends StatelessWidget {
  const BoardPreview({required this.board, this.ink, super.key});

  final Board board;

  /// Line colour; defaults to the text colour on panels.
  final Color? ink;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: board.cols / board.rows,
    child: CustomPaint(
      painter: _PreviewPainter(board, ink ?? GameColors.onSurface(context)),
    ),
  );
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter(this.board, this.ink);

  final Board board;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final t = size.width / board.cols;
    Offset centre(Cell c) => Offset((c.col + 0.5) * t, (c.row + 0.5) * t);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = t * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = ink;
    final wall = Paint()..color = ink.withValues(alpha: 0.25);
    for (final w in board.walls) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: centre(w), width: t * 0.8, height: t * 0.8),
          Radius.circular(t * 0.15),
        ),
        wall,
      );
    }
    for (final a in board.arrows.values) {
      final cells = a.cells;
      final d = a.direction;
      final head = centre(a.cell);
      final path = Path();
      if (cells.length == 1) {
        path.moveTo(head.dx - d.dCol * t * 0.36, head.dy - d.dRow * t * 0.36);
      } else {
        path.moveTo(centre(cells.first).dx, centre(cells.first).dy);
        for (final c in cells.skip(1)) {
          path.lineTo(centre(c).dx, centre(c).dy);
        }
      }
      path.lineTo(head.dx, head.dy);
      canvas.drawPath(path, line);
      // Head: a triangle pointing along the arrow's direction.
      final tip = head + Offset(d.dCol * t * 0.3, d.dRow * t * 0.3);
      final side = Offset(-d.dRow * t * 0.2, d.dCol * t * 0.2);
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(head.dx + side.dx, head.dy + side.dy)
          ..lineTo(head.dx - side.dx, head.dy - side.dy)
          ..close(),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_PreviewPainter old) =>
      old.board != board || old.ink != ink;
}
