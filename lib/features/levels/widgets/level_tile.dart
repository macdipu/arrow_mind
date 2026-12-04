import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// One level in the grid: a raised badge in the band's colour with the
/// number and best stars; locked levels are flat and grey.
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

  static const Map<Difficulty, Color> bandColors = {
    Difficulty.beginner: Color(0xFF29B6F6),
    Difficulty.easy: Color(0xFF2EC4B6),
    Difficulty.medium: Color(0xFFFF9F1C),
    Difficulty.hard: Color(0xFFFF5A6E),
    Difficulty.expert: Color(0xFF8E6CEF),
  };

  @override
  Widget build(BuildContext context) {
    final band = bandColors[level.difficulty]!;
    final (surface, surfaceEdge) = GameColors.surface(context);
    final face = unlocked ? band : surface.withValues(alpha: 0.6);
    final edge = unlocked
        ? Color.lerp(band, Colors.black, 0.28)!
        : surfaceEdge.withValues(alpha: 0.6);
    final text = unlocked
        ? Colors.white
        : GameColors.onSurface(context).withValues(alpha: 0.45);
    final radius = BorderRadius.circular(18);
    return Semantics(
      button: unlocked,
      label: unlocked
          ? 'Level ${level.number}, $stars stars'
          : 'Level ${level.number}, locked',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: edge,
            borderRadius: radius,
            border: current
                ? Border.all(color: GameColors.gold, width: 3)
                : null,
            boxShadow: current
                ? const [BoxShadow(color: Color(0x88FFC83D), blurRadius: 12)]
                : null,
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: unlocked ? 5 : 0),
            child: DecoratedBox(
              decoration: BoxDecoration(color: face, borderRadius: radius),
              // Shrinks with large system text instead of overflowing.
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Locked tiles keep their number so players can see
                      // how far the path goes.
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!unlocked) ...[
                            Icon(Icons.lock_rounded, size: 14, color: text),
                            const SizedBox(width: 2),
                          ],
                          Text(
                            '${level.number}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: text,
                            ),
                          ),
                        ],
                      ),
                      if (unlocked)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < 3; i++)
                              Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: i < stars
                                    ? GameColors.gold
                                    : Colors.black.withValues(alpha: 0.2),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
