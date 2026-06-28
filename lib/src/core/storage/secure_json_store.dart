import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureJsonStore {
  const SecureJsonStore(this._storage);

  final FlutterSecureStorage _storage;

  Future<Map<String, Object?>> readMap(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) return <String, Object?>{};

    final decoded = jsonDecode(raw);
    if (decoded is Map) return Map<String, Object?>.from(decoded);
    return <String, Object?>{};
  }

  Future<List<Object?>> readList(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) return <Object?>[];

    final decoded = jsonDecode(raw);
    if (decoded is List) return List<Object?>.from(decoded);
    return <Object?>[];
  }

  Future<void> writeJson(String key, Object? value) {
    return _storage.write(key: key, value: jsonEncode(value));
  }

  Future<void> delete(String key) {
    return _storage.delete(key: key);
  }
}
