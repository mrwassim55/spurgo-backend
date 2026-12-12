import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../notifications/match_party.dart';
import 'track_screen.dart';
import '../../notifications/models/notification_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/widgets/support_bottom_sheet.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../offers/models/offer_model.dart';

class TrackingDetailScreen extends StatelessWidget {
  const TrackingDetailScreen({super.key});

  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _green = Color(0xFF16A34A);
  static const _blue = Color(0xFF2563EB);
  static const _red = Color(0xFFDC2626);

  String _cleanTitle(String raw, AccessoryRequest? request, bool isArabic) {
    if (request != null) {
      final car = [
        request.vehicleBrand.trim(),
        request.vehicleModel.trim(),
        request.vehicleYear.trim(),
      ].where((s) => s.isNotEmpty).join(' ');
      if (car.isNotEmpty) return car;
    }

    var text = raw.trim();
    // Strip noisy system notification prefixes
    for (final prefix in [
      'طلب قطعة جديد:',
      'New Part Request:',
      'عرض جديد على طلبك:',
      'New Offer:',
    ]) {
      if (text.startsWith(prefix)) {
        text = text.substring(prefix.length).trim();
      }
    }

    // Translate trailing English category after "—"
    if (text.contains('—')) {
      final parts = text.split('—').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        final translatedTail = _translateCategory(parts.last, isArabic);
        return '${parts.first} · $translatedTail';
      }
      return parts.join(' ');
    }
    return text.isEmpty ? (isArabic ? 'تفاصيل الطلب' : 'Order Details') : text;
  }

  String _translateCategory(String raw, bool isArabic) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final translated = trimmed.tr;
    if (translated != trimmed && translated.isNotEmpty) return translated;
    if (!isArabic) return trimmed;
    switch (trimmed.toLowerCase()) {
      case 'accessories':
        return 'إكسسوارات';
      case 'engine parts':
      case 'engine':
        return 'قطع المحرك';
      case 'body parts':
      case 'body':
        return 'قطع الهيكل';
      case 'brake system':
      case 'brakes':
        return 'نظام المكابح';
      case 'suspension':
        return 'نظام التعليق';
      case 'electrical':
        return 'الكهرباء والإضاءة';
      case 'transmission':
        return 'ناقل الحركة';
      case 'cooling & ac':
        return 'التبريد والتكييف';
      case 'filters & fluids':
        return 'الفلاتر والزيوت';
      case 'wheels & tires':
        return 'الإطارات والجنوط';
      default:
        return trimmed;
    }
  }

  void _copyValue(String value, String label) {
    HapticFeedback.selectionClick();
    Clipboard.setData(ClipboardData(text: value));
    Get.snackbar(
      'copied'.tr,
      'copied_message'.trParams({'label': label}),
      backgroundColor: _green.withOpacity(0.95),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(14),
      borderRadius: 8,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _launchContact({
    required String type,
    required String value,
    required String label,
    required bool isArabic,
  }) async {
    HapticFeedback.selectionClick();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      Get.snackbar(
        'error'.tr,
        isArabic ? 'لا تتوفر بيانات تواصل حالياً.' : 'No contact detail available.',
        backgroundColor: _red.withOpacity(0.92),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
        borderRadius: 8,
      );
      return;
    }

    Uri? uri;
    if (type == 'call') {
      final cleaned = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
      uri = Uri(scheme: 'tel', path: cleaned);
    } else if (type == 'whatsapp') {
      final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
      uri = Uri.parse('https://wa.me/$digits');
    } else if (type == 'email') {
      uri = Uri(scheme: 'mailto', path: trimmed);
    }

    if (uri != null) {
      try {
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (launched) return;
      } catch (_) {}
    }

    // Fallback to copying cleanly if device cannot launch external app
    _copyValue(trimmed, label);
  }

  @override
  Widget build(BuildContext context) {
    final TrackingItem item = Get.arguments as TrackingItem;
    final bool isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    // Resolve linked request & offer once so the whole screen uses real live data
    final requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : null;
    final offersController = Get.isRegistered<OffersController>()
        ? Get.find<OffersController>()
        : null;

    final notif = item.notification;
    final AccessoryRequest? linkedRequest = item.request ??
        (notif?.requestId != null && requestsController != null
            ? (requestsController.availableRequests
                    .firstWhereOrNull((r) => r.id == notif!.requestId) ??
                requestsController.myRequests
                    .firstWhereOrNull((r) => r.id == notif!.requestId))
            : null);

    final Offer? linkedOffer = item.offer ??
        (notif?.offerId != null && offersController != null
            ? (offersController.allOffers
                    .firstWhereOrNull((o) => o.id == notif!.offerId) ??
                offersController.customerOffers
                    .firstWhereOrNull((o) => o.id == notif!.offerId))
            : null);

    final bool isSentOfferOnly = notif == null && linkedOffer != null;

    final Color accentColor;
    final IconData statusIcon;
    final String statusBadge;
    final String statusHeadline;
    final String statusSubline;

    if (item.status == 'accepted') {
      accentColor = _green;
      statusIcon = Icons.handshake_rounded;
      statusBadge = isArabic ? 'تم التطابق' : 'Matched';
      statusHeadline = isArabic ? 'الصفقة نشطة وجاهزة للتواصل' : 'Deal active & ready to connect';
      statusSubline = isArabic
          ? 'يمكنك التواصل مباشرة مع الطرف الآخر لإتمام التسليم.'
          : 'You can contact the other party directly to finalize delivery.';
    } else if (item.status == 'declined') {
      accentColor = _red;
      statusIcon = Icons.cancel_rounded;
      statusBadge = isArabic ? 'مرفوض' : 'Declined';
      statusHeadline = isSentOfferOnly
          ? (isArabic ? 'لم يتم قبول العرض' : 'Offer not accepted')
          : (isArabic ? 'تم إلغاء طلب التطابق' : 'Match request declined');
      statusSubline = isArabic
          ? 'يمكنك متابعة العروض أو الطلبات الأخرى المتاحة.'
          : 'You can browse other available offers or requests.';
    } else {
      accentColor = _orange;
      statusIcon = Icons.hourglass_top_rounded;
      statusBadge = isArabic ? 'قيد الانتظار' : 'Pending';
      statusHeadline = isSentOfferOnly
          ? (isArabic ? 'تم إرسال عرضك — بانتظار رد العميل' : 'Offer sent — awaiting customer')
          : (isArabic ? 'بانتظار قبول طلب التطابق' : 'Waiting for match acceptance');
      statusSubline = isSentOfferOnly
          ? (isArabic
              ? 'ستصلك إشعارات فورية وسيتم فتح بيانات التواصل فور قبول العميل لعرضك.'
              : 'You will be notified and contact details will unlock once the customer accepts your offer.')
          : (isArabic
              ? 'سيتم فتح بيانات التواصل فور قبول الطرف الآخر.'
              : 'Contact details unlock as soon as the other party accepts.');
    }

    final completedSteps = item.steps.where((s) => s.isCompleted).length;
    final totalSteps = item.steps.isEmpty ? 1 : item.steps.length;
    final progress = (completedSteps / totalSteps).clamp(0.0, 1.0);

    final cleanHeadline = _cleanTitle(item.title, linkedRequest, isArabic);
    final categoryLabel = linkedRequest != null && linkedRequest.category.trim().isNotEmpty
        ? _translateCategory(linkedRequest.category, isArabic)
        : '';
    final deliveryLabel = linkedOffer != null && linkedOffer.deliveryTime.trim().isNotEmpty
        ? linkedOffer.deliveryTime.tr
        : item.eta;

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
          automaticallyImplyLeading: false,
          centerTitle: true,
          toolbarHeight: 54,
          leadingWidth: 56,
          leading: const SpurgoBackButton(),
          title: Text(
            'track_status'.tr,
            style: GoogleFonts.cairo(
              color: _ink,
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, thickness: 1, color: _line),
          ),
        ),
        body: SafeArea(
          top: false,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Live Status & Progress Hero Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _line),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Column(
                        children: [
                          Container(height: 3.5, color: accentColor),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Order ref (tap to copy) + Status pill
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () => _copyValue(
                                        '#${item.orderId}',
                                        isArabic ? 'رقم الطلب' : 'Order ID',
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: _line),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              isArabic ? 'طلب' : 'Order',
                                              style: GoogleFonts.cairo(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: _muted,
                                                height: 1.1,
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            Directionality(
                                              textDirection: TextDirection.ltr,
                                              child: Text(
                                                '#${item.orderId}',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                  color: _ink,
                                                  height: 1.1,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            const Icon(
                                              Icons.copy_rounded,
                                              size: 12,
                                              color: _muted,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        statusBadge,
                                        style: GoogleFonts.cairo(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          height: 1.15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Status Icon + Headline
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        statusIcon,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            statusHeadline,
                                            style: GoogleFonts.cairo(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w900,
                                              color: _ink,
                                              height: 1.25,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            statusSubline,
                                            style: GoogleFonts.cairo(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              color: _muted,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                // Progress Bar + Step Fraction
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: progress,
                                          minHeight: 7,
                                          backgroundColor: const Color(0xFFF1F5F9),
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            accentColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        '$completedSteps / $totalSteps',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: accentColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),
                                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                const SizedBox(height: 12),

                                // Clean Order Summary Title + Metadata Chips
                                Text(
                                  cleanHeadline,
                                  style: GoogleFonts.cairo(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    if (categoryLabel.isNotEmpty)
                                      _buildMetaChip(
                                        icon: Icons.category_outlined,
                                        text: categoryLabel,
                                        color: const Color(0xFF1D4ED8),
                                        bg: const Color(0xFFDBEAFE),
                                        border: const Color(0xFF93C5FD),
                                      ),
                                    if (linkedOffer != null) ...[
                                      _buildMetaChip(
                                        icon: Icons.payments_outlined,
                                        text:
                                            '${linkedOffer.price.toStringAsFixed(linkedOffer.price.truncateToDouble() == linkedOffer.price ? 0 : 2)} ${'lyd'.tr}',
                                        color: const Color(0xFF15803D),
                                        bg: const Color(0xFFDCFCE7),
                                        border: const Color(0xFF86EFAC),
                                      ),
                                      if (linkedOffer.condition.trim().isNotEmpty)
                                        _buildMetaChip(
                                          icon: Icons.verified_outlined,
                                          text: linkedOffer.condition.tr,
                                          color: const Color(0xFF1E293B),
                                          bg: const Color(0xFFE2E8F0),
                                          border: const Color(0xFFCBD5E1),
                                        ),
                                    ],
                                    if (deliveryLabel.trim().isNotEmpty)
                                      _buildMetaChip(
                                        icon: Icons.local_shipping_outlined,
                                        text: deliveryLabel,
                                        color: const Color(0xFFC2410C),
                                        bg: const Color(0xFFFFEDD5),
                                        border: const Color(0xFFFDBA74),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 2. Partner Contact Card OR Sent Offer Summary Card OR Carrier Summary
                  if (notif != null && notif.sender.id != notif.receiver.id)
                    _buildPartnerCard(
                      context,
                      notif,
                      linkedRequest: linkedRequest,
                      linkedOffer: linkedOffer,
                      isArabic: isArabic,
                    )
                  else if (linkedOffer != null)
                    _buildOfferPropositionCard(
                      linkedOffer,
                      status: item.status,
                      isArabic: isArabic,
                    )
                  else
                    _buildCarrierCard(item, isArabic),

                  const SizedBox(height: 12),

                  // 3. Deal Progress Timeline Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _line),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Column(
                        children: [
                          Container(height: 3, color: _orange),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: _orange,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Icon(
                                        Icons.timeline_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        'deal_progress'.tr,
                                        style: GoogleFonts.cairo(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: _ink,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF7ED),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: const Color(0xFFFDBA74),
                                        ),
                                      ),
                                      child: Text(
                                        isArabic
                                            ? '$completedSteps من $totalSteps مكتمل'
                                            : '$completedSteps/$totalSteps done',
                                        style: GoogleFonts.cairo(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFFC2410C),
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: item.steps.length,
                                  itemBuilder: (context, index) {
                                    return _buildTimelineStep(
                                      item.steps[index],
                                      index == item.steps.length - 1,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 4. Compact Support Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: _orange,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.headset_mic_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'having_trouble_match'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: _ink,
                                  height: 1.25,
                                ),
                              ),
                              Text(
                                isArabic
                                    ? 'فريق الدعم متاح 24/7 لمساعدتك'
                                    : 'Support team available 24/7',
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  color: _muted,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () => showSupportBottomSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _orange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Text(
                              isArabic ? 'الدعم' : 'Support',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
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
        ),
      ),
    );
  }

  Widget _buildMetaChip({
    required IconData icon,
    required String text,
    required Color color,
    required Color bg,
    Color? border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: border ?? color.withOpacity(0.32),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferPropositionCard(
    Offer offer, {
    required String status,
    required bool isArabic,
  }) {
    final priceStr = offer.price.toStringAsFixed(
      offer.price.truncateToDouble() == offer.price ? 0 : 2,
    );
    final notes = (offer.notes ?? '').trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _orange,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.local_offer_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'تفاصيل عرضك المرسل' : 'Your Submitted Offer',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      offer.deliveryTime.trim().isNotEmpty
                          ? offer.deliveryTime.tr
                          : (isArabic ? 'الاستلام من المحل' : 'Pickup from store'),
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        color: _muted,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Text(
                  '$priceStr ${'lyd'.tr}',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: _green,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
          if (offer.deliveryAvailable || offer.exchangeAvailable || notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            if (offer.deliveryAvailable || offer.exchangeAvailable)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (offer.deliveryAvailable)
                    _buildMetaChip(
                      icon: Icons.local_shipping_outlined,
                      text: 'delivery_available'.tr,
                      color: const Color(0xFF1D4ED8),
                      bg: const Color(0xFFDBEAFE),
                      border: const Color(0xFF93C5FD),
                    ),
                  if (offer.exchangeAvailable)
                    _buildMetaChip(
                      icon: Icons.swap_horiz_rounded,
                      text: 'exchange_available'.tr,
                      color: const Color(0xFF6D28D9),
                      bg: const Color(0xFFEDE9FE),
                      border: const Color(0xFFC4B5FD),
                    ),
                ],
              ),
            if (notes.isNotEmpty) ...[
              if (offer.deliveryAvailable || offer.exchangeAvailable)
                const SizedBox(height: 8),
              Text(
                notes,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: const Color(0xFF334155),
                  height: 1.45,
                ),
              ),
            ],
          ],
          if (status != 'accepted') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline_rounded, color: _orange, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'بيانات التواصل مع العميل محمية وستُفتح تلقائياً فور قبول العميل لعرضك.'
                          : 'Customer contact details are locked and will unlock automatically once your offer is accepted.',
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF9A3412),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCarrierCard(TrackingItem item, bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _orange,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.inventory_2_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'شركة الشحن' : 'CARRIER',
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: _muted,
                  ),
                ),
                Text(
                  item.carrier,
                  style: GoogleFonts.cairo(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isArabic ? 'رقم التتبع' : 'TRACKING',
                style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: _muted,
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  item.trackingNumber,
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _orange,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerCard(
    BuildContext context,
    NotificationModel notif, {
    AccessoryRequest? linkedRequest,
    Offer? linkedOffer,
    required bool isArabic,
  }) {
    final currentUserId = Get.find<AuthController>().currentUser.value?.id;
    final isCurrentUserSender = notif.sender.id == currentUserId;
    final partner = isCurrentUserSender ? notif.receiver : notif.sender;
    final isAccepted = notif.status == 'accepted';
    final company = (partner.companyName ?? '').trim();
    final displayName = (partner.role == 'supplier' && company.isNotEmpty)
        ? company
        : partner.fullName.trim();
    final secondaryName = (partner.role == 'supplier' &&
            company.isNotEmpty &&
            partner.fullName.trim().isNotEmpty &&
            company.toLowerCase() != partner.fullName.trim().toLowerCase())
        ? partner.fullName.trim()
        : '';

    final isVerifiedSupplier =
        partner.role == 'supplier' && partner.verificationStatus == 'approved';

    final party = MatchParty.of(
      partner,
      request: linkedRequest,
      offer: linkedOffer,
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _orange,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  partner.role == 'supplier'
                      ? Icons.storefront_rounded
                      : Icons.person_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName
                                : (isArabic ? 'مستخدم سبورجو' : 'Spurgo User'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                              height: 1.25,
                            ),
                          ),
                        ),
                        if (isVerifiedSupplier) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: _blue,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: isVerifiedSupplier
                                ? const Color(0xFFEFF6FF)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            partner.role == 'supplier'
                                ? (isVerifiedSupplier
                                    ? (isArabic ? 'مورد موثّق' : 'Verified Supplier')
                                    : (isArabic ? 'حساب مورد' : 'Supplier'))
                                : (isArabic ? 'عميل' : 'Customer'),
                            style: GoogleFonts.cairo(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isVerifiedSupplier ? _blue : _muted,
                              height: 1.2,
                            ),
                          ),
                        ),
                        if (secondaryName.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              secondaryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                color: _muted,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          if (isAccepted) ...[
            if (party.phone.isNotEmpty) ...[
              InkWell(
                onTap: () => _copyValue(
                  party.phone,
                  isArabic ? 'رقم الهاتف' : 'Phone Number',
                ),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _line),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.phone_outlined, size: 15, color: _muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            party.phone,
                            textAlign: isArabic ? TextAlign.right : TextAlign.left,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isArabic ? 'نسخ' : 'Copy',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _orange,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Expanded(
                  child: _buildContactAction(
                    type: 'call',
                    icon: Icons.phone_rounded,
                    label: isArabic ? 'اتصال' : 'Call',
                    value: party.phone,
                    bgColor: _blue,
                    isArabic: isArabic,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildContactAction(
                    type: 'whatsapp',
                    icon: Icons.chat_bubble_rounded,
                    label: isArabic ? 'واتساب' : 'WhatsApp',
                    value: party.whatsapp,
                    bgColor: _green,
                    isArabic: isArabic,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildContactAction(
                    type: 'email',
                    icon: Icons.email_rounded,
                    label: isArabic ? 'البريد' : 'Email',
                    value: partner.email,
                    bgColor: const Color(0xFF334155),
                    isArabic: isArabic,
                  ),
                ),
              ],
            ),
            if (party.location.isNotEmpty) ...[
              const SizedBox(height: 10),
              Material(
                color: const Color(0xFFF8FAFC),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: _line),
                ),
                child: InkWell(
                  onTap: party.openMap,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: _orange,
                          size: 16,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            party.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF334155),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'open_in_maps'.tr,
                              style: GoogleFonts.cairo(
                                color: _orange,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.open_in_new_rounded,
                              size: 12.5,
                              color: _orange,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline_rounded, color: _orange, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'locked_contact_desc'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF9A3412),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactAction({
    required String type,
    required IconData icon,
    required String label,
    required String value,
    required Color bgColor,
    required bool isArabic,
  }) {
    final bool hasValue = value.trim().isNotEmpty;
    return SizedBox(
      height: 40,
      child: Material(
        color: hasValue ? bgColor : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: () => _launchContact(
            type: type,
            value: value,
            label: label,
            isArabic: isArabic,
          ),
          onLongPress: hasValue ? () => _copyValue(value, label) : null,
          borderRadius: BorderRadius.circular(6),
          splashColor: Colors.white.withOpacity(0.18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: hasValue ? Colors.white : const Color(0xFF94A3B8),
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: hasValue ? Colors.white : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? _orange : Colors.white,
                  border: isCompleted
                      ? null
                      : Border.all(
                          color: isActive ? _orange : const Color(0xFFCBD5E1),
                          width: 2,
                        ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                    : isActive
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: _orange,
                              ),
                            ),
                          )
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: isCompleted ? _orange : _line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 2 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      step.title,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: (isCompleted || isActive)
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: (isCompleted || isActive)
                            ? _ink
                            : const Color(0xFF94A3B8),
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFFFFF7ED)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      step.time,
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isCompleted
                            ? const Color(0xFFC2410C)
                            : const Color(0xFF64748B),
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
