import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  // Arrow 0 (>) runs into arrow 1 (v); arrow 1 leaves downward.
  final board = Board.parse(const ['>.v', '...']);

  test('removing a free arrow updates board, moves and history', () {
    final s = PuzzleSession.start(board);
    final (next, result) = s.tap(1);
    expect(result, ArrowRemoved(board.arrows[1]!));
    expect(next.board.arrows.keys, [0]);
    expect(next.moves, 1);
    expect(next.history, [board.arrows[1]]);
    expect(next.status, SessionStatus.playing);
  });

  test('blocked tap costs a life, counts a mistake, keeps the board', () {
    final s = PuzzleSession.start(board);
    final (next, result) = s.tap(0);
    expect(result, isA<ArrowBlocked>());
    expect((result as ArrowBlocked).blocker.arrowId, 1);
    expect(next.board, board);
    expect(next.lives, 2);
    expect(next.mistakes, 1);
    expect(next.moves, 0);
  });

  test('clearing the board wins (GP-009)', () {
    var s = PuzzleSession.start(board);
    (s, _) = s.tap(1);
    (s, _) = s.tap(0);
    expect(s.status, SessionStatus.won);
    expect(s.board.isEmpty, isTrue);
  });

  test('running out of lives loses (GP-010)', () {
    var s = PuzzleSession.start(board, rules: const GameRules(maxLives: 2));
    (s, _) = s.tap(0);
    expect(s.status, SessionStatus.playing);
    (s, _) = s.tap(0);
    expect(s.status, SessionStatus.lost);
    expect(s.lives, 0);
  });

  test('penalty larger than lives clamps to zero', () {
    final s = PuzzleSession.start(
      board,
      rules: const GameRules(maxLives: 2, mistakePenalty: 5),
    );
    final (next, _) = s.tap(0);
    expect(next.lives, 0);
    expect(next.status, SessionStatus.lost);
  });

  test('zen rules never lose', () {
    var s = PuzzleSession.start(board, rules: GameRules.zen);
    for (var i = 0; i < 10; i++) {
      (s, _) = s.tap(0);
    }
    expect(s.status, SessionStatus.playing);
    expect(s.mistakes, 10);
  });

  test('duplicate, unknown and post-game taps are ignored (GP-012)', () {
    var s = PuzzleSession.start(board);
    (s, _) = s.tap(1);
    final (again, r1) = s.tap(1);
    expect(r1, isA<MoveIgnored>());
    expect(again, s);
    expect(s.tap(42).$2, isA<MoveIgnored>());
    (s, _) = s.tap(0);
    expect(s.tap(0).$2, isA<MoveIgnored>());
  });

  group('undo', () {
    test('restores the last removed arrow and counts the undo', () {
      var s = PuzzleSession.start(board);
      (s, _) = s.tap(1);
      final undone = s.undo()!;
      expect(undone.board, board);
      expect(undone.history, isEmpty);
      expect(undone.undosUsed, 1);
      expect(undone.undosLeft, 2);
    });

    test('does not refund lives', () {
      var s = PuzzleSession.start(board);
      (s, _) = s.tap(0);
      (s, _) = s.tap(1);
      expect(s.undo()!.lives, 2);
    });

    test('respects the limit and needs history', () {
      var s = PuzzleSession.start(board, rules: const GameRules(undoLimit: 1));
      expect(s.undo(), isNull);
      (s, _) = s.tap(1);
      s = s.undo()!;
      (s, _) = s.tap(1);
      expect(s.canUndo, isFalse);
      expect(s.undo(), isNull);
      expect(s.undosLeft, 0);
    });

    test('unlimited undo', () {
      var s = PuzzleSession.start(board, rules: GameRules.zen);
      for (var i = 0; i < 5; i++) {
        (s, _) = s.tap(1);
        s = s.undo()!;
      }
      expect(s.undosLeft, -1);
      expect(s.undosUsed, 5);
    });

    test('not allowed after the game ends', () {
      var s = PuzzleSession.start(board);
      (s, _) = s.tap(1);
      (s, _) = s.tap(0);
      expect(s.undo(), isNull);
    });
  });

  test('restart gives a fresh attempt with the same rules (GP-011)', () {
    const rules = GameRules(maxLives: 5);
    var s = PuzzleSession.start(board, rules: rules);
    (s, _) = s.tap(0);
    (s, _) = s.tap(1);
    expect(s.restart(), PuzzleSession.start(board, rules: rules));
  });

  test('hints suggest a free arrow and are counted', () {
    final s = PuzzleSession.start(board);
    expect(s.hint(), board.arrows[1]);
    final (next, arrow) = s.useHint();
    expect(arrow, board.arrows[1]);
    expect(next.hintsUsed, 1);
    expect(next.board, board);
  });

  test('no hint when the game is over', () {
    var s = PuzzleSession.start(board);
    (s, _) = s.tap(1);
    (s, _) = s.tap(0);
    final (same, arrow) = s.useHint();
    expect(arrow, isNull);
    expect(same.hintsUsed, 0);
  });

  test('an empty board starts won', () {
    expect(
      PuzzleSession.start(Board(rows: 1, cols: 1)).status,
      SessionStatus.won,
    );
  });

  group('revive', () {
    test('a lost attempt continues with one heart', () {
      var s = PuzzleSession.start(board, rules: const GameRules(maxLives: 1));
      (s, _) = s.tap(0);
      expect(s.status, SessionStatus.lost);
      final revived = s.revive()!;
      expect(revived.status, SessionStatus.playing);
      expect(revived.lives, 1);
      expect(revived.mistakes, 1);
      expect(revived.tap(1).$2, isA<ArrowRemoved>());
    });

    test('only lost attempts with lives can revive', () {
      final playing = PuzzleSession.start(board);
      expect(playing.revive(), isNull);
      var zen = PuzzleSession.start(board, rules: GameRules.zen);
      (zen, _) = zen.tap(0);
      expect(zen.revive(), isNull);
      var lost = PuzzleSession.start(
        board,
        rules: const GameRules(maxLives: 1),
      );
      (lost, _) = lost.tap(0);
      expect(lost.revive(lives: 0), isNull);
      expect(lost.revive(lives: 9)!.lives, 1);
    });
  });
}
