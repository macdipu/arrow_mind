import 'package:equatable/equatable.dart';
import 'package:game_engine/src/board.dart';
import 'package:game_engine/src/difficulty.dart';
import 'package:game_engine/src/game_rules.dart';

/// A playable level. Pure data, independent of rendering (BRD 9.1).
class Level extends Equatable {
  const Level({
    required this.id,
    required this.number,
    required this.board,
    this.name,
    this.difficulty = Difficulty.medium,
    this.rules = const GameRules(),
    this.tutorial,
  });

  /// Reads one entry of a level pack. [number] is its 1-based position.
  factory Level.fromJson(Map<String, Object?> json, {required int number}) {
    final grid = (json['grid']! as List).cast<String>();
    final rules = json['rules'];
    return Level(
      id: json['id']! as String,
      number: number,
      name: json['name'] as String?,
      difficulty: Difficulty.fromName(json['difficulty'] as String? ?? ''),
      board: Board.parse(grid),
      rules: rules is Map
          ? GameRules.fromJson(rules.cast<String, Object?>())
          : const GameRules(),
      tutorial: json['tutorial'] as String?,
    );
  }

  /// Stable id used for saved progress; never reuse one for another board.
  final String id;

  /// 1-based position in its pack, shown to the player.
  final int number;
  final String? name;
  final Difficulty difficulty;
  final Board board;
  final GameRules rules;

  /// One-line instruction shown while playing (tutorial levels).
  final String? tutorial;

  Map<String, Object?> toJson() => {
    'id': id,
    if (name != null) 'name': name,
    'difficulty': difficulty.name,
    'grid': board.toGrid(),
    if (rules != const GameRules()) 'rules': rules.toJson(),
    if (tutorial != null) 'tutorial': tutorial,
    'meta': DifficultyEstimate.of(board).toJson(),
  };

  @override
  List<Object?> get props => [
    id,
    number,
    name,
    difficulty,
    board,
    rules,
    tutorial,
  ];
}
