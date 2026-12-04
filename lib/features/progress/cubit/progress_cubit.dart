import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/progress_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:game_engine/game_engine.dart';

/// Owns the player's saved progress. Every change is persisted at once so
/// a crash or kill never loses a win (BRD 10).
class ProgressCubit extends Cubit<PlayerProgress> {
  ProgressCubit(this._repository) : super(const PlayerProgress());

  final ProgressRepository _repository;

  void load() => emit(_repository.load() ?? const PlayerProgress());

  /// Records a pack level win and returns the coins earned.
  Future<int> recordWin(String levelId, int stars) async {
    final previous = state.starsFor(levelId);
    final coins = Rewards.coinsFor(stars: stars, previousBest: previous);
    if (stars <= previous) return 0;
    await _save(
      state.copyWith(
        bestStars: {...state.bestStars, levelId: stars},
        coins: state.coins + coins,
      ),
    );
    return coins;
  }

  /// Records a daily challenge win; pays once per day. Returns coins earned.
  /// Every [DailyChallenge.streakBonusEvery]-day streak adds one more
  /// free hint (BRD §6). Hints have no real-money value.
  Future<int> recordDailyWin(String dailyId) async {
    if (state.dailyWins.contains(dailyId)) return 0;
    final wins = {...state.dailyWins, dailyId};
    final day = DailyChallenge.dayOf(dailyId);
    final streak = day == null ? 0 : DailyChallenge.streak(wins, day);
    final bonus = streak > 0 && streak % DailyChallenge.streakBonusEvery == 0
        ? 1
        : 0;
    await _save(
      state.copyWith(
        dailyWins: wins,
        coins: state.coins + Rewards.dailyCoins,
        freeHints: state.freeHints + 1 + bonus,
      ),
    );
    return Rewards.dailyCoins;
  }

  /// Records achievements by id and pays their [coins] in total.
  Future<void> unlockAchievements(Iterable<String> ids, int coins) async {
    final fresh = ids.where((id) => !state.achievements.contains(id));
    if (fresh.isEmpty) return;
    await _save(
      state.copyWith(
        achievements: {...state.achievements, ...fresh},
        coins: state.coins + coins,
      ),
    );
  }

  /// Current daily streak as of [today].
  int dailyStreak(DateTime today) =>
      DailyChallenge.streak(state.dailyWins, today);

  bool get canAffordHint =>
      state.freeHints > 0 || state.coins >= Rewards.hintCost;

  /// Pays for one hint: a free hint first, else coins. False if neither.
  Future<bool> spendHint() async {
    if (state.freeHints > 0) {
      await _save(state.copyWith(freeHints: state.freeHints - 1));
      return true;
    }
    if (state.coins >= Rewards.hintCost) {
      await _save(state.copyWith(coins: state.coins - Rewards.hintCost));
      return true;
    }
    return false;
  }

  Future<void> _save(PlayerProgress next) async {
    emit(next);
    await _repository.save(next);
  }
}
