import 'dart:convert';

import 'package:game_engine/src/level.dart';
import 'package:game_engine/src/solver.dart';
import 'package:game_engine/src/symmetry.dart';

/// An ordered list of levels shipped as one JSON file.
class LevelPack {
  const LevelPack({
    required this.id,
    required this.name,
    required this.version,
    required this.levels,
  });

  factory LevelPack.fromJson(Map<String, Object?> json) {
    final raw = (json['levels']! as List).cast<Map<String, Object?>>();
    return LevelPack(
      id: json['id']! as String,
      name: json['name']! as String,
      version: json['version']! as int,
      levels: [
        for (var i = 0; i < raw.length; i++)
          Level.fromJson(raw[i], number: i + 1),
      ],
    );
  }

  factory LevelPack.decode(String source) =>
      LevelPack.fromJson(jsonDecode(source) as Map<String, Object?>);

  final String id;
  final String name;

  /// Bumped when level content changes, so saved data can be migrated.
  final int version;
  final List<Level> levels;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'version': version,
    'levels': [for (final l in levels) l.toJson()],
  };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Problems that must block publishing: unsolvable boards, duplicate ids,
  /// and duplicate boards up to rotation or reflection (BRD 13.2).
  List<String> validate() {
    final problems = <String>[];
    final ids = <String>{};
    final keys = <String, String>{};
    for (final l in levels) {
      if (!ids.add(l.id)) problems.add('duplicate id ${l.id}');
      if (l.board.isEmpty) problems.add('${l.id} has no arrows');
      final solved = Solver.solve(l.board);
      if (!solved.solvable) {
        problems.add('${l.id} is unsolvable: stuck ${solved.stuck}');
      }
      final key = l.board.canonicalKey;
      final twin = keys[key];
      if (twin != null) problems.add('${l.id} duplicates $twin');
      keys[key] = l.id;
    }
    return problems;
  }
}
