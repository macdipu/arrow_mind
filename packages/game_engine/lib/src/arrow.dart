import 'package:equatable/equatable.dart';
import 'package:game_engine/src/cell.dart';
import 'package:game_engine/src/direction.dart';

/// One arrow on the board: a path of cells from its tail to its head
/// (ADR-0006). Only the head's way out matters for blocking, because the
/// body slides along the cells the head has already cleared.
///
/// Ids are stable for the life of a level so the renderer can match
/// components to arrows across states.
class Arrow extends Equatable {
  /// [tail] lists the body cells from the tail end up to the cell just
  /// behind [cell], the head. Empty for a one-cell arrow. Use [Arrow.path]
  /// to build a checked multi-cell arrow.
  const Arrow({
    required this.id,
    required this.cell,
    required this.direction,
    this.tail = const [],
  });

  /// Builds an arrow from [cells] (tail first, head last). With two or more
  /// cells the direction is the last step's; a one-cell arrow needs
  /// [direction]. Throws [ArgumentError] for a broken or self-blocking path.
  factory Arrow.path(int id, List<Cell> cells, {Direction? direction}) {
    final (arrow, problem) = _build(id, cells, direction);
    if (problem != null) throw ArgumentError(problem);
    return arrow!;
  }

  /// Reads [encode]'s format: `"r,c r,c ... d"`, tail first, then the
  /// direction symbol.
  factory Arrow.decode(int id, String source) {
    final parts = source.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) throw FormatException('bad arrow "$source"');
    final dir = Direction.fromSymbol(parts.last);
    if (dir == null) throw FormatException('bad direction in "$source"');
    final cells = [
      for (final p in parts.sublist(0, parts.length - 1)) Cell.decode(p),
    ];
    final (arrow, problem) = _build(id, cells, dir);
    if (problem != null) throw FormatException(problem);
    return arrow!;
  }

  /// The arrow, or the reason [cells] cannot form one.
  static (Arrow?, String?) _build(
    int id,
    List<Cell> cells,
    Direction? direction,
  ) {
    if (cells.isEmpty) return (null, 'arrow $id has no cells');
    final head = cells.last;
    var dir = direction;
    if (cells.length > 1) {
      final last = _stepBetween(cells[cells.length - 2], head);
      if (last == null) return (null, 'arrow $id: last step is not one cell');
      if (dir != null && dir != last) {
        return (null, 'arrow $id: head must point the way it moves');
      }
      dir = last;
    }
    if (dir == null) {
      return (null, 'arrow $id: one-cell arrows need a direction');
    }
    final seen = <Cell>{};
    for (var i = 0; i < cells.length; i++) {
      if (!seen.add(cells[i])) {
        return (null, 'arrow $id crosses itself at ${cells[i]}');
      }
      if (i > 0 && _stepBetween(cells[i - 1], cells[i]) == null) {
        return (null, 'arrow $id: gap between ${cells[i - 1]} and ${cells[i]}');
      }
    }
    final arrow = Arrow(
      id: id,
      cell: head,
      direction: dir,
      tail: List.unmodifiable(cells.sublist(0, cells.length - 1)),
    );
    if (arrow.tail.any(arrow.isAhead)) {
      return (null, 'arrow $id: its own body is in its way');
    }
    return (arrow, null);
  }

  final int id;

  /// The head: the cell the arrow leaves from.
  final Cell cell;
  final Direction direction;

  /// Body cells, tail end first, ending next to the head.
  final List<Cell> tail;

  /// Every cell, tail end first, head last.
  List<Cell> get cells => [...tail, cell];

  int get length => tail.length + 1;

  /// True when [c] lies on the head's way out (not counting the head).
  bool isAhead(Cell c) => switch (direction) {
    Direction.up => c.col == cell.col && c.row < cell.row,
    Direction.down => c.col == cell.col && c.row > cell.row,
    Direction.left => c.row == cell.row && c.col < cell.col,
    Direction.right => c.row == cell.row && c.col > cell.col,
  };

  /// Same shape moved by [cellMap] with directions turned by [dirMap]:
  /// used for rotations and reflections.
  Arrow transformed(
    Cell Function(Cell) cellMap,
    Direction Function(Direction) dirMap,
  ) => Arrow(
    id: id,
    cell: cellMap(cell),
    direction: dirMap(direction),
    tail: List.unmodifiable(tail.map(cellMap)),
  );

  Arrow withId(int newId) =>
      Arrow(id: newId, cell: cell, direction: direction, tail: tail);

  String encode() =>
      [for (final c in cells) c.encode(), direction.symbol].join(' ');

  static Direction? _stepBetween(Cell a, Cell b) {
    for (final d in Direction.values) {
      if (a.step(d) == b) return d;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, cell, direction, tail];

  @override
  String toString() =>
      'Arrow#$id${direction.symbol}$cell'
      '${tail.isEmpty ? '' : '+${tail.length}'}';
}
