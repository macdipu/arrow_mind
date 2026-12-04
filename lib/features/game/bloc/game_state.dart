import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

/// Last tap outcome. [serial] grows on every tap so the board can tell a
/// repeated identical result (same arrow blocked twice) from no change.
class MoveFeedback extends Equatable {
  const MoveFeedback(this.result, this.serial);

  final MoveResult result;
  final int serial;

  @override
  List<Object?> get props => [result, serial];
}

class GameState extends Equatable {
  const GameState({
    this.level,
    this.session,
    this.paused = false,
    this.hintArrowId,
    this.feedback,
    this.attempt = 0,
    this.revived = false,
  });

  final Level? level;
  final PuzzleSession? session;
  final bool paused;

  /// Arrow currently highlighted by a hint.
  final int? hintArrowId;
  final MoveFeedback? feedback;

  /// Grows on start and restart so the board knows to rebuild.
  final int attempt;

  /// A rewarded revive was used this attempt (once per attempt).
  final bool revived;

  bool get isPlaying =>
      session != null && session!.status == SessionStatus.playing && !paused;

  bool get canUndo => isPlaying && session!.canUndo;

  bool get canHint =>
      isPlaying && hintArrowId == null && _hasHint(session!);

  // The hint runs the solver; widgets ask on every rebuild, so remember
  // the answer per (immutable) session (T5.8).
  static final Expando<bool> _hints = Expando('hint');

  static bool _hasHint(PuzzleSession s) => _hints[s] ??= s.hint() != null;

  GameState copyWith({
    Level? level,
    PuzzleSession? session,
    bool? paused,
    int? Function()? hintArrowId,
    MoveFeedback? Function()? feedback,
    int? attempt,
    bool? revived,
  }) => GameState(
    level: level ?? this.level,
    session: session ?? this.session,
    paused: paused ?? this.paused,
    hintArrowId: hintArrowId != null ? hintArrowId() : this.hintArrowId,
    feedback: feedback != null ? feedback() : this.feedback,
    attempt: attempt ?? this.attempt,
    revived: revived ?? this.revived,
  );

  @override
  List<Object?> get props => [
    level,
    session,
    paused,
    hintArrowId,
    feedback,
    attempt,
    revived,
  ];
}
