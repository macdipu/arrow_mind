// Builds the level packs in assets/levels and their manifest, packs.json.
// Pack 1 starts with handcrafted tutorials from tool/levels/handcrafted.json;
// every pack then gets generated levels per difficulty band.
// Deterministic: same code, same output. Run after changing an input:
//   bash scripts/dart.sh run tool/level_gen/level_gen.dart [--force]
//
// Level ids are save keys (stars, saves, stats). A shipped pack must never
// change, so the tool refuses to overwrite a pack file with different
// content. Add a new pack instead; --force is only for unreleased packs.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:game_engine/game_engine.dart';

/// One pack to build. [seed] ranges must not overlap between packs.
class PackSpec {
  const PackSpec({
    required this.id,
    required this.name,
    required this.version,
    required this.prefix,
    required this.seed,
    required this.plan,
    this.handcrafted,
    this.unlockAfter,
  });

  final String id;
  final String name;
  final int version;

  /// Level id prefix, e.g. `p1` gives `p1-001`.
  final String prefix;
  final int seed;

  /// Generated levels per band, in play order.
  final Map<Difficulty, int> plan;
  final String? handcrafted;

  /// Level id that must be cleared before this pack opens.
  final String? unlockAfter;
}

const packs = [
  PackSpec(
    id: 'pack_01',
    name: 'First Steps',
    version: 2,
    prefix: 'p1',
    seed: 1000,
    handcrafted: 'tool/levels/handcrafted.json',
    plan: {
      Difficulty.easy: 13,
      Difficulty.medium: 20,
      Difficulty.hard: 20,
      Difficulty.expert: 20,
    },
  ),
  PackSpec(
    id: 'pack_02',
    name: 'Deep Knots',
    version: 1,
    prefix: 'p2',
    seed: 50000,
    unlockAfter: 'p1-040',
    plan: {Difficulty.medium: 10, Difficulty.hard: 25, Difficulty.expert: 25},
  ),
  PackSpec(
    id: 'pack_03',
    name: 'Twisted Paths',
    version: 1,
    prefix: 'p3',
    seed: 100000,
    unlockAfter: 'p2-030',
    plan: {Difficulty.medium: 20, Difficulty.hard: 40, Difficulty.expert: 40},
  ),
  PackSpec(
    id: 'pack_04',
    name: 'Master Maze',
    version: 1,
    prefix: 'p4',
    seed: 150000,
    unlockAfter: 'p3-050',
    plan: {Difficulty.hard: 30, Difficulty.expert: 70},
  ),
];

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

void main(List<String> args) {
  final force = args.contains('--force');
  // Boards stay unique across every pack, not only within one.
  final seen = <String>{};
  final manifest = <Map<String, Object?>>[];
  for (final spec in packs) {
    final pack = _build(spec, seen);
    final problems = pack.validate();
    if (problems.isNotEmpty) {
      stderr.writeln('${spec.id}:\n${problems.join('\n')}');
      exitCode = 1;
      return;
    }
    final file = File('assets/levels/${spec.id}.json');
    final text = '${pack.encode()}\n';
    if (file.existsSync() &&
        file.readAsStringSync().replaceAll('\r\n', '\n') != text &&
        !force) {
      stderr.writeln(
        '${spec.id} would change, but its level ids are save keys. '
        'Add a new pack instead, or pass --force if it never shipped.',
      );
      exitCode = 1;
      return;
    }
    file.writeAsStringSync(text);
    manifest.add({
      'file': '${spec.id}.json',
      if (spec.unlockAfter != null) 'unlockAfter': spec.unlockAfter,
    });
    print('${spec.id}: ${pack.levels.length} levels');
    for (final l in pack.levels) {
      final e = DifficultyEstimate.of(l.board);
      print(
        '  ${l.id} ${l.difficulty.name.padRight(8)} '
        '${l.board.rows}x${l.board.cols} arrows ${e.arrowCount} '
        'depth ${e.depth} score ${e.score.toStringAsFixed(1)}',
      );
    }
  }
  File('assets/levels/packs.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
}

LevelPack _build(PackSpec spec, Set<String> seen) {
  final levels = <Level>[];
  if (spec.handcrafted case final path?) {
    final hand = (jsonDecode(File(path).readAsStringSync()) as List)
        .cast<Map<String, Object?>>();
    for (var i = 0; i < hand.length; i++) {
      levels.add(Level.fromJson(hand[i], number: i + 1));
    }
    seen.addAll(levels.map((l) => l.board.canonicalKey));
  }

  var seed = spec.seed;
  for (final MapEntry(key: band, value: count) in spec.plan.entries) {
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
          id: '${spec.prefix}-${number.toString().padLeft(3, '0')}',
          number: number,
          difficulty: band,
          board: candidates[i * _oversample + _oversample ~/ 2],
        ),
      );
    }
  }
  return LevelPack(
    id: spec.id,
    name: spec.name,
    version: spec.version,
    levels: levels,
  );
}
