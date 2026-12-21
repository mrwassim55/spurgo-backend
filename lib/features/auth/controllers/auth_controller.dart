import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/auth_api_service.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/user_model.dart';
import '../../home/controllers/dashboard_controller.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../../core/utils/token_storage.dart';
import '../../../core/utils/app_storage.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/web/web_shell.dart';

/// Manages auth state and orchestrates UI ↔ API flow.
class AuthController extends GetxController {
  final AuthApiService _authService = Get.find<AuthApiService>();

  // ── Reactive state ────────────────────────────────────────
  final isLoading = false.obs;
  final currentUser = Rxn<UserModel>();

  // ── Auth actions ──────────────────────────────────────────

  Future<void> login({required String email, required String password}) async {
    if (isLoading.value) return;
    // Step 1: Wipe any stale in-memory user before we start
    currentUser.value = null;

    final cleanEmail = email.trim().toLowerCase();

    isLoading.value = true;
    try {
      final result = await _authService.login(email: cleanEmail, password: password);

      if (!result.isSuccess) {
        isLoading.value = false;
        if (result.error == 'EMAIL_NOT_VERIFIED') {
          AppSnackbar.error('Please verify your email address.');
          Get.offNamed(AppRoutes.otpVerification, arguments: cleanEmail);
        } else if (result.error == 'SUPPLIER_REJECTED') {
          Get.dialog(
            AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.cancel_outlined, color: Colors.red),
                  SizedBox(width: 10),
                  Text('Registration Rejected', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              content: const Text(
                'Your supplier verification request was not approved. Please contact support for details.',
                style: TextStyle(height: 1.4),
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Get.back(),
                  child: const Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        } else {
          AppSnackbar.error(result.error!);
        }
        return;
      }

      // Step 2: Token is now saved on disk. Re-fetch the profile to guarantee
      // currentUser always reflects the NEWLY authenticated account — not a
      // cached object from the login response payload.
      print('AUTH: Token stored. Re-fetching fresh profile via /auth/me...');
      final meResult = await _authService.getMe();
      isLoading.value = false;

      if (meResult.isSuccess) {
        try {
          currentUser.value = UserModel.fromJson(meResult.data!);
          print('AUTH: Login confirmed. Role: ${currentUser.value?.role}, Email: ${currentUser.value?.email}');
          await _routeUserAfterAuth();
        } catch (e) {
          print('AUTH: Profile parsing failed: $e');
          await TokenStorage.clear();
          AppSnackbar.error('Login failed: invalid profile payload received from server.');
        }
      } else {
        print('AUTH: Profile fetch after login failed. Aborting.');
        await TokenStorage.clear();
        AppSnackbar.error('Login failed. Please try again.');
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Login failed: ${e.toString()}');
    }
  }

  Future<void> register(Map<String, dynamic> data) async {
    if (isLoading.value) return;
    if (data['email'] != null) {
      final cleaned = (data['email'] as String).trim().toLowerCase();
      if (cleaned.isEmpty) {
        data.remove('email');
      } else {
        data['email'] = cleaned;
      }
    }
    isLoading.value = true;
    try {
      final result = await _authService.register(data);
      isLoading.value = false;

      if (result.isSuccess) {
        AppSnackbar.success('otp_sent_whatsapp'.tr);
        final verificationKey = result.data?['email']?.toString() ??
            data['email']?.toString() ??
            data['phoneNumber']?.toString() ??
            '';
        Get.offNamed(AppRoutes.otpVerification, arguments: verificationKey);
      } else {
        AppSnackbar.error(result.error!);
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Registration failed: ${e.toString()}');
    }
  }

  Future<bool> refreshProfile() async {
    try {
      final result = await _authService.getMe();
      if (result.isSuccess && result.data != null) {
        currentUser.value = UserModel.fromJson(result.data!);
        return true;
      }
    } catch (e) {
      print('AUTH: refreshProfile error: $e');
    }
    return false;
  }

  Future<void> checkSession() async {
    final token = await TokenStorage.getAccessToken();
    
    if (token == null) {
      if (kIsWeb) {
        // No intro slides in the browser: the landing page did that. Sign-up still asks for the role.
        Get.offAllNamed(WebLink.take(signedIn: false) ?? AppRoutes.login);
        return;
      }
      final onboardingCompleted = await AppStorage.getBool('onboarding_completed', defaultValue: false);
      if (onboardingCompleted) {
        Get.offAllNamed(AppRoutes.login);
      } else {
        Get.offAllNamed(AppRoutes.onboarding);
      }
      return;
    }

    final result = await _authService.getMe();
    if (result.isSuccess) {
      try {
        currentUser.value = UserModel.fromJson(result.data!);
        print('AUTH: Session verified. User: ${currentUser.value?.email}, Role: ${currentUser.value?.role}');
        await _routeUserAfterAuth();
      } catch (e) {
        print('AUTH: Session profile parsing error: $e.');
        await _routeUserAfterAuth();
      }
    } else {
      // 404 = the account behind this token doesn't exist on this server (deleted, or a token from
      // another environment): the session is dead, so sign out instead of keeping it.
      if (result.statusCode == 401 || result.statusCode == 403 || result.statusCode == 404) {
        print('AUTH: Session unauthorized (Code: ${result.statusCode}). Clearing session.');
        await logout();
      } else {
        print('AUTH: Temporary network failure during session check (Code: ${result.statusCode}). Retaining session.');
        if (kIsWeb) {
          // A refresh during a server restart: the role is still unknown, so wait on the splash instead of
          // opening the wrong dashboard.
          await Future.delayed(const Duration(seconds: 3));
          return checkSession();
        }
        await _routeUserAfterAuth();
      }
    }
  }

  Future<void> logout() async {
    print('AUTH: Initiating total session termination...');
    isLoading.value = true;
    
    try {
      // While still signed in: stop this phone receiving the account's pushes.
      if (Get.isRegistered<FcmService>()) await Get.find<FcmService>().unregister();
      await _authService.logout();
    } catch (e) {
      print('AUTH: API Logout failed, proceeding with deep local cleanup...');
    } finally {
      // 1. Wipe Disk
      await TokenStorage.clear();
      
      // 2. Reset Auth State
      currentUser.value = null;
      
      // 3. Dismiss any active dialogs / popups
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      // 4. Reset Dashboard & feature controller caches so no previous account data leaks
      try {
        if (Get.isRegistered<RequestsController>()) {
          Get.find<RequestsController>().clear();
        }
        if (Get.isRegistered<OffersController>()) {
          Get.find<OffersController>().clear();
        }
        if (Get.isRegistered<DashboardController>()) {
          final dashboardController = Get.find<DashboardController>();
          dashboardController.changeIndex(0);
        }
      } catch (_) {}

      isLoading.value = false;
      
      print('AUTH: Cleanup complete. Redirecting.');
      
      // 4. Nuclear Redirect
      final onboardingCompleted = await AppStorage.getBool('onboarding_completed', defaultValue: false);
      if (onboardingCompleted || kIsWeb) {
        Get.offAllNamed(AppRoutes.login);
      } else {
        Get.offAllNamed(AppRoutes.onboarding);
      }
    }
  }

  Future<void> _routeUserAfterAuth() async {
    // Sync FCM Push Token upon successful authentication routing
    try {
      if (Get.isRegistered<FcmService>()) {
        Get.find<FcmService>().syncCurrentToken();
      }
    } catch (_) {}

    final user = currentUser.value;
    final role = user?.role;
    if (role == 'admin' || role == 'moderator' || role == 'staff' || role == 'supplier') {
      _openDashboard();
      return;
    }

    final userId = currentUser.value?.id;
    if (userId != null) {
      final hasSeenPlans = await AppStorage.getBool('has_seen_plans_$userId', defaultValue: false);
      if (hasSeenPlans) {
        _openDashboard();
        return;
      }
    }

    if (!AppConfig.allowInAppCheckout) {
      _openDashboard();
      return;
    }

    Get.offAllNamed(AppRoutes.choosePlan);
  }

  void _openDashboard() {
    final tab = WebLink.tab;
    final page = WebLink.take(signedIn: true); // the page a browser refresh was on; null on phones
    Get.offAllNamed(AppRoutes.dashboard, arguments: tab > 0 ? {'initialIndex': tab} : null);
    if (page != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => Get.toNamed(page));
    }
  }

  Future<void> markPlansAsSeen() async {
    final userId = currentUser.value?.id;
    if (userId != null) {
      await AppStorage.setBool('has_seen_plans_$userId', true);
    }
  }

  Future<bool> verifyOtp(String email, String code) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    try {
      final result = await _authService.verifyOtp(email, code);
      isLoading.value = false;

      if (result.isSuccess) {
        final data = result.data;
        final hasToken = data != null && data['accessToken'] != null;
        if (hasToken) {
          await TokenStorage.saveTokens(accessToken: data['accessToken']);
        }

        if (data != null && data['user'] != null) {
          final userMap = data['user'] as Map<String, dynamic>;
          currentUser.value = UserModel.fromJson(userMap);
        }

        AppSnackbar.success('otp_verified_success'.tr);
        if (hasToken && currentUser.value != null) {
          await _routeUserAfterAuth();
        } else {
          Get.offAllNamed(AppRoutes.login);
        }
        return true;
      } else {
        AppSnackbar.error(result.error ?? 'Verification failed.');
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Verification failed: ${e.toString()}');
      return false;
    }
  }

  Future<bool> resendOtp(String email) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    try {
      final result = await _authService.resendOtp(email);
      isLoading.value = false;

      if (result.isSuccess) {
        AppSnackbar.success('A new verification code has been sent.');
        return true;
      } else {
        AppSnackbar.error(result.error ?? 'Failed to resend verification code.');
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Failed to resend code: ${e.toString()}');
      return false;
    }
  }

  Future<void> forgotPassword(String email) async {
    if (isLoading.value) return;
    final cleanEmail = email.trim().toLowerCase();
    isLoading.value = true;
    try {
      final result = await _authService.forgotPassword(cleanEmail);
      isLoading.value = false;

      if (result.isSuccess) {
        AppSnackbar.success('Password reset code sent to your email.');
        Get.toNamed(AppRoutes.forgotPasswordOtp, arguments: cleanEmail);
      } else {
        AppSnackbar.error(result.error ?? 'Failed to send reset code.');
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Failed to request reset: ${e.toString()}');
    }
  }

  Future<bool> verifyResetOtp(String email, String code) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    try {
      final result = await _authService.verifyResetOtp(email, code);
      isLoading.value = false;

      if (result.isSuccess) {
        final resetToken = result.data?['resetToken'] as String?;
        if (resetToken != null) {
          AppSnackbar.success('Code verified successfully.');
          Get.offNamed(AppRoutes.resetPassword, arguments: {
            'email': email,
            'resetToken': resetToken,
          });
          return true;
        } else {
          AppSnackbar.error('Configuration error: No token received.');
          return false;
        }
      } else {
        AppSnackbar.error(result.error ?? 'Verification failed.');
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Verification failed: ${e.toString()}');
      return false;
    }
  }

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final result = await _authService.resetPassword(
        resetToken: resetToken,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      isLoading.value = false;

      if (result.isSuccess) {
        AppSnackbar.success('Password reset successfully! Please log in.');
        Get.offAllNamed(AppRoutes.login);
      } else {
        AppSnackbar.error(result.error ?? 'Failed to reset password.');
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Password reset failed: ${e.toString()}');
    }
  }

  Future<void> checkAuthStatus() async {
    await refreshProfile();
  }
}
