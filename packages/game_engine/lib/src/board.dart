import 'package:equatable/equatable.dart';
import 'package:game_engine/src/arrow.dart';
import 'package:game_engine/src/cell.dart';
import 'package:game_engine/src/direction.dart';

/// What stops an arrow: the first occupied cell on its way to the edge.
class Blocker extends Equatable {
  const Blocker({required this.cell, this.arrowId});

  final Cell cell;

  /// Null when the blocker is a wall.
  final int? arrowId;

  bool get isWall => arrowId == null;

  @override
  List<Object?> get props => [cell, arrowId];
}

/// Immutable puzzle board: arrows (one cell each) and walls.
class Board extends Equatable {
  Board({
    required this.rows,
    required this.cols,
    Iterable<Arrow> arrows = const [],
    Iterable<Cell> walls = const [],
  }) : arrows = Map.unmodifiable({for (final a in arrows) a.id: a}),
       walls = Set.unmodifiable(walls),
       _occupant = {} {
    if (rows <= 0 || cols <= 0) {
      throw ArgumentError('board must be at least 1x1, got ${rows}x$cols');
    }
    for (final w in this.walls) {
      _place(w, _wallMarker);
    }
    for (final a in this.arrows.values) {
      _place(a.cell, a.id);
    }
  }

  /// Parses the ASCII format: `>` `<` `^` `v` arrows, `#` wall, `.` empty.
  /// Arrow ids follow reading order starting at 0.
  factory Board.parse(List<String> grid) {
    if (grid.isEmpty) throw const FormatException('empty grid');
    final cols = grid.first.length;
    final arrows = <Arrow>[];
    final walls = <Cell>[];
    for (var r = 0; r < grid.length; r++) {
      final line = grid[r];
      if (line.length != cols) {
        throw FormatException('row $r has ${line.length} cells, want $cols');
      }
      for (var c = 0; c < cols; c++) {
        final ch = line[c];
        final dir = Direction.fromSymbol(ch);
        if (dir != null) {
          arrows.add(
            Arrow(id: arrows.length, cell: Cell(r, c), direction: dir),
          );
        } else if (ch == '#') {
          walls.add(Cell(r, c));
        } else if (ch != '.') {
          throw FormatException('unknown cell "$ch" at ($r,$c)');
        }
      }
    }
    return Board(rows: grid.length, cols: cols, arrows: arrows, walls: walls);
  }

  static const _wallMarker = -1;

  final int rows;
  final int cols;
  final Map<int, Arrow> arrows;
  final Set<Cell> walls;
  final Map<Cell, int> _occupant;

  void _place(Cell cell, int marker) {
    if (!contains(cell)) throw ArgumentError('$cell is outside the board');
    if (_occupant.containsKey(cell)) {
      throw ArgumentError('$cell is occupied twice');
    }
    _occupant[cell] = marker;
  }

  bool get isEmpty => arrows.isEmpty;

  bool contains(Cell cell) =>
      cell.row >= 0 && cell.row < rows && cell.col >= 0 && cell.col < cols;

  bool isOccupied(Cell cell) => _occupant.containsKey(cell);

  /// Arrow id at [cell], or null for empty cells and walls.
  int? arrowAt(Cell cell) {
    final id = _occupant[cell];
    return id == null || id == _wallMarker ? null : id;
  }

  /// Cells from the one next to [from] up to the edge, in [direction].
  Iterable<Cell> pathFrom(Cell from, Direction direction) sync* {
    var c = from.step(direction);
    while (contains(c)) {
      yield c;
      c = c.step(direction);
    }
  }

  /// First thing in the way of [arrow], or null if its path is clear.
  Blocker? blockerOf(Arrow arrow) {
    for (final c in pathFrom(arrow.cell, arrow.direction)) {
      final id = _occupant[c];
      if (id != null) {
        return Blocker(cell: c, arrowId: id == _wallMarker ? null : id);
      }
    }
    return null;
  }

  bool isFree(Arrow arrow) => blockerOf(arrow) == null;

  /// Arrows that can leave right now, in id order.
  List<Arrow> freeArrows() => [
    for (final a in _sortedArrows)
      if (isFree(a)) a,
  ];

  Iterable<Arrow> get _sortedArrows {
    final ids = arrows.keys.toList()..sort();
    return ids.map((id) => arrows[id]!);
  }

  Board withoutArrow(int id) {
    if (!arrows.containsKey(id)) throw ArgumentError('no arrow $id');
    return Board(
      rows: rows,
      cols: cols,
      arrows: arrows.values.where((a) => a.id != id),
      walls: walls,
    );
  }

  Board withArrow(Arrow arrow) => Board(
    rows: rows,
    cols: cols,
    arrows: [...arrows.values, arrow],
    walls: walls,
  );

  /// Inverse of [Board.parse].
  List<String> toGrid() => [
    for (var r = 0; r < rows; r++)
      [for (var c = 0; c < cols; c++) _symbolAt(Cell(r, c))].join(),
  ];

  String _symbolAt(Cell cell) {
    final id = _occupant[cell];
    if (id == null) return '.';
    if (id == _wallMarker) return '#';
    return arrows[id]!.direction.symbol;
  }

  @override
  List<Object?> get props => [rows, cols, arrows, walls];

  @override
  String toString() => toGrid().join('\n');
}
