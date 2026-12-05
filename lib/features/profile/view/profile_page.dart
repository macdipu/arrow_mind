import 'package:arrow_mind/data/models/player_stats.dart';
import 'package:arrow_mind/features/achievements/achievements.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/levels/view/level_select_page.dart';
import 'package:arrow_mind/features/levels/widgets/level_tile.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/stats/cubit/stats_cubit.dart';
import 'package:arrow_mind/widgets/game_ui/coin_icon.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:arrow_mind/widgets/stat_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Rewards and profile (BRD 7.1 #12): wallet, stars per difficulty,
/// achievements and statistics.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final levels = context.watch<LevelPackCubit>().state!.levels;
    final progress = context.watch<ProgressCubit>().state;
    final stats = context.watch<StatsCubit>().state;
    final ink = GameColors.onSurface(context);
    final bands = <Difficulty, List<Level>>{};
    for (final l in levels) {
      (bands[l.difficulty] ??= []).add(l);
    }
    final unlocked = Achievement.all
        .where((a) => progress.achievements.contains(a.id))
        .length;

    TextStyle heading() =>
        TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900);

    return GameScreen(
      title: 'Rewards',
      child: MenuWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                StatChip.coins(progress.coins),
                StatChip(
                  icon: Icons.lightbulb_rounded,
                  value: '${progress.freeHints}',
                  color: GameColors.gold,
                  label: 'Free hints',
                ),
                StatChip(
                  icon: Icons.star_rounded,
                  value: '${progress.totalStars}/${levels.length * 3}',
                  color: GameColors.gold,
                  label: 'Stars',
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Stars by difficulty', style: heading()),
            const SizedBox(height: 8),
            _Panel(
              child: Column(
                children: [
                  for (final MapEntry(key: band, value: levels)
                      in bands.entries)
                    _BandRow(
                      label: LevelSelectPage.bandLabel(band),
                      color: LevelTile.bandColors[band]!,
                      stars: levels.fold(
                        0,
                        (n, l) => n + progress.starsFor(l.id),
                      ),
                      max: levels.length * 3,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Achievements  $unlocked/${Achievement.all.length}',
              style: heading(),
            ),
            const SizedBox(height: 8),
            _Panel(
              child: Column(
                children: [
                  for (final a in Achievement.all)
                    _AchievementRow(
                      achievement: a,
                      unlocked: progress.achievements.contains(a.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Statistics', style: heading()),
            const SizedBox(height: 8),
            _Panel(child: _StatsTable(stats: stats)),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (face, edge) = GameColors.surface(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: face,
        borderRadius: BorderRadius.circular(22),
        border: Border(bottom: BorderSide(color: edge, width: 5)),
      ),
      child: child,
    );
  }
}

class _BandRow extends StatelessWidget {
  const _BandRow({
    required this.label,
    required this.color,
    required this.stars,
    required this.max,
  });

  final String label;
  final Color color;
  final int stars;
  final int max;

  @override
  Widget build(BuildContext context) {
    final ink = GameColors.onSurface(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(color: ink, fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: max == 0 ? 0 : stars / max,
                minHeight: 12,
                color: color,
                backgroundColor: color.withValues(alpha: 0.2),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$stars/$max',
            style: TextStyle(color: ink, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.achievement, required this.unlocked});

  final Achievement achievement;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final ink = GameColors.onSurface(context);
    final faded = ink.withValues(alpha: 0.45);
    return Semantics(
      label:
          '${achievement.title}, ${unlocked ? 'unlocked' : 'locked'}: '
          '${achievement.description}',
      excludeSemantics: true,
      child: Padding(
        key: Key('achievement_${achievement.id}'),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              unlocked ? Icons.emoji_events_rounded : Icons.lock_rounded,
              color: unlocked ? GameColors.gold : faded,
              size: 30,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: TextStyle(
                      color: unlocked ? ink : faded,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    achievement.description,
                    style: TextStyle(color: faded, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const CoinIcon(size: 18),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '+${achievement.coins} coins',
                          style: TextStyle(
                            color: unlocked ? GameColors.gold : faded,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsTable extends StatelessWidget {
  const _StatsTable({required this.stats});

  final PlayerStats stats;

  static String _duration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final ink = GameColors.onSurface(context);
    final played = stats.wins + stats.losses;
    final rows = [
      ('Boards cleared', '${stats.wins}'),
      ('Win rate', played == 0 ? '-' : '${stats.wins * 100 ~/ played}%'),
      ('Arrows cleared', '${stats.arrowsCleared}'),
      ('Mistakes', '${stats.mistakes}'),
      ('Hints used', '${stats.hintsUsed}'),
      ('Time played', _duration(stats.playSeconds)),
    ];
    return Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(color: ink, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
