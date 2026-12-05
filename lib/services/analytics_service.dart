import 'package:equatable/equatable.dart';

/// One analytics event (BRD 16). Names and parameters are fixed here, so
/// every backend logs the same thing. No personal data: level ids,
/// counts and the play mode only.
class AnalyticsEvent extends Equatable {
  const AnalyticsEvent._(this.name, [this.params = const {}]);

  factory AnalyticsEvent.levelStart(String levelId, {required String mode}) =>
      AnalyticsEvent._('level_start', {'level_id': levelId, 'mode': mode});

  factory AnalyticsEvent.levelWin(
    String levelId, {
    required int stars,
    required int moves,
    required int mistakes,
    required int hints,
  }) => AnalyticsEvent._('level_win', {
    'level_id': levelId,
    'stars': stars,
    'moves': moves,
    'mistakes': mistakes,
    'hints': hints,
  });

  factory AnalyticsEvent.levelFail(String levelId, {required int moves}) =>
      AnalyticsEvent._('level_fail', {'level_id': levelId, 'moves': moves});

  factory AnalyticsEvent.hintUsed(String levelId) =>
      AnalyticsEvent._('hint_used', {'level_id': levelId});

  factory AnalyticsEvent.undoUsed(String levelId) =>
      AnalyticsEvent._('undo_used', {'level_id': levelId});

  factory AnalyticsEvent.dailyWin(String levelId, {required int streak}) =>
      AnalyticsEvent._('daily_win', {'level_id': levelId, 'streak': streak});

  /// [placement] is `hint` or `revive`.
  factory AnalyticsEvent.adReward(String placement) =>
      AnalyticsEvent._('ad_reward', {'placement': placement});

  final String name;
  final Map<String, Object> params;

  @override
  List<Object?> get props => [name, params];
}

/// Analytics behind an interface (CLAUDE.md §3, T7.3). Callers check the
/// player's opt-out before logging.
abstract interface class AnalyticsService {
  /// False when nothing leaves the device; Settings then hides the
  /// opt-out switch, since there is nothing to opt out of.
  bool get collects;

  void log(AnalyticsEvent event);
}

/// Ships until a backend is chosen (T7.3: Firebase yes/no). Sends nothing.
class NoAnalyticsService implements AnalyticsService {
  const NoAnalyticsService();

  @override
  bool get collects => false;

  @override
  void log(AnalyticsEvent event) {}
}

/// Records events for tests.
class FakeAnalyticsService implements AnalyticsService {
  FakeAnalyticsService({this.collects = true});

  @override
  final bool collects;

  final List<AnalyticsEvent> events = [];

  List<String> get names => [for (final e in events) e.name];

  @override
  void log(AnalyticsEvent event) => events.add(event);
}
