import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/notification_model.dart';
import '../services/notification_api_service.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/widgets/common_widgets.dart';

class NotificationsController extends GetxController {
  final NotificationApiService _apiService = Get.put(NotificationApiService());

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxList<NotificationModel> myMatches = <NotificationModel>[].obs;
  final RxBool isMatchesLoading = false.obs;
  final RxBool isActionLoading = false.obs;

  final RxString selectedFilter = 'all'.obs;

  List<NotificationModel> get filteredNotifications {
    final filter = selectedFilter.value;
    if (filter == 'pending') {
      return notifications.where((n) => n.status.toLowerCase() == 'pending').toList();
    } else if (filter == 'accepted') {
      return notifications.where((n) => n.status.toLowerCase() == 'accepted').toList();
    } else if (filter == 'declined') {
      return notifications.where((n) => n.status.toLowerCase() == 'declined').toList();
    }
    return notifications;
  }

  int get countAll => notifications.length;
  int get countPending => notifications.where((n) => n.status.toLowerCase() == 'pending').length;
  int get countAccepted => notifications.where((n) => n.status.toLowerCase() == 'accepted').length;
  int get countDeclined => notifications.where((n) => n.status.toLowerCase() == 'declined').length;

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
    fetchMyMatches();
  }

  Future<void> fetchNotifications() async {
    if (!Get.isRegistered<AuthController>() || Get.find<AuthController>().currentUser.value == null) {
      return;
    }
    try {
      isLoading.value = true;
      final response = await _apiService.getNotifications();
      if (response.statusCode == 200 && response.data is List) {
        final List<dynamic> data = response.data;
        final parsed = <NotificationModel>[];
        for (final json in data) {
          try {
            if (json is Map<String, dynamic>) {
              parsed.add(NotificationModel.fromJson(json));
            }
          } catch (e) {
            debugPrint('⚠️ [NotificationsController] Error parsing notification item: $e');
          }
        }
        notifications.assignAll(parsed);
      }
    } catch (e) {
      debugPrint('❌ [NotificationsController] Error fetching notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMyMatches() async {
    if (!Get.isRegistered<AuthController>() || Get.find<AuthController>().currentUser.value == null) {
      return;
    }
    try {
      isMatchesLoading.value = true;
      final response = await _apiService.getNotifications(type: 'all');
      if (response.statusCode == 200 && response.data is List) {
        final List<dynamic> data = response.data;
        final parsed = <NotificationModel>[];
        for (final json in data) {
          try {
            if (json is Map<String, dynamic>) {
              parsed.add(NotificationModel.fromJson(json));
            }
          } catch (e) {
            debugPrint('⚠️ [NotificationsController] Error parsing match item: $e');
          }
        }
        myMatches.assignAll(parsed);
      }
    } catch (e) {
      debugPrint('❌ [NotificationsController] Error fetching my matches: $e');
    } finally {
      isMatchesLoading.value = false;
    }
  }

  Future<bool> sendMatchRequest({
    required String receiverId,
    String? requestId,
    String? offerId,
    String? message,
  }) async {
    if (isActionLoading.value) return false;
    isActionLoading.value = true;

    try {
      Get.dialog(
        const LoadingWidget(),
        barrierDismissible: false,
      );

      final payload = {
        'receiverId': receiverId,
        if (requestId != null) 'requestId': requestId,
        if (offerId != null) 'offerId': offerId,
        if (message != null) 'message': message,
      };

      final response = await _apiService.createNotification(payload);

      if (Get.isDialogOpen ?? false) Get.back();

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          'match_request_sent_title'.tr,
          'match_request_sent_desc'.tr,
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 16,
          icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 28),
        );
        isActionLoading.value = false;
        return true;
      }
      isActionLoading.value = false;
      return false;
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      isActionLoading.value = false;
      Get.snackbar(
        'match_request_failed_title'.tr,
        'match_request_failed_desc'.trParams({'error': e.toString()}),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
      );
      return false;
    }
  }

  Future<void> acceptMatch(String id) async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      Get.dialog(
        const LoadingWidget(),
        barrierDismissible: false,
      );

      final response = await _apiService.acceptNotification(id);

      if (Get.isDialogOpen ?? false) Get.back();
      isActionLoading.value = false;

      if (response.statusCode == 200) {
        Get.snackbar(
          'match_accepted_title'.tr,
          'match_accepted_desc'.tr,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 16,
          icon: const Icon(Icons.handshake_rounded, color: Colors.white, size: 28),
        );

        // Re-fetch everything to ensure complete synchronization across active, pending, history, track
        fetchNotifications();
        fetchMyMatches();
        
        if (Get.isRegistered<RequestsController>()) {
          Get.find<RequestsController>().fetchMyRequests();
        }
        if (Get.isRegistered<OffersController>()) {
          Get.find<OffersController>().fetchMyOffers();
          Get.find<OffersController>().fetchOffersForCustomerRequests();
        }
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      isActionLoading.value = false;
      Get.snackbar(
        'failed_to_accept_title'.tr,
        'error_occurred'.trParams({'error': e.toString()}),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> declineMatch(String id) async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      Get.dialog(
        const LoadingWidget(),
        barrierDismissible: false,
      );

      final response = await _apiService.declineNotification(id);

      if (Get.isDialogOpen ?? false) Get.back();
      isActionLoading.value = false;

      if (response.statusCode == 200) {
        Get.snackbar(
          'match_declined_title'.tr,
          'match_declined_desc'.tr,
          backgroundColor: Colors.grey.shade800,
          colorText: Colors.white,
        );
        fetchNotifications();
        fetchMyMatches();
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      isActionLoading.value = false;
      Get.snackbar(
        'failed_to_decline_title'.tr,
        'error_occurred'.trParams({'error': e.toString()}),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
