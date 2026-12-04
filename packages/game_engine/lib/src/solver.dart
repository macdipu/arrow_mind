import 'package:equatable/equatable.dart';
import 'package:game_engine/src/arrow.dart';
import 'package:game_engine/src/board.dart';

/// Result of [Solver.solve].
class SolveResult extends Equatable {
  const SolveResult({
    required this.sequence,
    required this.layers,
    required this.stuck,
  });

  /// A valid removal order (complete when [solvable]).
  final List<Arrow> sequence;

  /// Waves of removal: layers[0] are the arrows free at the start, and so on.
  final List<List<Arrow>> layers;

  /// Arrows that can never leave (blocking cycle or facing a wall).
  final List<Arrow> stuck;

  bool get solvable => stuck.isEmpty;

  int get depth => layers.length;

  @override
  List<Object?> get props => [sequence, layers, stuck];
}

/// Solves boards. Removing an arrow never adds a blocker, so removing
/// every free arrow in waves is complete: if waves stall, no order works
/// (ADR-0003).
abstract final class Solver {
  static SolveResult solve(Board board) {
    var current = board;
    final layers = <List<Arrow>>[];
    while (!current.isEmpty) {
      final free = current.freeArrows();
      if (free.isEmpty) break;
      layers.add(free);
      for (final a in free) {
        current = current.withoutArrow(a.id);
      }
    }
    final stuck = current.arrows.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return SolveResult(
      sequence: [for (final l in layers) ...l],
      layers: layers,
      stuck: stuck,
    );
  }

  static bool isSolvable(Board board) => solve(board).solvable;

  /// The free arrow whose removal frees the most others; ties go to the
  /// lowest id so hints are stable.
  static Arrow? bestHint(Board board) {
    final free = board.freeArrows();
    if (free.isEmpty) return null;
    final freeNow = free.length;
    Arrow? best;
    var bestGain = -1;
    for (final a in free) {
      final gain = board.withoutArrow(a.id).freeArrows().length - (freeNow - 1);
      if (gain > bestGain) {
        best = a;
        bestGain = gain;
      }
    }
    return best;
  }
}
