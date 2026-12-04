import 'package:game_engine/src/board.dart';
import 'package:game_engine/src/solver.dart';

/// Difficulty bands from the BRD (5.2), with the generator settings that
/// produce them (docs/GAME_DESIGN.md).
enum Difficulty {
  beginner(
    rows: [3, 4],
    cols: [3, 4],
    arrows: [3, 6],
    length: [1, 2],
    walls: [0, 0],
  ),
  easy(
    rows: [5, 5],
    cols: [5, 5],
    arrows: [5, 8],
    length: [1, 3],
    walls: [0, 1],
  ),
  medium(
    rows: [6, 6],
    cols: [6, 7],
    arrows: [8, 12],
    length: [2, 4],
    walls: [0, 2],
  ),
  hard(
    rows: [7, 8],
    cols: [7, 7],
    arrows: [11, 16],
    length: [2, 5],
    walls: [1, 3],
  ),
  expert(
    rows: [9, 10],
    cols: [8, 8],
    arrows: [15, 22],
    length: [2, 6],
    walls: [2, 4],
  );

  const Difficulty({
    required this.rows,
    required this.cols,
    required this.arrows,
    required this.length,
    required this.walls,
  });

  /// Inclusive `[min, max]` ranges.
  final List<int> rows;
  final List<int> cols;
  final List<int> arrows;

  /// Cells per arrow (ADR-0006).
  final List<int> length;
  final List<int> walls;

  static Difficulty fromName(String name) =>
      values.firstWhere((d) => d.name == name, orElse: () => medium);
}

/// Cheap difficulty signal from the solver's waves (ADR-0003).
class DifficultyEstimate {
  const DifficultyEstimate({
    required this.arrowCount,
    required this.depth,
    required this.initiallyFree,
  });

  factory DifficultyEstimate.of(Board board) {
    final r = Solver.solve(board);
    return DifficultyEstimate(
      arrowCount: board.arrows.length,
      depth: r.depth,
      initiallyFree: r.layers.isEmpty ? 0 : r.layers.first.length,
    );
  }

  final int arrowCount;

  /// Number of removal waves.
  final int depth;
  final int initiallyFree;

  /// Share of arrows that are traps at the start (not free).
  double get trapRatio => arrowCount == 0 ? 0 : 1 - initiallyFree / arrowCount;

  /// Higher is harder. Weights favour long dependency chains over raw size,
  /// because size mostly adds time while depth adds thinking.
  double get score => arrowCount * 0.5 + depth * 3 + trapRatio * 10;

  Map<String, Object?> toJson() => {
    'arrows': arrowCount,
    'depth': depth,
    'initiallyFree': initiallyFree,
    'score': double.parse(score.toStringAsFixed(2)),
  };
}
