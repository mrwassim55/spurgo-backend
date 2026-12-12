import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/dio_client.dart';

class WorkshopApiService {
  final Dio _dio = Get.find<DioClient>().dio;

  Future<ApiResult<List<Map<String, dynamic>>>> fetchWorkshops({
    String? search,
    String? specialization,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.workshops,
        queryParameters: {
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
          if (specialization != null && specialization.trim().isNotEmpty)
            'specialization': specialization.trim(),
        },
      );
      final list = (response.data as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return ApiResult.success(list, statusCode: response.statusCode);
    } on DioException catch (e) {
      return ApiResult.failure(
        dioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Public scrapyard directory: each yard with its car posts.
  Future<ApiResult<List<Map<String, dynamic>>>> fetchScrapyards() async {
    try {
      final response = await _dio.get(ApiEndpoints.scrapyards);
      final list = (response.data as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return ApiResult.success(list, statusCode: response.statusCode);
    } on DioException catch (e) {
      return ApiResult.failure(
        dioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<ApiResult<void>> sendMessageToWorkshop({
    required String workshopId,
    required String senderName,
    String? senderPhone,
    required String message,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.workshopSendMessage(workshopId),
        data: {
          'senderName': senderName,
          if (senderPhone != null && senderPhone.trim().isNotEmpty)
            'senderPhone': senderPhone.trim(),
          'message': message,
        },
      );
      return ApiResult.success(null, statusCode: response.statusCode);
    } on DioException catch (e) {
      return ApiResult.failure(
        dioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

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
