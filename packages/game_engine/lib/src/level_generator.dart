import 'package:game_engine/src/arrow.dart';
import 'package:game_engine/src/board.dart';
import 'package:game_engine/src/cell.dart';
import 'package:game_engine/src/difficulty.dart';
import 'package:game_engine/src/direction.dart';
import 'package:game_engine/src/seeded_random.dart';
import 'package:game_engine/src/solver.dart';

/// Shape of one generated board.
class GeneratorConfig {
  const GeneratorConfig({
    required this.rows,
    required this.cols,
    required this.arrows,
    this.minLength = 1,
    this.maxLength = 1,
    this.walls = 0,
    this.blockBias = 0.75,
    this.fill = 0,
  });

  /// Random size inside [band]'s ranges.
  factory GeneratorConfig.forBand(Difficulty band, SeededRandom rng) {
    int inRange(List<int> r) => r[0] + rng.nextInt(r[1] - r[0] + 1);
    return GeneratorConfig(
      rows: inRange(band.rows),
      cols: inRange(band.cols),
      arrows: inRange(band.arrows),
      minLength: band.length[0],
      maxLength: band.length[1],
      walls: inRange(band.walls),
      fill: band.fill,
    );
  }

  final int rows;
  final int cols;
  final int arrows;

  /// Cells per arrow, inclusive. Arrows end shorter only when the board
  /// has no room left.
  final int minLength;
  final int maxLength;
  final int walls;

  /// Chance (0..1) of choosing a placement that blocks the most existing
  /// arrows instead of a random one. Higher gives deeper puzzles.
  final double blockBias;

  /// Share of open cells to cover (0..1). After the [arrows] are placed,
  /// tails grow and new arrows seed into empty cells until this is met or
  /// nothing more fits. Dense boards read as one tangled picture.
  final double fill;
}

/// Builds solvable boards by placing arrows in reverse removal order: each
/// new arrow's head must have a clear way out among those already placed,
/// so the last one placed can always leave first (ADR-0003, ADR-0006).
class LevelGenerator {
  LevelGenerator(int seed) : _rng = SeededRandom(seed);

  final SeededRandom _rng;

  /// May place fewer arrows than asked if the board runs out of room.
  /// Arrow ids follow reading order of the heads.
  Board generate(GeneratorConfig config) {
    final cells = [
      for (var r = 0; r < config.rows; r++)
        for (var c = 0; c < config.cols; c++) Cell(r, c),
    ];
    _rng.shuffle(cells);
    var board = Board(
      rows: config.rows,
      cols: config.cols,
      walls: cells.take(config.walls),
    );

    for (var i = 0; i < config.arrows; i++) {
      final arrow =
          _place(board, cells, i, config, config.minLength) ??
          _place(board, cells, i, config, 1);
      if (arrow == null) break;
      board = board.withArrow(arrow);
    }
    if (config.fill > 0) board = _fill(board, cells, config);
    return board.renumbered();
  }

  /// Covers empty cells until [GeneratorConfig.fill] is met: first by
  /// growing a neighbour's tail into the cell, else by seeding a new arrow
  /// there. Each change is kept only if the board stays solvable, which
  /// also keeps the solver's greedy order valid (ADR-0006).
  Board _fill(Board board, List<Cell> cells, GeneratorConfig config) {
    final open = cells.length - config.walls;
    final target = (open * config.fill).ceil();
    var covered = board.arrows.values.fold(0, (n, a) => n + a.length);
    var nextId = board.arrows.keys.fold(0, (m, id) => id >= m ? id + 1 : m);
    var progress = true;
    while (covered < target && progress) {
      progress = false;
      for (final e in cells) {
        if (covered >= target) break;
        if (board.isOccupied(e) || board.walls.contains(e)) continue;
        final grown = _growInto(board, e, config.maxLength);
        if (grown != null) {
          board = grown;
          covered++;
          progress = true;
          continue;
        }
        final seeded = _seed(board, e, nextId, config);
        if (seeded != null) {
          covered += seeded.arrows[nextId]!.length;
          board = seeded;
          nextId++;
          progress = true;
        }
      }
    }
    return board;
  }

  /// Extends the arrow whose tail end touches [e] so it also covers [e].
  Board? _growInto(Board board, Cell e, int maxLength) {
    final dirs = Direction.values.toList();
    _rng.shuffle(dirs);
    for (final d in dirs) {
      final id = board.arrowAt(e.step(d));
      if (id == null) continue;
      final a = board.arrows[id]!;
      if (a.cells.first != e.step(d) || a.length >= maxLength) continue;
      if (a.isAhead(e)) continue;
      // A one-cell arrow can only grow straight behind its head.
      if (a.length == 1 && e != a.cell.step(a.direction.opposite)) continue;
      final next = board
          .withoutArrow(id)
          .withArrow(
            Arrow(
              id: id,
              cell: a.cell,
              direction: a.direction,
              tail: [e, ...a.tail],
            ),
          );
      if (Solver.isSolvable(next)) return next;
    }
    return null;
  }

  /// A new arrow with its head on [e], in any direction that keeps the
  /// board solvable.
  Board? _seed(Board board, Cell e, int id, GeneratorConfig config) {
    final dirs = Direction.values.toList();
    _rng.shuffle(dirs);
    for (final d in dirs) {
      final want =
          config.minLength +
          _rng.nextInt(config.maxLength - config.minLength + 1);
      final arrow = _grow(board, id, e, d, want);
      if (arrow == null) continue;
      final next = board.withArrow(arrow);
      if (Solver.isSolvable(next)) return next;
    }
    return null;
  }

  /// Picks one placement for arrow [id], or null when nothing fits with
  /// at least [minLength] cells.
  Arrow? _place(
    Board board,
    List<Cell> cells,
    int id,
    GeneratorConfig config,
    int minLength,
  ) {
    final candidates = <(Arrow, int)>[];
    var bestScore = 0;
    for (final head in cells) {
      if (board.isOccupied(head)) continue;
      for (final d in Direction.values) {
        if (!board.isFree(Arrow(id: id, cell: head, direction: d))) continue;
        final want =
            config.minLength +
            _rng.nextInt(config.maxLength - config.minLength + 1);
        final arrow = _grow(board, id, head, d, want);
        if (arrow == null || arrow.length < minLength) continue;
        final score = _blockedBy(board, arrow);
        candidates.add((arrow, score));
        if (score > bestScore) bestScore = score;
      }
    }
    if (candidates.isEmpty) return null;
    final pool = _rng.nextDouble() < config.blockBias && bestScore > 0
        ? candidates.where((c) => c.$2 == bestScore).toList()
        : candidates;
    return _rng.pick(pool).$1;
  }

  /// Grows a body backward from [head] by a random walk over free cells,
  /// up to [want] cells in all. The first step is straight behind the head
  /// so the arrowhead points the way the arrow moves.
  Arrow? _grow(Board board, int id, Cell head, Direction d, int want) {
    final path = [head];
    final used = {head};
    final probe = Arrow(id: id, cell: head, direction: d);
    bool open(Cell c) =>
        board.contains(c) &&
        !board.isOccupied(c) &&
        !used.contains(c) &&
        !probe.isAhead(c);

    var from = head;
    var heading = d.opposite;
    while (path.length < want) {
      final Cell next;
      if (path.length == 1) {
        next = head.step(heading);
        if (!open(next)) break;
      } else {
        // Prefer going straight a little, so bodies read as shapes rather
        // than noise.
        final options = [
          for (final step in Direction.values)
            if (step != heading.opposite && open(from.step(step))) step,
        ];
        if (options.isEmpty) break;
        final straight = options.contains(heading) && _rng.nextDouble() < 0.4;
        heading = straight ? heading : _rng.pick(options);
        next = from.step(heading);
      }
      path.add(next);
      used.add(next);
      from = next;
    }
    return Arrow.path(id, path.reversed.toList(), direction: d);
  }

  /// How many placed arrows have any cell of [arrow] in their way out.
  static int _blockedBy(Board board, Arrow arrow) {
    final body = arrow.cells;
    var n = 0;
    for (final a in board.arrows.values) {
      if (body.any(a.isAhead)) n++;
    }
    return n;
  }
}
