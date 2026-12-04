import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Board.parse', () {
    test('reads arrows in reading order, walls and size', () {
      final b = Board.parse(const ['>.#', '.^v']);
      expect(b.rows, 2);
      expect(b.cols, 3);
      expect(
        b.arrows[0],
        const Arrow(id: 0, cell: Cell(0, 0), direction: Direction.right),
      );
      expect(b.arrows[1]!.direction, Direction.up);
      expect(b.arrows[2]!.cell, const Cell(1, 2));
      expect(b.walls, {const Cell(0, 2)});
    });

    test('round-trips through toGrid', () {
      const grid = ['>.#v', '^<..', '..#>'];
      expect(Board.parse(grid).toGrid(), grid);
    });

    test('rejects ragged rows, unknown symbols and empty grids', () {
      expect(() => Board.parse(const ['>.', '.']), throwsFormatException);
      expect(() => Board.parse(const ['>x']), throwsFormatException);
      expect(() => Board.parse(const []), throwsFormatException);
    });
  });

  group('Board invariants (GP-001, GP-002)', () {
    test('rejects arrows outside the board', () {
      expect(
        () => Board(
          rows: 2,
          cols: 2,
          arrows: const [
            Arrow(id: 0, cell: Cell(2, 0), direction: Direction.up),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('rejects two things in one cell', () {
      expect(
        () => Board(
          rows: 2,
          cols: 2,
          arrows: const [
            Arrow(id: 0, cell: Cell(0, 0), direction: Direction.up),
          ],
          walls: const [Cell(0, 0)],
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty dimensions', () {
      expect(() => Board(rows: 0, cols: 3), throwsArgumentError);
    });
  });

  group('escape paths (GP-003, GP-004, GP-005)', () {
    test('arrow at the edge facing out is free', () {
      final b = Board.parse(const ['^..']);
      expect(b.isFree(b.arrows[0]!), isTrue);
    });

    test('path runs only in the arrow direction', () {
      final b = Board.parse(const ['.>.', '...', '.^.']);
      final up = b.arrows[1]!;
      expect(b.pathFrom(up.cell, up.direction).toList(), [
        const Cell(1, 1),
        const Cell(0, 1),
      ]);
    });

    test('first arrow in the path is the blocker, even far away', () {
      final b = Board.parse(const ['>..v.']);
      expect(
        b.blockerOf(b.arrows[0]!),
        const Blocker(cell: Cell(0, 3), arrowId: 1),
      );
      expect(b.blockerOf(b.arrows[1]!), isNull);
    });

    test('walls block and are reported as walls', () {
      final b = Board.parse(const ['>#']);
      final blocker = b.blockerOf(b.arrows[0]!)!;
      expect(blocker.isWall, isTrue);
      expect(blocker.cell, const Cell(0, 1));
    });

    test('arrows beside the path do not block', () {
      final b = Board.parse(const ['.v', '>.']);
      expect(b.isFree(b.arrows[1]!), isTrue);
    });

    test('freeArrows lists removable arrows in id order', () {
      final b = Board.parse(const ['^.<', '.v.']);
      expect(b.freeArrows().map((a) => a.id), [0, 2]);
    });
  });

  test('withoutArrow and withArrow are inverse and immutable', () {
    final b = Board.parse(const ['>.<']);
    final removed = b.withoutArrow(0);
    expect(b.arrows, hasLength(2));
    expect(removed.arrows.keys, [1]);
    expect(removed.withArrow(b.arrows[0]!), b);
    expect(() => b.withoutArrow(9), throwsArgumentError);
  });

  test('arrowAt ignores walls and empty cells', () {
    final b = Board.parse(const ['>#.']);
    expect(b.arrowAt(const Cell(0, 0)), 0);
    expect(b.arrowAt(const Cell(0, 1)), isNull);
    expect(b.arrowAt(const Cell(0, 2)), isNull);
  });

  test('direction helpers', () {
    expect(Direction.up.opposite, Direction.down);
    expect(Direction.left.clockwise, Direction.up);
    expect(Direction.left.mirrored, Direction.right);
    expect(Direction.up.mirrored, Direction.up);
    expect(Direction.fromSymbol('x'), isNull);
  });
}
