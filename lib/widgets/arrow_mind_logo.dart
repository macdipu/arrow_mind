import 'package:arrow_mind/widgets/brand_mark.dart';
import 'package:material_ui/material_ui.dart';

/// The brand mark as a widget; same drawing as the app icon.
class ArrowMindLogo extends StatelessWidget {
  const ArrowMindLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'ArrowMind logo',
    image: true,
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 24 / 108),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: const CustomPaint(painter: _LogoPainter()),
      ),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) => BrandMark.paint(canvas, size);

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
