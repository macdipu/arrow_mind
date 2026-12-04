import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Small icon + number pill for coins, hints and stars.
class StatChip extends StatelessWidget {
  const StatChip({
    required this.icon,
    required this.value,
    required this.color,
    this.label,
    super.key,
  });

  final IconData icon;
  final String value;
  final Color color;

  /// Read by screen readers before the value.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (face, edge) = GameColors.surface(context);
    return Semantics(
      label: label == null ? null : '$label: $value',
      excludeSemantics: label != null,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
        decoration: BoxDecoration(
          color: face,
          borderRadius: BorderRadius.circular(20),
          border: Border(bottom: BorderSide(color: edge, width: 3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 6),
            Text(
              value,
              style: TextStyle(
                color: GameColors.onSurface(context),
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
