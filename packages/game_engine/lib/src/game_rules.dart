import 'package:equatable/equatable.dart';

/// Penalty and assist limits for one attempt. Different difficulty modes
/// are just different rules; the session logic stays the same.
class GameRules extends Equatable {
  const GameRules({
    this.maxLives = 3,
    this.mistakePenalty = 1,
    this.undoLimit = 3,
  }) : assert(maxLives >= 0, 'maxLives >= 0'),
       assert(mistakePenalty >= 0, 'mistakePenalty >= 0'),
       assert(undoLimit >= -1, 'undoLimit >= -1');

  factory GameRules.fromJson(Map<String, Object?> json) {
    const d = GameRules();
    return GameRules(
      maxLives: (json['maxLives'] as int?) ?? d.maxLives,
      mistakePenalty: (json['mistakePenalty'] as int?) ?? d.mistakePenalty,
      undoLimit: (json['undoLimit'] as int?) ?? d.undoLimit,
    );
  }

  /// No lives lost, unlimited undo: tutorials and relaxed play.
  static const zen = GameRules(maxLives: 0, undoLimit: -1);

  /// 0 means unlimited lives.
  final int maxLives;
  final int mistakePenalty;

  /// -1 means unlimited.
  final int undoLimit;

  bool get hasLives => maxLives > 0;
  bool get unlimitedUndo => undoLimit < 0;

  Map<String, Object?> toJson() => {
    'maxLives': maxLives,
    'mistakePenalty': mistakePenalty,
    'undoLimit': undoLimit,
  };

  @override
  List<Object?> get props => [maxLives, mistakePenalty, undoLimit];
}
