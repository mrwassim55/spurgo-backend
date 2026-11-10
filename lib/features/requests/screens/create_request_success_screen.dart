import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';

class CreateRequestSuccessScreen extends StatelessWidget {
  const CreateRequestSuccessScreen({super.key});

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 30),

                    // Animated Success Icon with Glowing Rings
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFFFEDD5), width: 4),
                            ),
                            child: Center(
                              child: Container(
                                width: 84,
                                height: 84,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 50,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 28),

                    // Success Title
                    Text(
                      _tr('request_sent_title', 'Request Posted Successfully!', 'تم إرسال الطلب بنجاح!'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Subtitle Description
                    Text(
                      _tr(
                        'request_sent_desc',
                        'Your request has been broadcast to all local suppliers and mechanics. You will start receiving price offers shortly.',
                        'تم إرسال طلبك بنجاح إلى جميع الموردين والميكانيكيين المحليين المعتمدين. ستبدأ في تلقي التنبيهات والعروض قريباً.',
                      ),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: const Color(0xFF64748B),
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Next Steps Info Card
                    _buildNextStepsCard(),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // Bottom Actions Bar
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildNextStepsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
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
                child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFF7A00), size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                _tr('what_happens_next', 'What Happens Next?', 'ماذا يحدث الآن؟'),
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
            _tr('step_broadcast', 'Instant Supplier Broadcast', 'بث الطلب فورياً للموردين في منطقتك'),
            _tr('step_broadcast_desc', 'Verified stores receive instant notifications.', 'المحلات المعتمدة تتلقى تنبيهاً بالقطعة المطلوبة.'),
          ),
          const SizedBox(height: 12),
          _buildStepRow(
            '2',
            _tr('step_offers', 'Receive Competitive Offers', 'استقبال التنبيهات والعروض المنافسة'),
            _tr('step_offers_desc', 'Suppliers will submit prices and part condition.', 'سيقوم الموردون بتقديم الأسعار وحالة القطعة.'),
          ),
          const SizedBox(height: 12),
          _buildStepRow(
            '3',
            _tr('step_chat', 'Direct Contact & Order Completion', 'التواصل المباشر وإتمام الشراء'),
            _tr('step_chat_desc', 'Compare offers and accept the best price.', 'قارن بين العروض واختر الأنسب لسيارتك.'),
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
                  fontSize: 11,
                  color: const Color(0xFF64748B),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                Get.offAllNamed(AppRoutes.dashboard, arguments: {'initialIndex': 1});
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
                    _tr('view_your_requests', 'View Your Requests', 'عرض طلباتك'),
                    style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  const Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(Icons.arrow_back_rounded, size: 18, color: Colors.white),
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
                Get.offAllNamed(AppRoutes.dashboard, arguments: {'initialIndex': 0});
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(
                _tr('back_to_home', 'Return to Home', 'العودة للرئيسية'),
                style: GoogleFonts.cairo(fontSize: 13.5, fontWeight: FontWeight.bold, color: const Color(0xFF64748B)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
