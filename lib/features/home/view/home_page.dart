import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/features/daily/view/daily_page.dart';
import 'package:arrow_mind/features/game/cubit/active_game_cubit.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/levels/view/level_select_page.dart';
import 'package:arrow_mind/features/profile/view/profile_page.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/progress/progression.dart';
import 'package:arrow_mind/features/settings/view/settings_page.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/widgets/arrow_mind_logo.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/game_ui/round_button.dart';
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
    final library = context.watch<LevelPackCubit>().state!;
    final progress = context.watch<ProgressCubit>().state;
    final allDone =
        progress.completedCount(library.levels) == library.levels.length;
    final day = today ?? DateTime.now();
    final dailyDone = progress.dailyWins.contains(DailyChallenge.idFor(day));
    final ink = GameColors.onSurface(context);
    final active = context.watch<ActiveGameCubit>().state;
    // A saved attempt, in any pack, comes before the next new level.
    final saved = active == null ? null : library.locate(active.levelId);
    final resumable =
        saved != null &&
        active!.matches(saved.$1.levels[saved.$2], saved.$1) &&
        active.resume(saved.$1.levels[saved.$2]) != null;
    final (pack, next) = resumable ? saved : progress.continueTarget(library);
    final where = pack == library.packs.first
        ? 'level ${next + 1}'
        : '${pack.name} ${next + 1}';

    return GameScreen(
      showBack: false,
      actions: [
        RoundButton(
          key: const Key('home_profile'),
          tooltip: 'Rewards',
          icon: Icons.emoji_events_rounded,
          accent: GameColors.goldEdge,
          size: 46,
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const ProfilePage())),
        ),
        const SizedBox(width: 10),
        RoundButton(
          key: const Key('home_settings'),
          tooltip: 'Settings',
          icon: Icons.settings_rounded,
          size: 46,
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
        ),
      ],
      bottom: context.read<AdsService>().banner(),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: MenuWidth(
            maxWidth: 400,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: ArrowMindLogo(size: 110)),
                const SizedBox(height: 14),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppInfo.name,
                    style: TextStyle(
                      color: ink,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      shadows: const [
                        Shadow(
                          color: Color(0x40000000),
                          offset: Offset(0, 3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  AppInfo.tagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ink.withValues(alpha: 0.75),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                _Stats(progress: progress, levels: library.levels),
                const SizedBox(height: 28),
                GameButton(
                  key: const Key('home_play'),
                  icon: Icons.play_arrow_rounded,
                  height: 68,
                  label: resumable
                      ? 'Continue $where'
                      : allDone
                      ? 'Replay $where'
                      : 'Play $where',
                  onPressed: () => GamePage.open(
                    context,
                    pack: pack,
                    index: next,
                    saved: resumable ? active : null,
                  ),
                ),
                const SizedBox(height: 14),
                GameButton(
                  key: const Key('home_daily'),
                  kind: GameButtonKind.gold,
                  icon: dailyDone
                      ? Icons.check_circle_rounded
                      : Icons.today_rounded,
                  label: dailyDone ? 'Daily done' : 'Daily challenge',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DailyPage(today: today),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GameButton(
                  key: const Key('home_levels'),
                  kind: GameButtonKind.neutral,
                  icon: Icons.grid_view_rounded,
                  label: 'Levels',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LevelSelectPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.progress, required this.levels});

  final PlayerProgress progress;
  final List<Level> levels;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: WrapAlignment.center,
    children: [
      StatChip(
        icon: Icons.flag_rounded,
        value: '${progress.completedCount(levels)}/${levels.length}',
        color: GameColors.teal,
        label: 'Levels cleared',
      ),
      StatChip(
        icon: Icons.star_rounded,
        value: '${progress.totalStars}',
        color: GameColors.gold,
        label: 'Stars',
      ),
      StatChip(
        icon: Icons.monetization_on_rounded,
        value: '${progress.coins}',
        color: const Color(0xFFFF9F1C),
        label: 'Coins',
      ),
      StatChip(
        icon: Icons.lightbulb_rounded,
        value: '${progress.freeHints}',
        color: GameColors.goldEdge,
        label: 'Free hints',
      ),
    ],
  );
}
