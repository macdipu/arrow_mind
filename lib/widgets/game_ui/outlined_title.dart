import 'package:material_ui/material_ui.dart';

/// Big white title with a dark outline and drop shadow: the logo-style
/// lettering games use, readable on any skin's gradient (ADR-0007).
class OutlinedTitle extends StatelessWidget {
  const OutlinedTitle(
    this.text, {
    this.fontSize = 40,
    this.outline = const Color(0xFF1B1446),
    super.key,
  });

  final String text;
  final double fontSize;
  final Color outline;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 1,
      height: 1.1,
    );
    return Stack(
      children: [
        // Outline and shadow layer, painted under the fill.
        ExcludeSemantics(
          child: Text(
            text,
            style: style.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = fontSize * 0.16
                ..strokeJoin = StrokeJoin.round
                ..color = outline,
              shadows: const [
                Shadow(
                  color: Color(0x59000000),
                  offset: Offset(0, 4),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ),
        Text(text, style: style.copyWith(color: Colors.white)),
      ],
    );
  }
}
