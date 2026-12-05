import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/data/models/level_library.dart';
import 'package:bloc/bloc.dart';

/// Holds every bundled pack once loaded; null until then.
class LevelPackCubit extends Cubit<LevelLibrary?> {
  LevelPackCubit(this._repository) : super(null);

  final LevelRepository _repository;

  Future<void> load() async {
    if (state != null) return;
    emit(await _repository.loadLibrary());
  }
}
