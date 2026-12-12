import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/dio_client.dart';

class WorkshopApiService {
  final Dio _dio = Get.find<DioClient>().dio;

  Future<ApiResult<Map<String, dynamic>>> fetchMessages() async {
    try {
      final response = await _dio.get(ApiEndpoints.workshopMessages);
      return ApiResult.success(
        Map<String, dynamic>.from(response.data as Map),
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(
        dioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<ApiResult<void>> markRead(String messageId) async {
    try {
      final response =
          await _dio.patch(ApiEndpoints.workshopMessageRead(messageId));
      return ApiResult.success(null, statusCode: response.statusCode);
    } on DioException catch (e) {
      return ApiResult.failure(
        dioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<ApiResult<void>> reply(String messageId, String replyText) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.workshopMessageReply(messageId),
        data: {'reply': replyText},
      );
      return ApiResult.success(null, statusCode: response.statusCode);
    } on DioException catch (e) {
      return ApiResult.failure(
        dioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<ApiResult<void>> deleteMessage(String messageId) async {
    try {
      final response =
          await _dio.delete(ApiEndpoints.workshopMessageDelete(messageId));
      return ApiResult.success(null, statusCode: response.statusCode);
    } on DioException catch (e) {
      return ApiResult.failure(
        dioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }
}
