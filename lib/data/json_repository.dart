import 'dart:convert';

import 'package:arrow_mind/data/key_value_store.dart';

/// Loads and saves one JSON object under one key. Corrupt data reads as
/// null so callers fall back to defaults instead of crashing (BRD 12).
class JsonRepository<T> {
  JsonRepository({
    required this.store,
    required this.key,
    required this.fromJson,
    required this.toJson,
  });

  final KeyValueStore store;
  final String key;
  final T Function(Map<String, Object?> json) fromJson;
  final Map<String, Object?> Function(T value) toJson;

  T? load() {
    final raw = store.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, Object?> ? fromJson(decoded) : null;
    } on Object {
      return null;
    }
  }

  Future<void> save(T value) => store.setString(key, jsonEncode(toJson(value)));
}
