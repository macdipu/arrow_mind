import 'dart:ui';

import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:flame/components.dart';

/// A fixed obstacle tile with a cross-hatch, so it never reads as an arrow.
class WallComponent extends PositionComponent {
  WallComponent({required this.palette}) : super(anchor: Anchor.center);

  final BoardPalette palette;
  final Path _hatch = Path();
  RRect _tile = RRect.zero;

  void layout(Vector2 center, double tile) {
    position.setFrom(center);
    if (size.x == tile) return;
    size.setValues(tile, tile);
    final inset = tile * 0.08;
    _tile = RRect.fromLTRBR(
      inset,
      inset,
      tile - inset,
      tile - inset,
      Radius.circular(tile * 0.16),
    );
    _hatch.reset();
    final a = tile * 0.3;
    final b = tile * 0.7;
    _hatch
      ..moveTo(a, a)
      ..lineTo(b, b)
      ..moveTo(b, a)
      ..lineTo(a, b);
    palette.wallLinePaint.strokeWidth = tile * 0.06;
  }

  @override
  void render(Canvas canvas) {
    canvas
      ..drawRRect(_tile, palette.wallPaint)
      ..drawPath(_hatch, palette.wallLinePaint);
  }
}
