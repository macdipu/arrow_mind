/// Minimal persistent string storage, so repositories do not depend on a
/// plugin and tests can use [InMemoryKeyValueStore].
abstract interface class KeyValueStore {
  String? getString(String key);

  Future<void> setString(String key, String value);
}

/// Fake store for tests and previews.
class InMemoryKeyValueStore implements KeyValueStore {
  InMemoryKeyValueStore([Map<String, String>? initial])
    : values = {...?initial};

  final Map<String, String> values;

  @override
  String? getString(String key) => values[key];

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}
