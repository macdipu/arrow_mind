import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/levels/widgets/level_tile.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/progress/progression.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:arrow_mind/widgets/stat_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// All levels grouped by difficulty; locked ones cannot be opened (BRD 4.4).
class LevelSelectPage extends StatelessWidget {
  const LevelSelectPage({super.key});

  static String bandLabel(Difficulty d) =>
      d.name[0].toUpperCase() + d.name.substring(1);

  @override
  Widget build(BuildContext context) {
    final pack = context.watch<LevelPackCubit>().state!;
    final progress = context.watch<ProgressCubit>().state;
    final groups = <Difficulty, List<int>>{};
    for (var i = 0; i < pack.levels.length; i++) {
      (groups[pack.levels[i].difficulty] ??= []).add(i);
    }

    return GameScreen(
      title: 'Levels',
      actions: [
        StatChip(
          icon: Icons.flag_rounded,
          value: '${progress.completedCount(pack)}/${pack.levels.length}',
          color: LevelTile.bandColors[Difficulty.easy]!,
          label: 'Levels cleared',
        ),
      ],
      bottom: context.read<AdsService>().banner(),
      child: MenuWidth(
        child: CustomScrollView(
          slivers: [
            for (final MapEntry(key: band, value: indexes)
                in groups.entries) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: LevelTile.bandColors[band],
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        bandLabel(band),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 76,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: indexes.length,
                  itemBuilder: (context, i) {
                    final index = indexes[i];
                    final level = pack.levels[index];
                    final unlocked = progress.isUnlocked(pack, index);
                    return LevelTile(
                      key: Key('level_tile_${level.number}'),
                      level: level,
                      stars: progress.starsFor(level.id),
                      unlocked: unlocked,
                      current: unlocked && !progress.isCompleted(level.id),
                      onTap: unlocked
                          ? () =>
                                GamePage.open(context, pack: pack, index: index)
                          : null,
                    );
                  },
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}
