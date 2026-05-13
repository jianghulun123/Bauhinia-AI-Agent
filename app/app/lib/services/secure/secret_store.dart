import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecretStore {
  final FlutterSecureStorage _storage;

  const SecretStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> save(String key, String value) {
    return _storage.write(key: key, value: value);
  }

  Future<String?> read(String key) {
    if (key.isEmpty) {
      return Future.value(null);
    }
    return _storage.read(key: key);
  }

  Future<void> delete(String key) {
    if (key.isEmpty) {
      return Future.value();
    }
    return _storage.delete(key: key);
  }
}
