import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../../../core/config/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class MarketplaceApiService {
  final DioClient _dioClient;

  MarketplaceApiService([DioClient? dioClient])
      : _dioClient = dioClient ??
            (Get.isRegistered<DioClient>() ? Get.find<DioClient>() : DioClient());

  /// Fetch marketplace items with optional filters
  Future<Response> getItems({
    String? search,
    String? make,
    String? category,
    String? condition,
    String? sort,
    int? page,
    int? limit,
  }) async {
    final Map<String, dynamic> queryParams = {};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (make != null && make.trim().isNotEmpty && make != 'الكل' && make != 'All') {
      queryParams['make'] = make.trim();
    }
    if (category != null && category.trim().isNotEmpty && category != 'الكل' && category != 'All') {
      queryParams['category'] = category.trim();
    }
    if (condition != null && condition.trim().isNotEmpty && condition != 'all') {
      queryParams['condition'] = condition.trim();
    }
    if (sort != null && sort.isNotEmpty) {
      queryParams['sort'] = sort;
    }
    if (page != null) queryParams['page'] = page;
    if (limit != null) queryParams['limit'] = limit;

    return await _dioClient.get(
      ApiEndpoints.marketplaceItems,
      queryParameters: queryParams,
    );
  }

  /// Get featured pieces for top carousel / banners
  Future<Response> getFeaturedItems() async {
    return await _dioClient.get(ApiEndpoints.marketplaceFeatured);
  }

  /// Get distinct available categories (managed from admin)
  Future<Response> getCategories({String? scope}) async {
    final Map<String, dynamic> params = {};
    if (scope != null && scope.isNotEmpty) {
      params['scope'] = scope;
    }
    return await _dioClient.get(
      ApiEndpoints.categories,
      queryParameters: params.isNotEmpty ? params : null,
    );
  }

  /// Get distinct makes/brands
  Future<Response> getMakes() async {
    return await _dioClient.get(ApiEndpoints.marketplaceMakes);
  }

  /// Get item details by ID
  Future<Response> getItemDetails(String id) async {
    return await _dioClient.get(ApiEndpoints.marketplaceItem(id));
  }

  /// Submit purchase / interest inquiry for a piece
  Future<Response> submitInquiry({
    required String itemId,
    required String customerName,
    required String customerPhone,
    String? city,
    String? notes,
  }) async {
    return await _dioClient.post(
      ApiEndpoints.marketplaceInquire,
      data: {
        'itemId': itemId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        if (city != null && city.isNotEmpty) 'city': city,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
  }
}

