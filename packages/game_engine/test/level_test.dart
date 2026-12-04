import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('symmetry', () {
    final b = Board.parse(const ['>.#', '.^.']);

    test('rotation turns cells and directions', () {
      final r = b.rotated();
      expect(r.toGrid(), ['.v', '>.', '.#']);
      expect(b.rotated().rotated().rotated().rotated(), b);
    });

    test('mirror flips columns and left/right', () {
      expect(b.mirrored().toGrid(), ['#.<', '.^.']);
    });

    test('canonical key is shared by all 8 transforms', () {
      final key = b.canonicalKey;
      expect(b.rotated().canonicalKey, key);
      expect(b.mirrored().rotated().canonicalKey, key);
      expect(Board.parse(const ['>..', '.^.']).canonicalKey, isNot(key));
    });
  });

  group('Level JSON', () {
    test('round-trips with defaults omitted', () {
      final level = Level(
        id: 'p1-001',
        number: 1,
        name: 'First',
        difficulty: Difficulty.beginner,
        board: Board.parse(const ['>.', '.^']),
        rules: GameRules.zen,
        tutorial: 'Tap an arrow',
      );
      final json = level.toJson();
      expect(json['grid'], ['>.', '.^']);
      expect(json['meta'], isA<Map<String, Object?>>());
      expect(Level.fromJson(json, number: 1), level);
    });

    test('missing optional fields use defaults', () {
      final level = Level.fromJson(const {
        'id': 'x',
        'grid': ['^'],
      }, number: 3);
      expect(level.rules, const GameRules());
      expect(level.difficulty, Difficulty.medium);
      expect(level.toJson().containsKey('rules'), isFalse);
      expect(level.number, 3);
    });

    test('GameRules JSON round-trip', () {
      const rules = GameRules(maxLives: 5, mistakePenalty: 2, undoLimit: -1);
      expect(GameRules.fromJson(rules.toJson()), rules);
      expect(rules.unlimitedUndo, isTrue);
    });
  });

  group('LevelPack', () {
    Level lvl(String id, List<String> grid) =>
        Level(id: id, number: 1, board: Board.parse(grid));

    test('encode/decode keeps order and numbers levels', () {
      final pack = LevelPack(
        id: 'p',
        name: 'Pack',
        version: 2,
        levels: [
          lvl('a', ['^.']),
          lvl('b', ['.v']),
        ],
      );
      final back = LevelPack.decode(pack.encode());
      expect(back.levels.map((l) => l.id), ['a', 'b']);
      expect(back.levels.map((l) => l.number), [1, 2]);
      expect(back.version, 2);
      expect(back.validate(), ['b duplicates a']);
    });

    test('validate reports unsolvable, empty and duplicate ids', () {
      final pack = LevelPack(
        id: 'p',
        name: 'Pack',
        version: 1,
        levels: [
          lvl('a', ['>.<']),
          lvl('a', ['...']),
        ],
      );
      final problems = pack.validate();
      expect(problems, contains(startsWith('a is unsolvable')));
      expect(problems, contains('duplicate id a'));
      expect(problems, contains('a has no arrows'));
    });
  });

  group('Rewards', () {
    test('stars', () {
      expect(Rewards.stars(mistakes: 0, hintsUsed: 0), 3);
      expect(Rewards.stars(mistakes: 0, hintsUsed: 1), 2);
      expect(Rewards.stars(mistakes: 1, hintsUsed: 0), 2);
      expect(Rewards.stars(mistakes: 2, hintsUsed: 0), 1);
    });

    test('coins only for improvement', () {
      expect(Rewards.coinsFor(stars: 3, previousBest: 0), 30);
      expect(Rewards.coinsFor(stars: 3, previousBest: 2), 10);
      expect(Rewards.coinsFor(stars: 2, previousBest: 3), 0);
    });
  });

  group('DailyChallenge', () {
    final day = DateTime(2026, 12, 4);

    test('same day gives the same solvable level', () {
      final a = DailyChallenge.forDay(day);
      expect(a, DailyChallenge.forDay(DateTime(2026, 12, 4, 23, 59)));
      expect(a.id, 'daily-2026-12-04');
      expect(Solver.isSolvable(a.board), isTrue);
    });

    test('different days differ', () {
      expect(
        DailyChallenge.forDay(day).board,
        isNot(DailyChallenge.forDay(DateTime(2026, 12, 5)).board),
      );
    });
  });
}
