import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

Arrow _a(int id, String path) => Arrow.decode(id, path);

void main() {
  group('Arrow.path', () {
    test('takes its direction from the last step', () {
      final a = Arrow.path(0, const [Cell(2, 0), Cell(2, 1), Cell(1, 1)]);
      expect(a.direction, Direction.up);
      expect(a.cell, const Cell(1, 1));
      expect(a.tail, const [Cell(2, 0), Cell(2, 1)]);
      expect(a.length, 3);
      expect(a.cells.last, a.cell);
    });

    test('one-cell arrows need a direction', () {
      expect(() => Arrow.path(0, const [Cell(0, 0)]), throwsArgumentError);
      expect(
        Arrow.path(0, const [Cell(0, 0)], direction: Direction.left).direction,
        Direction.left,
      );
    });

    test('rejects gaps, crossings, a turned head and self-blocking', () {
      expect(
        () => Arrow.path(0, const [Cell(0, 0), Cell(0, 2)]),
        throwsArgumentError,
      );
      expect(
        () => Arrow.path(0, const [Cell(0, 0), Cell(0, 1), Cell(0, 0)]),
        throwsArgumentError,
      );
      expect(
        () => Arrow.path(0, const [
          Cell(0, 0),
          Cell(0, 1),
        ], direction: Direction.up),
        throwsArgumentError,
      );
      // Hook shape whose head points back at its own tail.
      expect(
        () => Arrow.path(0, const [
          Cell(0, 0),
          Cell(1, 0),
          Cell(1, 1),
          Cell(1, 2),
          Cell(0, 2),
          Cell(0, 1),
        ]),
        throwsArgumentError,
      );
    });

    test('encode and decode round trip', () {
      final a = _a(3, '3,0 3,1 2,1 2,2 >');
      expect(a.encode(), '3,0 3,1 2,1 2,2 >');
      expect(Arrow.decode(3, a.encode()), a);
      expect(() => Arrow.decode(0, '0,0'), throwsFormatException);
      expect(() => Arrow.decode(0, '0,0 0,2 >'), throwsFormatException);
      expect(() => Arrow.decode(0, '0;0 >'), throwsFormatException);
    });
  });

  group('Board with long arrows', () {
    // 4x4: arrow 0 runs along row 3, then turns up column 3; its way out
    // is (1,3), (0,3). Arrow 1 points down column 1 into arrow 0's body
    // at (3,1).
    Board board() => Board(
      rows: 4,
      cols: 4,
      arrows: [_a(0, '3,0 3,1 3,2 3,3 2,3 ^'), _a(1, '0,1 1,1 v')],
    );

    test('every cell of an arrow is occupied and tappable', () {
      final b = board();
      for (final c in b.arrows[0]!.cells) {
        expect(b.arrowAt(c), 0);
      }
      expect(b.arrowAt(const Cell(0, 1)), 1);
      expect(b.arrowAt(const Cell(0, 0)), isNull);
    });

    test('a body blocks other arrows; only the head path matters', () {
      final b = board();
      expect(
        b.blockerOf(b.arrows[1]!),
        const Blocker(cell: Cell(3, 1), arrowId: 0),
      );
      expect(b.isFree(b.arrows[0]!), isTrue);
      expect(Solver.solve(b).sequence.map((a) => a.id), [0, 1]);
    });

    test('rejects arrows that overlap or leave the board', () {
      expect(
        () => Board(
          rows: 3,
          cols: 3,
          arrows: [_a(0, '0,0 0,1 >'), _a(1, '1,1 0,1 ^')],
        ),
        throwsArgumentError,
      );
      expect(
        () => Board(rows: 2, cols: 2, arrows: [_a(0, '1,1 1,2 >')]),
        throwsArgumentError,
      );
    });

    test('json round trip keeps paths, walls and size', () {
      final b = Board(
        rows: 4,
        cols: 5,
        arrows: board().arrows.values,
        walls: const [Cell(0, 4)],
      );
      final json = b.toJson();
      expect(json.containsKey('grid'), isFalse);
      expect(Board.fromJson(json), b);
    });

    test('one-cell boards still serialise as the readable grid', () {
      final b = Board.parse(const ['>.v', '#..']);
      expect(b.toJson(), {
        'grid': ['>.v', '#..'],
      });
      expect(Board.fromJson(b.toJson()), b);
    });

    test('rotations and reflections share a canonical key', () {
      final b = board();
      expect(b.rotated().canonicalKey, b.canonicalKey);
      expect(b.mirrored().canonicalKey, b.canonicalKey);
      expect(b.rotated().rotated().mirrored().canonicalKey, b.canonicalKey);
      final other = Board(
        rows: 4,
        cols: 4,
        arrows: [_a(0, '3,0 3,1 3,2 3,3 2,3 ^'), _a(1, '0,0 1,0 v')],
      );
      expect(other.canonicalKey, isNot(b.canonicalKey));
    });

    test('renumbered orders ids by head position', () {
      final b = Board(
        rows: 3,
        cols: 3,
        arrows: [_a(0, '2,0 2,1 2,2 >'), _a(1, '1,0 0,0 ^')],
      ).renumbered();
      expect(b.arrows[0]!.cell, const Cell(0, 0));
      expect(b.arrows[1]!.cell, const Cell(2, 2));
    });

    test('a session removes the whole arrow and undo restores it', () {
      final s0 = PuzzleSession.start(board());
      final (s1, r) = s0.tap(0);
      expect(r, isA<ArrowRemoved>());
      for (final c in board().arrows[0]!.cells) {
        expect(s1.board.isOccupied(c), isFalse);
      }
      expect(s1.undo()!.board, s0.board);
    });
  });

  group('LevelGenerator with long arrows', () {
    test('grows bodies within the length range and stays solvable', () {
      for (var seed = 1; seed <= 20; seed++) {
        const cfg = GeneratorConfig(
          rows: 7,
          cols: 7,
          arrows: 14,
          minLength: 2,
          maxLength: 5,
          walls: 2,
        );
        final b = LevelGenerator(seed).generate(cfg);
        expect(Solver.isSolvable(b), isTrue, reason: 'seed $seed\n$b');
        expect(b.hasLongArrows, isTrue);
        for (final a in b.arrows.values) {
          expect(a.length, lessThanOrEqualTo(5));
        }
        // Survives serialisation, so packs can store it.
        expect(Board.fromJson(b.toJson()), b);
      }
    });

    test('most arrows reach the minimum length when there is room', () {
      const cfg = GeneratorConfig(
        rows: 8,
        cols: 8,
        arrows: 10,
        minLength: 3,
        maxLength: 4,
      );
      final b = LevelGenerator(11).generate(cfg);
      final long = b.arrows.values.where((a) => a.length >= 3).length;
      expect(long, greaterThanOrEqualTo(8));
    });

    test('fill covers the board and stays solvable', () {
      for (var seed = 1; seed <= 10; seed++) {
        const cfg = GeneratorConfig(
          rows: 8,
          cols: 8,
          arrows: 10,
          minLength: 3,
          maxLength: 8,
          walls: 1,
          fill: 0.95,
        );
        final b = LevelGenerator(seed).generate(cfg);
        final covered = b.arrows.values.fold(0, (n, a) => n + a.length);
        expect(covered, greaterThanOrEqualTo((63 * 0.95).ceil()));
        expect(Solver.isSolvable(b), isTrue, reason: 'seed $seed\n$b');
        expect(b.arrows.values.every((a) => a.length <= 8), isTrue);
      }
    });

    test('every band fills to its target', () {
      for (final band in Difficulty.values.where((d) => d.fill > 0)) {
        final rng = SeededRandom(5);
        final b = LevelGenerator(
          5,
        ).generate(GeneratorConfig.forBand(band, rng));
        final open = b.rows * b.cols - b.walls.length;
        final covered = b.arrows.values.fold(0, (n, a) => n + a.length);
        expect(covered / open, greaterThanOrEqualTo(band.fill - 0.1));
      }
    });
  });
}
