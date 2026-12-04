import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  // Arrow 0 (>) is blocked by arrow 1 (v), which is free.
  final level = Level(
    id: 'x',
    number: 1,
    board: Board.parse(const ['>.v', '...']),
  );

  GameBloc started() => GameBloc()..add(GameStarted(level));

  test('start creates a session from the level rules', () async {
    final bloc = started();
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.session!.board, level.board);
    expect(bloc.state.attempt, 1);
    expect(bloc.state.isPlaying, isTrue);
    expect(bloc.state.canUndo, isFalse);
  });

  blocTest<GameBloc, GameState>(
    'valid tap removes the arrow and reports it',
    build: started,
    act: (b) => b.add(const ArrowTapped(1)),
    skip: 1,
    verify: (b) {
      expect(b.state.session!.board.arrows.keys, [0]);
      expect(b.state.feedback!.result, isA<ArrowRemoved>());
      expect(b.state.canUndo, isTrue);
    },
  );

  blocTest<GameBloc, GameState>(
    'blocked taps give distinct feedback each time',
    build: started,
    act: (b) => b
      ..add(const ArrowTapped(0))
      ..add(const ArrowTapped(0)),
    skip: 1,
    expect: () => [
      isA<GameState>().having((s) => s.session!.lives, 'lives', 2),
      isA<GameState>().having((s) => s.session!.lives, 'lives', 1),
    ],
  );

  blocTest<GameBloc, GameState>(
    'unknown arrows and taps while paused change nothing (GP-012)',
    build: started,
    act: (b) => b
      ..add(const ArrowTapped(99))
      ..add(const PauseChanged(paused: true))
      ..add(const ArrowTapped(1)),
    skip: 1,
    expect: () => [isA<GameState>().having((s) => s.paused, 'paused', true)],
  );

  blocTest<GameBloc, GameState>(
    'hint highlights a free arrow and clears when it is removed',
    build: started,
    act: (b) => b
      ..add(const HintRequested())
      ..add(const HintRequested())
      ..add(const ArrowTapped(1)),
    skip: 1,
    expect: () => [
      isA<GameState>().having((s) => s.hintArrowId, 'hint', 1),
      isA<GameState>().having((s) => s.hintArrowId, 'hint', null),
    ],
    verify: (b) => expect(b.state.session!.hintsUsed, 1),
  );

  blocTest<GameBloc, GameState>(
    'undo puts the arrow back; restart starts a new attempt',
    build: started,
    act: (b) => b
      ..add(const ArrowTapped(1))
      ..add(const UndoRequested())
      ..add(const UndoRequested())
      ..add(const ArrowTapped(0))
      ..add(const RestartRequested()),
    skip: 1,
    expect: () => [
      isA<GameState>().having((s) => s.session!.moves, 'moves', 1),
      isA<GameState>().having(
        (s) => s.session!.board.arrows.length,
        'arrows',
        2,
      ),
      isA<GameState>().having((s) => s.session!.lives, 'lives', 2),
      isA<GameState>()
          .having((s) => s.attempt, 'attempt', 2)
          .having((s) => s.session!.lives, 'lives', 3)
          .having((s) => s.feedback, 'feedback', null),
    ],
  );

  blocTest<GameBloc, GameState>(
    'clearing the board wins and blocks further input',
    build: started,
    act: (b) => b
      ..add(const ArrowTapped(1))
      ..add(const ArrowTapped(0))
      ..add(const UndoRequested())
      ..add(const HintRequested()),
    skip: 1,
    expect: () => [
      isA<GameState>(),
      isA<GameState>().having(
        (s) => s.session!.status,
        'status',
        SessionStatus.won,
      ),
    ],
  );

  blocTest<GameBloc, GameState>(
    'events before start are ignored',
    build: GameBloc.new,
    act: (b) => b
      ..add(const ArrowTapped(0))
      ..add(const RestartRequested())
      ..add(const PauseChanged(paused: true)),
    expect: () => const <GameState>[],
  );

  blocTest<GameBloc, GameState>(
    'revive after losing continues once with one heart',
    build: () => GameBloc()
      ..add(
        GameStarted(
          Level(
            id: 'r',
            number: 1,
            board: Board.parse(const ['>.v', '...']),
            rules: const GameRules(maxLives: 1),
          ),
        ),
      ),
    act: (b) => b
      ..add(const ReviveRequested())
      ..add(const ArrowTapped(0))
      ..add(const ReviveRequested()),
    skip: 2,
    expect: () => [
      isA<GameState>()
          .having((s) => s.revived, 'revived', true)
          .having((s) => s.session!.lives, 'lives', 1)
          .having((s) => s.isPlaying, 'playing', true),
    ],
  );
}
