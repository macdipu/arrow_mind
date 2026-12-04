import 'package:arrow_mind/data/json_repository.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/game_settings.dart';

class SettingsRepository extends JsonRepository<GameSettings> {
  SettingsRepository(KeyValueStore store)
    : super(
        store: store,
        key: 'settings.v1',
        fromJson: GameSettings.fromJson,
        toJson: (s) => s.toJson(),
      );
}
