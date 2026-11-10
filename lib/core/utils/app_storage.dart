import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppStorage {
  AppStorage._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static const String accessKey = 'spurgo_access_token';
  static const String refreshKey = 'spurgo_refresh_token';

  static FlutterSecureStorage get instance => _storage;

  static Future<void> saveTokens({required String access, String? refresh}) async {
    print('STORAGE: Deleting old tokens before write (cache eviction)...');
    // Delete before write — on Android encryptedSharedPreferences, overwriting
    // can return the old cached value on the next read. Explicit delete forces flush.
    await _storage.delete(key: accessKey);
    if (refresh != null) await _storage.delete(key: refreshKey);

    print('STORAGE: Writing new tokens to disk...');
    await _storage.write(key: accessKey, value: access);
    if (refresh != null) {
      await _storage.write(key: refreshKey, value: refresh);
    }
    print('STORAGE: Token write complete.');
  }

  static Future<String?> getAccessToken() async {
    final t = await _storage.read(key: accessKey);
    print('STORAGE: Reading access token (Found: ${t != null})');
    return t;
  }

  static Future<void> clearAll() async {
    print('STORAGE: Purging all secure data...');
    await _storage.delete(key: accessKey);
    await _storage.delete(key: refreshKey);
    print('STORAGE: Purge complete.');
  }

  static Future<void> setBool(String key, bool value) async {
    await _storage.write(key: key, value: value.toString());
  }

  static Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final val = await _storage.read(key: key);
    if (val == null) return defaultValue;
    return val == 'true';
  }

  static Future<void> setString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  static Future<String?> getString(String key) async {
    return await _storage.read(key: key);
  }
}
