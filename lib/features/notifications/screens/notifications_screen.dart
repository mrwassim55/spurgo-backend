import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../controllers/notifications_controller.dart';
import '../models/notification_model.dart';
import '../widgets/notification_details_dialog.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/models/offer_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/widgets/spurgo_top_bar.dart';
import '../../../core/services/fcm_service.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationsController());

    // Refresh notifications on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchNotifications();
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: SpurgoTopBar(
          showBackButton: Navigator.canPop(context),
          backgroundColor: Colors.white,
          showBottomBorder: true,
          onBack: () => Get.back(),
        ),
        body: Obx(() {
          final notifications = controller.filteredNotifications;
          final isLoading = controller.isLoading.value;

          return Column(
            children: [
              // Page Title + Refresh row
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'notifications'.tr.isNotEmpty && 'notifications'.tr != 'notifications'
                          ? 'notifications'.tr
                          : 'الإشعارات',
                      style: GoogleFonts.cairo(
                        color: const Color(0xFF0F172A),
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            try {
                              Get.find<FcmService>().showTestPopupNotification();
                            } catch (_) {}
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFA7F3D0)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.volume_up_rounded, color: Color(0xFF059669), size: 15),
                                const SizedBox(width: 4),
                                Text(
                                  Get.locale?.languageCode == 'ar' ? 'صوت التنبيه' : 'Sound Test',
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFF059669),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.fetchNotifications(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFFFEDD5)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.refresh_rounded, color: Color(0xFFFF7A00), size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  Get.locale?.languageCode == 'ar' ? 'تحديث' : 'Refresh',
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFFFF7A00),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Filter Chips Bar
              _buildFilterBar(controller),

              Expanded(
                child: isLoading && controller.notifications.isEmpty
                    ? const LoadingWidget()
                    : notifications.isEmpty
                        ? _buildEmptyState(context, controller)
                        : RefreshIndicator(
                            color: const Color(0xFFFF7A00),
                            onRefresh: () => controller.fetchNotifications(),
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              itemCount: notifications.length,
                              itemBuilder: (context, index) {
                                final notif = notifications[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _buildNotificationCard(context, controller, notif),
                                );
                              },
                            ),
                          ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildFilterBar(NotificationsController controller) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            _buildFilterChip(
              controller: controller,
              filterKey: 'all',
              label: Get.locale?.languageCode == 'ar' ? 'الكل' : 'All',
              count: controller.countAll,
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              controller: controller,
              filterKey: 'pending',
              label: Get.locale?.languageCode == 'ar' ? 'قيد الانتظار' : 'Pending',
              count: controller.countPending,
              activeColor: const Color(0xFFF59E0B),
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              controller: controller,
              filterKey: 'accepted',
              label: Get.locale?.languageCode == 'ar' ? 'المقبولة' : 'Accepted',
              count: controller.countAccepted,
              activeColor: const Color(0xFF16A34A),
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              controller: controller,
              filterKey: 'declined',
              label: Get.locale?.languageCode == 'ar' ? 'المرفوضة' : 'Declined',
              count: controller.countDeclined,
              activeColor: const Color(0xFFEF4444),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required NotificationsController controller,
    required String filterKey,
    required String label,
    required int count,
    Color activeColor = const Color(0xFFFF7A00),
  }) {
    final isSelected = controller.selectedFilter.value == filterKey;
    return InkWell(
      onTap: () => controller.setFilter(filterKey),
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : const Color(0xFFF1F5E9),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withOpacity(0.25) : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$count',
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, NotificationsController controller) {
    final isFiltered = controller.selectedFilter.value != 'all';
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFF7A00).withOpacity(0.04),
                  ),
                ),
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFF7A00).withOpacity(0.08),
                  ),
                ),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8F27), Color(0xFFFF7A00)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF7A00).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 32),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              isFiltered
                  ? (Get.locale?.languageCode == 'ar' ? 'لا توجد إشعارات في هذا التصنيف' : 'No notifications in this filter')
                  : 'all_caught_up'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFiltered
                  ? (Get.locale?.languageCode == 'ar' ? 'قم بتغيير الفلتر أو تحديث الصفحة لعرض بقية الإشعارات.' : 'Try changing the filter or refresh to view notifications.')
                  : 'notifications_empty_desc'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                color: const Color(0xFF64748B),
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => controller.fetchNotifications(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                Get.locale?.languageCode == 'ar' ? 'تحديث الإشعارات' : 'Refresh Notifications',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationsController controller,
    NotificationModel notif,
  ) {
    final sender = notif.sender;
    final locRepo = Get.isRegistered<LibyaLocationRepository>() ? Get.find<LibyaLocationRepository>() : null;

    AccessoryRequest? request;
    if (notif.requestId != null && Get.isRegistered<RequestsController>()) {
      final reqsCtrl = Get.find<RequestsController>();
      request = reqsCtrl.availableRequests.firstWhereOrNull((r) => r.id == notif.requestId) ??
                reqsCtrl.myRequests.firstWhereOrNull((r) => r.id == notif.requestId);
    }

    Offer? offer;
    if (notif.offerId != null && Get.isRegistered<OffersController>()) {
      final offersCtrl = Get.find<OffersController>();
      offer = offersCtrl.allOffers.firstWhereOrNull((o) => o.id == notif.offerId) ??
              offersCtrl.customerOffers.firstWhereOrNull((o) => o.id == notif.offerId);
    }

    final isSupplier = Get.isRegistered<AuthController>() 
        ? (Get.find<AuthController>().currentUser.value?.role == 'supplier')
        : false;

    final String formPhone;
    if (isSupplier) {
      formPhone = (request?.phoneNumber != null && request!.phoneNumber!.trim().isNotEmpty)
          ? request.phoneNumber!.trim()
          : (sender.phoneNumber ?? '');
    } else {
      formPhone = (offer?.phoneNumber != null && offer!.phoneNumber!.trim().isNotEmpty)
          ? offer.phoneNumber!.trim()
          : (sender.phoneNumber ?? '');
    }

    final formWhatsapp = (sender.whatsapp != null && sender.whatsapp!.trim().isNotEmpty)
        ? sender.whatsapp!.trim()
        : formPhone;

    final String targetRegion;
    final String targetCity;
    final String targetAddress;

    if (isSupplier) {
      targetRegion = request?.region ?? '';
      targetCity = request?.city ?? '';
      targetAddress = request?.address ?? '';
    } else {
      targetRegion = offer?.region ?? '';
      targetCity = offer?.city ?? '';
      targetAddress = '';
    }

    final formLoc = locRepo != null
        ? [
            locRepo.getCityName(targetRegion, targetCity),
            locRepo.getRegionName(targetRegion),
            if (targetAddress.trim().isNotEmpty) targetAddress.trim(),
          ].where((s) => s.isNotEmpty).join(', ')
        : [targetCity, targetRegion, targetAddress].where((s) => s.isNotEmpty).join(', ');

    final statusLower = notif.status.toLowerCase();
    final isPending = statusLower == 'pending';
    final isAccepted = statusLower == 'accepted';
    final isDeclined = statusLower == 'declined';
    final formattedDate = DateFormat('yyyy/MM/dd • h:mm a').format(notif.createdAt);

    final Color cardBorderColor;
    final Color badgeBg;
    final Color badgeTextColor;
    final IconData badgeIcon;

    if (isAccepted) {
      cardBorderColor = const Color(0xFFBBF7D0);
      badgeBg = const Color(0xFFF0FDF4);
      badgeTextColor = const Color(0xFF16A34A);
      badgeIcon = Icons.check_circle_rounded;
    } else if (isDeclined) {
      cardBorderColor = const Color(0xFFFEE2E2);
      badgeBg = const Color(0xFFFEF2F2);
      badgeTextColor = const Color(0xFFEF4444);
      badgeIcon = Icons.cancel_rounded;
    } else {
      cardBorderColor = const Color(0xFFFFEDD5);
      badgeBg = const Color(0xFFFFF7ED);
      badgeTextColor = const Color(0xFFFF7A00);
      badgeIcon = Icons.hourglass_top_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: cardBorderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: badgeTextColor.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Colored Status Accent Line
            Container(
              height: 3,
              width: double.infinity,
              decoration: BoxDecoration(
                color: badgeTextColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3.2)),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Avatar, Sender Name, Status Badge
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: badgeTextColor.withOpacity(0.3), width: 1.5),
                        ),
                        child: SafeNetworkAvatar(
                          url: sender.avatar,
                          radius: 18,
                          fallbackIcon: Icons.person,
                          iconSize: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sender.fullName.isNotEmpty ? sender.fullName : 'مستخدم سبورجو',
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              sender.companyName ?? (sender.role == 'supplier' ? 'certified_supplier'.tr : 'customer_role'.tr),
                              style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: cardBorderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              notif.displayStatus,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: badgeTextColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(badgeIcon, size: 12, color: badgeTextColor),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Notification Message Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      notif.displayMessage,
                      style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF334155), height: 1.45),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Timestamp
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 12, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 4),
                      Text(
                        formattedDate,
                        style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 11),
                      ),
                    ],
                  ),

                  // Unlocked Contact Info Card (If Accepted)
                  if (isAccepted) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.lock_open_rounded, color: Color(0xFF16A34A), size: 15),
                              const SizedBox(width: 6),
                              Text(
                                'match_unlocked_title'.tr,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  color: const Color(0xFF16A34A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (sender.email.isNotEmpty)
                            _buildUnlockedContactRow(Icons.email_outlined, sender.email),
                          if (formPhone.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _buildUnlockedContactRow(Icons.phone_android_outlined, formPhone),
                          ],
                          if (formWhatsapp.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _buildUnlockedContactRow(Icons.chat_bubble_outline_rounded, formWhatsapp),
                          ],
                          if (formLoc.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _buildUnlockedContactRow(Icons.location_on_outlined, formLoc),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // Action Buttons
                  const SizedBox(height: 12),
                  if (isPending) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => controller.declineMatch(notif.id),
                            icon: const Icon(Icons.close_rounded, size: 14),
                            label: Text(
                              Get.locale?.languageCode == 'ar' ? 'رفض' : 'Decline',
                              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFEF4444),
                              side: const BorderSide(color: Color(0xFFFCA5A5)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => controller.acceptMatch(notif.id),
                            icon: const Icon(Icons.check_rounded, size: 14),
                            label: Text(
                              Get.locale?.languageCode == 'ar' ? 'قبول' : 'Accept',
                              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7A00),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => NotificationDetailsDialog.show(
                            context: context,
                            notification: notif,
                          ),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF475569)),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    ElevatedButton(
                      onPressed: () => NotificationDetailsDialog.show(
                        context: context,
                        notification: notif,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAccepted ? const Color(0xFF16A34A) : const Color(0xFF334155),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 42),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isAccepted ? 'view_match_info'.tr : 'see_details'.tr,
                            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.remove_red_eye_rounded, size: 14),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlockedContactRow(IconData icon, String value) {
    return Row(
      children: [
        InkWell(
          onTap: () {
            Clipboard.setData(ClipboardData(text: value));
            Get.snackbar(
              'copied'.tr,
              'value_copied_clipboard'.trParams({'value': value}),
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFF0F172A),
              colorText: Colors.white,
              duration: const Duration(milliseconds: 1500),
              margin: const EdgeInsets.all(12),
              borderRadius: 4,
            );
          },
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(Icons.copy_rounded, color: Colors.grey.shade500, size: 14),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: const Color(0xFF0F172A),
            ),
          ),
        ),
        Icon(icon, color: const Color(0xFF16A34A), size: 15),
      ],
    );
  }
}
