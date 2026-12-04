import 'package:equatable/equatable.dart';
import 'package:game_engine/src/arrow.dart';
import 'package:game_engine/src/board.dart';

/// Outcome of one tap. The renderer picks an animation from the subtype.
sealed class MoveResult extends Equatable {
  const MoveResult();
}

/// The arrow left the board.
class ArrowRemoved extends MoveResult {
  const ArrowRemoved(this.arrow);

  final Arrow arrow;

  @override
  List<Object?> get props => [arrow];
}

/// The arrow could not leave; a mistake was counted.
class ArrowBlocked extends MoveResult {
  const ArrowBlocked(this.arrow, this.blocker);

  final Arrow arrow;
  final Blocker blocker;

  @override
  List<Object?> get props => [arrow, blocker];
}

/// Nothing happened: unknown or already removed arrow, or the attempt is
/// over. Guards against double taps and stale input (GP-012).
class MoveIgnored extends MoveResult {
  const MoveIgnored(this.reason);

  final String reason;

  @override
  List<Object?> get props => [reason];
}
