import 'package:equatable/equatable.dart';
import 'package:game_engine/src/arrow.dart';
import 'package:game_engine/src/board.dart';
import 'package:game_engine/src/game_rules.dart';
import 'package:game_engine/src/move_result.dart';
import 'package:game_engine/src/solver.dart';

enum SessionStatus { playing, won, lost }

/// One attempt at a level: the authoritative game state. Immutable; every
/// action returns the next session.
class PuzzleSession extends Equatable {
  const PuzzleSession._({
    required this.initialBoard,
    required this.board,
    required this.rules,
    required this.lives,
    required this.moves,
    required this.mistakes,
    required this.undosUsed,
    required this.hintsUsed,
    required this.history,
    required this.status,
  });

  factory PuzzleSession.start(
    Board board, {
    GameRules rules = const GameRules(),
  }) => PuzzleSession._(
    initialBoard: board,
    board: board,
    rules: rules,
    lives: rules.maxLives,
    moves: 0,
    mistakes: 0,
    undosUsed: 0,
    hintsUsed: 0,
    history: const [],
    status: board.isEmpty ? SessionStatus.won : SessionStatus.playing,
  );

  /// Rebuilds a saved attempt (from [toJson]) on [initial], the level's
  /// starting board. Returns null if the save does not fit the board, e.g.
  /// the level changed in a pack update, so callers start fresh instead.
  static PuzzleSession? resume(
    Board initial,
    Map<String, Object?> json, {
    GameRules rules = const GameRules(),
  }) {
    final ids = json['removed'];
    final lives = json['lives'];
    final moves = json['moves'];
    final mistakes = json['mistakes'];
    final undos = json['undos'];
    final hints = json['hints'];
    if (ids is! List ||
        lives is! int ||
        moves is! int ||
        mistakes is! int ||
        undos is! int ||
        hints is! int) {
      return null;
    }
    var board = initial;
    final history = <Arrow>[];
    for (final id in ids) {
      final arrow = id is int ? board.arrows[id] : null;
      // Each saved removal must have been legal on the board at the time.
      if (arrow == null || !board.isFree(arrow)) return null;
      history.add(arrow);
      board = board.withoutArrow(arrow.id);
    }
    if (lives < 0 || lives > rules.maxLives) return null;
    final lost = rules.hasLives && lives == 0;
    return PuzzleSession._(
      initialBoard: initial,
      board: board,
      rules: rules,
      lives: lives,
      moves: moves,
      mistakes: mistakes,
      undosUsed: undos,
      hintsUsed: hints,
      history: history,
      status: board.isEmpty
          ? SessionStatus.won
          : (lost ? SessionStatus.lost : SessionStatus.playing),
    );
  }

  /// Compact save: the order of removed arrows plus counters. The board
  /// itself is rebuilt from the level, so a save never holds stale shapes.
  Map<String, Object?> toJson() => {
    'removed': [for (final a in history) a.id],
    'lives': lives,
    'moves': moves,
    'mistakes': mistakes,
    'undos': undosUsed,
    'hints': hintsUsed,
  };

  final Board initialBoard;
  final Board board;
  final GameRules rules;

  /// Lives left; meaningless when [GameRules.hasLives] is false.
  final int lives;
  final int moves;
  final int mistakes;
  final int undosUsed;
  final int hintsUsed;

  /// Removed arrows, oldest first, for undo.
  final List<Arrow> history;
  final SessionStatus status;

  bool get isOver => status != SessionStatus.playing;

  /// -1 when unlimited.
  int get undosLeft => rules.unlimitedUndo
      ? -1
      : (rules.undoLimit - undosUsed).clamp(0, rules.undoLimit);

  bool get canUndo =>
      status == SessionStatus.playing &&
      history.isNotEmpty &&
      (rules.unlimitedUndo || undosUsed < rules.undoLimit);

  /// Validates and applies a tap on arrow [id] (BRD 4.6).
  (PuzzleSession, MoveResult) tap(int id) {
    if (isOver) return (this, const MoveIgnored('attempt is over'));
    final arrow = board.arrows[id];
    if (arrow == null) return (this, MoveIgnored('no arrow $id on the board'));

    final blocker = board.blockerOf(arrow);
    if (blocker != null) {
      final left = rules.hasLives
          ? (lives - rules.mistakePenalty).clamp(0, rules.maxLives)
          : lives;
      final lost = rules.hasLives && left == 0;
      return (
        _copy(
          lives: left,
          mistakes: mistakes + 1,
          status: lost ? SessionStatus.lost : status,
        ),
        ArrowBlocked(arrow, blocker),
      );
    }

    final next = board.withoutArrow(id);
    return (
      _copy(
        board: next,
        moves: moves + 1,
        history: [...history, arrow],
        status: next.isEmpty ? SessionStatus.won : status,
      ),
      ArrowRemoved(arrow),
    );
  }

  /// Puts back the last removed arrow, or returns null when not allowed.
  /// Lives are not refunded: a mistake is not a move.
  PuzzleSession? undo() {
    if (!canUndo) return null;
    return _copy(
      board: board.withArrow(history.last),
      history: history.sublist(0, history.length - 1),
      undosUsed: undosUsed + 1,
    );
  }

  /// Rewarded recovery (BRD 4.7): back to playing with [lives] hearts.
  /// Only from a lost attempt under rules that use lives.
  PuzzleSession? revive({int lives = 1}) {
    if (status != SessionStatus.lost || !rules.hasLives || lives <= 0) {
      return null;
    }
    return _copy(
      lives: lives.clamp(1, rules.maxLives),
      status: SessionStatus.playing,
    );
  }

  /// Fresh attempt on the same level and rules.
  PuzzleSession restart() => PuzzleSession.start(initialBoard, rules: rules);

  /// Suggests a removable arrow without playing it, or null when none.
  Arrow? hint() => isOver ? null : Solver.bestHint(board);

  /// Like [hint], but counts it against the star rating.
  (PuzzleSession, Arrow?) useHint() {
    final arrow = hint();
    if (arrow == null) return (this, null);
    return (_copy(hintsUsed: hintsUsed + 1), arrow);
  }

  PuzzleSession _copy({
    Board? board,
    int? lives,
    int? moves,
    int? mistakes,
    int? undosUsed,
    int? hintsUsed,
    List<Arrow>? history,
    SessionStatus? status,
  }) => PuzzleSession._(
    initialBoard: initialBoard,
    board: board ?? this.board,
    rules: rules,
    lives: lives ?? this.lives,
    moves: moves ?? this.moves,
    mistakes: mistakes ?? this.mistakes,
    undosUsed: undosUsed ?? this.undosUsed,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    history: List.unmodifiable(history ?? this.history),
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [
    initialBoard,
    board,
    rules,
    lives,
    moves,
    mistakes,
    undosUsed,
    hintsUsed,
    history,
    status,
  ];
}
