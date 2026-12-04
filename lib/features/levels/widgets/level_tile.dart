import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// One level in the grid: number, best stars, lock, difficulty colour.
class LevelTile extends StatelessWidget {
  const LevelTile({
    required this.level,
    required this.stars,
    required this.unlocked,
    required this.current,
    required this.onTap,
    super.key,
  });

  final Level level;
  final int stars;
  final bool unlocked;
  final bool current;
  final VoidCallback? onTap;

  static const Map<Difficulty, Color> _bandColors = {
    Difficulty.beginner: Color(0xFF4DD0E1),
    Difficulty.easy: Color(0xFF81C784),
    Difficulty.medium: Color(0xFFFFB74D),
    Difficulty.hard: Color(0xFFFF8A65),
    Difficulty.expert: Color(0xFFB39DDB),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final band = _bandColors[level.difficulty]!;
    return Material(
      color: unlocked ? band.withValues(alpha: 0.22) : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: current ? band : Colors.transparent,
          width: 2.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        // Shrinks with large system text instead of overflowing the tile.
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Locked tiles keep their number so players can see how far
                // the path goes.
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!unlocked) ...[
                      Icon(Icons.lock_rounded, size: 14, color: scheme.outline),
                      const SizedBox(width: 2),
                    ],
                    Text(
                      '${level.number}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: unlocked ? null : scheme.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 13,
                        color: i < stars ? Colors.amber : scheme.outlineVariant,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
