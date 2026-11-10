import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() => _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  final AdminController controller = Get.find<AdminController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshNotificationsList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leadingWidth: 58,
        leading: Padding(
          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Color(0xFFFF7A00), size: 20),
            ),
          ),
        ),
        title: Text(
          'مركز الإشعارات',
          style: GoogleFonts.cairo(
            color: const Color(0xFFFF7A00),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Obx(() {
            final unreadCount = controller.unreadNotificationsCount.value;
            if (unreadCount == 0) return const SizedBox.shrink();
            return TextButton.icon(
              onPressed: () => controller.markAllNotificationsRead(),
              icon: const Icon(Icons.done_all_rounded, size: 16, color: Color(0xFFFF7A00)),
              label: Text(
                'تحديد الكل كمقروء',
                style: GoogleFonts.cairo(
                  color: const Color(0xFFFF7A00),
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFFFF7A00),
        onRefresh: () => controller.refreshNotificationsList(),
        child: Obx(() {
          if (controller.isAdminNotificationsLoading.value && controller.paginatedNotifications.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
            );
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: controller.paginatedNotifications.isEmpty ? 2 : controller.paginatedNotifications.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                // Top Header Card
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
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
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: const Icon(Icons.notifications_active_rounded, color: Color(0xFFFF7A00), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'سجل الإشعارات والتنبيهات',
                              style: GoogleFonts.cairo(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'متابعة انضمام المستخدمين الجدد وتحديثات النظام بشكل لحظي',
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
                  ),
                );
              }

              if (controller.paginatedNotifications.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF7ED),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFFFF7A00),
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'لا يوجد إشعارات حتى الآن',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF0F172A),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ستظهر هنا جميع تنبيهات النظام وإشعارات تسجيل المستخدمين الجدد.',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF64748B),
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              if (index == controller.paginatedNotifications.length + 1) {
                // Render "See More" button at the bottom
                return Obx(() {
                  if (!controller.hasMoreNotifications.value) {
                    return const SizedBox(height: 24);
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: controller.isLoadMoreLoading.value
                            ? null
                            : () => controller.loadMoreNotificationsList(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFF7A00)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: controller.isLoadMoreLoading.value
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFFF7A00),
                                ),
                              )
                            : Text(
                                'عرض المزيد من الإشعارات',
                                style: GoogleFonts.cairo(
                                  color: const Color(0xFFFF7A00),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                      ),
                    ),
                  );
                });
              }

              final notif = controller.paginatedNotifications[index - 1];
              final String rawTitle = notif['title'] ?? 'تنبيه النظام';
              final String rawMessage = notif['message'] ?? '';
              final bool isRead = notif['isRead'] == true ||
                  notif['isRead'] == 1 ||
                  notif['isRead'].toString() == 'true';
              final String createdAt = notif['createdAt'] != null ? notif['createdAt'].toString() : '';
              final String timeStr = createdAt.length >= 16 ? createdAt.substring(11, 16) : '';
              final String dateStr = createdAt.length >= 10 ? createdAt.substring(0, 10) : '';

              final isSupplier = rawMessage.contains('(supplier)');
              final isStaff = rawMessage.contains('(staff)');

              final Color accentColor = isSupplier
                  ? const Color(0xFF16A34A)
                  : (isStaff ? const Color(0xFFFF7A00) : const Color(0xFF0284C7));

              final Color bgIconColor = isSupplier
                  ? const Color(0xFFF0FDF4)
                  : (isStaff ? const Color(0xFFFFF7ED) : const Color(0xFFE0F2FE));

              final IconData notifIcon = isSupplier
                  ? Icons.storefront_rounded
                  : (isStaff ? Icons.shield_outlined : Icons.person_add_alt_1_rounded);

              final String roleLabel = isSupplier ? 'مورد' : (isStaff ? 'موظف' : 'عميل');

              final String name = rawMessage
                  .replaceAll('(supplier)', '')
                  .replaceAll('(customer)', '')
                  .replaceAll('(staff)', '')
                  .replaceAll('has joined Spurgo.', '')
                  .replaceAll('has joined Spurgo', '')
                  .trim();

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isRead ? Colors.white : const Color(0xFFFFF7ED),
                  border: Border.all(
                    color: isRead
                        ? const Color(0xFFE2E8F0)
                        : const Color(0xFFFFEDD5),
                  ),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.01),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dynamic Role Avatar Box
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: bgIconColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: accentColor.withOpacity(0.2)),
                      ),
                      child: Icon(notifIcon, color: accentColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'انضمام مستخدم جديد',
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: accentColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                    child: Text(
                                      roleLabel,
                                      style: GoogleFonts.cairo(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: accentColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.access_time_rounded, size: 12, color: Color(0xFF94A3B8)),
                                  const SizedBox(width: 3),
                                  Text(
                                    '$timeStr • $dateStr',
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFF94A3B8),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF475569)),
                              children: [
                                const TextSpan(text: 'سجّل '),
                                TextSpan(
                                  text: roleLabel,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const TextSpan(text: ' '),
                                TextSpan(
                                  text: name.isEmpty ? 'جديد' : name,
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                const TextSpan(text: ' حسابه بنجاح في منصة سبورجو.'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
