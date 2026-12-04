import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final board = Board.parse(const ['>.v', '#..']);

  test('a saved attempt resumes with the same board and counters', () {
    var s = PuzzleSession.start(board);
    (s, _) = s.tap(0); // blocked: costs a heart
    (s, _) = s.tap(1);
    (s, _) = s.useHint();
    final resumed = PuzzleSession.resume(board, s.toJson())!;
    expect(resumed.board, s.board);
    expect(resumed.lives, 2);
    expect(resumed.moves, 1);
    expect(resumed.mistakes, 1);
    expect(resumed.hintsUsed, 1);
    expect(resumed.history, s.history);
    expect(resumed.status, SessionStatus.playing);
    // Undo still works after resuming.
    expect(resumed.undo()!.board, board);
  });

  test('a save that no longer fits the level is rejected', () {
    final s = PuzzleSession.start(board).tap(1).$1;
    final other = Board.parse(const ['<..', '..>']);
    expect(
      PuzzleSession.resume(other, {
        ...s.toJson(),
        'removed': [5],
      }),
      isNull,
    );
    // Removing arrow 0 first is illegal: it is blocked by arrow 1.
    expect(
      PuzzleSession.resume(board, {
        ...s.toJson(),
        'removed': [0],
      }),
      isNull,
    );
    expect(PuzzleSession.resume(board, {'removed': 'x'}), isNull);
    expect(PuzzleSession.resume(board, {...s.toJson(), 'lives': 9}), isNull);
  });

  test('status is recomputed from the save', () {
    var s = PuzzleSession.start(board);
    for (var i = 0; i < 3; i++) {
      (s, _) = s.tap(0);
    }
    expect(PuzzleSession.resume(board, s.toJson())!.status, SessionStatus.lost);
  });
}
