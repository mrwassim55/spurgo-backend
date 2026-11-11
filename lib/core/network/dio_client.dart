import 'package:dio/dio.dart';
import 'package:get/get.dart' as get_pkg;
import '../config/app_config.dart';
import '../../routes/app_routes.dart';
import '../utils/app_storage.dart';

/// A pre-configured [Dio] instance shared across all API services.
class DioClient {
  late final Dio _dio;

  DioClient() {
    final baseUrl = AppConfig.apiBaseUrl;
    print('NETWORK: DioClient initializing with Base URL: $baseUrl');
    
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Bypass-Tunnel-Reminder': 'true',
        'bypass-tunnel-reminder': 'true',
      },
    ));

    _dio.interceptors.addAll([
      _authInterceptor(),
      if (AppConfig.isDev) LogInterceptor(responseBody: true, requestBody: true),
    ]);
  }

  void updateBaseUrl(String newUrl) {
    _dio.options.baseUrl = newUrl;
    print('NETWORK: Base URL dynamically updated to $newUrl');
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) => 
      _dio.get(path, queryParameters: queryParameters);

  Future<Response> post(String path, {dynamic data}) => 
      _dio.post(path, data: data);

  Future<Response> delete(String path, {dynamic data}) => 
      _dio.delete(path, data: data);

  Dio get dio => _dio;

  InterceptorsWrapper _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await AppStorage.instance.read(key: AppStorage.accessKey);
        if (token != null) {
          print('NETWORK: Attaching token to ${options.path}');
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401) {
          final path = error.requestOptions.path;
          // Do not auto-logout if the 401 is from login/register/otp endpoints
          if (!path.contains('/auth/login') &&
              !path.contains('/auth/register') &&
              !path.contains('/auth/verify-otp') &&
              !path.contains('/auth/resend-otp')) {
            print('NETWORK: 401 Unauthorized detected on protected route $path. Clearing token session...');
            await AppStorage.clearAll();
            get_pkg.Get.offAllNamed(AppRoutes.login);
          }
        }
        handler.next(error);
      },
    );
  }
}
