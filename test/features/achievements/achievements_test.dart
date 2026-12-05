import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/models/player_stats.dart';
import 'package:arrow_mind/features/achievements/achievements.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  // 50 levels: 10 per band from easy to expert, plus 10 beginner.
  final bands = [
    Difficulty.beginner,
    Difficulty.easy,
    Difficulty.medium,
    Difficulty.hard,
    Difficulty.expert,
  ];
  final pack = LevelPack(
    id: 'p',
    name: 'P',
    version: 1,
    levels: [
      for (var i = 0; i < 50; i++)
        Level(
          id: 'l$i',
          number: i + 1,
          difficulty: bands[i ~/ 10],
          board: Board.parse(const ['>']),
        ),
    ],
  );

  Set<String> earned({
    Map<String, int> stars = const {},
    Set<String> daily = const {},
    PlayerStats stats = const PlayerStats(),
    Set<String> already = const {},
  }) => {
    for (final a in Achievement.newlyEarned(
      AchievementContext(
        progress: PlayerProgress(
          bestStars: stars,
          dailyWins: daily,
          achievements: already,
        ),
        stats: stats,
        levels: pack.levels,
      ),
    ))
      a.id,
  };

  Map<String, int> levels(Iterable<int> ids, int stars) => {
    for (final i in ids) 'l$i': stars,
  };

  test('ids are unique and every rule is reachable', () {
    final ids = Achievement.all.map((a) => a.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids, hasLength(16));
    final everything = earned(
      stars: levels(List.generate(50, (i) => i), 3),
      daily: {
        for (var d = 1; d <= 7; d++) DailyChallenge.idFor(DateTime(2026, 1, d)),
      },
      stats: const PlayerStats(wins: 50, arrowsCleared: 500, playSeconds: 3600),
    );
    expect(everything, ids.toSet());
  });

  test('nothing is earned on a fresh profile', () {
    expect(earned(), isEmpty);
  });

  test('clear counts', () {
    expect(earned(stars: levels([0], 1)), {'first_clear'});
    expect(
      earned(stars: levels(List.generate(10, (i) => i), 1)),
      contains('clear_10'),
    );
    expect(
      earned(stars: levels(List.generate(39, (i) => i), 1)),
      isNot(contains('clear_40')),
    );
    expect(
      earned(stars: levels(List.generate(40, (i) => i), 1)),
      contains('clear_40'),
    );
    expect(
      earned(stars: levels(List.generate(49, (i) => i), 1)),
      isNot(contains('clear_all')),
    );
  });

  test('perfect counts and bands', () {
    expect(earned(stars: levels([0], 3)), containsAll(['perfect_1']));
    expect(
      earned(stars: levels(List.generate(10, (i) => i), 3)),
      contains('perfect_10'),
    );
    // Beginner does not count for "Flawless"; a full easy band does.
    expect(
      earned(stars: levels(List.generate(10, (i) => i), 3)),
      isNot(contains('perfect_band')),
    );
    expect(
      earned(stars: levels(List.generate(10, (i) => i + 10), 3)),
      contains('perfect_band'),
    );
    expect(earned(stars: levels([45], 3)), contains('expert_perfect'));
    expect(earned(stars: levels([45], 2)), isNot(contains('expert_perfect')));
  });

  test('band clears', () {
    for (final (i, band) in [
      (1, 'easy'),
      (2, 'medium'),
      (3, 'hard'),
      (4, 'expert'),
    ]) {
      final full = levels(List.generate(10, (j) => i * 10 + j), 1);
      expect(earned(stars: full), contains('band_$band'));
      final missing = levels(List.generate(9, (j) => i * 10 + j), 1);
      expect(earned(stars: missing), isNot(contains('band_$band')));
    }
  });

  test('streaks, arrows and play time', () {
    Set<String> days(int n) => {
      for (var d = 1; d <= n; d++) DailyChallenge.idFor(DateTime(2026, 1, d)),
    };
    expect(earned(daily: days(2)), isNot(contains('streak_3')));
    expect(earned(daily: days(3)), {'streak_3'});
    expect(earned(daily: days(7)), {'streak_3', 'streak_7'});
    expect(earned(stats: const PlayerStats(arrowsCleared: 499)), isEmpty);
    expect(earned(stats: const PlayerStats(arrowsCleared: 500)), {
      'arrows_500',
    });
    expect(earned(stats: const PlayerStats(playSeconds: 3600)), {'play_hour'});
    expect(earned(stats: const PlayerStats(wins: 1)), {'first_clear'});
  });

  test('already unlocked achievements are not earned again', () {
    expect(earned(stars: levels([0], 1), already: {'first_clear'}), isEmpty);
  });
}
