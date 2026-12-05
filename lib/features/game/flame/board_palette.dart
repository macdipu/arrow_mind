import 'dart:ui';

import 'package:arrow_mind/widgets/game_ui/skin_colors.dart';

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
       trayPaint = Paint()..color = const Color(0x2E000000),
       trayEdgePaint = Paint()
         ..color = const Color(0x33FFFFFF)
         ..style = PaintingStyle.stroke
         ..strokeWidth = 2,
       errorColor = error,
       errorPaint = Paint()
         ..color = error
         ..style = PaintingStyle.stroke
         ..strokeCap = StrokeCap.round
         ..strokeJoin = StrokeJoin.round;

  /// Board colours from a skin (T6.6). Hint and error colours stay the
  /// same in every skin so their meaning never changes.
  factory BoardPalette.fromSkin(SkinColors skin, {required bool dark}) =>
      BoardPalette(
        ink: skin.ink,
        dot: skin.dot,
        wall: skin.wall,
        wallLine: skin.wallLine,
        hint: dark ? const Color(0xCCFFC83D) : const Color(0xCCFFB300),
        error: dark ? const Color(0xFFFF5A6E) : const Color(0xFFE53950),
      );

  /// Soft white ink over the night gradient.
  factory BoardPalette.dark() =>
      BoardPalette.fromSkin(SkinColors.classicDark, dark: true);

  /// Deep navy ink over the pale sky gradient.
  factory BoardPalette.light() =>
      BoardPalette.fromSkin(SkinColors.classicLight, dark: false);

  /// The board sits on the Flutter background gradient.
  final Color background = const Color(0x00000000);
  final Color ink;
  final Paint dotPaint;
  final Paint wallPaint;
  final Paint wallLinePaint;

  /// Recessed tray under the cells, so the board reads as a game board
  /// rather than lines on a page.
  final Paint trayPaint;
  final Paint trayEdgePaint;
  final Color errorColor;
  final Paint hintPaint;
  final Paint errorPaint;
}
