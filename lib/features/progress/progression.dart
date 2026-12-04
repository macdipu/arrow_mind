import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:game_engine/game_engine.dart';

/// Unlock rules for a linear pack (BRD 4.4): the first level is open and
/// each win opens the next.
extension Progression on PlayerProgress {
  bool isUnlocked(LevelPack pack, int index) =>
      index == 0 || isCompleted(pack.levels[index - 1].id);

  /// Index of the level "Continue" should open: the first unfinished one,
  /// or the last level once everything is done.
  int continueIndex(LevelPack pack) {
    for (var i = 0; i < pack.levels.length; i++) {
      if (!isCompleted(pack.levels[i].id)) return i;
    }
    return pack.levels.length - 1;
  }

  int completedCount(LevelPack pack) =>
      pack.levels.where((l) => isCompleted(l.id)).length;
}
