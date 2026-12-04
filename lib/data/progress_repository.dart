import 'package:arrow_mind/data/json_repository.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/player_progress.dart';

class ProgressRepository extends JsonRepository<PlayerProgress> {
  ProgressRepository(KeyValueStore store)
    : super(
        store: store,
        key: 'progress.v1',
        fromJson: PlayerProgress.fromJson,
        toJson: (p) => p.toJson(),
      );
}
