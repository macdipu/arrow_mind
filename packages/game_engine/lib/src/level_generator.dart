import 'package:game_engine/src/arrow.dart';
import 'package:game_engine/src/board.dart';
import 'package:game_engine/src/cell.dart';
import 'package:game_engine/src/difficulty.dart';
import 'package:game_engine/src/direction.dart';
import 'package:game_engine/src/seeded_random.dart';

/// Shape of one generated board.
class GeneratorConfig {
  const GeneratorConfig({
    required this.rows,
    required this.cols,
    required this.arrows,
    this.walls = 0,
    this.blockBias = 0.75,
  });

  /// Random size inside [band]'s ranges.
  factory GeneratorConfig.forBand(Difficulty band, SeededRandom rng) {
    int inRange(List<int> r) => r[0] + rng.nextInt(r[1] - r[0] + 1);
    return GeneratorConfig(
      rows: inRange(band.rows),
      cols: inRange(band.cols),
      arrows: inRange(band.arrows),
      walls: inRange(band.walls),
    );
  }

  final int rows;
  final int cols;
  final int arrows;
  final int walls;

  /// Chance (0..1) of choosing a placement that blocks the most existing
  /// arrows instead of a random one. Higher gives deeper puzzles.
  final double blockBias;
}

/// Builds solvable boards by placing arrows in reverse removal order: each
/// new arrow must have a clear path among those already placed, so the
/// last one placed can always leave first (ADR-0003).
class LevelGenerator {
  LevelGenerator(int seed) : _rng = SeededRandom(seed);

  final SeededRandom _rng;

  /// May place fewer arrows than asked if the board runs out of room.
  /// Arrow ids follow reading order, matching [Board.parse].
  Board generate(GeneratorConfig config) {
    var board = Board(rows: config.rows, cols: config.cols);
    final cells = [
      for (var r = 0; r < config.rows; r++)
        for (var c = 0; c < config.cols; c++) Cell(r, c),
    ];

    _rng.shuffle(cells);
    final walls = cells.take(config.walls).toList();
    board = Board(rows: config.rows, cols: config.cols, walls: walls);

    for (var i = 0; i < config.arrows; i++) {
      final candidates = <(Arrow, int)>[];
      var bestScore = 0;
      for (final cell in cells) {
        if (board.isOccupied(cell)) continue;
        for (final d in Direction.values) {
          final arrow = Arrow(id: i, cell: cell, direction: d);
          if (!board.isFree(arrow)) continue;
          final score = _blockedBy(board, cell);
          candidates.add((arrow, score));
          if (score > bestScore) bestScore = score;
        }
      }
      if (candidates.isEmpty) break;

      final pool = _rng.nextDouble() < config.blockBias && bestScore > 0
          ? candidates.where((c) => c.$2 == bestScore).toList()
          : candidates;
      board = board.withArrow(_rng.pick(pool).$1);
    }
    return Board.parse(board.toGrid());
  }

  /// How many placed arrows would have [cell] in their path.
  static int _blockedBy(Board board, Cell cell) {
    var n = 0;
    for (final a in board.arrows.values) {
      final dr = cell.row - a.cell.row;
      final dc = cell.col - a.cell.col;
      final ahead = switch (a.direction) {
        Direction.up => dc == 0 && dr < 0,
        Direction.down => dc == 0 && dr > 0,
        Direction.left => dr == 0 && dc < 0,
        Direction.right => dr == 0 && dc > 0,
      };
      if (ahead) n++;
    }
    return n;
  }
}
