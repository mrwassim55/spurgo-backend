import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../auth/models/user_model.dart';
import '../controllers/notifications_controller.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/app_snackbar.dart';
import '../match_party.dart';

import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/models/offer_model.dart';

class MatchContactDialog {
  static void show({
    required BuildContext context,
    required UserModel targetUser,
    String? requestId,
    String? offerId,
    String? contactPhone,
  }) {
    final notificationsController = Get.put(NotificationsController());

    AccessoryRequest? request;
    if (requestId != null && Get.isRegistered<RequestsController>()) {
      final reqsCtrl = Get.find<RequestsController>();
      request = reqsCtrl.availableRequests.firstWhereOrNull((r) => r.id == requestId) ??
                reqsCtrl.myRequests.firstWhereOrNull((r) => r.id == requestId);
    }

    Offer? offer;
    if (offerId != null && Get.isRegistered<OffersController>()) {
      final offersCtrl = Get.find<OffersController>();
      offer = offersCtrl.allOffers.firstWhereOrNull((o) => o.id == offerId) ??
              offersCtrl.customerOffers.firstWhereOrNull((o) => o.id == offerId);
    }

    final party = MatchParty.of(targetUser, request: request, offer: offer, contactPhone: contactPhone);

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Orange Accent Line
            Container(
              height: 3,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFFF7A00),
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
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
                              'proposed_match_title'.tr.isNotEmpty && 'proposed_match_title'.tr != 'proposed_match_title'
                                  ? 'proposed_match_title'.tr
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

                    // Store / customer card
                    Text(
                      party.header,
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
                            url: targetUser.avatar,
                            radius: 20,
                            fallbackIcon: party.isStore ? Icons.storefront_rounded : Icons.person,
                            iconSize: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  party.title,
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                Text(
                                  party.subtitle,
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

                    // Contact Info Section
                    Text(
                      'contact_information_header'.tr.isNotEmpty && 'contact_information_header'.tr != 'contact_information_header'
                          ? 'contact_information_header'.tr
                          : 'قنوات الاتصال',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        color: const Color(0xFF16A34A),
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildContactRow(
                      Icons.email_outlined,
                      'email_address_label'.tr,
                      targetUser.email,
                      isLtrValue: targetUser.email.trim().isNotEmpty,
                    ),
                    const SizedBox(height: 8),
                    _buildContactRow(
                      Icons.phone_android_outlined,
                      'phone_number_label'.tr,
                      party.phone.isNotEmpty ? party.phone : 'not_provided_label'.tr,
                      isLtrValue: party.phone.isNotEmpty,
                    ),
                    const SizedBox(height: 8),
                    _buildContactRow(
                      Icons.chat_bubble_outline_rounded,
                      'whatsapp_label_short'.tr,
                      party.whatsapp.isNotEmpty ? party.whatsapp : 'not_provided_label'.tr,
                      isLtrValue: party.whatsapp.isNotEmpty,
                    ),
                    const SizedBox(height: 8),
                    _buildContactRow(
                      Icons.location_on_outlined,
                      party.locationLabel,
                      party.location.isNotEmpty ? party.location : 'not_provided_label'.tr,
                      onOpen: party.location.isNotEmpty ? party.openMap : null,
                    ),

                    const SizedBox(height: 20),

                    // Notify Action Button
                    ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        await notificationsController.sendMatchRequest(
                          receiverId: targetUser.id,
                          requestId: requestId,
                          offerId: offerId,
                        );
                        if (Get.isRegistered<OffersController>()) {
                          Get.find<OffersController>().fetchOffersForCustomerRequests();
                        }
                      },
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildContactRow(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onOpen,
    bool isLtrValue = false,
  }) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, color: const Color(0xFF16A34A), size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.isNotEmpty ? label : 'معلومات الاتصال',
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF94A3B8),
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    value,
                    textDirection: isLtrValue ? TextDirection.ltr : null,
                    textAlign: isLtrValue
                        ? (isAr ? TextAlign.right : TextAlign.left)
                        : TextAlign.start,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                if (onOpen != null)
                  Text(
                    'open_in_maps'.tr,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFF7A00),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              AppSnackbar.show(
                title: 'copied_title'.tr.isNotEmpty && 'copied_title'.tr != 'copied_title'
                    ? 'copied_title'.tr
                    : 'تم النسخ',
                message: 'value_copied_clipboard'.trParams({'value': value}),
                icon: Icons.copy_rounded,
                accentColor: const Color(0xFFFF7A00),
                duration: const Duration(milliseconds: 1800),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Icon(
                Icons.copy_rounded,
                color: Colors.grey.shade600,
                size: 14,
              ),
            ),
          ),
        ],
      ),
    );
    return onOpen == null ? row : GestureDetector(onTap: onOpen, behavior: HitTestBehavior.opaque, child: row);
  }
}
