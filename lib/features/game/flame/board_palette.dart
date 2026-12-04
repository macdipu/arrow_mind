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
    required Color glyph,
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
       glyphPaint = Paint()
         ..color = glyph
         ..style = PaintingStyle.stroke
         ..strokeCap = StrokeCap.round
         ..strokeJoin = StrokeJoin.round,
       hintPaint = Paint()
         ..color = hint
         ..style = PaintingStyle.stroke,
       errorPaint = Paint()..color = error.withValues(alpha: 0.55),
       arrowPaints = {
         for (final MapEntry(:key, :value) in arrows.entries)
           key: Paint()..color = value,
       };

  /// Deep navy with bright, distinct hues per direction.
  factory BoardPalette.dark() => BoardPalette(
    background: const Color(0xFF0F1626),
    panel: const Color(0xFF172238),
    slot: const Color(0xFF1F2D47),
    wall: const Color(0xFF3A4660),
    wallLine: const Color(0xFF55637F),
    glyph: const Color(0xFF0F1626),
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
    slot: const Color(0xFFECE7DC),
    wall: const Color(0xFF5B6170),
    wallLine: const Color(0xFF7D8392),
    glyph: const Color(0xFFFFFFFF),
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
  final Paint glyphPaint;
  final Paint hintPaint;
  final Paint errorPaint;
  final Map<Direction, Paint> arrowPaints;
}
