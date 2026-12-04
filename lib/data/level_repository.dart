import 'package:flutter/services.dart';
import 'package:game_engine/game_engine.dart';

/// Source of level packs, so tests can supply small packs.
abstract interface class LevelRepository {
  Future<LevelPack> loadPack();
}

/// Reads the bundled pack; levels ship with the app (offline, BRD 10).
class AssetLevelRepository implements LevelRepository {
  AssetLevelRepository(
    this._bundle, {
    this.path = 'assets/levels/pack_01.json',
  });

  final AssetBundle _bundle;
  final String path;

  @override
  Future<LevelPack> loadPack() async =>
      LevelPack.decode(await _bundle.loadString(path));
}

/// In-memory pack for tests.
class FakeLevelRepository implements LevelRepository {
  FakeLevelRepository(this.pack);

  final LevelPack pack;

  @override
  Future<LevelPack> loadPack() async => pack;
}
