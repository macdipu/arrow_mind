import 'dart:ui';

import 'package:game_engine/game_engine.dart';

/// Colours for one theme (ADR-0002). Paints are built once per palette so
/// components never allocate them while rendering.
class BoardPalette {
  BoardPalette({
    required this.background,
    required Color panel,
    required Color slot,
    required Color wall,
    required Color wallLine,
    required Color hint,
    required Color error,
    required Map<Direction, Color> arrows,
  }) : panelPaint = Paint()..color = panel,
       slotPaint = Paint()..color = slot,
       wallPaint = Paint()..color = wall,
       wallLinePaint = Paint()
         ..color = wallLine
         ..style = PaintingStyle.stroke
         ..strokeCap = StrokeCap.round,
       hintPaint = Paint()
         ..color = hint
         ..style = PaintingStyle.stroke
         ..strokeCap = StrokeCap.round
         ..strokeJoin = StrokeJoin.round,
       errorColor = error,
       errorPaint = Paint()
         ..color = error.withValues(alpha: 0.85)
         ..style = PaintingStyle.stroke
         ..strokeCap = StrokeCap.round
         ..strokeJoin = StrokeJoin.round,
       arrowColors = Map.unmodifiable(arrows);

  /// Deep navy with bright, distinct hues per direction.
  factory BoardPalette.dark() => BoardPalette(
    background: const Color(0xFF0F1626),
    panel: const Color(0xFF172238),
    slot: const Color(0xFF2C3D5E),
    wall: const Color(0xFF3A4660),
    wallLine: const Color(0xFF55637F),
    hint: const Color(0xFFFFF176),
    error: const Color(0xFFFF5252),
    arrows: const {
      Direction.up: Color(0xFF4DD0E1),
      Direction.right: Color(0xFFFFB74D),
      Direction.down: Color(0xFFB39DDB),
      Direction.left: Color(0xFF81C784),
    },
  );

  /// Paper white with deeper hues so arrows keep contrast.
  factory BoardPalette.light() => BoardPalette(
    background: const Color(0xFFF4F1EA),
    panel: const Color(0xFFFFFFFF),
    slot: const Color(0xFFD6CFC0),
    wall: const Color(0xFF5B6170),
    wallLine: const Color(0xFF7D8392),
    hint: const Color(0xFFF9A825),
    error: const Color(0xFFD32F2F),
    arrows: const {
      Direction.up: Color(0xFF00838F),
      Direction.right: Color(0xFFEF6C00),
      Direction.down: Color(0xFF6A4FB3),
      Direction.left: Color(0xFF2E7D32),
    },
  );

  final Color background;
  final Paint panelPaint;
  final Paint slotPaint;
  final Paint wallPaint;
  final Paint wallLinePaint;
  final Color errorColor;
  final Paint hintPaint;
  final Paint errorPaint;
  final Map<Direction, Color> arrowColors;
}
