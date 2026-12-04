import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/levels/widgets/level_tile.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/progress/progression.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Levels  ${progress.completedCount(pack)}/${pack.levels.length}',
        ),
      ),
      bottomNavigationBar: context.read<AdsService>().banner(),
      body: MenuWidth(
        child: CustomScrollView(
          slivers: [
            for (final MapEntry(key: band, value: indexes)
                in groups.entries) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    bandLabel(band),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 76,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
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
