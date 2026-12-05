import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/data/settings_repository.dart';
import 'package:arrow_mind/features/skins/skin.dart';
import 'package:bloc/bloc.dart';
import 'package:game_engine/game_engine.dart';

class SettingsCubit extends Cubit<GameSettings> {
  SettingsCubit(this._repository) : super(const GameSettings());

  final SettingsRepository _repository;

  void load() => emit(_repository.load() ?? const GameSettings());

  Future<void> setMusic({required bool on}) => _save(state.copyWith(music: on));

  Future<void> setSound({required bool on}) => _save(state.copyWith(sound: on));

  Future<void> setVibration({required bool on}) =>
      _save(state.copyWith(vibration: on));

  Future<void> setMode(PlayMode mode) => _save(state.copyWith(mode: mode));

  /// Equips [skin]; the caller checks it is owned.
  Future<void> setSkin(Skin skin) => _save(state.copyWith(skin: skin));

  Future<void> setAnalytics({required bool on}) =>
      _save(state.copyWith(analytics: on));

  Future<void> setTheme(ThemeChoice theme) =>
      _save(state.copyWith(theme: theme));

  Future<void> _save(GameSettings next) async {
    emit(next);
    await _repository.save(next);
  }
}
