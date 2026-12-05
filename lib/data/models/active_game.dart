import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

/// A half-played pack level, saved so it survives the app being closed
/// (BRD 4.10, BRD 9).
class ActiveGame extends Equatable {
  const ActiveGame({
    required this.levelId,
    required this.packVersion,
    required this.session,
    this.rules,
    this.revived = false,
  });

  factory ActiveGame.fromJson(Map<String, Object?> json) => ActiveGame(
    levelId: json['levelId']! as String,
    packVersion: json['packVersion']! as int,
    session: (json['session']! as Map).cast<String, Object?>(),
    rules: switch (json['rules']) {
      final Map<Object?, Object?> r => GameRules.fromJson(r.cast()),
      _ => null,
    },
    revived: json['revived'] as bool? ?? false,
  );

  final String levelId;

  /// A pack update may change the level; a save from another version is
  /// discarded.
  final int packVersion;

  /// [PuzzleSession.toJson] output.
  final Map<String, Object?> session;

  /// Rules the attempt started with, so changing the play mode later
  /// does not change a game in progress. Null in saves before T6.5.
  final GameRules? rules;
  final bool revived;

  bool matches(Level level, LevelPack pack) =>
      level.id == levelId && pack.version == packVersion;

  /// The saved attempt on [level], or null if it no longer fits.
  PuzzleSession? resume(Level level) =>
      PuzzleSession.resume(level.board, session, rules: rules ?? level.rules);

  Map<String, Object?> toJson() => {
    'levelId': levelId,
    'packVersion': packVersion,
    'session': session,
    if (rules != null) 'rules': rules!.toJson(),
    'revived': revived,
  };

  @override
  List<Object?> get props => [levelId, packVersion, session, rules, revived];
}
