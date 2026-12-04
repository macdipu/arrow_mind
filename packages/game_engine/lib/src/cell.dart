import 'package:equatable/equatable.dart';
import 'package:game_engine/src/direction.dart';

/// A board coordinate. Row 0 is the top row, column 0 the left column.
class Cell extends Equatable implements Comparable<Cell> {
  const Cell(this.row, this.col);

  /// Reads `"row,col"`.
  factory Cell.decode(String source) {
    final parts = source.split(',');
    final r = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final c = parts.length == 2 ? int.tryParse(parts[1]) : null;
    if (r == null || c == null) throw FormatException('bad cell "$source"');
    return Cell(r, c);
  }

  final int row;
  final int col;

  Cell step(Direction d) => Cell(row + d.dRow, col + d.dCol);

  String encode() => '$row,$col';

  @override
  int compareTo(Cell other) =>
      row != other.row ? row - other.row : col - other.col;

  @override
  List<Object?> get props => [row, col];

  @override
  String toString() => '($row,$col)';
}
