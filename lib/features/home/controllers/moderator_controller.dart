import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../auth/services/auth_api_service.dart';
import '../../auth/controllers/auth_controller.dart';

class ModeratorController extends GetxController {
  final AuthApiService _apiService = Get.find<AuthApiService>();
  final AuthController authController = Get.find<AuthController>();

  // UI state navigation (Sidebar/Drawer selection index)
  final RxInt selectedViewIndex = 0.obs;

  // Overview Metrics State
  final RxList<dynamic> reports = <dynamic>[].obs;
  final RxBool isReportsLoading = false.obs;

  // Paginated Users State & Search
  final RxList<dynamic> users = <dynamic>[].obs;
  final RxInt currentUsersPage = 1.obs;
  final RxBool hasMoreUsers = true.obs;
  final RxBool isUsersLoading = false.obs;
  final RxInt totalUsersCount = 0.obs;
  final userSearchController = TextEditingController();
  final RxString userSearchQuery = ''.obs;

  // Assigned Matches Tracking State
  final RxList<dynamic> matches = <dynamic>[].obs;
  final RxBool isMatchesLoading = false.obs;

  // Pending Suppliers State
  final RxList<dynamic> pendingSuppliers = <dynamic>[].obs;
  final RxBool isPendingSuppliersLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshAllData();
  }

  Future<void> refreshAllData() async {
    await Future.wait([
      loadReports(),
      loadPendingSuppliers(),
      loadMatches(),
      loadUsers(refresh: true),
    ]);
  }

  // Calculate this week's flags (reports created in last 7 days)
  int get thisWeeksFlagsCount {
    final now = DateTime.now();
    final oneWeekAgo = now.subtract(const Duration(days: 7));
    return reports.where((report) {
      if (report['createdAt'] == null) return false;
      try {
        final createdAt = DateTime.parse(report['createdAt']);
        return createdAt.isAfter(oneWeekAgo);
      } catch (_) {
        return false;
      }
    }).length;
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

  Future<void> loadPendingSuppliers() async {
    isPendingSuppliersLoading.value = true;
    try {
      final result = await _apiService.getPendingSuppliers();
      if (result.isSuccess && result.data != null) {
        pendingSuppliers.assignAll(result.data as List);
      }
    } finally {
      isPendingSuppliersLoading.value = false;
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
        loadUsers(refresh: true);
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

  Future<void> loadMatches() async {
    isMatchesLoading.value = true;
    try {
      final result = await _apiService.getModeratorMatches();
      if (result.isSuccess) {
        matches.assignAll(result.data!);
      }
    } finally {
      isMatchesLoading.value = false;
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
        loadMatches(); // reload to reflect deletions if matches affected
        loadUsers(refresh: true); // reload to reflect any status modifications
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

  void logout() {
    authController.logout();
  }

  @override
  void onClose() {
    userSearchController.dispose();
    _debounceTimer?.cancel();
    super.onClose();
  }
}
