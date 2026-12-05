import 'dart:convert';

import 'package:arrow_mind/data/models/level_library.dart';
import 'package:flutter/services.dart';
import 'package:game_engine/game_engine.dart';

/// Source of level packs, so tests can supply small packs.
abstract interface class LevelRepository {
  Future<LevelLibrary> loadLibrary();
}

/// Reads the bundled packs listed in the manifest; levels ship with the
/// app (offline, BRD 10).
class AssetLevelRepository implements LevelRepository {
  AssetLevelRepository(this._bundle, {this.dir = 'assets/levels'});

  final AssetBundle _bundle;
  final String dir;

  @override
  Future<LevelLibrary> loadLibrary() async {
    final manifest = (jsonDecode(
      await _bundle.loadString('$dir/packs.json'),
    ) as List).cast<Map<String, Object?>>();
    final packs = await Future.wait([
      for (final entry in manifest)
        _bundle
            .loadString('$dir/${entry['file']! as String}')
            .then(LevelPack.decode),
    ]);
    return LevelLibrary(
      packs,
      unlockAfter: {
        for (var i = 0; i < packs.length; i++)
          if (manifest[i]['unlockAfter'] case final String gate)
            packs[i].id: gate,
      },
    );
  }
}

/// In-memory packs for tests.
class FakeLevelRepository implements LevelRepository {
  FakeLevelRepository(
    LevelPack pack, {
    List<LevelPack> more = const [],
    Map<String, String> unlockAfter = const {},
  }) : library = LevelLibrary([pack, ...more], unlockAfter: unlockAfter);

  final LevelLibrary library;

  @override
  Future<LevelLibrary> loadLibrary() async => library;
}
