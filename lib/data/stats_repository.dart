import 'package:arrow_mind/data/json_repository.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/player_stats.dart';

class StatsRepository extends JsonRepository<PlayerStats> {
  StatsRepository(KeyValueStore store)
    : super(
        store: store,
        key: 'stats.v1',
        fromJson: PlayerStats.fromJson,
        toJson: (s) => s.toJson(),
      );
}
