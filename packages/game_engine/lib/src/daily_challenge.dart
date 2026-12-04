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

  static String _two(int n) => n.toString().padLeft(2, '0');
}
