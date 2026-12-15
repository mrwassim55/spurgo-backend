import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide MultipartFile, FormData;
import '../../../core/network/api_result.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/config/api_endpoints.dart';
import '../../../core/utils/token_storage.dart';

/// HTTP layer for auth.
/// Pure data fetching/sending — zero business logic, zero state.
/// Returns [ApiResult] so controllers handle success/error uniformly.
class AuthApiService {
  final Dio _dio = Get.find<DioClient>().dio;

  Future<ApiResult<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.authLogin,
        data: {'email': email, 'password': password},
      );
      final body = response.data as Map<String, dynamic>;

      // Persist tokens as soon as we have them
      await TokenStorage.saveTokens(
        accessToken: body['accessToken'],
        refreshToken: body['refreshToken'], // Note: Backend currently only returns accessToken, but we keep this for future
      );

      return ApiResult.success(body, statusCode: response.statusCode);
    } on DioException catch (e) {
      print('AUTH_ERROR: Login failed: ${e.message}');
      if (e.response != null) {
        print('AUTH_ERROR: Response data: ${e.response?.data}');
      }
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> register(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.authRegister,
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

  Future<ApiResult<Map<String, dynamic>>> getMe() async {
    try {
      final response = await _dio.get(ApiEndpoints.authMe);
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<void>> deleteAccount() async {
    try {
      await _dio.delete('/users/me');
      return ApiResult.success(null);
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.authLogout);
    } catch (_) {
      // Best-effort: clear local tokens regardless of server response
    } finally {
      await TokenStorage.clear();
    }
  }

  Future<ApiResult<Map<String, dynamic>>> verifyOtp(String email, String code) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.authVerifyOtp,
        data: {
          'email': email,
          'code': code,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> resendOtp(String email) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.authResendOtp,
        data: {
          'email': email,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> forgotPassword(String email) async {
    try {
      final response = await _dio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> verifyResetOtp(String email, String code) async {
    try {
      final response = await _dio.post(
        '/auth/verify-reset-otp',
        data: {'email': email, 'code': code},
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/reset-password',
        data: {
          'resetToken': resetToken,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }


  Future<ApiResult<List<dynamic>>> getPointsHistory() async {
    try {
      final response = await _dio.get(ApiEndpoints.pointsHistory);
      return ApiResult.success(response.data as List<dynamic>, statusCode: response.statusCode);
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getAdminUsers({int page = 1, int limit = 10, String? search}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.adminUsers,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getAdminStats() async {
    try {
      final response = await _dio.get(ApiEndpoints.adminStats);
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> adminUpdatePoints(String userId, int points) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.adminUpdatePoints(userId),
        data: {'points': points},
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> createAdminUser({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiEndpoints.users}/admin/users/create',
        data: {
          'email': email,
          'password': password,
          'fullName': fullName,
          'role': role,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getAdminMatches() async {
    try {
      final response = await _dio.get('${ApiEndpoints.users}/admin/matches');
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> adminUpdateRole(String userId, String role) async {
    try {
      final response = await _dio.post(
        '${ApiEndpoints.users}/admin/users/$userId/role',
        data: {'role': role},
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> adminDeleteMatch(String matchId) async {
    try {
      final response = await _dio.delete(
        '${ApiEndpoints.users}/admin/matches/$matchId',
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> submitReport({
    required String targetType,
    required String targetId,
    String? description,
  }) async {
    try {
      final response = await _dio.post(
        '/reports',
        data: {
          'targetType': targetType,
          'targetId': targetId,
          if (description != null && description.isNotEmpty) 'description': description,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getReports() async {
    try {
      final response = await _dio.get('/reports');
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getPaymentPlans() async {
    try {
      final response = await _dio.get('/payments/plans');
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> initiatePayment({
    required String planId,
    double? amountLYD,
    int? points,
    String? phone,
    String? paymentMethod,
  }) async {
    try {
      final response = await _dio.post(
        '/payments/initiate',
        data: {
          'planId': planId,
          if (amountLYD != null) 'amountLYD': amountLYD,
          if (points != null) 'points': points,
          if (phone != null) 'phone': phone,
          if (paymentMethod != null) 'paymentMethod': paymentMethod,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> verifyPayment({
    required String customRef,
    String? otp,
    String? identityCard,
    String? phone,
  }) async {
    try {
      final response = await _dio.post(
        '/payments/verify/$customRef',
        data: {
          if (otp != null) 'otp': otp,
          if (identityCard != null) 'identityCard': identityCard,
          if (phone != null) 'phone': phone,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getPaymentStatus(String customRef) async {
    try {
      final response = await _dio.get('/payments/status/$customRef');
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> deleteReportedItem(String reportId) async {
    try {
      final response = await _dio.delete('/reports/$reportId');
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> dismissReport(String reportId) async {
    try {
      final response = await _dio.delete('/reports/$reportId/dismiss');
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getModerators() async {
    try {
      final response = await _dio.get('${ApiEndpoints.users}/admin/moderators');
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> assignMatchToModerator(String matchId, String? moderatorId) async {
    try {
      final response = await _dio.post(
        '${ApiEndpoints.users}/admin/matches/$matchId/assign',
        data: {'moderatorId': moderatorId},
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getModeratorMatches() async {
    try {
      final response = await _dio.get('${ApiEndpoints.users}/moderator/matches');
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getStaffMatches() async {
    try {
      final response = await _dio.get('${ApiEndpoints.users}/staff/matches');
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getPointsConfig() async {
    try {
      final response = await _dio.get(ApiEndpoints.adminPointsConfig);
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> updatePointsConfig({
    required int signupPoints,
    required int consumptionRate,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.adminPointsConfig,
        data: {
          'signupPoints': signupPoints,
          'consumptionRate': consumptionRate,
        },
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> toggleUserActive(String userId, bool isActive) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.adminToggleActive(userId),
        data: {'isActive': isActive},
      );
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<dynamic>> getAdminNotifications({int? page, int? limit}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;
      final response = await _dio.get(
        ApiEndpoints.adminNotifications,
        queryParameters: queryParams,
      );
      return ApiResult.success(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> markAllAdminNotificationsRead() async {
    try {
      final response = await _dio.post(ApiEndpoints.adminNotificationsReadAll);
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> uploadSupplierDocuments(List<File> files) async {
    try {
      final documentUrls = <String>[];

      for (final f in files) {
        final filename = f.path.split(RegExp(r'[/\\]')).last;
        final fileFormData = FormData.fromMap({
          'file': await MultipartFile.fromFile(
            f.path,
            filename: filename,
          ),
        });

        final uploadResponse = await _dio.post(
          ApiEndpoints.upload,
          data: fileFormData,
        );

        if (uploadResponse.data != null && uploadResponse.data['url'] != null) {
          documentUrls.add(uploadResponse.data['url'].toString());
        }
      }

      if (documentUrls.isEmpty) {
        return ApiResult.failure('Failed to upload document files');
      }

      try {
        final response = await _dio.patch(
          ApiEndpoints.myProfile,
          data: {'verificationDocuments': documentUrls},
        );

        return ApiResult.success(
          response.data as Map<String, dynamic>,
          statusCode: response.statusCode,
        );
      } catch (_) {
        final response = await _dio.post(
          ApiEndpoints.supplierDocuments,
          data: {'verificationDocuments': documentUrls},
        );

        return ApiResult.success(
          response.data as Map<String, dynamic>,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<List<dynamic>>> getPendingSuppliers() async {
    try {
      final response = await _dio.get(ApiEndpoints.adminPendingSuppliers);
      return ApiResult.success(
        response.data as List<dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> approveSupplier(String userId) async {
    try {
      final response = await _dio.patch(ApiEndpoints.adminApproveSupplier(userId));
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> rejectSupplier(String userId) async {
    try {
      final response = await _dio.patch(ApiEndpoints.adminRejectSupplier(userId));
      return ApiResult.success(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResult.failure(dioErrorMessage(e), statusCode: e.response?.statusCode);
    }
  }
}
