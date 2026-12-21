import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import '../../../core/network/api_result.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/config/api_endpoints.dart';
import 'package:spurgo/core/utils/local_photo.dart';

class ProfileApiService {
  final Dio _dio = Get.find<DioClient>().dio;

  Future<ApiResult<Map<String, dynamic>>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.myProfile,
        data: data,
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> uploadImage(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await photoPart(filePath),
      });

      final response = await _dio.post(
        ApiEndpoints.upload,
        data: formData,
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }
}
