import 'package:material_ui/material_ui.dart';

/// The in-game coin: a drawn gold disc with a rim and shine. No currency
/// sign, because coins have no real-money value (BRD 6).
class CoinIcon extends StatelessWidget {
  const CoinIcon({this.size = 22, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _CoinPainter()),
  );
}

class _CoinPainter extends CustomPainter {
  const _CoinPainter();

  static final _rim = Paint()..color = const Color(0xFFD08F00);
  static final _edge = Paint()
    ..color = const Color(0xFFB06F00)
    ..style = PaintingStyle.stroke;
  static final _face = Paint()..color = const Color(0xFFFFC83D);
  static final _ring = Paint()
    ..color = const Color(0xFFE8A400)
    ..style = PaintingStyle.stroke;
  static final _shine = Paint()..color = const Color(0xB3FFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = Offset(r, r);
    canvas
      // Thick lower rim gives the coin depth.
      ..drawCircle(c.translate(0, r * 0.1), r * 0.92, _rim)
      ..drawCircle(c, r * 0.9, _face)
      ..drawCircle(c, r * 0.9, _edge..strokeWidth = r * 0.08)
      ..drawCircle(c, r * 0.58, _ring..strokeWidth = r * 0.14)
      ..drawOval(
        Rect.fromCenter(
          center: c.translate(-r * 0.34, -r * 0.38),
          width: r * 0.42,
          height: r * 0.22,
        ),
        _shine,
      );
  }

  @override
  bool shouldRepaint(_CoinPainter oldDelegate) => false;
}
