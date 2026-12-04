// Builds assets/levels/pack_01.json: handcrafted tutorials from
// tool/levels/handcrafted.json, then generated levels per difficulty band.
// Deterministic: same code, same output. Run after changing either input:
//   bash scripts/dart.sh run tool/level_gen/level_gen.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:game_engine/game_engine.dart';

/// How many generated levels each band gets, in play order.
const Map<Difficulty, int> _plan = {
  Difficulty.easy: 14,
  Difficulty.medium: 20,
  Difficulty.hard: 20,
  Difficulty.expert: 20,
};

/// Generate this many candidates per kept level, then keep an even spread
/// across the band's difficulty scores.
const _oversample = 3;

/// Bands below this solver depth feel like "tap anything" and are skipped.
const Map<Difficulty, int> _minDepth = {
  Difficulty.easy: 3,
  Difficulty.medium: 4,
  Difficulty.hard: 5,
  Difficulty.expert: 6,
};

void main() {
  final hand = (jsonDecode(
    File('tool/levels/handcrafted.json').readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();
  final levels = <Level>[
    for (var i = 0; i < hand.length; i++)
      Level.fromJson(hand[i], number: i + 1),
  ];
  final seen = {for (final l in levels) l.board.canonicalKey};

  var seed = 1000;
  for (final MapEntry(key: band, value: count) in _plan.entries) {
    final candidates = <Board>[];
    while (candidates.length < count * _oversample) {
      seed++;
      final rng = SeededRandom(seed);
      final board = LevelGenerator(seed)
          .generate(GeneratorConfig.forBand(band, rng));
      final solved = Solver.solve(board);
      if (!solved.solvable ||
          board.arrows.length < band.arrows[0] ||
          solved.depth < _minDepth[band]! ||
          !seen.add(board.canonicalKey)) {
        continue;
      }
      candidates.add(board);
    }
    candidates.sort(
      (a, b) =>
          DifficultyEstimate.of(a).score
              .compareTo(DifficultyEstimate.of(b).score),
    );
    for (var i = 0; i < count; i++) {
      final number = levels.length + 1;
      levels.add(
        Level(
          id: 'p1-${number.toString().padLeft(3, '0')}',
          number: number,
          difficulty: band,
          board: candidates[i * _oversample + _oversample ~/ 2],
        ),
      );
    }
  }

  final pack = LevelPack(
    id: 'pack_01',
    name: 'First Steps',
    version: 1,
    levels: levels,
  );
  final problems = pack.validate();
  if (problems.isNotEmpty) {
    stderr.writeln(problems.join('\n'));
    exitCode = 1;
    return;
  }
  File('assets/levels/pack_01.json').writeAsStringSync('${pack.encode()}\n');
  print('Wrote ${levels.length} levels (last seed $seed).');
  for (final l in levels) {
    final e = DifficultyEstimate.of(l.board);
    print(
      '${l.id} ${l.difficulty.name.padRight(8)} '
      '${l.board.rows}x${l.board.cols} arrows ${e.arrowCount} '
      'depth ${e.depth} score ${e.score.toStringAsFixed(1)}',
    );
  }
}
