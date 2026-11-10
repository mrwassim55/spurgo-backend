import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class OffersHubScreen extends StatelessWidget {
  const OffersHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Get.locale?.languageCode == 'ar';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 70,
          leading: Center(
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(4),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5)),
                ),
                child: Icon(
                  isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                  color: const Color(0xFFFF7A00),
                  size: 18,
                ),
              ),
            ),
          ),
          title: Text(
            'offers_hub'.tr.isNotEmpty && 'offers_hub'.tr != 'offers_hub'
                ? 'offers_hub'.tr
                : 'مركز العروض',
            style: GoogleFonts.cairo(
              color: const Color(0xFFFF7A00),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'manage_your_business'.tr.isNotEmpty && 'manage_your_business'.tr != 'manage_your_business'
                    ? 'manage_your_business'.tr
                    : 'إدارة عملك',
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'manage_business_desc'.tr.isNotEmpty && 'manage_business_desc'.tr != 'manage_business_desc'
                    ? 'manage_business_desc'.tr
                    : 'تتبع العروض النشطة واطلع على أداء مبيعاتك.',
                style: GoogleFonts.cairo(
                  color: const Color(0xFF64748B),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              _buildActionCard(
                title: 'track_active_offers'.tr.isNotEmpty && 'track_active_offers'.tr != 'track_active_offers'
                    ? 'track_active_offers'.tr
                    : 'تتبع العروض النشطة',
                subtitle: 'track_active_offers_desc'.tr.isNotEmpty && 'track_active_offers_desc'.tr != 'track_active_offers_desc'
                    ? 'track_active_offers_desc'.tr
                    : 'مراقبة المفاوضات والحالة.',
                icon: Icons.power_settings_new_rounded,
                color: const Color(0xFFEFF6FF),
                iconColor: const Color(0xFF2563EB),
                accentColor: const Color(0xFF2563EB),
                isRtl: isRtl,
                onTap: () => Get.toNamed(AppRoutes.manageOffers),
              ),
              const SizedBox(height: 14),
              _buildActionCard(
                title: 'add_new_offer'.tr.isNotEmpty && 'add_new_offer'.tr != 'add_new_offer'
                    ? 'add_new_offer'.tr
                    : 'إضافة عرض جديد',
                subtitle: 'add_new_offer_desc'.tr.isNotEmpty && 'add_new_offer_desc'.tr != 'add_new_offer_desc'
                    ? 'add_new_offer_desc'.tr
                    : 'الرد على طلب قطع غيار آخر.',
                icon: Icons.storefront_rounded,
                color: const Color(0xFFFFF7ED),
                iconColor: const Color(0xFFFF7A00),
                accentColor: const Color(0xFFFF7A00),
                isRtl: isRtl,
                onTap: () => Get.toNamed(AppRoutes.createOfferStep1),
              ),
              const SizedBox(height: 14),
              _buildActionCard(
                title: 'offers_history_title'.tr.isNotEmpty && 'offers_history_title'.tr != 'offers_history_title'
                    ? 'offers_history_title'.tr
                    : 'سجل العروض',
                subtitle: 'offers_history_desc'.tr.isNotEmpty && 'offers_history_desc'.tr != 'offers_history_desc'
                    ? 'offers_history_desc'.tr
                    : 'مراجعة مبيعاتك السابقة الناجحة.',
                icon: Icons.assignment_turned_in_rounded,
                color: const Color(0xFFF0FDF4),
                iconColor: const Color(0xFF16A34A),
                accentColor: const Color(0xFF16A34A),
                isRtl: isRtl,
                onTap: () => Get.toNamed(AppRoutes.manageOffers),
              ),
              const SizedBox(height: 28),
              _buildProTip(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required Color accentColor,
    required bool isRtl,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3.2),
          child: Column(
            children: [
              // Top Accent Line Strip
              Container(
                height: 3,
                width: double.infinity,
                color: accentColor,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: accentColor.withOpacity(0.2)),
                      ),
                      child: Icon(icon, color: iconColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF64748B),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Icon(
                        isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                        color: const Color(0xFF94A3B8),
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProTip() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFFFEDD5)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          children: [
            Container(
              height: 3,
              width: double.infinity,
              color: const Color(0xFFFF7A00),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.stars_rounded, color: Color(0xFFD97706), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'pro_tip'.tr.isNotEmpty && 'pro_tip'.tr != 'pro_tip'
                              ? 'pro_tip'.tr
                              : 'نصيحة محترفة',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'pro_tip_desc'.tr.isNotEmpty && 'pro_tip_desc'.tr != 'pro_tip_desc'
                              ? 'pro_tip_desc'.tr
                              : 'قم بالرد في غضون 15 دقيقة لزيادة فرصة القبول بنسبة 40%.',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFF9A3412),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
