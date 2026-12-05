import 'package:equatable/equatable.dart';

/// Everything the player has earned. Saved as JSON; unknown or broken
/// fields fall back to defaults so a bad save never blocks the game.
class PlayerProgress extends Equatable {
  const PlayerProgress({
    this.bestStars = const {},
    this.coins = 0,
    this.freeHints = startingHints,
    this.dailyWins = const {},
    this.achievements = const {},
    this.skins = const {},
  });

  factory PlayerProgress.fromJson(Map<String, Object?> json) {
    final stars = json['bestStars'];
    final daily = json['dailyWins'];
    final achieved = json['achievements'];
    final skins = json['skins'];
    return PlayerProgress(
      bestStars: {
        if (stars is Map)
          for (final MapEntry(:key, :value) in stars.entries)
            if (key is String && value is int) key: value.clamp(1, 3),
      },
      coins: _nonNegative(json['coins'], 0),
      freeHints: _nonNegative(json['freeHints'], startingHints),
      dailyWins: {
        if (daily is List)
          for (final id in daily)
            if (id is String) id,
      },
      achievements: {
        if (achieved is List)
          for (final id in achieved)
            if (id is String) id,
      },
      skins: {
        if (skins is List)
          for (final id in skins)
            if (id is String) id,
      },
    );
  }

  static const startingHints = 3;

  /// Level id to best star rating (1-3). Present means completed.
  final Map<String, int> bestStars;
  final int coins;
  final int freeHints;

  /// Ids of won daily challenges (`daily-YYYY-MM-DD`).
  final Set<String> dailyWins;

  /// Ids of unlocked achievements (T6.3).
  final Set<String> achievements;

  /// Names of skins bought with coins (T6.6). Free skins are not listed.
  final Set<String> skins;

  bool isCompleted(String levelId) => bestStars.containsKey(levelId);

  int starsFor(String levelId) => bestStars[levelId] ?? 0;

  int get totalStars => bestStars.values.fold(0, (a, b) => a + b);

  PlayerProgress copyWith({
    Map<String, int>? bestStars,
    int? coins,
    int? freeHints,
    Set<String>? dailyWins,
    Set<String>? achievements,
    Set<String>? skins,
  }) => PlayerProgress(
    bestStars: bestStars ?? this.bestStars,
    coins: coins ?? this.coins,
    freeHints: freeHints ?? this.freeHints,
    dailyWins: dailyWins ?? this.dailyWins,
    achievements: achievements ?? this.achievements,
    skins: skins ?? this.skins,
  );

  Map<String, Object?> toJson() => {
    'bestStars': bestStars,
    'coins': coins,
    'freeHints': freeHints,
    'dailyWins': dailyWins.toList()..sort(),
    'achievements': achievements.toList()..sort(),
    'skins': skins.toList()..sort(),
  };

  static int _nonNegative(Object? v, int fallback) =>
      v is int && v >= 0 ? v : fallback;

  @override
  List<Object?> get props => [
    bestStars,
    coins,
    freeHints,
    dailyWins,
    achievements,
    skins,
  ];
}
