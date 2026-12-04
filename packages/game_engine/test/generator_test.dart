import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('LevelGenerator', () {
    test('every generated board is solvable, across bands and seeds', () {
      for (final band in Difficulty.values) {
        for (var seed = 1; seed <= 15; seed++) {
          final rng = SeededRandom(seed);
          final b = LevelGenerator(
            seed,
          ).generate(GeneratorConfig.forBand(band, rng));
          expect(Solver.isSolvable(b), isTrue, reason: '$band seed $seed\n$b');
          expect(b.rows, inInclusiveRange(band.rows[0], band.rows[1]));
          expect(b.cols, inInclusiveRange(band.cols[0], band.cols[1]));
        }
      }
    });

    test('same seed gives the same board', () {
      const cfg = GeneratorConfig(rows: 6, cols: 6, arrows: 20, walls: 2);
      expect(LevelGenerator(7).generate(cfg), LevelGenerator(7).generate(cfg));
      expect(
        LevelGenerator(7).generate(cfg),
        isNot(LevelGenerator(8).generate(cfg)),
      );
    });

    test('places the requested arrows and walls when there is room', () {
      const cfg = GeneratorConfig(rows: 6, cols: 6, arrows: 20, walls: 2);
      final b = LevelGenerator(3).generate(cfg);
      expect(b.arrows, hasLength(20));
      expect(b.walls, hasLength(2));
    });

    test('stops early instead of failing when the board is full', () {
      const cfg = GeneratorConfig(rows: 2, cols: 2, arrows: 10);
      final b = LevelGenerator(1).generate(cfg);
      expect(b.arrows.length, lessThanOrEqualTo(4));
      expect(Solver.isSolvable(b), isTrue);
    });

    test('ids follow reading order like Board.parse', () {
      final b = LevelGenerator(
        5,
      ).generate(const GeneratorConfig(rows: 5, cols: 5, arrows: 12));
      expect(Board.parse(b.toGrid()), b);
    });

    test('block bias makes deeper puzzles on average', () {
      int depthSum(double bias) {
        var sum = 0;
        for (var seed = 1; seed <= 20; seed++) {
          final b = LevelGenerator(seed).generate(
            GeneratorConfig(rows: 7, cols: 7, arrows: 30, blockBias: bias),
          );
          sum += Solver.solve(b).depth;
        }
        return sum;
      }

      expect(depthSum(1), greaterThan(depthSum(0)));
    });
  });

  group('SeededRandom', () {
    test('is deterministic and in range', () {
      final a = SeededRandom(42);
      final b = SeededRandom(42);
      for (var i = 0; i < 100; i++) {
        final x = a.nextInt(7);
        expect(x, b.nextInt(7));
        expect(x, inInclusiveRange(0, 6));
      }
      final d = SeededRandom(1).nextDouble();
      expect(d, inInclusiveRange(0, 1));
    });

    test('seed 0 still produces values', () {
      final r = SeededRandom(0);
      expect({for (var i = 0; i < 10; i++) r.nextUint32()}.length, 10);
    });

    test('shuffle keeps elements; nextInt rejects bad bounds', () {
      final list = [1, 2, 3, 4, 5];
      SeededRandom(3).shuffle(list);
      expect(list.toSet(), {1, 2, 3, 4, 5});
      expect(() => SeededRandom(1).nextInt(0), throwsArgumentError);
    });
  });

  group('DifficultyEstimate', () {
    test('deeper and trap-heavy boards score higher', () {
      final easy = DifficultyEstimate.of(Board.parse(const ['^^^']));
      final hard = DifficultyEstimate.of(
        Board.parse(const ['.v^', '>v.', '...']),
      );
      expect(easy.depth, 1);
      expect(easy.trapRatio, 0);
      expect(hard.score, greaterThan(easy.score));
      expect(hard.toJson()['depth'], 2);
    });

    test('empty board', () {
      expect(DifficultyEstimate.of(Board(rows: 1, cols: 1)).trapRatio, 0);
    });

    test('unknown band names fall back to medium', () {
      expect(Difficulty.fromName('hard'), Difficulty.hard);
      expect(Difficulty.fromName('nope'), Difficulty.medium);
    });
  });
}
