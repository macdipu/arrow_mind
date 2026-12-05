import 'package:arrow_mind/features/skins/skin.dart';
import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

enum ThemeChoice { system, light, dark }

/// Player preferences (BRD 4.13).
class GameSettings extends Equatable {
  const GameSettings({
    this.music = true,
    this.sound = true,
    this.vibration = true,
    this.theme = ThemeChoice.system,
    this.mode = PlayMode.normal,
    this.skin = Skin.classic,
    this.analytics = true,
  });

  factory GameSettings.fromJson(Map<String, Object?> json) => GameSettings(
    music: json['music'] != false,
    sound: json['sound'] != false,
    vibration: json['vibration'] != false,
    theme: ThemeChoice.values.firstWhere(
      (t) => t.name == json['theme'],
      orElse: () => ThemeChoice.system,
    ),
    mode: PlayMode.fromName(json['mode']),
    skin: Skin.fromName(json['skin']),
    analytics: json['analytics'] != false,
  );

  final bool music;
  final bool sound;
  final bool vibration;
  final ThemeChoice theme;

  /// Lives and undos for pack and daily levels (T6.5).
  final PlayMode mode;

  /// Equipped look (T6.6); ownership lives in PlayerProgress.
  final Skin skin;

  /// Usage statistics allowed (T7.3); only matters when a backend
  /// collects anything.
  final bool analytics;

  GameSettings copyWith({
    bool? music,
    bool? sound,
    bool? vibration,
    ThemeChoice? theme,
    PlayMode? mode,
    Skin? skin,
    bool? analytics,
  }) => GameSettings(
    music: music ?? this.music,
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    theme: theme ?? this.theme,
    mode: mode ?? this.mode,
    skin: skin ?? this.skin,
    analytics: analytics ?? this.analytics,
  );

  Map<String, Object?> toJson() => {
    'music': music,
    'sound': sound,
    'vibration': vibration,
    'theme': theme.name,
    'mode': mode.name,
    'skin': skin.name,
    'analytics': analytics,
  };

  @override
  List<Object?> get props => [
    music,
    sound,
    vibration,
    theme,
    mode,
    skin,
    analytics,
  ];
}
