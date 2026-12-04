import 'package:arrow_mind/data/models/player_stats.dart';
import 'package:arrow_mind/data/stats_repository.dart';
import 'package:bloc/bloc.dart';

/// Lifetime statistics (BRD 9). Each record is saved at once; a lost
/// stat is harmless, so failures never block play.
class StatsCubit extends Cubit<PlayerStats> {
  StatsCubit(this._repository) : super(const PlayerStats());

  final StatsRepository _repository;

  void load() => emit(_repository.load() ?? const PlayerStats());

  Future<void> attemptStarted(String levelId) {
    final level = state.forLevel(levelId);
    return _save(
      state.copyWith(
        levels: {
          ...state.levels,
          levelId: LevelStats(
            attempts: level.attempts + 1,
            bestMoves: level.bestMoves,
            fewestMistakes: level.fewestMistakes,
          ),
        },
      ),
    );
  }

  Future<void> attemptWon(
    String levelId, {
    required int moves,
    required int mistakes,
  }) => _save(
    state.copyWith(
      wins: state.wins + 1,
      levels: {
        ...state.levels,
        levelId: state.forLevel(levelId).won(moves: moves, mistakes: mistakes),
      },
    ),
  );

  Future<void> attemptLost() => _save(state.copyWith(losses: state.losses + 1));

  Future<void> arrowCleared() =>
      _save(state.copyWith(arrowsCleared: state.arrowsCleared + 1));

  Future<void> mistakeMade() =>
      _save(state.copyWith(mistakes: state.mistakes + 1));

  Future<void> hintUsed() =>
      _save(state.copyWith(hintsUsed: state.hintsUsed + 1));

  Future<void> addPlayTime(Duration played) {
    if (played.inSeconds <= 0) return Future.value();
    return _save(
      state.copyWith(playSeconds: state.playSeconds + played.inSeconds),
    );
  }

  Future<void> _save(PlayerStats next) async {
    emit(next);
    await _repository.save(next);
  }
}
