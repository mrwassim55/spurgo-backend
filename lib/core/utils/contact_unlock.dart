import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_fonts/google_fonts.dart';
import '../network/api_result.dart';
import 'app_snackbar.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/offers/models/offer_model.dart';
import '../../features/offers/services/offer_api_service.dart';
import '../../features/points/widgets/payment_checkout_dialog.dart';
import '../../features/offers/controllers/offers_controller.dart';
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

  /// Already matched (store accepted, or the request is closed): no more match requests for this offer.
  static bool isMatched(Offer offer) {
    if (offer.status.toLowerCase() == 'accepted') return true;
    final requestStatus = offer.request?.status ??
        (Get.isRegistered<RequestsController>()
            ? Get.find<RequestsController>().myRequests.firstWhereOrNull((r) => r.id == offer.requestId)?.status
            : null);
    return requestStatus?.toLowerCase() == 'completed';
  }

  /// Replaces the match button on the offer the customer matched with.
  static Widget matchedBadge() => Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded, size: 15, color: Color(0xFF16A34A)),
            const SizedBox(width: 6),
            Text('matched_done'.tr,
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 11.5, color: const Color(0xFF16A34A))),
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

    return Get.bottomSheet<Object>(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_outline_rounded, color: Color(0xFFFF7A00), size: 36),
                const SizedBox(height: 8),
                Text('unlock_store_title'.tr,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A))),
                const SizedBox(height: 4),
                Text('unlock_store_desc'.tr,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF64748B))),
                if (trialStillValid) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      'trial_outside_hours'.trParams({'open': '$open', 'close': '$close'}),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF9A3412)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                for (final plan in plans) _planTile(plan),
                if (cost > 0) ...[
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: balance >= cost ? () => Get.back(result: 'points') : null,
                    icon: const Icon(Icons.stars_rounded, color: Color(0xFFFFB800)),
                    label: Text(
                      'unlock_with_points'.trParams({'cost': '$cost', 'balance': '$balance'}),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
                TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  static Widget _planTile(Map<String, dynamic> plan) {
    final name = (_isAr ? (plan['nameAr'] ?? plan['nameEn']) : (plan['nameEn'] ?? plan['nameAr']))?.toString() ?? plan['planId'].toString();
    final rawFeatures = _isAr ? (plan['featuresAr'] ?? plan['featuresEn']) : (plan['featuresEn'] ?? plan['featuresAr']);
    final List<String> features = [];
    if (rawFeatures is List) {
      features.addAll(rawFeatures.map((e) => e.toString().trim()).where((e) => e.isNotEmpty));
    } else if (rawFeatures is String && rawFeatures.trim().isNotEmpty) {
      features.addAll(rawFeatures.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty));
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Get.back(result: plan),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.4), width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800)),
                    for (final f in features)
                      Text('• $f', style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF475569))),
                  ],
                ),
              ),
              Text('${plan['price']} ${'lyd'.tr}',
                  style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFFFF7A00))),
            ],
          ),
        ),
      ),
    );
  }
}
