import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../controllers/notifications_controller.dart';
import '../models/notification_model.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/services/libya_location_repository.dart';

class NotificationDetailsDialog {
  static void show({
    required BuildContext context,
    required NotificationModel notification,
  }) {
    final notificationsController = Get.isRegistered<NotificationsController>() ? Get.find<NotificationsController>() : Get.put(NotificationsController());
    final requestsController = Get.isRegistered<RequestsController>() ? Get.find<RequestsController>() : Get.put(RequestsController());
    final offersController = Get.isRegistered<OffersController>() ? Get.find<OffersController>() : Get.put(OffersController());
    final authController = Get.isRegistered<AuthController>() ? Get.find<AuthController>() : Get.put(AuthController());

    final isSupplier = authController.currentUser.value?.role == 'supplier';
    final sender = notification.sender;
    final locRepo = Get.isRegistered<LibyaLocationRepository>() ? Get.find<LibyaLocationRepository>() : null;
    final isPending = notification.status == 'pending';
    final isAccepted = notification.status == 'accepted';

    // Look up Request
    final request = requestsController.availableRequests.firstWhereOrNull((r) => r.id == notification.requestId) ??
        requestsController.myRequests.firstWhereOrNull((r) => r.id == notification.requestId);

    // Look up Offer
    final offer = offersController.allOffers.firstWhereOrNull((o) => o.id == notification.offerId) ??
        offersController.customerOffers.firstWhereOrNull((o) => o.id == notification.offerId);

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

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Accent Bar Line
            Container(
              height: 3,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isAccepted ? const Color(0xFF16A34A) : const Color(0xFFFF7A00),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFFFEDD5)),
                              ),
                              child: const Icon(Icons.handshake_rounded, color: Color(0xFFFF7A00), size: 18),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'match_details_title'.tr.isNotEmpty && 'match_details_title'.tr != 'match_details_title'
                                  ? 'match_details_title'.tr
                                  : 'تفاصيل التطابق',
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Match details reference header
                    Text(
                      'matched_partnership_header'.tr.isNotEmpty && 'matched_partnership_header'.tr != 'matched_partnership_header'
                          ? 'matched_partnership_header'.tr
                          : 'شراكة متطابقة',
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (request != null) ...[
                      // Visual Request Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  request.category,
                                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13.5, color: const Color(0xFFFF7A00)),
                                ),
                                Text(
                                  request.city,
                                  style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF64748B), fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${request.vehicleBrand} ${request.vehicleModel} (${request.vehicleYear})',
                              style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 14, color: const Color(0xFF0F172A)),
                            ),
                            if (request.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                request.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF475569), height: 1.4),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ] else if (offer != null) ...[
                      // Visual Offer Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    offer.description,
                                    style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 14, color: const Color(0xFF0F172A)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFFFEDD5)),
                                  ),
                                  child: Text(
                                    '${offer.price.toStringAsFixed(0)} د.ل',
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFFFF7A00),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _buildInfoBadge('condition_label'.trParams({'condition': offer.condition})),
                                const SizedBox(width: 6),
                                _buildInfoBadge('delivery_label'.trParams({'delivery': offer.deliveryTime})),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Fallback Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          notification.displayMessage,
                          style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF334155), height: 1.4),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Partner User Header & Card
                    Text(
                      'requesting_user_header'.tr.isNotEmpty && 'requesting_user_header'.tr != 'requesting_user_header'
                          ? 'requesting_user_header'.tr
                          : 'المستخدم صاحب الطلب',
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFFFEDD5)),
                      ),
                      child: Row(
                        children: [
                          SafeNetworkAvatar(
                            url: sender.avatar,
                            radius: 20,
                            fallbackIcon: Icons.person,
                            iconSize: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sender.fullName.isNotEmpty ? sender.fullName : 'الصديق',
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                Text(
                                  sender.companyName != null && sender.companyName!.isNotEmpty
                                      ? sender.companyName!
                                      : (sender.role == 'supplier' ? 'certified_supplier'.tr : 'customer_role'.tr),
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFF64748B),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Contact Channels Section
                    if (isAccepted) ...[
                      Text(
                        'contact_channels_header'.tr.isNotEmpty && 'contact_channels_header'.tr != 'contact_channels_header'
                            ? 'contact_channels_header'.tr
                            : 'قنوات الاتصال',
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (sender.email.isNotEmpty)
                        _buildUnlockedContactRow(Icons.email_outlined, 'email_address_label'.tr, sender.email),
                      () {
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

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (formPhone.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _buildUnlockedContactRow(Icons.phone_android_outlined, 'phone_number_label'.tr, formPhone),
                            ],
                            if (formWhatsapp.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _buildUnlockedContactRow(Icons.chat_bubble_outline_rounded, 'whatsapp_label_short'.tr, formWhatsapp),
                            ],
                            if (formLoc.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _buildUnlockedContactRow(Icons.location_on_outlined, 'store_delivery_address_label'.tr, formLoc),
                            ],
                          ],
                        );
                      }(),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_rounded, color: Color(0xFFFF7A00), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'unlock_channels_desc'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  color: const Color(0xFFC67C4E),
                                  fontWeight: FontWeight.bold,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Action Buttons
                    if (isPending) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                Get.back();
                                await notificationsController.declineMatch(notification.id);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFEF4444),
                                side: const BorderSide(color: Color(0xFFFCA5A5)),
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              ),
                              child: Text(
                                'decline_btn'.tr,
                                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                Get.back();
                                await notificationsController.acceptMatch(notification.id);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF7A00),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                elevation: 0,
                              ),
                              child: Text(
                                'accept_match_btn'.tr,
                                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A00),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          elevation: 0,
                        ),
                        child: Text(
                          'done_btn'.tr.isNotEmpty && 'done_btn'.tr != 'done_btn' ? 'done_btn'.tr : 'تم',
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildInfoBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        text,
        style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF475569), fontWeight: FontWeight.bold),
      ),
    );
  }

  static Widget _buildUnlockedContactRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              Get.snackbar(
                'copied_title'.tr.isNotEmpty && 'copied_title'.tr != 'copied_title' ? 'copied_title'.tr : 'تم النسخ',
                'value_copied_clipboard'.trParams({'value': value}),
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFFFF7A00),
                colorText: Colors.white,
                duration: const Duration(milliseconds: 1500),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.copy_rounded, color: Colors.grey.shade500, size: 14),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.isNotEmpty ? label : 'معلومات الاتصال',
                  style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 10.5, fontWeight: FontWeight.bold),
                ),
                Text(
                  value,
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, color: const Color(0xFF16A34A), size: 16),
          ),
        ],
      ),
    );
  }
}
