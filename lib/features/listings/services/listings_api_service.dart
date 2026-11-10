import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/config/api_endpoints.dart';

/// HTTP layer for listings.
/// Fetches and sends listing data — nothing else.
class ListingsApiService {
  final Dio _dio = Get.find<DioClient>().dio;

  Future<ApiResult<List<dynamic>>> getListings({
    int page = 1,
    int limit = 20,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.listings,
        queryParameters: {
          'page': page,
          'limit': limit,
          ...?filters,
        },
      );
      return ApiResult.success(
        response.data['data'] as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getListingById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.listing(id));
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> createListing(
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _dio.post(ApiEndpoints.listings, data: payload);
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> updateListing(
    String id,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _dio.patch(ApiEndpoints.listing(id), data: payload);
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<void>> deleteListing(String id) async {
    try {
      await _dio.delete(ApiEndpoints.listing(id));
      return ApiResult.success(null);
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getMyListings() async {
    try {
      final response = await _dio.get(ApiEndpoints.myListings);
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }
}
