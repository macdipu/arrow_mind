import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/levels/view/level_select_page.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/progress/progression.dart';
import 'package:arrow_mind/features/settings/view/settings_page.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/widgets/arrow_mind_logo.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:arrow_mind/widgets/stat_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Start screen; the big button always continues play (BRD 4.3).
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.today});

  /// Overrides the clock for tests.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final pack = context.watch<LevelPackCubit>().state!;
    final progress = context.watch<ProgressCubit>().state;
    final next = progress.continueIndex(pack);
    final allDone = progress.completedCount(pack) == pack.levels.length;
    final day = today ?? DateTime.now();
    final dailyDone = progress.dailyWins.contains(DailyChallenge.idFor(day));
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            key: const Key('home_settings'),
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      bottomNavigationBar: context.read<AdsService>().banner(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: MenuWidth(
              maxWidth: 480,
              child: Column(
                children: [
                  const ArrowMindLogo(),
                  const SizedBox(height: 16),
                  Text(AppInfo.name, style: text.displaySmall),
                  Text(AppInfo.tagline, style: text.titleMedium),
                  const SizedBox(height: 20),
                  _Stats(progress: progress, pack: pack),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    key: const Key('home_play'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      allDone
                          ? 'Replay level ${next + 1}'
                          : 'Play level ${next + 1}',
                    ),
                    onPressed: () =>
                        GamePage.open(context, pack: pack, index: next),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('home_levels'),
                    icon: const Icon(Icons.grid_view_rounded),
                    label: const Text('Levels'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LevelSelectPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('home_daily'),
                    icon: Icon(
                      dailyDone
                          ? Icons.check_circle_rounded
                          : Icons.today_rounded,
                    ),
                    label: Text(dailyDone ? 'Daily done' : 'Daily challenge'),
                    onPressed: () => GamePage.openDaily(context, day),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.progress, required this.pack});

  final PlayerProgress progress;
  final LevelPack pack;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: WrapAlignment.center,
    children: [
      StatChip(
        icon: Icons.flag_rounded,
        value: '${progress.completedCount(pack)}/${pack.levels.length}',
        color: Colors.teal,
      ),
      StatChip(
        icon: Icons.star_rounded,
        value: '${progress.totalStars}',
        color: Colors.amber,
      ),
      StatChip(
        icon: Icons.monetization_on_rounded,
        value: '${progress.coins}',
        color: Colors.orange,
      ),
      StatChip(
        icon: Icons.lightbulb_rounded,
        value: '${progress.freeHints}',
        color: Colors.yellow.shade700,
      ),
    ],
  );
}
