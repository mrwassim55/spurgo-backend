import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'track_screen.dart';
import '../../notifications/models/notification_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/widgets/support_bottom_sheet.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';

import 'package:google_fonts/google_fonts.dart';

class TrackingDetailScreen extends StatelessWidget {
  const TrackingDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TrackingItem item = Get.arguments as TrackingItem;

    Color statusBgColor;
    Color statusTextColor;
    String displayStatus = '';
    if (item.status == 'accepted') {
      statusBgColor = const Color(0xFFF0FDF4);
      statusTextColor = const Color(0xFF16A34A);
      displayStatus = 'connected'.tr;
    } else if (item.status == 'declined') {
      statusBgColor = const Color(0xFFFEF2F2);
      statusTextColor = const Color(0xFFDC2626);
      displayStatus = 'declined'.tr;
    } else {
      statusBgColor = const Color(0xFFFFF7ED);
      statusTextColor = const Color(0xFFFF7A00);
      displayStatus = 'pending'.tr;
    }

    final accentColor = item.status == 'accepted' ? const Color(0xFF16A34A) : const Color(0xFFFF7A00);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1),
                ),
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(
                      (Get.locale?.languageCode == 'en')
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: const Color(0xFFFF7A00),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            'track_status'.tr,
            style: GoogleFonts.cairo(
              color: const Color(0xFFFF7A00),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              color: const Color(0xFFF1F5F9),
              height: 1.2,
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Map Header Card
              Container(
                height: 190,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2),
                  child: Stack(
                    children: [
                      Image.asset(
                        'lib/assets/delivery_map.png',
                        height: double.infinity,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFF23393E),
                            child: const Center(
                              child: Icon(Icons.map_outlined, color: Colors.white30, size: 48),
                            ),
                          );
                        },
                      ),
                      // Gradient Overlay for High Contrast
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withOpacity(0.35),
                                Colors.transparent,
                                Colors.black.withOpacity(0.2),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      // Top Accent Line
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 3,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF7A00),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
                          ),
                        ),
                      ),
                      // ETA Badge
                      Positioned(
                        left: 14,
                        bottom: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFFFEDD5), width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF16A34A),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.local_shipping_rounded, color: Color(0xFFFF7A00), size: 15),
                              const SizedBox(width: 6),
                              Text(
                                'ETA: ${item.eta.toUpperCase()}',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2. Order Information Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: accentColor.withOpacity(0.25), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2),
                  child: Column(
                    children: [
                      Container(
                        height: 3,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(3.2)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Text(
                                    'ORDER #${item.orderId}',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusBgColor,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: statusTextColor.withOpacity(0.3)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: statusTextColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        displayStatus.toUpperCase(),
                                        style: GoogleFonts.cairo(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: statusTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.title,
                              style: GoogleFonts.cairo(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Text(
                                item.vehicleInfo,
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Partner Details
                            if (item.notification != null) ...[
                              _buildPartnerBox(context, item.notification!),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: const Icon(Icons.inventory_2_rounded, color: Color(0xFFFF7A00), size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'CARRIER',
                                            style: GoogleFonts.cairo(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF94A3B8),
                                            ),
                                          ),
                                          Text(
                                            item.carrier,
                                            style: GoogleFonts.cairo(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'TRACKING',
                                          style: GoogleFonts.cairo(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF94A3B8),
                                          ),
                                        ),
                                        Text(
                                          item.trackingNumber,
                                          style: GoogleFonts.cairo(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: const Color(0xFFFF7A00),
                                          ),
                                        ),
                                      ],
                                    ),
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
              ),
              const SizedBox(height: 14),

              // 3. Delivery Progress Stepper
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2),
                  child: Column(
                    children: [
                      Container(
                        height: 3,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF7A00),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'deal_progress'.tr,
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFF0F172A),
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
                                    '${item.steps.length} خطوات',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFFF7A00),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: item.steps.length,
                              itemBuilder: (context, index) {
                                final step = item.steps[index];
                                final isLast = index == item.steps.length - 1;
                                return _buildTimelineStep(step, isLast);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 4. Contact Support Banner Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF7ED), Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF7A00).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(Icons.headset_mic_rounded, color: Color(0xFFFF7A00), size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'having_trouble_match'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'فريق الدعم متاح 24/7 لمساعدتك',
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => showSupportBottomSheet(context),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF7A00).withOpacity(0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.support_agent_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'contact_support'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildPartnerBox(BuildContext context, NotificationModel notif) {
    final currentUserId = Get.find<AuthController>().currentUser.value?.id;
    final isCurrentUserSender = notif.sender.id == currentUserId;
    final partner = isCurrentUserSender ? notif.receiver : notif.sender;
    final isAccepted = notif.status == 'accepted';

    final partnerRoleText = partner.role == 'supplier'
        ? ('supplier_role'.tr.isNotEmpty && 'supplier_role'.tr != 'supplier_role' ? 'supplier_role'.tr : 'Supplier')
        : ('customer_role'.tr.isNotEmpty && 'customer_role'.tr != 'customer_role' ? 'customer_role'.tr : 'Customer');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.2)),
                ),
                child: const Center(
                  child: Icon(Icons.person_rounded, color: Color(0xFFFF7A00), size: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      partnerRoleText.toUpperCase(),
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      partner.fullName,
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    if (partner.companyName != null && partner.companyName!.isNotEmpty) ...[
                      Text(
                        partner.companyName!,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 14),
          if (isAccepted) ...[
            // Unlocked contact actions
            (() {
              final requestsController = Get.isRegistered<RequestsController>() ? Get.find<RequestsController>() : null;
              final offersController = Get.isRegistered<OffersController>() ? Get.find<OffersController>() : null;

              final request = notif.requestId != null && requestsController != null
                  ? (requestsController.availableRequests.firstWhereOrNull((r) => r.id == notif.requestId) ??
                     requestsController.myRequests.firstWhereOrNull((r) => r.id == notif.requestId))
                  : null;

              final offer = notif.offerId != null && offersController != null
                  ? (offersController.allOffers.firstWhereOrNull((o) => o.id == notif.offerId) ??
                     offersController.customerOffers.firstWhereOrNull((o) => o.id == notif.offerId))
                  : null;

              final partnerIsSupplier = partner.role == 'supplier';
              final effectivePhone = partnerIsSupplier
                  ? (offer?.phoneNumber ?? partner.phoneNumber ?? '')
                  : (request?.phoneNumber ?? partner.phoneNumber ?? '');

              final effectiveRegion = partnerIsSupplier
                  ? (offer?.region ?? '')
                  : (request?.region ?? '');

              final effectiveCity = partnerIsSupplier
                  ? (offer?.city ?? '')
                  : (request?.city ?? '');

              final effectiveAddress = partnerIsSupplier
                  ? ''
                  : (request?.address ?? '');

              final locRepo = Get.find<LibyaLocationRepository>();
              final locString = [
                locRepo.getCityName(effectiveRegion, effectiveCity),
                locRepo.getRegionName(effectiveRegion),
                if (effectiveAddress.trim().isNotEmpty) effectiveAddress.trim(),
              ].where((s) => s.isNotEmpty).join(', ');

              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildContactAction(
                        context: context,
                        icon: Icons.phone_android_rounded,
                        label: 'Call',
                        value: effectivePhone,
                        bgTint: const Color(0xFFEFF6FF),
                        borderTint: const Color(0xFFBFDBFE),
                        themeColor: const Color(0xFF2563EB),
                      ),
                      _buildContactAction(
                        context: context,
                        icon: Icons.chat_bubble_rounded,
                        label: 'WhatsApp',
                        value: partner.whatsapp ?? '',
                        bgTint: const Color(0xFFF0FDF4),
                        borderTint: const Color(0xFFBBF7D0),
                        themeColor: const Color(0xFF16A34A),
                      ),
                      _buildContactAction(
                        context: context,
                        icon: Icons.email_rounded,
                        label: 'Email',
                        value: partner.email,
                        bgTint: const Color(0xFFFFF7ED),
                        borderTint: const Color(0xFFFFEDD5),
                        themeColor: const Color(0xFFFF7A00),
                      ),
                    ],
                  ),
                  if (locString.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on_rounded, color: Color(0xFFFF7A00), size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              locString,
                              style: GoogleFonts.cairo(color: const Color(0xFF475569), fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            })(),
          ] else ...[
            // Locked info
            Row(
              children: [
                const Icon(Icons.lock_outline_rounded, color: Color(0xFFFF7A00), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'locked_contact_desc'.tr,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactAction({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    Color? bgTint,
    Color? borderTint,
    Color? themeColor,
  }) {
    final effectiveBg = bgTint ?? const Color(0xFFFFF7ED);
    final effectiveBorder = borderTint ?? const Color(0xFFFFEDD5);
    final effectiveTheme = themeColor ?? const Color(0xFFFF7A00);

    return InkWell(
      onTap: () {
        if (value.isEmpty) {
          Get.snackbar(
            'error'.tr,
            'No contact detail available.',
            backgroundColor: Colors.red.withOpacity(0.8),
            colorText: Colors.white,
          );
          return;
        }
        Clipboard.setData(ClipboardData(text: value));
        Get.snackbar(
          'copied'.tr,
          'copied_message'.trParams({'label': label}),
          backgroundColor: const Color(0xFF16A34A).withOpacity(0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      },
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: effectiveBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: effectiveTheme, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: effectiveTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep(TrackingStep step, bool isLast) {
    final isCompleted = step.isCompleted;
    final isActive = step.isActive;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vertical Indicator Line Builder
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? const Color(0xFFFF7A00)
                      : Colors.white,
                  border: isCompleted
                      ? null
                      : Border.all(
                          color: isActive
                              ? const Color(0xFFFF7A00)
                              : const Color(0xFFCBD5E1),
                          width: 2,
                        ),
                  boxShadow: isCompleted || isActive
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFF7A00).withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : isActive
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFFF7A00),
                              ),
                            ),
                          )
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isCompleted
                        ? const Color(0xFFFF7A00)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Step Description Builder
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: (isCompleted || isActive)
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isCompleted || isActive) ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    step.time,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: (isCompleted || isActive)
                          ? const Color(0xFF475569)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
