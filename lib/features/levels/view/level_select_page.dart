import 'package:arrow_mind/data/models/level_library.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/levels/widgets/level_tile.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/progress/progression.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:arrow_mind/widgets/stat_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Levels grouped by pack and difficulty; locked ones cannot be opened
/// (BRD 4.4). Packs after the first open once their gate level is cleared
/// (T6.7).
class LevelSelectPage extends StatelessWidget {
  const LevelSelectPage({super.key});

  static String bandLabel(Difficulty d) =>
      d.name[0].toUpperCase() + d.name.substring(1);

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LevelPackCubit>().state!;
    final progress = context.watch<ProgressCubit>().state;
    final packs = library.packs;
    final (current, _) = progress.continueTarget(library);
    final ink = GameColors.onSurface(context);

    Widget page(LevelPack pack) => progress.isPackUnlocked(library, pack)
        ? _PackGrid(pack: pack, first: pack == packs.first, progress: progress)
        : _LockedPack(library: library, pack: pack);

    return DefaultTabController(
      length: packs.length,
      initialIndex: packs.indexOf(current),
      child: GameScreen(
        title: 'Levels',
        actions: [
          StatChip(
            icon: Icons.flag_rounded,
            value:
                '${progress.completedCount(library.levels)}/'
                '${library.levels.length}',
            color: LevelTile.bandColors[Difficulty.easy]!,
            label: 'Levels cleared',
          ),
        ],
        bottom: context.read<AdsService>().banner(),
        child: MenuWidth(
          child: packs.length == 1
              ? page(packs.single)
              : Column(
                  children: [
                    TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.center,
                      labelColor: ink,
                      unselectedLabelColor: ink.withValues(alpha: 0.6),
                      indicatorColor: GameColors.teal,
                      dividerColor: Colors.transparent,
                      labelStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                      tabs: [
                        for (final p in packs)
                          Tab(
                            key: Key('pack_tab_${p.id}'),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!progress.isPackUnlocked(library, p)) ...[
                                  const Icon(Icons.lock_rounded, size: 18),
                                  const SizedBox(width: 4),
                                ],
                                Text(p.name),
                              ],
                            ),
                          ),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [for (final p in packs) page(p)],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PackGrid extends StatelessWidget {
  const _PackGrid({
    required this.pack,
    required this.first,
    required this.progress,
  });

  final LevelPack pack;

  /// The first pack keeps the short tile keys older tests use.
  final bool first;
  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final groups = <Difficulty, List<int>>{};
    for (var i = 0; i < pack.levels.length; i++) {
      (groups[pack.levels[i].difficulty] ??= []).add(i);
    }
    return CustomScrollView(
      slivers: [
        for (final MapEntry(key: band, value: indexes) in groups.entries) ...[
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
                    LevelSelectPage.bandLabel(band),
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
                  key: Key(
                    first
                        ? 'level_tile_${level.number}'
                        : 'level_tile_${pack.id}_${level.number}',
                  ),
                  level: level,
                  stars: progress.starsFor(level.id),
                  unlocked: unlocked,
                  current: unlocked && !progress.isCompleted(level.id),
                  onTap: unlocked
                      ? () => GamePage.open(context, pack: pack, index: index)
                      : null,
                );
              },
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

/// A pack that is not open yet, and what opens it.
class _LockedPack extends StatelessWidget {
  const _LockedPack({required this.library, required this.pack});

  final LevelLibrary library;
  final LevelPack pack;

  @override
  Widget build(BuildContext context) {
    final gate = library.gateOf(pack);
    final gatePack = gate == null ? null : library.locate(gate.id)?.$1;
    final ink = GameColors.onSurface(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          key: const Key('pack_locked'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_rounded, size: 56, color: ink),
            const SizedBox(height: 12),
            Text(
              gate == null || gatePack == null
                  ? '${pack.name} is locked.'
                  : 'Clear level ${gate.number} of ${gatePack.name} '
                        'to open ${pack.name}.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
