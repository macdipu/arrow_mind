import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen gradient with a faint scatter of dots, so every screen
/// feels like the same game world (ADR-0007).
class GameBackground extends StatelessWidget {
  const GameBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.background(context);
    final dark = GameColors.isDark(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: CustomPaint(
        painter: _SpecklePainter(
          dark ? const Color(0x1AFFFFFF) : const Color(0x1422315C),
        ),
        child: child,
      ),
    );
  }
}

class _SpecklePainter extends CustomPainter {
  _SpecklePainter(Color color) : _paint = Paint()..color = color;

  final Paint _paint;

  @override
  void paint(Canvas canvas, Size size) {
    // Fixed pseudo-random pattern: same on every frame and every screen.
    var seed = 7;
    int next() => seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    final count = (size.width * size.height / 9000).round();
    for (var i = 0; i < count; i++) {
      final x = next() % 10000 / 10000 * size.width;
      final y = next() % 10000 / 10000 * size.height;
      final r = 1 + next() % 3 / 2;
      canvas.drawCircle(Offset(x, y), r, _paint);
    }
  }

  @override
  bool shouldRepaint(_SpecklePainter old) => old._paint.color != _paint.color;
}
