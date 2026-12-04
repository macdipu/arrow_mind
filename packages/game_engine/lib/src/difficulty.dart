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
    arrows: [4, 6],
    length: [2, 4],
    walls: [0, 0],
    fill: 0.8,
  ),
  medium(
    rows: [6, 7],
    cols: [6, 6],
    arrows: [6, 9],
    length: [2, 6],
    walls: [0, 1],
    fill: 0.9,
  ),
  hard(
    rows: [8, 8],
    cols: [7, 8],
    arrows: [8, 12],
    length: [3, 8],
    walls: [0, 2],
    fill: 0.95,
  ),
  expert(
    rows: [10, 10],
    cols: [8, 8],
    arrows: [10, 14],
    length: [3, 10],
    walls: [0, 2],
    fill: 1,
  );

  const Difficulty({
    required this.rows,
    required this.cols,
    required this.arrows,
    required this.length,
    required this.walls,
    this.fill = 0,
  });

  /// Inclusive `[min, max]` ranges.
  final List<int> rows;
  final List<int> cols;
  final List<int> arrows;

  /// Cells per arrow (ADR-0006).
  final List<int> length;
  final List<int> walls;

  /// Share of open cells the generator tries to cover with arrows.
  final double fill;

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
