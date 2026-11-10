import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../../../core/network/dio_client.dart';
import '../../../core/config/api_endpoints.dart';

class NotificationApiService {
  final Dio _dio = Get.find<DioClient>().dio;

  Future<Response> createNotification(Map<String, dynamic> data) async {
    try {
      return await _dio.post(
        ApiEndpoints.notifications,
        data: data,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getNotifications({String? type}) async {
    try {
      return await _dio.get(
        ApiEndpoints.notifications,
        queryParameters: type != null ? {'type': type} : null,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> acceptNotification(String id) async {
    try {
      return await _dio.put(ApiEndpoints.acceptNotification(id));
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> declineNotification(String id) async {
    try {
      return await _dio.put(ApiEndpoints.declineNotification(id));
    } catch (e) {
      rethrow;
    }
  }
}
