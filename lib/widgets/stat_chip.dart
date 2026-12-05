import 'package:arrow_mind/widgets/game_ui/coin_icon.dart';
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
  }) : leading = null;

  /// The player's coins, with the drawn coin and the word "coins".
  const StatChip.coins(int coins, {super.key})
    : icon = null,
      leading = const CoinIcon(),
      value = '$coins ${coins == 1 ? 'coin' : 'coins'}',
      color = GameColors.gold,
      label = 'Coins';

  final IconData? icon;
  final Widget? leading;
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
            leading ?? Icon(icon, color: color, size: 22),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: GameColors.onSurface(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
