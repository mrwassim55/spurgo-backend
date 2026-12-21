import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../utils/app_storage.dart';

/// Reads typed values from the loaded .env file.
/// Call [AppConfig.load] once in [main] before [runApp].
class AppConfig {
  AppConfig._();

  static String? _baseUrlOverride;

  static Future<void> load(String envFile) async {
    print('DEBUG: Loading env file: $envFile');
    await dotenv.load(fileName: envFile);
    print('DEBUG: Loaded keys: ${dotenv.env.keys}');
  }

  static Future<void> loadBaseUrlOverride() async {
    _baseUrlOverride = await AppStorage.getString('api_url_override');
    if (_baseUrlOverride != null && 
        (_baseUrlOverride!.contains('trycloudflare') || 
         _baseUrlOverride!.contains('any-stay-pros-thursday') || 
         _baseUrlOverride!.contains('lhr.life') || 
         _baseUrlOverride!.contains('loca.lt') ||
         _baseUrlOverride!.contains('do3irru0qn2gt6vlj5chfhur') ||
         _baseUrlOverride!.contains('apeyha3ommgdlbqpgtlehgnt'))) {
      print('DEBUG: Clearing legacy dead or outdated URL override');
      await setBaseUrlOverride(null);
    }
    print('DEBUG: Loaded Base URL Override: $_baseUrlOverride');
  }

  static Future<void> setBaseUrlOverride(String? url) async {
    _baseUrlOverride = url;
    if (url == null) {
      await AppStorage.instance.delete(key: 'api_url_override');
    } else {
      await AppStorage.setString('api_url_override', url);
    }
  }

  static String get apiBaseUrl {
    // The backend serves the web build at /app, so its API is always on the same host (no CORS, works on staging too).
    if (kIsWeb && kReleaseMode) return '${Uri.base.origin}/api';
    String url = '';
    if (_baseUrlOverride != null && _baseUrlOverride!.isNotEmpty) {
      url = _baseUrlOverride!;
    } else {
      url = dotenv.env['API_BASE_URL'] ?? 'https://spurgo.io/api';
    }
    // Always enforce HTTPS for the production server
    if (url.startsWith('http://spurgo.io') || url.startsWith('http://apeyha3qmmgdibepgtlchgnt.2.25.8.141.sslip.io')) {
      url = url.replaceFirst('http://', 'https://');
    }
    return url;
  }

  static String get appName => dotenv.env['APP_NAME'] ?? 'Spurgo';

  static String get env => dotenv.env['ENV'] ?? 'dev';

  static bool get isDev => env == 'dev';

  /// External payment gateways for digital goods (unlocks, subscriptions)
  /// are hidden on iOS to comply with App Store Review Guideline 3.1.1.
  static bool get allowInAppCheckout => kIsWeb || !Platform.isIOS;
}
