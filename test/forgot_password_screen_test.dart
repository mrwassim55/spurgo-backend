import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:spurgo/features/auth/controllers/auth_controller.dart';
import 'package:spurgo/features/auth/screens/forgot_password_screen.dart';
import 'package:spurgo/features/auth/models/user_model.dart';

class FakeAuthController extends GetxController implements AuthController {
  @override
  final isLoading = false.obs;
  @override
  final currentUser = Rxn<UserModel>();

  bool forgotPasswordCalled = false;
  String? lastEmailCalled;

  @override
  Future<void> forgotPassword(String email) async {
    forgotPasswordCalled = true;
    lastEmailCalled = email;
  }

  @override
  Future<void> login({required String email, required String password}) async {}
  @override
  Future<void> register(Map<String, dynamic> data) async {}
  @override
  Future<void> logout() async {}
  @override
  Future<void> checkAuthStatus() async {}
  @override
  Future<bool> refreshProfile() async => true;
  @override
  Future<void> checkSession() async {}
  @override
  Future<void> markPlansAsSeen() async {}
  @override
  Future<bool> verifyOtp(String email, String code) async => true;
  @override
  Future<bool> resendOtp(String email) async => true;
  @override
  Future<bool> verifyResetOtp(String email, String code) async => true;
  @override
  Future<void> resetPassword({required String resetToken, required String newPassword, required String confirmPassword}) async {}
}

void main() {
  setUp(() {
    Get.reset();
  });

  testWidgets('ForgotPasswordScreen tap send code button test', (WidgetTester tester) async {
    final fakeController = FakeAuthController();
    Get.put<AuthController>(fakeController);

    await tester.pumpWidget(
      const GetMaterialApp(
        home: ForgotPasswordScreen(),
      ),
    );

    // Enter email
    final emailField = find.byType(TextField);
    expect(emailField, findsOneWidget);
    await tester.enterText(emailField, 'csddghaefgeag@gmail.com');
    await tester.pump();

    // Scroll to make sure the button is visible
    final scrollFinder = find.byType(SingleChildScrollView);
    expect(scrollFinder, findsOneWidget);
    await tester.drag(scrollFinder, const Offset(0, -300));
    await tester.pumpAndSettle();

    // Find the button and tap it
    final button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump();

    // Verify it called forgotPassword on the controller
    expect(fakeController.forgotPasswordCalled, true);
    expect(fakeController.lastEmailCalled, 'csddghaefgeag@gmail.com');
  });
}
