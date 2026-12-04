import 'package:game_engine/game_engine.dart';

/// Small pack: a 1-arrow zen level, then two normal levels.
LevelPack testPack() => LevelPack(
  id: 'test',
  name: 'Test',
  version: 1,
  levels: [
    Level(
      id: 't1',
      number: 1,
      board: Board.parse(const ['.^.']),
      rules: GameRules.zen,
      tutorial: 'Tap the arrow',
    ),
    Level(id: 't2', number: 2, board: Board.parse(const ['>.v', '...'])),
    Level(id: 't3', number: 3, board: Board.parse(const ['<..', '..>'])),
  ],
);
