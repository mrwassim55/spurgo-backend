import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import '../../../core/network/dio_client.dart';
import '../../../core/config/api_endpoints.dart';

class OfferApiService {
  final Dio _dio = Get.find<DioClient>().dio;

  Future<Response> createOffer(Map<String, dynamic> offerData) async {
    try {
      return await _dio.post(
        ApiEndpoints.offers,
        data: offerData,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Uploads a local photo; returns the stored URL (Cloudinary or the server's /uploads/…).
  Future<String?> uploadPhoto(String filePath) async {
    final form = FormData.fromMap({'file': await MultipartFile.fromFile(filePath, filename: filePath.split('/').last)});
    final res = await _dio.post(ApiEndpoints.upload, data: form);
    final url = res.data is Map ? res.data['url'] : null;
    return url?.toString();
  }

  Future<Response> getMyOffers() async {
    try {
      return await _dio.get(ApiEndpoints.myOffers);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getAllOffers() async {
    try {
      return await _dio.get(ApiEndpoints.offers);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getOffersByRequest(String requestId) async {
    try {
      return await _dio.get('${ApiEndpoints.offersByRequest}/$requestId');
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> deleteOffer(String id) async {
    try {
      return await _dio.delete('${ApiEndpoints.offers}/$id');
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> updateQuantity(String id, int quantity) async {
    try {
      return await _dio.put(
        '${ApiEndpoints.offers}/$id/quantity',
        data: {'quantity': quantity},
      );
    } catch (e) {
      rethrow;
    }
  }

  /// 200 → offer with store visible. 402 (DioException) → data has { plans, pointsCost, points }.
  Future<Response> unlockOffer(String id, {bool usePoints = false}) =>
      _dio.post(ApiEndpoints.offerUnlock(id), data: {if (usePoints) 'method': 'points'});

  Future<Response> completeOffer(String id) => _dio.post(ApiEndpoints.offerComplete(id));

  Future<Response> requestRating(String id) => _dio.post(ApiEndpoints.offerRatingRequest(id));

  Future<Response> rateOffer(String id, int stars, {String? comment}) =>
      _dio.post(ApiEndpoints.offerRate(id), data: {'stars': stars, if (comment != null && comment.isNotEmpty) 'comment': comment});
}
