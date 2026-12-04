/// The four ways an arrow can point. Row grows downward, column rightward.
enum Direction {
  up(-1, 0, '^'),
  right(0, 1, '>'),
  down(1, 0, 'v'),
  left(0, -1, '<');

  const Direction(this.dRow, this.dCol, this.symbol);

  final int dRow;
  final int dCol;

  /// Character used in the ASCII level format.
  final String symbol;

  Direction get opposite => values[(index + 2) % 4];

  /// Quarter turn clockwise.
  Direction get clockwise => values[(index + 1) % 4];

  /// Mirror across the vertical axis (left and right swap).
  Direction get mirrored => switch (this) {
    left => right,
    right => left,
    _ => this,
  };

  static Direction? fromSymbol(String symbol) {
    for (final d in values) {
      if (d.symbol == symbol) return d;
    }
    return null;
  }
}
