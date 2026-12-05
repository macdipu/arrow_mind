import 'package:game_engine/src/game_rules.dart';
import 'package:game_engine/src/level.dart';

/// Player-chosen challenge (BRD 6). Changes lives and undos only; the
/// board and the star rules are the same in every mode, so stars count
/// everywhere.
enum PlayMode {
  easy(GameRules(maxLives: 5, undoLimit: -1)),
  normal(GameRules()),
  hard(GameRules(maxLives: 2, undoLimit: 1)),
  expert(GameRules(maxLives: 1, undoLimit: 0));

  const PlayMode(this.rules);

  final GameRules rules;

  /// Rules for [level] in this mode. Tutorial and other no-lives levels
  /// keep their own relaxed rules: they teach, they do not test.
  GameRules rulesFor(Level level) =>
      level.tutorial != null || !level.rules.hasLives ? level.rules : rules;

  static PlayMode fromName(Object? name) =>
      values.firstWhere((m) => m.name == name, orElse: () => PlayMode.normal);
}
