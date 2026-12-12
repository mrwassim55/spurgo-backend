import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';

class CreateRequestSuccessScreen extends StatelessWidget {
  const CreateRequestSuccessScreen({super.key});

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  String _txt(String ar, String en) => _isAr ? ar : en;

  bool get _hasActiveSubscription {
    if (!Get.isRegistered<AuthController>()) return false;
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return false;
    return user.searchCredits > 0 || user.trialActiveNow;
  }

  @override
  Widget build(BuildContext context) {
    final isSubscribed = _hasActiveSubscription;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Brand Orange Gradient Accent Line
            Container(
              height: 3.5,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),

                    // Animated Success Icon with Glowing Rings
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            width: 108,
                            height: 108,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFFEDD5),
                                width: 4,
                              ),
                            ),
                            child: Center(
                              child: Container(
                                width: 76,
                                height: 76,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFFF7A00),
                                      Color(0xFFEA580C),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 46,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 22),

                    // Success Title
                    Text(
                      _txt('تم إرسال طلبك!', 'Your request has been sent!'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle Description
                    Text(
                      _txt(
                        'تم إرسال طلبك إلى الموردين والمحلات في منطقتك. ستبدأ العروض بالوصول قريباً.',
                        'Your request has been sent to suppliers and shops in your area. Offers will start arriving soon.',
                      ),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: const Color(0xFF64748B),
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Next Steps Info Card (adapts to subscription status)
                    _buildNextStepsCard(isSubscribed),

                    const SizedBox(height: 12),

                    // Pre-purchase Notice Card
                    _buildPrePurchaseNotice(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Bottom Actions Bar
            _buildBottomActions(isSubscribed),
          ],
        ),
      ),
    );
  }

  Widget _buildNextStepsCard(bool isSubscribed) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFFF7A00),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _txt('ماذا يحدث الآن؟', 'What happens now?'),
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildStepRow(
            '1',
            _txt('استقبال العروض', 'Receive offers'),
            isSubscribed
                ? _txt(
                    'ستصلك عروض المحلات متضمنة سعر القطعة وحالتها وبيانات المحل.',
                    'You will receive shop offers including part price, condition, and shop details.',
                  )
                : _txt(
                    'ستصلك عروض المحلات متضمنة سعر القطعة وحالتها.',
                    'You will receive shop offers including the part price and condition.',
                  ),
          ),
          const SizedBox(height: 12),
          _buildStepRow(
            '2',
            _txt('مراجعة العروض', 'Review offers'),
            isSubscribed
                ? _txt(
                    'اطّلع على تفاصيل القطع وقارن الأسعار واختر العرض الأنسب.',
                    'Check part details, compare prices, and choose the best offer.',
                  )
                : _txt(
                    'قارن الأسعار وحالة القطع لاختيار العرض الأنسب.',
                    'Compare prices and part conditions to choose the best offer.',
                  ),
          ),
          const SizedBox(height: 12),
          _buildStepRow(
            '3',
            isSubscribed
                ? _txt('التواصل وإتمام الشراء', 'Contact & complete purchase')
                : _txt('تفعيل الاشتراك', 'Activate subscription'),
            isSubscribed
                ? _txt(
                    'تواصل مباشرة مع التاجر للاستفسار والاتفاق على تفاصيل الشراء.',
                    'Contact the merchant directly to inquire and agree on purchase details.',
                  )
                : _txt(
                    'اشترك للاطلاع على بيانات المحل والتواصل المباشر مع التاجر.',
                    'Subscribe to view shop details and contact the merchant directly.',
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrePurchaseNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFFD97706),
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _txt('تنبيه قبل الشراء', 'Note before purchasing'),
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _txt(
                    'تأكد من مطابقة القطعة المطلوبة ومواصفاتها، واستفسر من التاجر عن شروط الاستبدال أو الإرجاع قبل إتمام الشراء.',
                    'Verify that the requested part and its specifications match, and ask the merchant about exchange or return terms before completing your purchase.',
                  ),
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF78350F),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepRow(String number, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Color(0xFFFFF7ED),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.cairo(
                color: const Color(0xFFFF7A00),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  color: const Color(0xFF64748B),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(bool isSubscribed) {
    final primaryLabel = isSubscribed
        ? _txt('متابعة طلباتي', 'Track my requests')
        : _txt('عرض طلباتي', 'View my requests');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                Get.offAllNamed(
                  AppRoutes.dashboard,
                  arguments: {'initialIndex': 3},
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    primaryLabel,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(
                      _isAr
                          ? Icons.arrow_back_rounded
                          : Icons.arrow_forward_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () {
                Get.offAllNamed(
                  AppRoutes.dashboard,
                  arguments: {'initialIndex': 0},
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(
                _txt('العودة للرئيسية', 'Return to Home'),
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
