import 'package:arrow_mind/data/level_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:game_engine/game_engine.dart';

/// Holds the bundled pack once loaded; null until then.
class LevelPackCubit extends Cubit<LevelPack?> {
  LevelPackCubit(this._repository) : super(null);

  final LevelRepository _repository;

  Future<void> load() async {
    if (state != null) return;
    emit(await _repository.loadPack());
  }
}
