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
  );

  final bool music;
  final bool sound;
  final bool vibration;
  final ThemeChoice theme;

  /// Lives and undos for pack and daily levels (T6.5).
  final PlayMode mode;

  GameSettings copyWith({
    bool? music,
    bool? sound,
    bool? vibration,
    ThemeChoice? theme,
    PlayMode? mode,
  }) => GameSettings(
    music: music ?? this.music,
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    theme: theme ?? this.theme,
    mode: mode ?? this.mode,
  );

  Map<String, Object?> toJson() => {
    'music': music,
    'sound': sound,
    'vibration': vibration,
    'theme': theme.name,
    'mode': mode.name,
  };

  @override
  List<Object?> get props => [music, sound, vibration, theme, mode];
}
