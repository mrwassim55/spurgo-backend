import 'dart:async';
import 'package:get/get.dart';
import '../../auth/services/auth_api_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../requests/services/request_api_service.dart';

class StaffController extends GetxController {
  final AuthApiService _apiService = Get.find<AuthApiService>();
  final AuthController authController = Get.find<AuthController>();

  final RequestApiService _requestsApi = Get.find<RequestApiService>();

  // Agent (مندوب) requests: every new request with its target stores, offers and follow-up log.
  final RxList<Map<String, dynamic>> requests = <Map<String, dynamic>>[].obs;
  final RxBool isRequestsLoading = false.obs;
  final RxBool showClosed = false.obs;

  // Matches Tracking State
  final RxList<dynamic> matches = <dynamic>[].obs;
  final RxBool isMatchesLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadRequests();
    loadMatches();
  }

  Future<void> loadRequests() async {
    isRequestsLoading.value = true;
    try {
      final res = await _requestsApi.getAgentRequests(all: showClosed.value);
      requests.assignAll((res.data as List).map((e) => Map<String, dynamic>.from(e as Map)));
    } catch (e) {
      print('AGENT: loadRequests error: $e');
    } finally {
      isRequestsLoading.value = false;
    }
  }

  Map<String, dynamic>? requestById(String id) => requests.firstWhereOrNull((r) => r['id'] == id);

  Future<void> addTarget(String requestId, String supplierId) async {
    await _requestsApi.addTarget(requestId, supplierId);
    await loadRequests();
  }

  Future<void> addLog(String requestId, String type, String note) async {
    await _requestsApi.addLog(requestId, type, note);
    await loadRequests();
  }

  Future<List<Map<String, dynamic>>> searchStores(String query) async {
    final res = await _requestsApi.searchStores(query);
    return ((res.data['users'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> loadMatches() async {
    isMatchesLoading.value = true;
    try {
      final result = await _apiService.getStaffMatches();
      if (result.isSuccess) {
        matches.assignAll(result.data!);
      }
    } finally {
      isMatchesLoading.value = false;
    }
  }

  void logout() {
    authController.logout();
  }
}
