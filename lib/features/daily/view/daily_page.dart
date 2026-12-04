import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/widgets/board_preview.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Today's puzzle, the daily streak and the last week (BRD 7.1 #11).
class DailyPage extends StatefulWidget {
  const DailyPage({super.key, this.today});

  /// Overrides the clock for tests.
  final DateTime? today;

  @override
  State<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends State<DailyPage> {
  late final DateTime _day = widget.today ?? DateTime.now();

  // Generated once: the generator retries seeds and is not free.
  late final Level _level = DailyChallenge.forDay(_day);

  @override
  Widget build(BuildContext context) {
    final wins = context.watch<ProgressCubit>().state.dailyWins;
    final done = wins.contains(DailyChallenge.idFor(_day));
    final streak = DailyChallenge.streak(wins, _day);
    final best = DailyChallenge.bestStreak(wins);
    const every = DailyChallenge.streakBonusEvery;
    final toBonus = every - streak % every;
    final ink = GameColors.onSurface(context);
    final (face, edge) = GameColors.surface(context);

    return GameScreen(
      title: 'Daily challenge',
      bottom: context.read<AdsService>().banner(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: MenuWidth(
          maxWidth: 440,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Card(
                face: face,
                edge: edge,
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFFF7A3D),
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$streak-day streak',
                            key: const Key('daily_streak'),
                            style: TextStyle(
                              color: ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Best $best · bonus hint in $toBonus '
                            '${toBonus == 1 ? 'day' : 'days'}',
                            style: TextStyle(
                              color: ink.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Week(today: _day, wins: wins),
              const SizedBox(height: 14),
              _Card(
                face: face,
                edge: edge,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Semantics(
                    label: "Preview of today's board",
                    image: true,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: Center(child: BoardPreview(board: _level.board)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GameButton(
                key: const Key('daily_play'),
                kind: done ? GameButtonKind.neutral : GameButtonKind.gold,
                icon: done ? Icons.refresh_rounded : Icons.play_arrow_rounded,
                height: 64,
                label: done ? 'Play again' : "Play today's puzzle",
                onPressed: () => GamePage.openDaily(context, _day),
              ),
              if (done) ...[
                const SizedBox(height: 10),
                Text(
                  'Done for today. A new puzzle arrives tomorrow.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.face, required this.edge, required this.child});

  final Color face;
  final Color edge;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: face,
      borderRadius: BorderRadius.circular(22),
      border: Border(bottom: BorderSide(color: edge, width: 5)),
    ),
    child: child,
  );
}

/// The last seven days: a tick for each daily won, today outlined.
class _Week extends StatelessWidget {
  const _Week({required this.today, required this.wins});

  final DateTime today;
  final Set<String> wins;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final ink = GameColors.onSurface(context);
    final (face, _) = GameColors.surface(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 6; i >= 0; i--)
          () {
            final day = DateTime(today.year, today.month, today.day - i);
            final won = wins.contains(DailyChallenge.idFor(day));
            final isToday = i == 0;
            return Semantics(
              label: '${day.month}/${day.day}: ${won ? 'won' : 'not played'}',
              excludeSemantics: true,
              child: Column(
                children: [
                  Text(
                    _letters[day.weekday - 1],
                    style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: won ? GameColors.teal : face,
                      border: isToday
                          ? Border.all(color: GameColors.gold, width: 3)
                          : null,
                    ),
                    child: won
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 22,
                          )
                        : null,
                  ),
                ],
              ),
            );
          }(),
      ],
    );
  }
}
