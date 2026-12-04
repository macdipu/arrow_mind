import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The brand mark: four direction tiles around a centre, each with the
/// same chevron used on the board (ADR-0002).
class ArrowMindLogo extends StatelessWidget {
  const ArrowMindLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CustomPaint(painter: _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  static const _colors = [
    Color(0xFF4DD0E1),
    Color(0xFFFFB74D),
    Color(0xFFB39DDB),
    Color(0xFF81C784),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = size.width / 2;
    final glyph = Paint()
      ..color = const Color(0xFF0F1626)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = t * 0.1;
    // Tiles in a 2x2 grid; each chevron points diagonally away from the
    // centre (TL, TR, BL, BR). The glyph points up at angle 0.
    const angles = [
      -math.pi / 4,
      math.pi / 4,
      -3 * math.pi / 4,
      3 * math.pi / 4,
    ];
    for (var i = 0; i < 4; i++) {
      final dx = (i % 2) * t;
      final dy = (i ~/ 2) * t;
      final rect = Rect.fromLTWH(dx, dy, t, t).deflate(t * 0.07);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(t * 0.22)),
          Paint()..color = _colors[i],
        )
        ..save()
        ..translate(rect.center.dx, rect.center.dy)
        ..rotate(angles[i])
        ..drawPath(
          Path()
            ..moveTo(0, t * 0.22)
            ..lineTo(0, -t * 0.2)
            ..moveTo(-t * 0.15, -t * 0.05)
            ..lineTo(0, -t * 0.21)
            ..lineTo(t * 0.15, -t * 0.05),
          glyph,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
