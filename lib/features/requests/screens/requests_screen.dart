import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../requests/controllers/requests_controller.dart';

import '../../../core/widgets/spurgo_top_bar.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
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
      appBar: SpurgoTopBar(
        showBackButton: Navigator.canPop(context),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Quick Stats Highlights Bar (Fixed flex layout - NO OVERFLOW)
            _buildHighlightsSummaryBar(),

            const SizedBox(height: 16),

            // 2. Section Header: Quick Actions
            _buildSectionHeader(_tr('quick_actions', 'Quick Actions & Services', 'الخدمات والإجراءات السريعة')),
            const SizedBox(height: 10),

            // 3. Primary Card: Add New Request (6px Border Radius, Orange Accent)
            Obx(() {
              final authController = Get.find<AuthController>();
              final user = authController.currentUser.value;
              final points = user?.points ?? 0;
              final hasEnough = points >= 10;

              return _buildPrimaryActionCard(
                icon: hasEnough ? Icons.add_circle_outline_rounded : Icons.lock_rounded,
                title: _tr('add_new_request', 'Add New Request', 'إضافة طلب جديد'),
                subtitle: _tr('add_new_request_desc', 'Post a new spare parts request', 'انشر طلباً جديداً لقطع الغيار'),
                onTap: () => Get.toNamed(AppRoutes.createRequestStep1),
              );
            }),

            const SizedBox(height: 12),

            // 4. Track Requests Card (6px Border Radius, Blue Accent, Left Chevron <)
            _buildStandardActionCard(
              icon: Icons.local_shipping_rounded,
              color: const Color(0xFF3B82F6),
              bgColor: const Color(0xFFEFF6FF),
              title: _tr('track_requests', 'Track Current Requests', 'تتبع الطلبات الحالية'),
              subtitle: _tr('track_requests_desc', 'Check live status of your active requests', 'التحقق من الحالة المباشرة لطلباتك النشطة'),
              onTap: () => Get.toNamed(AppRoutes.requestHistory, arguments: const {'filterStatus': 'pending'}),
            ),

            const SizedBox(height: 12),

            // 5. Request History Card (6px Border Radius, Green Accent, Left Chevron <)
            _buildStandardActionCard(
              icon: Icons.history_rounded,
              color: const Color(0xFF10B981),
              bgColor: const Color(0xFFECFDF5),
              title: _tr('requests_history_title', 'Requests History', 'سجل الطلبات'),
              subtitle: _tr('requests_history_desc', 'View & manage your past parts requests', 'عرض وإدارة طلبات القطع السابقة الخاصة بك'),
              onTap: () => Get.toNamed(AppRoutes.requestHistory, arguments: const {'filterStatus': 'all'}),
            ),

            const SizedBox(height: 18),

            // 6. Pro Tip Banner Card
            _buildProTipBannerCard(),

            const SizedBox(height: 24),

            // Branding Footer
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.directions_car_filled_rounded,
                      size: 22,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Spurgo Elite v1.0',
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF94A3B8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3.5,
          height: 14,
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightsSummaryBar() {
    return Obx(() {
      int activeCount = 0;
      if (Get.isRegistered<RequestsController>()) {
        activeCount = Get.find<RequestsController>().myRequests.where((r) => r.status != 'closed').length;
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildStatPill(
                icon: Icons.track_changes_rounded,
                iconColor: const Color(0xFFFF7A00),
                label: '$activeCount ${_tr('active_label', 'Active', 'نشطة')}',
              ),
            ),
            Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
            Expanded(
              child: _buildStatPill(
                icon: Icons.verified_rounded,
                iconColor: const Color(0xFF3B82F6),
                label: _tr('certified_network', 'Certified', 'معتمدون'),
              ),
            ),
            Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
            Expanded(
              child: _buildStatPill(
                icon: Icons.bolt_rounded,
                iconColor: const Color(0xFF10B981),
                label: _tr('fast_responses', 'Fast Response', 'سريعة'),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatPill({required IconData icon, required Color iconColor, required String label}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 13, color: iconColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF475569),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFF7A00),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFEA580C), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3.5,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                  ),
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                splashColor: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white, // White Icon
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                Text(
                                  title,
                                  style: GoogleFonts.cairo(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _tr('post_now', 'Post Now', 'انشر الآن'),
                                    style: GoogleFonts.cairo(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Left Arrow Badge <
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Directionality(
                          textDirection: TextDirection.ltr,
                          child: Icon(
                            Icons.chevron_left_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStandardActionCard({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3.5,
              child: Container(color: color),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                splashColor: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: color.withOpacity(0.18)),
                        ),
                        child: Icon(icon, color: color, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: GoogleFonts.cairo(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Left Arrow Badge <
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Directionality(
                          textDirection: TextDirection.ltr,
                          child: Icon(
                            Icons.chevron_left_rounded,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProTipBannerCard() {
    return Container(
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
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFCD34D)),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFD97706),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('pro_tip', 'Pro Tip', 'نصيحة محترفة'),
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _tr(
                    'pro_tip_desc',
                    'Adding accurate vehicle year & engine specs increases supplier response speed by 50%!',
                    'توفير معلومات دقيقة وسنة صنع السيارة يزيد من سرعة استجابة الموردين لطلبك بنسبة 50%!',
                  ),
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: const Color(0xFF78350F),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
