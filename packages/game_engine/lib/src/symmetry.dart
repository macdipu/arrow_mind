import 'package:game_engine/src/board.dart';
import 'package:game_engine/src/cell.dart';

/// Rotations and reflections of boards, for duplicate detection.
extension BoardSymmetry on Board {
  /// Quarter turn clockwise; arrows turn with the board.
  Board rotated() {
    Cell turn(Cell c) => Cell(c.col, rows - 1 - c.row);
    return Board(
      rows: cols,
      cols: rows,
      arrows: [
        for (final a in arrows.values) a.transformed(turn, (d) => d.clockwise),
      ],
      walls: walls.map(turn),
    );
  }

  /// Mirror left to right.
  Board mirrored() {
    Cell flip(Cell c) => Cell(c.row, cols - 1 - c.col);
    return Board(
      rows: rows,
      cols: cols,
      arrows: [
        for (final a in arrows.values) a.transformed(flip, (d) => d.mirrored),
      ],
      walls: walls.map(flip),
    );
  }

  /// Same string for every board that is a rotation or reflection of this
  /// one, so two such levels count as duplicates. Ids are ignored.
  String get canonicalKey {
    String? best;
    for (final start in [this, mirrored()]) {
      var b = start;
      for (var i = 0; i < 4; i++) {
        final key = b._shapeKey;
        if (best == null || key.compareTo(best) < 0) best = key;
        b = b.rotated();
      }
    }
    return best!;
  }

  String get _shapeKey {
    final arrowKeys = [for (final a in arrows.values) a.encode()]..sort();
    final wallKeys = [for (final w in walls) w.encode()]..sort();
    return '${rows}x$cols|${wallKeys.join(';')}|${arrowKeys.join(';')}';
  }
}
