import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/models/player_stats.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/stats/cubit/stats_cubit.dart';
import 'package:game_engine/game_engine.dart';

/// Unlocks every achievement the player has earned but not yet recorded,
/// pays their coins and returns them. Runs after each win and once at
/// start-up, so progress made before an achievement existed still counts.
Future<List<Achievement>> unlockEarnedAchievements({
  required ProgressCubit progress,
  required StatsCubit stats,
  required List<Level> levels,
}) async {
  final earned = Achievement.newlyEarned(
    AchievementContext(
      progress: progress.state,
      stats: stats.state,
      levels: levels,
    ),
  );
  await progress.unlockAchievements(
    earned.map((a) => a.id),
    earned.fold(0, (sum, a) => sum + a.coins),
  );
  return earned;
}

/// Everything an achievement rule may look at.
class AchievementContext {
  const AchievementContext({
    required this.progress,
    required this.stats,
    required this.levels,
  });

  final PlayerProgress progress;
  final PlayerStats stats;

  /// Every level of every pack (T6.7).
  final List<Level> levels;

  int get cleared => levels.where((l) => progress.isCompleted(l.id)).length;

  int get perfect => levels.where((l) => progress.starsFor(l.id) == 3).length;

  Iterable<Level> band(Difficulty d) => levels.where((l) => l.difficulty == d);

  bool bandCleared(Difficulty d) {
    final levels = band(d);
    return levels.isNotEmpty && levels.every((l) => progress.isCompleted(l.id));
  }

  bool bandPerfect(Difficulty d) {
    final levels = band(d);
    return levels.isNotEmpty &&
        levels.every((l) => progress.starsFor(l.id) == 3);
  }

  int get bestStreak => DailyChallenge.bestStreak(progress.dailyWins);
}

/// One goal with a coin reward (BRD §6). Coins have no real-money value.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.coins,
    required this.test,
  });

  /// Saved in `PlayerProgress.achievements`; never rename.
  final String id;
  final String title;
  final String description;
  final int coins;
  final bool Function(AchievementContext c) test;

  static Achievement? byId(String id) {
    for (final a in all) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Achievements earned in [c] that are not yet recorded.
  static List<Achievement> newlyEarned(AchievementContext c) => [
    for (final a in all)
      if (!c.progress.achievements.contains(a.id) && a.test(c)) a,
  ];

  static final List<Achievement> all = [
    Achievement(
      id: 'first_clear',
      title: 'First steps',
      description: 'Clear your first board.',
      coins: 10,
      test: (c) => c.stats.wins >= 1 || c.cleared >= 1,
    ),
    Achievement(
      id: 'clear_10',
      title: 'Getting the hang of it',
      description: 'Clear 10 levels.',
      coins: 20,
      test: (c) => c.cleared >= 10,
    ),
    Achievement(
      id: 'clear_40',
      title: 'Halfway there',
      description: 'Clear 40 levels.',
      coins: 50,
      test: (c) => c.cleared >= 40,
    ),
    Achievement(
      id: 'clear_all',
      title: 'Grid master',
      description: 'Clear every level in every pack.',
      coins: 100,
      test: (c) => c.cleared == c.levels.length,
    ),
    Achievement(
      id: 'perfect_1',
      title: 'Clean sweep',
      description: 'Earn 3 stars on a level.',
      coins: 10,
      test: (c) => c.perfect >= 1,
    ),
    Achievement(
      id: 'perfect_10',
      title: 'Sharp eye',
      description: 'Earn 3 stars on 10 levels.',
      coins: 30,
      test: (c) => c.perfect >= 10,
    ),
    Achievement(
      id: 'perfect_band',
      title: 'Flawless',
      description: 'Earn 3 stars on every level of one difficulty.',
      coins: 60,
      test: (c) => const [
        Difficulty.easy,
        Difficulty.medium,
        Difficulty.hard,
        Difficulty.expert,
      ].any(c.bandPerfect),
    ),
    for (final (band, title, coins) in const [
      (Difficulty.easy, 'Warmed up', 20),
      (Difficulty.medium, 'In the flow', 30),
      (Difficulty.hard, 'Hard as nails', 40),
      (Difficulty.expert, 'Expert untangler', 60),
    ])
      Achievement(
        id: 'band_${band.name}',
        title: title,
        description: 'Clear every ${band.name} level.',
        coins: coins,
        test: (c) => c.bandCleared(band),
      ),
    Achievement(
      id: 'expert_perfect',
      title: 'Cool head',
      description: 'Earn 3 stars on an expert level.',
      coins: 30,
      test: (c) =>
          c.band(Difficulty.expert).any((l) => c.progress.starsFor(l.id) == 3),
    ),
    Achievement(
      id: 'streak_3',
      title: 'Habit forming',
      description: 'Win the daily challenge 3 days in a row.',
      coins: 15,
      test: (c) => c.bestStreak >= 3,
    ),
    Achievement(
      id: 'streak_7',
      title: 'Week of wits',
      description: 'Win the daily challenge 7 days in a row.',
      coins: 40,
      test: (c) => c.bestStreak >= 7,
    ),
    Achievement(
      id: 'arrows_500',
      title: 'Arrow wrangler',
      description: 'Clear 500 arrows.',
      coins: 25,
      test: (c) => c.stats.arrowsCleared >= 500,
    ),
    Achievement(
      id: 'play_hour',
      title: 'Deep thinker',
      description: 'Play for an hour in total.',
      coins: 20,
      test: (c) => c.stats.playSeconds >= 3600,
    ),
  ];
}
