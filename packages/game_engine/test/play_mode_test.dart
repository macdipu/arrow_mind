import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final board = Board.parse(const ['>.', '.^']);
  final level = Level(id: 'p1-005', number: 5, board: board);
  final tutorial = Level(
    id: 'p1-001',
    number: 1,
    board: board,
    rules: GameRules.zen,
    tutorial: 'Tap an arrow',
  );

  test('presets give 5/3/2/1 lives and shrinking undos', () {
    expect(PlayMode.values.map((m) => m.rules.maxLives), [5, 3, 2, 1]);
    expect(PlayMode.easy.rules.unlimitedUndo, isTrue);
    expect(PlayMode.values.skip(1).map((m) => m.rules.undoLimit), [3, 1, 0]);
  });

  test('applies to normal levels, not tutorials', () {
    for (final m in PlayMode.values) {
      expect(m.rulesFor(level), m.rules);
      expect(m.rulesFor(tutorial), GameRules.zen);
    }
    final noLives = Level(
      id: 'x',
      number: 9,
      board: board,
      rules: GameRules.zen,
    );
    expect(PlayMode.expert.rulesFor(noLives), GameRules.zen);
  });

  test('expert ends on the first mistake', () {
    // Arrow 0 points right into arrow 1: blocked.
    final b = Board.parse(const ['>v', '..']);
    final (lost, _) = PuzzleSession.start(
      b,
      rules: PlayMode.expert.rules,
    ).tap(0);
    expect(lost.status, SessionStatus.lost);
  });

  test('expert allows no undo; easy allows it', () {
    final b = Board.parse(const ['>.', '.>']);
    final (e, _) = PuzzleSession.start(b, rules: PlayMode.expert.rules).tap(0);
    expect(e.canUndo, isFalse);
    final (z, _) = PuzzleSession.start(b, rules: PlayMode.easy.rules).tap(0);
    expect(z.canUndo, isTrue);
  });

  test('fromName falls back to normal', () {
    expect(PlayMode.fromName('hard'), PlayMode.hard);
    expect(PlayMode.fromName(null), PlayMode.normal);
    expect(PlayMode.fromName('bogus'), PlayMode.normal);
  });
}
