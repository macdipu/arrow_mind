import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/data/settings_repository.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  final store = InMemoryKeyValueStore();

  blocTest<SettingsCubit, GameSettings>(
    'each setting changes and persists',
    build: () => SettingsCubit(SettingsRepository(store)),
    act: (c) async {
      await c.setMusic(on: false);
      await c.setSound(on: false);
      await c.setVibration(on: false);
      await c.setTheme(ThemeChoice.light);
      await c.setMode(PlayMode.hard);
    },
    expect: () => const [
      GameSettings(music: false),
      GameSettings(music: false, sound: false),
      GameSettings(music: false, sound: false, vibration: false),
      GameSettings(
        music: false,
        sound: false,
        vibration: false,
        theme: ThemeChoice.light,
      ),
      GameSettings(
        music: false,
        sound: false,
        vibration: false,
        theme: ThemeChoice.light,
        mode: PlayMode.hard,
      ),
    ],
    verify: (_) {
      final c = SettingsCubit(SettingsRepository(store))..load();
      expect(c.state.theme, ThemeChoice.light);
      expect(c.state.mode, PlayMode.hard);
    },
  );
}
