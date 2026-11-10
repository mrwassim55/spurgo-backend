import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/config/api_endpoints.dart';

class RequestApiService {
  final DioClient _dioClient;

  RequestApiService(this._dioClient);

  Future<Response> createRequest(Map<String, dynamic> requestData) async {
    try {
      return await _dioClient.post(
        ApiEndpoints.requests,
        data: requestData,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getMyRequests() async {
    try {
      return await _dioClient.get(ApiEndpoints.myRequests);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getAllRequests() async {
    try {
      return await _dioClient.get(ApiEndpoints.requests);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> deleteRequest(String id) async {
    try {
      return await _dioClient.delete('${ApiEndpoints.requests}/$id');
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> uploadImage(String filePath) async {
    try {
      final fileName = filePath.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });
      return await _dioClient.post(
        ApiEndpoints.upload,
        data: formData,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Store side
  Future<Response> getTargetedRequests() => _dioClient.get(ApiEndpoints.targetedRequests);

  /// action: 'decline' | 'unavailable'
  Future<Response> respondToRequest(String id, String action) =>
      _dioClient.post(ApiEndpoints.requestRespond(id), data: {'action': action});

  // Agent (staff) side
  Future<Response> getAgentRequests({bool all = false}) =>
      _dioClient.get(ApiEndpoints.agentRequests, queryParameters: all ? {'all': '1'} : null);

  Future<Response> addTarget(String requestId, String supplierId) =>
      _dioClient.post(ApiEndpoints.requestTargets(requestId), data: {'supplierId': supplierId});

  /// type: 'store_contact' | 'customer_contact' | 'update' (update also notifies the customer)
  Future<Response> addLog(String requestId, String type, String note) =>
      _dioClient.post(ApiEndpoints.requestLogs(requestId), data: {'type': type, 'note': note});

  Future<Response> searchStores(String query) => _dioClient.get(
        ApiEndpoints.adminUsers,
        queryParameters: {'role': 'supplier', 'search': query, 'limit': '15'},
      );
}
