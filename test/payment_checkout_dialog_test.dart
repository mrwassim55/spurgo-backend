import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:spurgo/features/auth/controllers/auth_controller.dart';
import 'package:spurgo/features/auth/services/auth_api_service.dart';
import 'package:spurgo/features/auth/models/user_model.dart';
import 'package:spurgo/features/points/widgets/payment_checkout_dialog.dart';
import 'package:spurgo/core/network/api_result.dart';

class FakeAuthController extends GetxController implements AuthController {
  @override
  final isLoading = false.obs;
  @override
  final currentUser = Rxn<UserModel>(
    UserModel(
      id: 'u-test',
      email: 'customer@spurgo.ly',
      fullName: 'عميل سبورجو',
      role: 'customer',
      phoneNumber: '091-1234567',
      isApproved: true,
      points: 100,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  );

  @override
  Future<void> checkAuthStatus() async {}
  @override
  Future<bool> refreshProfile() async => true;
  @override
  Future<void> checkSession() async {}
  @override
  Future<void> markPlansAsSeen() async {}
  @override
  Future<void> login({required String email, required String password}) async {}
  @override
  Future<void> register(Map<String, dynamic> data) async {}
  @override
  Future<void> logout() async {}
  @override
  Future<bool> verifyOtp(String email, String code) async => true;
  @override
  Future<bool> resendOtp(String email) async => true;
  @override
  Future<bool> verifyResetOtp(String email, String code) async => true;
  @override
  Future<void> resetPassword({required String resetToken, required String newPassword, required String confirmPassword}) async {}
  @override
  Future<void> forgotPassword(String email) async {}
}

class FakeAuthApiService extends GetxService implements AuthApiService {
  bool sandbox = true;
  String? lastPlanId;
  String? lastPhone;
  String? lastMethod;

  @override
  Future<ApiResult<Map<String, dynamic>>> initiatePayment({
    required String planId,
    double? amountLYD,
    int? points,
    String? phone,
    String? paymentMethod,
  }) async {
    lastPlanId = planId;
    lastPhone = phone;
    lastMethod = paymentMethod;
    return ApiResult.success({
      'success': true,
      'customRef': 'PAY-TEST-999',
      'checkoutUrl': 'https://example.ly/api/payments/edfaly/checkout/PAY-TEST-999',
      'sandbox': sandbox,
    });
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> verifyPayment({
    required String customRef,
    String? otp,
    String? identityCard,
    String? phone,
  }) async {
    return ApiResult.success({
      'success': true,
      'status': 'COMPLETED',
      'amount': 25.0,
      'pointsCredited': 50,
    });
  }

  int statusChecks = 0;

  @override
  Future<ApiResult<Map<String, dynamic>>> getPaymentStatus(String customRef) async {
    statusChecks++;
    return ApiResult.success({
      'status': 'COMPLETED',
      'amount': 25.0,
      'pointsCredited': 50,
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    Get.reset();
    Get.put<AuthController>(FakeAuthController());
    Get.put<AuthApiService>(FakeAuthApiService());
  });

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('ar'),
        home: const Scaffold(
          body: PaymentCheckoutDialog(
            planId: 'basic',
            planName: 'باقة 50 نقطة',
            amountLYD: 25.0,
            points: 50,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('live payments never show the test card', (tester) async {
    (Get.find<AuthApiService>() as FakeAuthApiService).sandbox = false;
    await openDialog(tester);
    await tester.tap(find.textContaining('المتابعة والدفع'));
    await tester.pumpAndSettle();

    expect(find.text('فتح بوابة الدفع'), findsOneWidget);
    expect(find.text('666666'), findsNothing);
    expect(find.textContaining('إتمام الاختبار'), findsNothing);
  });

  testWidgets('sandbox shows the test card once the payment is initiated', (tester) async {
    await openDialog(tester);

    // Check Edfaly method title is displayed
    expect(find.text('إدفع لي'), findsOneWidget);
    expect(find.text('Edfaly'), findsOneWidget);

    // Nothing about the test card until the server says this is the sandbox
    expect(find.text('666666'), findsNothing);

    // Verify proceed button
    expect(find.textContaining('25.00'), findsWidgets);

    // Tap proceed button
    await tester.tap(find.textContaining('المتابعة والدفع'));
    await tester.pumpAndSettle();

    final api = Get.find<AuthApiService>() as FakeAuthApiService;
    expect(api.lastPlanId, 'basic');
    expect(api.lastMethod, 'edfaly');
    expect(api.lastPhone, '0911234567'); // sent to the gateway without spaces or dashes

    expect(find.text('666666'), findsOneWidget);
    expect(find.text('6666'), findsOneWidget);

    // Verify dialog transitioned to initiated state with "فتح بوابة الدفع" and "التحقق من الدفع"
    expect(find.text('فتح بوابة الدفع'), findsOneWidget);
    expect(find.text('التحقق من الدفع'), findsOneWidget);

    // Scroll to and tap quick test card button
    await tester.ensureVisible(find.textContaining('إتمام الاختبار ببطاقة إدفع لي'));
    await tester.tap(find.textContaining('إتمام الاختبار ببطاقة إدفع لي'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('coming back from the gateway checks the payment by itself', (tester) async {
    (Get.find<AuthApiService>() as FakeAuthApiService).sandbox = false;
    await openDialog(tester);
    await tester.tap(find.textContaining('المتابعة والدفع'));
    await tester.pumpAndSettle();
    final api = Get.find<AuthApiService>() as FakeAuthApiService;
    expect(api.statusChecks, 0);

    // Same order as a real phone: resumed → inactive → hidden → paused, then back.
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused,
        AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(api.statusChecks, 1);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
