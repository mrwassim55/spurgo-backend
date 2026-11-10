import 'app_storage.dart';

/// Legacy proxy for AppStorage to maintain backward compatibility.
class TokenStorage {
  TokenStorage._();

  static Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) => AppStorage.saveTokens(access: accessToken, refresh: refreshToken);

  static Future<String?> getAccessToken() => AppStorage.getAccessToken();

  static Future<String?> getRefreshToken() => AppStorage.instance.read(key: AppStorage.refreshKey);

  static Future<void> clear() => AppStorage.clearAll();
}
