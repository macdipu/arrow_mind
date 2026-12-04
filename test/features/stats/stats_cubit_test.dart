import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/player_stats.dart';
import 'package:arrow_mind/data/stats_repository.dart';
import 'package:arrow_mind/features/stats/cubit/stats_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StatsRepository repo;

  setUp(() => repo = StatsRepository(InMemoryKeyValueStore()));

  test('records attempts, best results and totals, and saves them', () async {
    final cubit = StatsCubit(repo);
    await cubit.attemptStarted('a');
    await cubit.mistakeMade();
    await cubit.attemptLost();
    await cubit.attemptStarted('a');
    await cubit.arrowCleared();
    await cubit.hintUsed();
    await cubit.attemptWon('a', moves: 9, mistakes: 2);
    await cubit.attemptStarted('a');
    await cubit.attemptWon('a', moves: 12, mistakes: 0);
    await cubit.addPlayTime(const Duration(seconds: 75));

    final s = cubit.state;
    expect(
      s.forLevel('a'),
      const LevelStats(attempts: 3, bestMoves: 9, fewestMistakes: 0),
    );
    expect((s.wins, s.losses, s.mistakes), (2, 1, 1));
    expect((s.arrowsCleared, s.hintsUsed, s.playSeconds), (1, 1, 75));

    final reloaded = StatsCubit(repo)..load();
    expect(reloaded.state, s);
  });

  test('broken saves read as empty stats', () {
    final store = InMemoryKeyValueStore({
      'stats.v1': '{"wins": -3, "levels": 7}',
    });
    final cubit = StatsCubit(StatsRepository(store))..load();
    expect(cubit.state, const PlayerStats());
  });
}
