import 'package:arrow_mind/data/active_game_repository.dart';
import 'package:arrow_mind/data/models/active_game.dart';
import 'package:bloc/bloc.dart';

/// The saved half-played level, if any; Home offers to continue it.
class ActiveGameCubit extends Cubit<ActiveGame?> {
  ActiveGameCubit(this._repository) : super(null);

  final ActiveGameRepository _repository;

  void load() => emit(_repository.load());

  Future<void> save(ActiveGame game) async {
    if (game == state) return;
    emit(game);
    await _repository.save(game);
  }

  Future<void> clear() async {
    if (state == null) return;
    emit(null);
    await _repository.clear();
  }
}
