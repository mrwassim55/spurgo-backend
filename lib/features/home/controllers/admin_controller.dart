import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../auth/services/auth_api_service.dart';
import '../../auth/controllers/auth_controller.dart';

class AdminController extends GetxController {
  final AuthApiService _apiService = Get.find<AuthApiService>();
  final AuthController authController = Get.find<AuthController>();

  // UI state navigation (Sidebar/Drawer selection index)
  final RxInt selectedViewIndex = 0.obs;

  // Overview / Stats State
  final RxMap<String, dynamic> stats = <String, dynamic>{}.obs;
  final RxBool isStatsLoading = false.obs;

  // Paginated Users State & Search
  final RxList<dynamic> users = <dynamic>[].obs;
  final RxInt currentUsersPage = 1.obs;
  final RxBool hasMoreUsers = true.obs;
  final RxBool isUsersLoading = false.obs;
  final RxInt totalUsersCount = 0.obs;
  final userSearchController = TextEditingController();
  final RxString userSearchQuery = ''.obs;

  // Staff / Moderator Creation State
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final RxString selectedRole = 'moderator'.obs; // 'moderator' or 'staff'
  final RxBool isCreatingUser = false.obs;

  // Points Config State
  final signupPointsController = TextEditingController();
  final consumptionRateController = TextEditingController();
  final RxBool isPointsConfigLoading = false.obs;
  final RxBool isPointsConfigSaving = false.obs;

  // Matches Tracking State
  final RxList<dynamic> matches = <dynamic>[].obs;
  final RxBool isMatchesLoading = false.obs;

  // Flags / Reports State
  final RxList<dynamic> reports = <dynamic>[].obs;
  final RxBool isReportsLoading = false.obs;

  // Moderators list for dropdown
  final RxList<dynamic> moderators = <dynamic>[].obs;
  final RxBool isModeratorsLoading = false.obs;

  // Notifications Hub State
  final RxList<dynamic> adminNotifications = <dynamic>[].obs;
  final RxInt unreadNotificationsCount = 0.obs;
  final RxBool isAdminNotificationsLoading = false.obs;

  // New paginated variables
  final RxList<dynamic> paginatedNotifications = <dynamic>[].obs;
  final RxInt notificationsPage = 1.obs;
  final RxBool hasMoreNotifications = true.obs;
  final RxBool isLoadMoreLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Fetch initial admin overview stats
    fetchStats();
    // Fetch points configuration settings
    fetchPointsConfig();
    // Load first page of users
    loadUsers(refresh: true);
    // Load matches
    loadMatches();
    // Load flags/reports
    loadReports();
    // Load moderators for matching assignments
    loadModerators();
    // Load notifications
    loadAdminNotifications();
  }

  Future<void> fetchStats() async {
    isStatsLoading.value = true;
    try {
      final result = await _apiService.getAdminStats();
      if (result.isSuccess) {
        stats.assignAll(result.data!);
      }
      loadAdminNotifications();
    } finally {
      isStatsLoading.value = false;
    }
  }

  Future<void> loadUsers({bool refresh = false}) async {
    if (isUsersLoading.value) return;

    if (refresh) {
      currentUsersPage.value = 1;
      users.clear();
      hasMoreUsers.value = true;
    }

    if (!hasMoreUsers.value) return;

    isUsersLoading.value = true;
    try {
      final result = await _apiService.getAdminUsers(
        page: currentUsersPage.value,
        limit: 10,
        search: userSearchQuery.value,
      );

      if (result.isSuccess) {
        final data = result.data!;
        final List<dynamic> fetchedUsers = data['users'] ?? [];
        totalUsersCount.value = data['total'] ?? 0;

        if (fetchedUsers.isEmpty || fetchedUsers.length < 10) {
          hasMoreUsers.value = false;
        }

        users.addAll(fetchedUsers);
        currentUsersPage.value++;
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to load users',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isUsersLoading.value = false;
    }
  }

  Timer? _debounceTimer;

  void triggerUserSearch(String query) {
    userSearchQuery.value = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      loadUsers(refresh: true);
    });
  }

  Future<void> updatePoints(String userId, int points) async {
    isUsersLoading.value = true;
    try {
      final result = await _apiService.adminUpdatePoints(userId, points);
      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'Updated user points successfully!',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        // Refresh the first page and fetch stats again
        loadUsers(refresh: true);
        fetchStats();
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to update user points',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isUsersLoading.value = false;
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    isUsersLoading.value = true;
    try {
      final result = await _apiService.adminUpdateRole(userId, role);
      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'Successfully changed user role to $role!',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        // Refresh the users list and overview metrics
        loadUsers(refresh: true);
        fetchStats();
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to change user role',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isUsersLoading.value = false;
    }
  }

  Future<void> createStaffUser() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final name = nameController.text.trim();
    final role = selectedRole.value;

    if (email.isEmpty || password.isEmpty || name.isEmpty) {
      Get.snackbar(
        'Required Fields',
        'Please fill in all the details',
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
      );
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Invalid Email Address',
        'Please enter a valid email address',
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    if (password.length < 6) {
      Get.snackbar(
        'Weak Password',
        'Password must be at least 6 characters long',
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    isCreatingUser.value = true;
    try {
      final result = await _apiService.createAdminUser(
        email: email,
        password: password,
        fullName: name,
        role: role,
      );

      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'Successfully created $role!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        emailController.clear();
        passwordController.clear();
        nameController.clear();
        loadUsers(refresh: true); // Reload users
        fetchStats(); // Update metrics
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to create user',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isCreatingUser.value = false;
    }
  }

  Future<void> loadMatches() async {
    isMatchesLoading.value = true;
    try {
      final result = await _apiService.getAdminMatches();
      if (result.isSuccess) {
        matches.assignAll(result.data!);
      }
    } finally {
      isMatchesLoading.value = false;
    }
  }

  Future<void> deleteMatch(String matchId) async {
    isMatchesLoading.value = true;
    try {
      final result = await _apiService.adminDeleteMatch(matchId);
      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'Successfully deleted match and notified users!',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        loadMatches();
        fetchStats();
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to delete match',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isMatchesLoading.value = false;
    }
  }

  void logout() {
    authController.logout();
  }

  Future<void> loadReports() async {
    isReportsLoading.value = true;
    try {
      final result = await _apiService.getReports();
      if (result.isSuccess) {
        reports.assignAll(result.data!);
      }
    } finally {
      isReportsLoading.value = false;
    }
  }

  Future<void> loadModerators() async {
    isModeratorsLoading.value = true;
    try {
      final result = await _apiService.getModerators();
      if (result.isSuccess) {
        moderators.assignAll(result.data!);
      }
    } finally {
      isModeratorsLoading.value = false;
    }
  }

  Future<void> assignMatch(String matchId, String? moderatorId) async {
    try {
      final result = await _apiService.assignMatchToModerator(matchId, moderatorId);
      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'Successfully assigned match to moderator!',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        loadMatches();
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to assign match',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> deleteReportedItem(String reportId) async {
    isReportsLoading.value = true;
    try {
      final result = await _apiService.deleteReportedItem(reportId);
      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'Reported item has been deleted cleanly.',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        loadReports();
        loadMatches(); // might clean matches
        fetchStats(); // update overview
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to delete reported item',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isReportsLoading.value = false;
    }
  }

  Future<void> dismissReport(String reportId) async {
    isReportsLoading.value = true;
    try {
      final result = await _apiService.dismissReport(reportId);
      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'Report dismissed successfully.',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        loadReports();
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to dismiss report',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isReportsLoading.value = false;
    }
  }

  Future<void> fetchPointsConfig() async {
    isPointsConfigLoading.value = true;
    try {
      final result = await _apiService.getPointsConfig();
      if (result.isSuccess) {
        final data = result.data!;
        signupPointsController.text = (data['signupPoints'] ?? 100).toString();
        consumptionRateController.text = (data['consumptionRate'] ?? 25).toString();
      }
    } finally {
      isPointsConfigLoading.value = false;
    }
  }

  Future<void> updatePointsConfig() async {
    final signupPointsText = signupPointsController.text.trim();
    final consumptionRateText = consumptionRateController.text.trim();

    if (signupPointsText.isEmpty || consumptionRateText.isEmpty) {
      Get.snackbar(
        'Required Fields',
        'Please fill in all setting fields',
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
      );
      return;
    }

    final signupPoints = int.tryParse(signupPointsText);
    final consumptionRate = int.tryParse(consumptionRateText);

    if (signupPoints == null || consumptionRate == null || signupPoints < 0 || consumptionRate < 0) {
      Get.snackbar(
        'Invalid Value',
        'Please enter valid non-negative integers',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isPointsConfigSaving.value = true;
    try {
      final result = await _apiService.updatePointsConfig(
        signupPoints: signupPoints,
        consumptionRate: consumptionRate,
      );

      if (result.isSuccess) {
        Get.snackbar(
          'Success',
          'System settings updated successfully!',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        fetchPointsConfig();
        fetchStats();
      } else {
        Get.snackbar(
          'Error',
          result.error ?? 'Failed to update settings',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isPointsConfigSaving.value = false;
    }
  }

  Future<void> loadAdminNotifications() async {
    isAdminNotificationsLoading.value = true;
    try {
      final result = await _apiService.getAdminNotifications(page: 1, limit: 1);
      if (result.isSuccess) {
        final dataMap = result.data;
        if (dataMap is Map<String, dynamic> && dataMap.containsKey('unreadCount')) {
          unreadNotificationsCount.value = dataMap['unreadCount'] ?? 0;
        } else if (dataMap is List) {
          unreadNotificationsCount.value = dataMap.where((n) {
            final isReadVal = n['isRead'];
            return isReadVal == false || isReadVal == 0 || isReadVal.toString() == 'false';
          }).length;
        }
      }
    } finally {
      isAdminNotificationsLoading.value = false;
    }
  }

  Future<void> refreshNotificationsList() async {
    notificationsPage.value = 1;
    hasMoreNotifications.value = true;
    await loadMoreNotificationsList(clear: true);
  }

  Future<void> loadMoreNotificationsList({bool clear = false}) async {
    if (!hasMoreNotifications.value && !clear) return;
    if (clear) {
      isAdminNotificationsLoading.value = true;
    } else {
      isLoadMoreLoading.value = true;
    }

    try {
      final result = await _apiService.getAdminNotifications(
        page: notificationsPage.value,
        limit: 10,
      );
      if (result.isSuccess) {
        final dataMap = result.data;
        List<dynamic> list = [];
        int total = 0;
        int unread = 0;

        if (dataMap is Map<String, dynamic>) {
          list = dataMap['data'] ?? [];
          total = dataMap['total'] ?? 0;
          unread = dataMap['unreadCount'] ?? 0;
        } else if (dataMap is List) {
          list = dataMap;
          total = dataMap.length;
          unread = dataMap.where((n) {
            final isReadVal = n['isRead'];
            return isReadVal == false || isReadVal == 0 || isReadVal.toString() == 'false';
          }).length;
        }

        // Deep copy maps to allow mutation of 'isRead'
        final copiedList = list.map((item) {
          if (item is Map) {
            return Map<String, dynamic>.from(item);
          }
          return item;
        }).toList();

        if (clear) {
          paginatedNotifications.assignAll(copiedList);
        } else {
          paginatedNotifications.addAll(copiedList);
        }

        unreadNotificationsCount.value = unread;
        
        if (list.length < 10 || paginatedNotifications.length >= total) {
          hasMoreNotifications.value = false;
        } else {
          notificationsPage.value++;
        }
      }
    } finally {
      isAdminNotificationsLoading.value = false;
      isLoadMoreLoading.value = false;
    }
  }

  Future<void> markAllNotificationsRead() async {
    try {
      final result = await _apiService.markAllAdminNotificationsRead();
      if (result.isSuccess) {
        Get.snackbar(
          'success'.tr,
          'Notifications marked read successfully.',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        unreadNotificationsCount.value = 0;
        for (var notif in paginatedNotifications) {
          if (notif is Map<String, dynamic>) {
            notif['isRead'] = true;
          }
        }
        paginatedNotifications.refresh();
      } else {
        Get.snackbar(
          'error'.tr,
          result.error ?? 'Failed to mark notifications read',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> toggleUserActive(String userId, bool isActive) async {
    isUsersLoading.value = true;
    try {
      final result = await _apiService.toggleUserActive(userId, isActive);
      if (result.isSuccess) {
        Get.snackbar(
          'success'.tr,
          isActive ? 'User access restored successfully!' : 'User access revoked successfully!',
          backgroundColor: const Color(0xFFFF7A00),
          colorText: Colors.white,
        );
        loadUsers(refresh: true);
        fetchStats();
      } else {
        Get.snackbar(
          'error'.tr,
          result.error ?? 'Failed to update user active status',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isUsersLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    userSearchController.dispose();
    signupPointsController.dispose();
    consumptionRateController.dispose();
    _debounceTimer?.cancel();
    super.onClose();
  }
}
