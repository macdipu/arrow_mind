import 'package:equatable/equatable.dart';

/// Per-level record (BRD 9 game statistics).
class LevelStats extends Equatable {
  const LevelStats({this.attempts = 0, this.bestMoves, this.fewestMistakes});

  factory LevelStats.fromJson(Map<String, Object?> json) => LevelStats(
    attempts: _count(json['attempts']),
    bestMoves: json['bestMoves'] is int ? json['bestMoves']! as int : null,
    fewestMistakes: json['fewestMistakes'] is int
        ? json['fewestMistakes']! as int
        : null,
  );

  final int attempts;

  /// Null until the level is won.
  final int? bestMoves;
  final int? fewestMistakes;

  LevelStats won({required int moves, required int mistakes}) => LevelStats(
    attempts: attempts,
    bestMoves: bestMoves == null || moves < bestMoves! ? moves : bestMoves,
    fewestMistakes: fewestMistakes == null || mistakes < fewestMistakes!
        ? mistakes
        : fewestMistakes,
  );

  Map<String, Object?> toJson() => {
    'attempts': attempts,
    'bestMoves': ?bestMoves,
    'fewestMistakes': ?fewestMistakes,
  };

  @override
  List<Object?> get props => [attempts, bestMoves, fewestMistakes];
}

/// Lifetime totals plus per-level records. Kept apart from
/// `PlayerProgress` so stats can grow without touching rewards.
class PlayerStats extends Equatable {
  const PlayerStats({
    this.levels = const {},
    this.wins = 0,
    this.losses = 0,
    this.arrowsCleared = 0,
    this.mistakes = 0,
    this.hintsUsed = 0,
    this.playSeconds = 0,
  });

  factory PlayerStats.fromJson(Map<String, Object?> json) {
    final levels = json['levels'];
    return PlayerStats(
      levels: {
        if (levels is Map)
          for (final MapEntry(:key, :value) in levels.entries)
            if (key is String && value is Map)
              key: LevelStats.fromJson(value.cast<String, Object?>()),
      },
      wins: _count(json['wins']),
      losses: _count(json['losses']),
      arrowsCleared: _count(json['arrowsCleared']),
      mistakes: _count(json['mistakes']),
      hintsUsed: _count(json['hintsUsed']),
      playSeconds: _count(json['playSeconds']),
    );
  }

  final Map<String, LevelStats> levels;
  final int wins;
  final int losses;
  final int arrowsCleared;
  final int mistakes;
  final int hintsUsed;
  final int playSeconds;

  LevelStats forLevel(String id) => levels[id] ?? const LevelStats();

  PlayerStats copyWith({
    Map<String, LevelStats>? levels,
    int? wins,
    int? losses,
    int? arrowsCleared,
    int? mistakes,
    int? hintsUsed,
    int? playSeconds,
  }) => PlayerStats(
    levels: levels ?? this.levels,
    wins: wins ?? this.wins,
    losses: losses ?? this.losses,
    arrowsCleared: arrowsCleared ?? this.arrowsCleared,
    mistakes: mistakes ?? this.mistakes,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    playSeconds: playSeconds ?? this.playSeconds,
  );

  Map<String, Object?> toJson() => {
    'levels': {
      for (final MapEntry(:key, :value) in levels.entries) key: value.toJson(),
    },
    'wins': wins,
    'losses': losses,
    'arrowsCleared': arrowsCleared,
    'mistakes': mistakes,
    'hintsUsed': hintsUsed,
    'playSeconds': playSeconds,
  };

  @override
  List<Object?> get props => [
    levels,
    wins,
    losses,
    arrowsCleared,
    mistakes,
    hintsUsed,
    playSeconds,
  ];
}

int _count(Object? v) => v is int && v >= 0 ? v : 0;
