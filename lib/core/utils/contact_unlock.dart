import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_fonts/google_fonts.dart';
import '../config/app_config.dart';
import '../network/api_result.dart';
import 'app_snackbar.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/offers/models/offer_model.dart';
import '../../features/offers/services/offer_api_service.dart';
import '../../features/points/widgets/payment_checkout_dialog.dart';
import '../../features/offers/controllers/offers_controller.dart';
import '../../features/notifications/controllers/notifications_controller.dart';
import '../../features/notifications/widgets/match_contact_dialog.dart';
import '../../features/requests/controllers/requests_controller.dart';

/// Reveals the store behind an offer (client doc §3). The server decides:
/// free trial → unused paid search → points → 402 with the search plans.
/// Returns the offer with its store visible, or null if the user backed out.
class ContactUnlock {
  ContactUnlock._();

  static Future<Offer?> unlock(String offerId) async {
    final api = Get.find<OfferApiService>();
    try {
      return Offer.fromJson((await api.unlockOffer(offerId)).data);
    } on DioException catch (e) {
      if (e.response?.statusCode != 402) {
        AppSnackbar.error(dioErrorMessage(e));
        return null;
      }
      final paywall = Map<String, dynamic>.from(e.response!.data as Map);
      final choice = await _showPaywall(paywall);
      if (choice == null) return null;

      try {
        if (choice == 'points') {
          final res = await api.unlockOffer(offerId, usePoints: true);
          await Get.find<AuthController>().refreshProfile();
          return Offer.fromJson(res.data);
        }
        if (!AppConfig.allowInAppCheckout) {
          return null;
        }
        final plan = choice as Map<String, dynamic>;
        final paid = await PaymentCheckoutDialog.show(
          Get.context!,
          planId: plan['planId'].toString(),
          planName: _isAr ? plan['nameAr'].toString() : plan['nameEn'].toString(),
          amountLYD: double.tryParse('${plan['price']}') ?? 0,
          points: int.tryParse('${plan['points']}') ?? 0,
        );
        if (!paid) return null;
        return Offer.fromJson((await api.unlockOffer(offerId)).data);
      } on DioException catch (e) {
        AppSnackbar.error(dioErrorMessage(e));
        return null;
      }
    }
  }

  /// Already matched (store accepted, customer confirmed purchase, or the request is closed).
  static bool isMatched(Offer offer) {
    if (offer.status.toLowerCase() == 'accepted' || offer.completedAt != null) {
      return true;
    }
    if (Get.isRegistered<NotificationsController>()) {
      final matches = Get.find<NotificationsController>().myMatches;
      final hasAccepted = matches.any(
        (m) =>
            m.sender.id != m.receiver.id &&
            m.offerId == offer.id &&
            m.status.toLowerCase() == 'accepted',
      );
      if (hasAccepted) return true;
    }
    final requestStatus = offer.request?.status ??
        (Get.isRegistered<RequestsController>()
            ? Get.find<RequestsController>()
                .myRequests
                .firstWhereOrNull((r) => r.id == offer.requestId)
                ?.status
            : null);
    return requestStatus?.toLowerCase() == 'completed';
  }

  /// Customer already sent a match/accept request on this offer and is awaiting store confirmation.
  static bool hasPendingMatch(Offer offer) {
    if (isMatched(offer)) return false;
    if (!Get.isRegistered<NotificationsController>()) return false;
    final matches = Get.find<NotificationsController>().myMatches;
    return matches.any(
      (m) =>
          m.sender.id != m.receiver.id &&
          m.offerId == offer.id &&
          m.status.toLowerCase() == 'pending',
    );
  }

  /// Replaces the match button on the offer once accepted or confirmed.
  static Widget matchedBadge({bool completed = false}) => Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFA7F3D0), width: 1.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded,
                size: 16, color: Color(0xFF059669)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                completed
                    ? (_isAr ? 'تم تأكيد الطلب' : 'Order Confirmed')
                    : (_isAr ? 'تم القبول' : 'Accepted'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: const Color(0xFF065F46),
                ),
              ),
            ),
          ],
        ),
      );

  /// Shown when the customer already sent a match request and is awaiting the store's reply.
  static Widget pendingMatchBadge() => Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFBFDBFE), width: 1.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hourglass_top_rounded,
                size: 15, color: Color(0xFF1D4ED8)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _isAr ? 'بانتظار رد المتجر' : 'Awaiting Store',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: const Color(0xFF1D4ED8),
                ),
              ),
            ),
          ],
        ),
      );

  /// Contact button on an offer card: unlock first if the store is hidden, then show the contact dialog.
  static Future<void> openContact(BuildContext context, Offer offer) async {
    var target = offer;
    if (target.locked || target.supplier == null) {
      final unlocked = await unlock(offer.id);
      if (unlocked?.supplier == null) return;
      target = unlocked!;
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchOffersForCustomerRequests(); // cards now show the store
      }
    }
    if (!context.mounted) return;
    MatchContactDialog.show(
      context: context,
      targetUser: target.supplier!,
      requestId: target.requestId,
      offerId: target.id,
    );
  }

  static bool get _isAr => (Get.locale?.languageCode ?? 'ar') == 'ar';

  /// Returns 'points', a plan map, or null. Shows what each search type gives BEFORE paying (§2).
  static Future<Object?> _showPaywall(Map<String, dynamic> data) {
    final plans = (data['plans'] as List? ?? []).cast<Map>().map((p) => Map<String, dynamic>.from(p)).toList();
    final cost = int.tryParse('${data['pointsCost']}') ?? 0;
    final balance = int.tryParse('${data['points']}') ?? 0;
    final open = data['shopOpenHour'] ?? 10;
    final close = data['shopCloseHour'] ?? 16;
    final trialEnds = data['trialEndsAt'] != null ? DateTime.tryParse(data['trialEndsAt'].toString())?.toLocal() : null;
    final trialStillValid = trialEnds != null && DateTime.now().isBefore(trialEnds);
    final canUsePoints = balance >= cost && cost > 0;

    return Get.bottomSheet<Object>(
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.88),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(top: 10, bottom: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Scrollable Content
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Row (Solid icon + title + subtitle)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF7A00),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.lock_open_rounded,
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
                                    'unlock_store_title'.tr,
                                    style: GoogleFonts.cairo(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xFF0F172A),
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'unlock_store_desc'.tr,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: const Color(0xFF64748B),
                                      fontWeight: FontWeight.w500,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        if (trialStillValid) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFFED7AA), width: 1.1),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.schedule_rounded, size: 16, color: Color(0xFFEA580C)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'trial_outside_hours'.trParams({'open': '$open', 'close': '$close'}),
                                    style: GoogleFonts.cairo(
                                      fontSize: 11.5,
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

                        const SizedBox(height: 14),

                        // Plan Cards (hidden on iOS per App Store Guideline 3.1.1)
                        if (AppConfig.allowInAppCheckout)
                          for (final plan in plans) _planTile(plan),

                        if (!AppConfig.allowInAppCheckout && !canUsePoints) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF64748B)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _isAr
                                        ? 'رصيد النقاط غير كافٍ لفتح بيانات هذا المتجر.'
                                        : 'Insufficient points balance to unlock this store.',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF475569),
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],

                        // Points Option
                        if (cost > 0) ...[
                          const SizedBox(height: 2),
                          SizedBox(
                            height: 48,
                            child: Material(
                              color: canUsePoints ? const Color(0xFF059669) : const Color(0xFFF1F5F9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                                side: BorderSide(
                                  color: canUsePoints ? const Color(0xFF059669) : const Color(0xFFE2E8F0),
                                  width: 1.2,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: canUsePoints
                                    ? () {
                                        HapticFeedback.lightImpact();
                                        Get.back(result: 'points');
                                      }
                                    : null,
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: canUsePoints ? Colors.white : const Color(0xFFE2E8F0),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Icon(
                                          Icons.stars_rounded,
                                          size: 16,
                                          color: canUsePoints ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: Text(
                                          'unlock_with_points'.trParams({'cost': '$cost', 'balance': '$balance'}),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.cairo(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: canUsePoints ? Colors.white : const Color(0xFF94A3B8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Sticky Clean Cancel Footer
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
                  ),
                  child: SizedBox(
                    height: 44,
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        backgroundColor: const Color(0xFFF8FAFC),
                        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: Text(
                        'cancel'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  static Widget _planTile(Map<String, dynamic> plan) {
    final planId = (plan['planId'] ?? '').toString().toLowerCase();
    final isSmart = planId.contains('smart');
    final accent = isSmart ? const Color(0xFF2563EB) : const Color(0xFFFF7A00);
    final softBorder = isSmart ? const Color(0xFFBFDBFE) : const Color(0xFFFED7AA);
    final icon = isSmart ? Icons.auto_fix_high_rounded : Icons.search_rounded;

    final name = (_isAr ? (plan['nameAr'] ?? plan['nameEn']) : (plan['nameEn'] ?? plan['nameAr']))?.toString() ??
        plan['planId'].toString();
    final rawFeatures = _isAr ? (plan['featuresAr'] ?? plan['featuresEn']) : (plan['featuresEn'] ?? plan['featuresAr']);
    final List<String> features = [];
    if (rawFeatures is List) {
      features.addAll(rawFeatures.map((e) => e.toString().trim()).where((e) => e.isNotEmpty));
    } else if (rawFeatures is String && rawFeatures.trim().isNotEmpty) {
      features.addAll(rawFeatures.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: softBorder, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            Get.back(result: plan);
          },
          splashColor: accent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 3, color: accent),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plan Header Row: Solid Icon + Name + Solid Price Pill
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(icon, size: 16, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${plan['price']} ${'lyd'.tr}',
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Full-width Feature Bullets (clean hanging indent)
                    if (features.isNotEmpty) ...[
                      const SizedBox(height: 9),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 8),
                      for (var i = 0; i < features.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.only(top: 7),
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                features[i],
                                style: GoogleFonts.cairo(
                                  fontSize: 11.8,
                                  color: const Color(0xFF475569),
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (i != features.length - 1) const SizedBox(height: 4),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
