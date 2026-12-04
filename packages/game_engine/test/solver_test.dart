import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  test('solves in waves and returns a valid sequence', () {
    // 1 (v) blocks 0 (>); 2 (^) is free from the start.
    final b = Board.parse(const ['>.v', '.^.']);
    final r = Solver.solve(b);
    expect(r.solvable, isTrue);
    expect(r.layers.map((l) => l.map((a) => a.id).toList()), [
      [1, 2],
      [0],
    ]);
    expect(r.depth, 2);

    var s = PuzzleSession.start(b);
    for (final a in r.sequence) {
      final (next, result) = s.tap(a.id);
      expect(result, isA<ArrowRemoved>());
      s = next;
    }
    expect(s.status, SessionStatus.won);
  });

  test('two arrows facing each other are a deadlock', () {
    final r = Solver.solve(Board.parse(const ['>.<']));
    expect(r.solvable, isFalse);
    expect(r.stuck.map((a) => a.id), [0, 1]);
  });

  test('a longer blocking cycle is detected', () {
    // 0 > blocked by 1, 1 v blocked by 3, 3 < blocked by 2, 2 ^ by 0.
    final r = Solver.solve(Board.parse(const ['>v', '^<']));
    expect(r.solvable, isFalse);
    expect(r.stuck, hasLength(4));
  });

  test('an arrow facing a wall can never leave', () {
    final r = Solver.solve(Board.parse(const ['^.', '#.', '^.']));
    expect(r.solvable, isFalse);
    expect(r.stuck.single.id, 1);
    expect(Solver.isSolvable(Board.parse(const ['^.', '#.', '.>'])), isTrue);
  });

  test('empty board is solved with depth 0', () {
    final r = Solver.solve(Board(rows: 2, cols: 2));
    expect(r.solvable, isTrue);
    expect(r.depth, 0);
  });

  test('bestHint prefers the arrow that frees the most others', () {
    // Arrow 3 (v) blocks both 0 and 2; arrow 1 (^) frees nothing.
    final b = Board.parse(const ['.v^', '>v.', '...']);
    expect(Solver.bestHint(b)!.id, 3);
  });

  test('bestHint is null when stuck or empty', () {
    expect(Solver.bestHint(Board.parse(const ['>.<'])), isNull);
    expect(Solver.bestHint(Board(rows: 1, cols: 1)), isNull);
  });
}
