import 'package:game_engine/src/arrow.dart';
import 'package:game_engine/src/board.dart';
import 'package:game_engine/src/cell.dart';

/// Rotations and reflections of boards, for duplicate detection.
extension BoardSymmetry on Board {
  /// Quarter turn clockwise; arrows turn with the board.
  Board rotated() => Board(
    rows: cols,
    cols: rows,
    arrows: [
      for (final a in arrows.values)
        Arrow(
          id: a.id,
          cell: Cell(a.cell.col, rows - 1 - a.cell.row),
          direction: a.direction.clockwise,
        ),
    ],
    walls: [for (final w in walls) Cell(w.col, rows - 1 - w.row)],
  );

  /// Mirror left to right.
  Board mirrored() => Board(
    rows: rows,
    cols: cols,
    arrows: [
      for (final a in arrows.values)
        Arrow(
          id: a.id,
          cell: Cell(a.cell.row, cols - 1 - a.cell.col),
          direction: a.direction.mirrored,
        ),
    ],
    walls: [for (final w in walls) Cell(w.row, cols - 1 - w.col)],
  );

  /// Same string for every board that is a rotation or reflection of this
  /// one, so two such levels count as duplicates.
  String get canonicalKey {
    String? best;
    for (final start in [this, mirrored()]) {
      var b = start;
      for (var i = 0; i < 4; i++) {
        final key = '${b.rows}x${b.cols}:${b.toGrid().join('/')}';
        if (best == null || key.compareTo(best) < 0) best = key;
        b = b.rotated();
      }
    }
    return best!;
  }
}
