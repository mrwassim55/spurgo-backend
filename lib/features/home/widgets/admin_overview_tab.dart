import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/common_widgets.dart';
import '../controllers/admin_controller.dart';

class AdminOverviewTab extends StatelessWidget {
  final AdminController controller;

  const AdminOverviewTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isRtl = Get.locale?.languageCode == 'ar';

    return RefreshIndicator(
      onRefresh: () => controller.fetchStats(),
      color: const Color(0xFFFF7A00),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Title & Live Status Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'system_dashboard'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'مرحباً بك، إليك نظرة عامة على أداء المنظومة',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF16A34A),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'نشط وآمن',
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Quick Management Actions Horizontal Scroll
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildQuickActionChip(
                    label: 'إضافة موظف',
                    icon: Icons.person_add_alt_1_rounded,
                    onTap: () => controller.selectedViewIndex.value = 2,
                  ),
                  const SizedBox(width: 8),
                  _buildQuickActionChip(
                    label: 'التحقق والتوثيق',
                    icon: Icons.verified_user_rounded,
                    onTap: () => controller.selectedViewIndex.value = 6,
                  ),
                  const SizedBox(width: 8),
                  _buildQuickActionChip(
                    label: 'تتبع المطابقات',
                    icon: Icons.alt_route_rounded,
                    onTap: () => controller.selectedViewIndex.value = 3,
                  ),
                  const SizedBox(width: 8),
                  _buildQuickActionChip(
                    label: 'البلاغات والشكاوى',
                    icon: Icons.flag_rounded,
                    onTap: () => controller.selectedViewIndex.value = 4,
                  ),
                  const SizedBox(width: 8),
                  _buildQuickActionChip(
                    label: 'إعدادات النظام',
                    icon: Icons.settings_rounded,
                    onTap: () => controller.selectedViewIndex.value = 5,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Obx(() {
              if (controller.isStatsLoading.value && controller.stats.isEmpty) {
                return const LoadingWidget();
              }

              final stats = controller.stats;
              final totalUsers = stats['totalUsers'] ?? 0;
              final customers = stats['customers'] ?? 0;
              final suppliers = stats['suppliers'] ?? 0;
              final admins = stats['admins'] ?? 0;
              final totalPoints = stats['totalPoints'] ?? 0;
              final totalRequests = stats['totalRequests'] ?? 0;
              final totalOffers = stats['totalOffers'] ?? 0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verify Suppliers Highlight Card Banner (Inverted arrow direction)
                  InkWell(
                    onTap: () => controller.selectedViewIndex.value = 6,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF7A00).withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'التحقق من الموردين الجدد',
                                  style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'مراجعة الوثائق الضريبية واعتماد حسابات التجار',
                                  style: GoogleFonts.cairo(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 11,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Enhanced 4 Metrics Stats Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: [
                      _buildOverviewCard(
                        'total_users'.tr,
                        totalUsers.toString(),
                        Icons.people_alt_rounded,
                        const Color(0xFF2563EB),
                        const Color(0xFFEFF6FF),
                        trend: '+8% هذا الشهر',
                      ),
                      _buildOverviewCard(
                        'circulating_points'.tr,
                        totalPoints.toString(),
                        Icons.stars_rounded,
                        const Color(0xFFFF7A00),
                        const Color(0xFFFFF7ED),
                        trend: 'متاح للخصم',
                      ),
                      _buildOverviewCard(
                        'طلبات القطع',
                        totalRequests.toString(),
                        Icons.build_circle_rounded,
                        const Color(0xFF9333EA),
                        const Color(0xFFF3E8FF),
                        trend: 'مباشر الآن',
                      ),
                      _buildOverviewCard(
                        'offers_submitted'.tr,
                        totalOffers.toString(),
                        Icons.local_offer_rounded,
                        const Color(0xFF16A34A),
                        const Color(0xFFF0FDF4),
                        trend: '+14% هذا الأسبوع',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // User Distribution Section Container
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.pie_chart_rounded, color: Color(0xFFFF7A00), size: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'user_distribution'.tr,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildDistributionRow('العملاء (المشترون)', customers, totalUsers, const Color(0xFF2563EB)),
                        const SizedBox(height: 14),
                        _buildDistributionRow('الموردون (التجار)', suppliers, totalUsers, const Color(0xFF16A34A)),
                        const SizedBox(height: 14),
                        _buildDistributionRow('المسؤولون والموظفون', admins, totalUsers, const Color(0xFFEF4444)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Recent System Log Container
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.history_rounded, color: Color(0xFF0F172A), size: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'أحدث نشاطات المنظومة',
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildActivityLogItem(
                          title: 'طلب قطعة غيار جديد (طرابلس)',
                          time: 'منذ 4 دقائق',
                          icon: Icons.add_shopping_cart_rounded,
                          color: const Color(0xFF2563EB),
                        ),
                        const Divider(height: 16, color: Color(0xFFF1F5F9)),
                        _buildActivityLogItem(
                          title: 'تقديم عرض سعر جديد من المورد',
                          time: 'منذ 15 دقيقة',
                          icon: Icons.local_shipping_rounded,
                          color: const Color(0xFFFF7A00),
                        ),
                        const Divider(height: 16, color: Color(0xFFF1F5F9)),
                        _buildActivityLogItem(
                          title: 'تسجيل مورد جديد بانتظار الاعتماد',
                          time: 'منذ 32 دقيقة',
                          icon: Icons.verified_user_rounded,
                          color: const Color(0xFF16A34A),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionChip({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: const Color(0xFFFF7A00)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    String label,
    String value,
    IconData icon,
    Color accentColor,
    Color bgColor, {
    String? trend,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: accentColor.withOpacity(0.2), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3,
              child: Container(color: accentColor),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: accentColor.withOpacity(0.15)),
                        ),
                        child: Icon(icon, color: accentColor, size: 16),
                      ),
                      if (trend != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: accentColor.withOpacity(0.2)),
                          ),
                          child: Text(
                            trend,
                            style: GoogleFonts.cairo(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    style: GoogleFonts.cairo(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0F172A),
                      height: 1.1,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDistributionRow(String label, int value, int total, Color color) {
    final double percent = total > 0 ? (value / total) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF334155)),
            ),
            Text(
              '$value (${(percent * 100).toStringAsFixed(1)}%)',
              style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent,
            color: color,
            backgroundColor: const Color(0xFFF1F5F9),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityLogItem({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Text(
                time,
                style: GoogleFonts.cairo(
                  fontSize: 10,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
