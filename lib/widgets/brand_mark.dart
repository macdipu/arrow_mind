import 'dart:ui';

/// The ArrowMind mark (ADR-0007): a white snake arrow winding out of a
/// night-gradient tile, with two ink dots for empty cells. Shared by the
/// in-app logo and the icon generator (`tool/asset_gen`), so they match.
///
/// Drawn in a 108-unit box, the Android adaptive-icon canvas; the arrow
/// keeps inside the central 66-unit safe zone so launcher masks never cut
/// it.
abstract final class BrandMark {
  static const nightTop = Color(0xFF2A1E6B);
  static const nightBottom = Color(0xFF0D2A4A);
  static const teal = Color(0xFF2EC4B6);
  static const gold = Color(0xFFFFC83D);

  /// Paints the mark into [size].
  ///
  /// [background]: fill the gradient tile. [cornerRadius] in 108-units;
  /// 0 gives a full square (iOS and adaptive backgrounds mask it).
  static void paint(
    Canvas canvas,
    Size size, {
    bool background = true,
    double cornerRadius = 24,
    bool foreground = true,
  }) {
    final s = size.shortestSide / 108;
    canvas
      ..save()
      ..scale(s);
    if (background) {
      const box = Rect.fromLTWH(0, 0, 108, 108);
      final paint = Paint()
        ..shader = Gradient.linear(Offset.zero, const Offset(0, 108), const [
          nightTop,
          nightBottom,
        ]);
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, Radius.circular(cornerRadius)),
        paint,
      );
    }
    if (foreground) _arrow(canvas);
    canvas.restore();
  }

  static void _arrow(Canvas canvas) {
    final line = Paint()
      ..color = const Color(0xFFF2F5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // A body that bends three times, then the head leaves to the right.
    final body = Path()
      ..moveTo(34, 76)
      ..lineTo(34, 42)
      ..lineTo(56, 42)
      ..lineTo(56, 62)
      ..lineTo(70, 62);
    canvas.drawPath(body, line);
    final head = Path()
      ..moveTo(82, 62)
      ..lineTo(68, 53)
      ..lineTo(68, 71)
      ..close();
    canvas
      ..drawPath(head, Paint()..color = const Color(0xFFF2F5FF))
      ..drawCircle(const Offset(76, 38), 4.5, Paint()..color = gold)
      ..drawCircle(const Offset(48, 76), 4.5, Paint()..color = teal);
  }
}
