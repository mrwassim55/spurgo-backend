import 'package:dio/dio.dart';
import '../services/offer_api_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/network/api_result.dart';
import '../../../core/utils/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/contact_unlock.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/offers_controller.dart';
import '../../../routes/app_routes.dart';
import '../models/offer_model.dart';
import '../../../core/widgets/common_widgets.dart';

import '../../../core/widgets/spurgo_top_bar.dart';

class RecommendedOffersScreen extends StatefulWidget {
  final String? requestId;
  const RecommendedOffersScreen({super.key, this.requestId});

  @override
  State<RecommendedOffersScreen> createState() => _RecommendedOffersScreenState();
}

class _RecommendedOffersScreenState extends State<RecommendedOffersScreen> {
  late final OffersController _offersController;

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  @override
  void initState() {
    super.initState();
    _offersController = Get.isRegistered<OffersController>()
        ? Get.find<OffersController>()
        : Get.put(OffersController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _offersController.fetchOffersForCustomerRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: SpurgoTopBar(
        showBackButton: Navigator.canPop(context),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: Obx(() {
        final String? filterRequestId = widget.requestId;
        final allOffers = _offersController.customerOffers;
        final offers = filterRequestId != null
            ? allOffers.where((o) => o.requestId == filterRequestId).toList()
            : allOffers;
        final isLoading = _offersController.isLoading.value;

        if (isLoading && offers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF7A00)),
                  strokeWidth: 2.5,
                ),
                const SizedBox(height: 16),
                Text(
                  _tr('loading_offers', 'Loading matching offers...', 'جاري تحميل العروض المطابقة...'),
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        if (offers.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 3.5,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: Color(0xFFEFF6FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.local_offer_rounded,
                                color: Color(0xFF2563EB),
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              _tr('no_offers_yet', 'No Offers Yet', 'لا توجد عروض بعد'),
                              style: GoogleFonts.cairo(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _tr(
                                'no_offers_yet_desc',
                                'Once suppliers respond to your active requests, top matching offers will appear here.',
                                'بمجرد استجابة الموردين لطلباتك النشطة، ستظهر أفضل العروض المطابقة مع التفاصيل المعتمدة هنا.',
                              ),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF64748B),
                                fontSize: 12.5,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _offersController.fetchOffersForCustomerRequests(),
                                    icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF2563EB)),
                                    label: Text(
                                      _tr('refresh', 'Refresh', 'تحديث القائمة'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2563EB),
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFFDBEAFE), width: 1.2),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
                                    icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                                    label: Text(
                                      _tr('create_request', 'Create Request', 'إنشاء طلب'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7A00),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    ),
                                  ),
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
            ),
          );
        }

        // Matched offers list
        return RefreshIndicator(
          color: const Color(0xFFFF7A00),
          onRefresh: () => _offersController.fetchOffersForCustomerRequests(),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              final isBestPrice = index == 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildOfferCard(context, offer, isBestPrice: isBestPrice),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildOfferCard(BuildContext context, Offer offer, {required bool isBestPrice}) {
    final supplierName = offer.locked
        ? 'store_hidden'.tr
        : (offer.supplier?.companyName ?? offer.supplier?.fullName ?? _tr('certified_supplier', 'Certified Supplier', 'مورد معتمد'));
    final requestCategory = offer.request?.category != null ? _tr(offer.request!.category, offer.request!.category, offer.request!.category) : _tr('spare_part', 'Spare Part', 'قطع غيار');
    final requestVehicle = offer.request != null
        ? '${offer.request!.vehicleBrand} ${offer.request!.vehicleModel}'
        : _tr('compatibility_specified', 'Compatible Specs', 'مواصفات متوافقة');

    final accentGradient = isBestPrice
        ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
        : const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)]);

    final avatarBgColors = [
      const Color(0xFF2563EB), // Cobalt / Royal Blue
      const Color(0xFF7C3AED), // Royal Violet
      const Color(0xFF059669), // Emerald
      const Color(0xFF0284C7), // Sky Blue
      const Color(0xFFD97706), // Warm Amber
      const Color(0xFF475569), // Slate
    ];
    final colorHash = (offer.supplier?.id ?? offer.id).hashCode.abs();
    final avatarBgColor = avatarBgColors[colorHash % avatarBgColors.length];

    final matchBtnColor = isBestPrice ? const Color(0xFFFF7A00) : const Color(0xFF2563EB);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isBestPrice ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3.5,
              child: Container(
                decoration: BoxDecoration(gradient: accentGradient),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Supplier info header
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: avatarBgColor,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: SafeNetworkAvatar(
                            url: offer.supplier?.avatar,
                            radius: 20,
                            fallbackIcon: Icons.person_rounded,
                            iconColor: Colors.white,
                            iconSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              supplierName,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: const Color(0xFF0F172A),
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$requestVehicle • $requestCategory',
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Price tag
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${offer.price.toInt() == offer.price ? offer.price.toInt() : offer.price.toStringAsFixed(2)} د.ل',
                            style: GoogleFonts.cairo(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: isBestPrice ? const Color(0xFF059669) : const Color(0xFF0F172A),
                            ),
                          ),
                          if (isBestPrice) ...[
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Text(
                                _tr('best_deal', 'Best Deal', 'أفضل صفقة'),
                                style: GoogleFonts.cairo(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF059669),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Part description preview
                  if (offer.description.isNotEmpty) ...[
                    Text(
                      offer.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        color: const Color(0xFF64748B),
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Specs summary row with refined colored chips
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _buildSpecChip(Icons.info_outline_rounded, offer.condition.tr),
                      _buildSpecChip(Icons.local_shipping_outlined, offer.deliveryTime),
                      _buildSpecChip(Icons.location_on_outlined, offer.city),
                    ],
                  ),
                  if ((offer.notes ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${'notes'.tr}: ${offer.notes}',
                      style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF475569)),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Action Buttons Row
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Get.toNamed(
                              AppRoutes.offerDetails,
                              arguments: offer,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF334155),
                            backgroundColor: const Color(0xFFF8FAFC),
                            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                            minimumSize: const Size(0, 36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          child: Text(
                            _tr('view_proposal', 'View Proposal', 'عرض المقترح'),
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                              color: const Color(0xFF334155),
                            ),
                          ),
                        ),
                      ),
                      // Matched already: no second match request, only a "matched" label on the chosen offer.
                      if (!ContactUnlock.isMatched(offer)) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => ContactUnlock.openContact(context, offer),
                            icon: const Icon(Icons.handshake_rounded, size: 15, color: Colors.white),
                            label: Text(
                              _tr('match', 'Match', 'مطابقة'),
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 11.5,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: matchBtnColor,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 36),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ] else if (offer.status.toLowerCase() == 'accepted') ...[
                        const SizedBox(width: 10),
                        Expanded(child: ContactUnlock.matchedBadge()),
                      ],
                    ],
                  ),
                  if (widget.requestId != null && !offer.locked) _buildDealActions(offer),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // After unlocking: confirm the purchase, then rate (client doc §8 points).
  Widget _buildDealActions(Offer offer) {
    final api = Get.find<OfferApiService>();
    Future<void> run(Future<void> Function() call, String successKey) async {
      try {
        await call();
        AppSnackbar.success(successKey.tr);
        await _offersController.fetchOffersForCustomerRequests();
        await Get.find<AuthController>().refreshProfile();
      } on DioException catch (e) {
        AppSnackbar.error(dioErrorMessage(e));
      }
    }

    if (offer.rating != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text('${'your_rating'.tr}: ${'★' * offer.rating!}',
            style: GoogleFonts.cairo(color: const Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
      );
    }
    final completed = offer.completedAt != null;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: Icon(completed ? Icons.star_rate_rounded : Icons.verified_rounded,
              size: 16, color: completed ? const Color(0xFFF59E0B) : const Color(0xFF059669)),
          label: Text(completed ? 'rate_experience'.tr : 'confirm_purchase'.tr,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 38),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          onPressed: () async {
            if (!completed) {
              final ok = await Get.dialog<bool>(AlertDialog(
                title: Text('confirm_purchase'.tr),
                content: Text('confirm_purchase_desc'.tr),
                actions: [
                  TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr)),
                  ElevatedButton(onPressed: () => Get.back(result: true), child: Text('confirm'.tr)),
                ],
              ));
              if (ok == true) await run(() => api.completeOffer(offer.id), 'purchase_confirmed');
              return;
            }
            final rating = await _askRating();
            if (rating != null) {
              await run(() => api.rateOffer(offer.id, rating.$1, comment: rating.$2), 'rating_thanks');
            }
          },
        ),
      ),
    );
  }

  Future<(int, String)?> _askRating() {
    var stars = 5;
    final comment = TextEditingController();
    return Get.dialog<(int, String)>(StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text('rate_experience'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    onPressed: () => setState(() => stars = i),
                    icon: Icon(i <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                        color: const Color(0xFFF59E0B), size: 32),
                  ),
              ],
            ),
            TextField(controller: comment, decoration: InputDecoration(hintText: 'rating_comment_hint'.tr), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(onPressed: () => Get.back(result: (stars, comment.text.trim())), child: Text('send'.tr)),
        ],
      ),
    ));
  }

  Widget _buildSpecChip(IconData icon, String label) {
    if (label.isEmpty) return const SizedBox.shrink();

    Color bgColor = const Color(0xFFF8FAFC);
    Color borderColor = const Color(0xFFE2E8F0);
    Color contentColor = const Color(0xFF475569);

    final lower = label.toLowerCase();
    if (icon == Icons.info_outline_rounded || lower.contains('new') || lower.contains('جديد')) {
      bgColor = const Color(0xFFECFDF5);
      borderColor = const Color(0xFFA7F3D0);
      contentColor = const Color(0xFF065F46);
    } else if (lower.contains('used') || lower.contains('مستعمل')) {
      bgColor = const Color(0xFFFFFBEB);
      borderColor = const Color(0xFFFDE68A);
      contentColor = const Color(0xFF92400E);
    } else if (icon == Icons.local_shipping_outlined || lower.contains('day') || lower.contains('يوم')) {
      bgColor = const Color(0xFFEFF6FF);
      borderColor = const Color(0xFFDBEAFE);
      contentColor = const Color(0xFF1D4ED8);
    } else if (icon == Icons.location_on_outlined) {
      bgColor = const Color(0xFFF5F3FF);
      borderColor = const Color(0xFFDDD6FE);
      contentColor = const Color(0xFF6D28D9);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: contentColor),
          const SizedBox(width: 4),
          Text(
            _tr(label, label, label),
            style: GoogleFonts.cairo(
              color: contentColor,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
