import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/web_shell.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/common_widgets.dart';
import '../controllers/moderator_controller.dart';

class ModeratorOverviewTab extends StatelessWidget {
  final ModeratorController controller;

  const ModeratorOverviewTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isRtl = Get.locale?.languageCode == 'ar';

    return RefreshIndicator(
      onRefresh: () => controller.refreshAllData(),
      color: const Color(0xFFFF7A00),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'moderation_overview'.tr,
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFFFEDD5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shield_rounded, color: Color(0xFFFF7A00), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'role_moderator'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFF7A00),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Obx(() {
              final isInitialLoading =
                  controller.isReportsLoading.value &&
                  controller.reports.isEmpty &&
                  controller.pendingSuppliers.isEmpty;

              if (isInitialLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: LoadingWidget(),
                );
              }

              final flagsCount = controller.thisWeeksFlagsCount;
              final pendingSuppliersCount = controller.pendingSuppliers.length;
              final matchesCount = controller.matches.length;
              final usersCount = controller.totalUsersCount.value;

              return Column(
                children: [
                  // Primary Action Hero Card (Verify Suppliers)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => controller.selectedViewIndex.value = 4,
                      borderRadius: BorderRadius.circular(6),
                      child: Ink(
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
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.verified_user_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'verify_new_suppliers'.tr,
                                          style: GoogleFonts.cairo(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      if (pendingSuppliersCount > 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            '$pendingSuppliersCount',
                                            style: GoogleFonts.cairo(
                                              color: const Color(0xFFEA580C),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'review_tax_docs'.tr,
                                    style: GoogleFonts.cairo(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 12,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2x2 Responsive Stat Metrics Grid
                  GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cardColumns(context) > 2 ? 4 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      mainAxisExtent: isDesktopWeb(context) ? 126 : null,
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildMetricCard(
                        label: 'this_weeks_flags'.tr,
                        value: flagsCount.toString(),
                        icon: Icons.flag_rounded,
                        accentColor: const Color(0xFFEF4444),
                        onTap: () => controller.selectedViewIndex.value = 3,
                      ),
                      _buildMetricCard(
                        label: 'pending_suppliers_count'.tr,
                        value: pendingSuppliersCount.toString(),
                        icon: Icons.verified_user_rounded,
                        accentColor: const Color(0xFFFF7A00),
                        onTap: () => controller.selectedViewIndex.value = 4,
                      ),
                      _buildMetricCard(
                        label: 'assigned_matches_count'.tr,
                        value: matchesCount.toString(),
                        icon: Icons.handshake_rounded,
                        accentColor: const Color(0xFF2563EB),
                        onTap: () => controller.selectedViewIndex.value = 2,
                      ),
                      _buildMetricCard(
                        label: 'total_users_count'.tr,
                        value: usersCount.toString(),
                        icon: Icons.people_alt_rounded,
                        accentColor: const Color(0xFF10B981),
                        onTap: () => controller.selectedViewIndex.value = 1,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Moderator Information & Quick Instructions Card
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
                          blurRadius: 6,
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
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFFFEDD5)),
                              ),
                              child: const Icon(
                                Icons.security_rounded,
                                color: Color(0xFFFF7A00),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'moderator_info'.tr,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 12),
                        _buildInstructionItem(
                          icon: Icons.flag_outlined,
                          text: isRtl
                              ? 'مراجعة البلاغات والطلبات المبلغ عنها للحفاظ على جودة المحتوى.'
                              : 'Track flags to review reported requests and offers.',
                        ),
                        const SizedBox(height: 10),
                        _buildInstructionItem(
                          icon: Icons.delete_outline_rounded,
                          text: isRtl
                              ? 'حذف المحتوى المخالف والغير صالحة من المنصة بسهولة.'
                              : 'Delete items that violate platform rules cleanly.',
                        ),
                        const SizedBox(height: 10),
                        _buildInstructionItem(
                          icon: Icons.task_alt_rounded,
                          text: isRtl
                              ? 'التحقق من مستندات الموردين الجدد وتأكيد الهوية.'
                              : 'Verify new supplier commercial files and tax records.',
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

  Widget _buildMetricCard({
    required String label,
    required String value,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(icon, color: accentColor, size: 19),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8),
                    size: 18,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0F172A),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionItem({required IconData icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFFF7A00), size: 16),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: const Color(0xFF334155),
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
