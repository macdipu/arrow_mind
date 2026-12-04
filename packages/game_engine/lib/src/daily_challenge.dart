import 'package:game_engine/src/difficulty.dart';
import 'package:game_engine/src/level.dart';
import 'package:game_engine/src/level_generator.dart';
import 'package:game_engine/src/seeded_random.dart';
import 'package:game_engine/src/solver.dart';

/// Same puzzle for every player on a given calendar day, generated on
/// device so it works offline.
abstract final class DailyChallenge {
  static const _minDepth = 4;
  static const _attempts = 40;

  static String idFor(DateTime day) =>
      'daily-${day.year}-${_two(day.month)}-${_two(day.day)}';

  static Level forDay(DateTime day) {
    final seed = day.year * 10000 + day.month * 100 + day.day;
    final rng = SeededRandom(seed);
    var best = LevelGenerator(
      seed,
    ).generate(GeneratorConfig.forBand(Difficulty.medium, rng));
    // Retry a few seeds for a board with real dependency chains; keep the
    // deepest seen so the loop always ends with something solvable.
    for (
      var i = 1;
      i < _attempts && Solver.solve(best).depth < _minDepth;
      i++
    ) {
      final next = LevelGenerator(
        seed * 31 + i,
      ).generate(GeneratorConfig.forBand(Difficulty.medium, rng));
      if (Solver.solve(next).depth > Solver.solve(best).depth) best = next;
    }
    return Level(
      id: idFor(day),
      number: 0,
      name: 'Daily challenge',
      board: best,
    );
  }

  /// The calendar day of a daily id, or null for other ids.
  static DateTime? dayOf(String id) {
    final m = RegExp(r'^daily-(\d{4})-(\d{2})-(\d{2})$').firstMatch(id);
    if (m == null) return null;
    return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  /// Days in a row won, ending today, or yesterday while today is still
  /// open, so the streak does not drop until a whole day is missed.
  /// Calendar days in local time; the `DateTime` constructor handles
  /// month ends and daylight-saving changes.
  static int streak(Set<String> wins, DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!wins.contains(idFor(day))) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var n = 0;
    while (wins.contains(idFor(day))) {
      n++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }

  /// Longest run of consecutive days ever won.
  static int bestStreak(Set<String> wins) {
    final days = wins.map(dayOf).whereType<DateTime>().toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final d in days) {
      final next = previous == null
          ? null
          : DateTime(previous.year, previous.month, previous.day + 1);
      run = next == d ? run + 1 : 1;
      if (run > best) best = run;
      previous = d;
    }
    return best;
  }

  /// Streak length that earns a bonus hint (BRD §6 streaks).
  static const streakBonusEvery = 7;

  static String _two(int n) => n.toString().padLeft(2, '0');
}
