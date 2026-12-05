import 'package:arrow_mind/data/models/level_library.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:game_engine/game_engine.dart';

/// Unlock rules (BRD 4.4): inside a pack the first level is open and each
/// win opens the next; a later pack opens once its gate level is cleared.
extension Progression on PlayerProgress {
  bool isUnlocked(LevelPack pack, int index) =>
      index == 0 || isCompleted(pack.levels[index - 1].id);

  bool isPackUnlocked(LevelLibrary library, LevelPack pack) =>
      switch (library.unlockAfter[pack.id]) {
        final gate? => isCompleted(gate),
        null => true,
      };

  /// Index of the level "Continue" should open: the first unfinished one,
  /// or the last level once everything is done.
  int continueIndex(LevelPack pack) {
    for (var i = 0; i < pack.levels.length; i++) {
      if (!isCompleted(pack.levels[i].id)) return i;
    }
    return pack.levels.length - 1;
  }

  /// Where "Continue" goes across packs: the first open pack with an
  /// unfinished level, else the last level of the last open pack.
  (LevelPack, int) continueTarget(LevelLibrary library) {
    final open = [
      for (final p in library.packs)
        if (isPackUnlocked(library, p)) p,
    ];
    for (final p in open) {
      if (completedCount(p.levels) < p.levels.length) {
        return (p, continueIndex(p));
      }
    }
    return (open.last, open.last.levels.length - 1);
  }

  int completedCount(Iterable<Level> levels) =>
      levels.where((l) => isCompleted(l.id)).length;
}
