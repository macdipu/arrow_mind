import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

sealed class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

final class GameStarted extends GameEvent {
  const GameStarted(this.level, {this.rules, this.saved, this.revived = false});

  final Level level;

  /// The play mode's rules (T6.5); null keeps the level's own.
  final GameRules? rules;

  /// A resumed attempt (T5.7); null starts fresh.
  final PuzzleSession? saved;

  /// Whether the resumed attempt already used its revive.
  final bool revived;

  @override
  List<Object?> get props => [level, rules, saved, revived];
}

/// Sent by an arrow component when the player taps it.
final class ArrowTapped extends GameEvent {
  const ArrowTapped(this.arrowId);

  final int arrowId;

  @override
  List<Object?> get props => [arrowId];
}

final class UndoRequested extends GameEvent {
  const UndoRequested();
}

/// The hint is already paid for by the caller (ProgressCubit).
final class HintRequested extends GameEvent {
  const HintRequested();
}

final class RestartRequested extends GameEvent {
  const RestartRequested();
}

final class PauseChanged extends GameEvent {
  const PauseChanged({required this.paused});

  final bool paused;

  @override
  List<Object?> get props => [paused];
}

/// The rewarded ad was watched to the end; continue with one heart.
final class ReviveRequested extends GameEvent {
  const ReviveRequested();
}
