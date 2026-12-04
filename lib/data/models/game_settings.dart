import 'package:equatable/equatable.dart';

enum ThemeChoice { system, light, dark }

/// Player preferences (BRD 4.13).
class GameSettings extends Equatable {
  const GameSettings({
    this.music = true,
    this.sound = true,
    this.vibration = true,
    this.theme = ThemeChoice.system,
  });

  factory GameSettings.fromJson(Map<String, Object?> json) => GameSettings(
    music: json['music'] != false,
    sound: json['sound'] != false,
    vibration: json['vibration'] != false,
    theme: ThemeChoice.values.firstWhere(
      (t) => t.name == json['theme'],
      orElse: () => ThemeChoice.system,
    ),
  );

  final bool music;
  final bool sound;
  final bool vibration;
  final ThemeChoice theme;

  GameSettings copyWith({
    bool? music,
    bool? sound,
    bool? vibration,
    ThemeChoice? theme,
  }) => GameSettings(
    music: music ?? this.music,
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    theme: theme ?? this.theme,
  );

  Map<String, Object?> toJson() => {
    'music': music,
    'sound': sound,
    'vibration': vibration,
    'theme': theme.name,
  };

  @override
  List<Object?> get props => [music, sound, vibration, theme];
}
