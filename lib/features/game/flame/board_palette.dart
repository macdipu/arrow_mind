import 'dart:ui';

/// Colours for one theme (ADR-0002, ADR-0007). Paints are built once per
/// palette so components never allocate them while rendering.
///
/// Arrows share one ink colour: on dense boards many hues turn to noise,
/// while one ink reads as a single tangled picture to untie.
class BoardPalette {
  BoardPalette({
    required this.ink,
    required Color dot,
    required Color wall,
    required Color wallLine,
    required Color hint,
    required Color error,
  }) : dotPaint = Paint()..color = dot,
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
         ..color = error
         ..style = PaintingStyle.stroke
         ..strokeCap = StrokeCap.round
         ..strokeJoin = StrokeJoin.round;

  /// Soft white ink over the night gradient.
  factory BoardPalette.dark() => BoardPalette(
    ink: const Color(0xFFF2F5FF),
    dot: const Color(0x40C9D6FF),
    wall: const Color(0xFF3B3F7A),
    wallLine: const Color(0xFF5C61A8),
    hint: const Color(0xCCFFC83D),
    error: const Color(0xFFFF5A6E),
  );

  /// Deep navy ink over the pale sky gradient.
  factory BoardPalette.light() => BoardPalette(
    ink: const Color(0xFF22315C),
    dot: const Color(0x4022315C),
    wall: const Color(0xFF8C97B8),
    wallLine: const Color(0xFFB4BED8),
    hint: const Color(0xCCFFB300),
    error: const Color(0xFFE53950),
  );

  /// The board sits on the Flutter background gradient.
  final Color background = const Color(0x00000000);
  final Color ink;
  final Paint dotPaint;
  final Paint wallPaint;
  final Paint wallLinePaint;
  final Color errorColor;
  final Paint hintPaint;
  final Paint errorPaint;
}
