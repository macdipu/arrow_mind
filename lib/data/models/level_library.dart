import 'package:game_engine/game_engine.dart';

/// Every bundled pack in play order, with the rule that opens each one
/// (T6.7). Built from assets/levels/packs.json.
class LevelLibrary {
  LevelLibrary(this.packs, {this.unlockAfter = const {}})
    : assert(packs.isNotEmpty, 'at least one pack');

  /// One pack, always open: tests and old builds.
  LevelLibrary.single(LevelPack pack) : this([pack]);

  final List<LevelPack> packs;

  /// Pack id to the level id that must be cleared first. Packs not listed
  /// are open from the start.
  final Map<String, String> unlockAfter;

  /// Every level of every pack, in play order.
  late final List<Level> levels = [for (final p in packs) ...p.levels];

  late final Map<String, (LevelPack, int)> _byId = {
    for (final p in packs)
      for (var i = 0; i < p.levels.length; i++) p.levels[i].id: (p, i),
  };

  /// The pack and index holding [levelId], or null if no pack has it.
  (LevelPack, int)? locate(String levelId) => _byId[levelId];

  /// The level that opens [pack], or null when it is open from the start.
  Level? gateOf(LevelPack pack) {
    final id = unlockAfter[pack.id];
    final at = id == null ? null : locate(id);
    return at == null ? null : at.$1.levels[at.$2];
  }
}
