import 'package:arrow_mind/data/json_repository.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/active_game.dart';

class ActiveGameRepository extends JsonRepository<ActiveGame> {
  ActiveGameRepository(KeyValueStore store)
    : super(
        store: store,
        key: 'active.v1',
        fromJson: ActiveGame.fromJson,
        toJson: (g) => g.toJson(),
      );

  /// JSON null reads back as "no saved game".
  Future<void> clear() => store.setString(key, 'null');
}
