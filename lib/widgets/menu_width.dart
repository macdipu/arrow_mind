import 'package:material_ui/material_ui.dart';

/// Keeps menu screens a readable column on tablets; phones use the full
/// width (owner decision: every screen size).
class MenuWidth extends StatelessWidget {
  const MenuWidth({required this.child, this.maxWidth = 600, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
