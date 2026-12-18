import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/contact_unlock.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/offers_controller.dart';
import '../../../routes/app_routes.dart';
import '../models/offer_model.dart';
import '../../../core/widgets/common_widgets.dart';

class CustomerOffersSearchScreen extends StatelessWidget {
  const CustomerOffersSearchScreen({super.key});

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  @override
  Widget build(BuildContext context) {
    final offersController = Get.find<OffersController>();

    // Reset search query when opening screen, unless an initialQuery argument is passed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dynamic rawArg = Get.arguments;
      final Map<String, dynamic>? args = rawArg is Map<String, dynamic>
          ? rawArg
          : (rawArg is Map ? Map<String, dynamic>.from(rawArg) : null);
      if (args != null && args.containsKey('initialQuery')) {
        final initialQuery = args['initialQuery'] as String;
        offersController.customerSearchController.text = initialQuery;
        offersController.customerSearchQuery.value = initialQuery;
      } else {
        offersController.customerSearchController.clear();
        offersController.customerSearchQuery.value = '';
      }
      offersController.fetchOffersForCustomerRequests();
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                ),
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(
                      ((Get.locale?.languageCode ?? 'ar').startsWith('ar'))
                          ? Icons.chevron_right_rounded
                          : Icons.chevron_left_rounded,
                      color: const Color(0xFF0F172A),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        titleSpacing: 8,
        title: Container(
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: TextField(
            controller: offersController.customerSearchController,
            autofocus: true,
            onChanged: (val) {
              offersController.customerSearchQuery.value = val;
            },
            style: GoogleFonts.cairo(fontSize: 13.5, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: _tr('search_offers_hint', 'Search by accessory, brand, city...', 'البحث عن ملحق، علامة تجارية، مدينة...'),
              hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 18),
              prefixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 0),
              suffixIcon: Obx(() {
                final isQueryNotEmpty = offersController.customerSearchQuery.value.isNotEmpty;
                return isQueryNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, color: Color(0xFF64748B), size: 18),
                        onPressed: () {
                          offersController.customerSearchController.clear();
                          offersController.customerSearchQuery.value = '';
                        },
                      )
                    : const SizedBox.shrink();
              }),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: Obx(() {
        final isLoading = offersController.isLoading.value;
        final filteredList = offersController.filteredCustomerOffers;

        if (isLoading && filteredList.isEmpty) {
          return const LoadingWidget();
        }

        if (filteredList.isEmpty) {
          return _buildEmptyState(
            icon: Icons.search_off_rounded,
            title: _tr('search_no_offers_found', 'No Offers Found', 'لم يتم العثور على عروض'),
            subtitle: offersController.customerSearchQuery.value.isEmpty
                ? _tr('no_offers_yet_desc', 'Once suppliers respond to your active requests, matching offers will appear here.', 'بمجرد استجابة الموردين لطلباتك النشطة، ستظهر أفضل العروض المطابقة هنا.')
                : '${_tr('search_no_results_matching_offers', 'No offers match your query', 'لا توجد عروض تطابق البحث')} "${offersController.customerSearchQuery.value}".',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  Container(
                    width: 3.5,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7A00),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    offersController.customerSearchQuery.value.isEmpty
                        ? _tr('matching_offers', 'Matching Offers', 'العروض المطابقة')
                        : '${_tr('search_results_count', 'Search Results', 'نتائج البحث')} (${filteredList.length})',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            // Request Unavailable Part Quick Action Banner (client doc §2)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: InkWell(
                onTap: () => Get.toNamed(AppRoutes.createRequestStep1),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFFEDD5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFFF7A00), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _tr(
                            'request_unavailable_banner',
                            'Didn\'t find your part? Request it across Spurgo network',
                            'لم تجد قطعتك؟ أرسل طلباً للبحث عنها في السوق عبر شبكة سبورجو والمندوب',
                          ),
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFC2410C),
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFF7A00), size: 12),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFFFF7A00),
                onRefresh: () => offersController.fetchOffersForCustomerRequests(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final offer = filteredList[index];
                    final isBestPrice = index == 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildOfferCard(context, offer, isBestPrice: isBestPrice),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF7ED),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.search_off_rounded, color: Color(0xFFFF7A00), size: 30),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12.5, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16, color: Colors.white),
                  label: Text(
                    _tr('request_unavailable_part', 'Request Unavailable Part', 'طلب قطعة غير متوفرة'),
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _tr(
                  'request_unavailable_desc',
                  'Search the market via Spurgo store network & representative',
                  'ابحث عنها في السوق من خلال شبكة متاجر سبورجو ومندوب سبورجو',
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, Offer offer, {required bool isBestPrice}) {
    final supplierName = offer.locked
        ? 'store_hidden'.tr
        : (offer.supplier?.companyName ?? offer.supplier?.fullName ?? _tr('certified_supplier', 'Certified Supplier', 'مورد معتمد'));
    final requestCategory = _tr(offer.category ?? offer.request?.category ?? 'Spare Part', 'Spare Part', 'قطعة غيار');
    final requestVehicle = offer.request != null
        ? '${offer.request!.vehicleBrand} ${offer.request!.vehicleModel}'
        : (offer.vehicleBrand != null ? '${offer.vehicleBrand} ${offer.vehicleModel ?? ""}' : _tr('compatibility_specified', 'Specified Vehicle', 'مركبة محددة'));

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
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: avatarBgColor,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: SafeNetworkAvatar(
                            url: offer.supplier?.avatar,
                            radius: 18,
                            fallbackIcon: Icons.store_rounded,
                            iconColor: Colors.white,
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
                              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13.5, color: const Color(0xFF0F172A)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '$requestVehicle • $requestCategory',
                              style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w500),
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
                              fontSize: 16,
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
                                _tr('best_deal', 'Best Deal', 'أفضل سعر ⚡'),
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
                      style: GoogleFonts.cairo(color: const Color(0xFF475569), fontSize: 12, height: 1.4),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Specs summary row
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _buildSpecChip(Icons.info_outline_rounded, offer.condition.tr),
                      _buildSpecChip(Icons.local_shipping_outlined, offer.deliveryTime),
                      _buildSpecChip(Icons.location_on_outlined, offer.city),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Action Buttons Row
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton(
                            onPressed: () {
                              Get.toNamed(
                                AppRoutes.offerDetails,
                                arguments: offer,
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF0F172A),
                              backgroundColor: const Color(0xFFF8FAFC),
                              side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_tr('view_proposal', 'View Details', 'عرض التفاصيل'), style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12)),
                                const SizedBox(width: 4),
                                const Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Icon(Icons.chevron_left_rounded, size: 14),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (!ContactUnlock.isMatched(offer)) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: ElevatedButton.icon(
                              onPressed: offer.locked
                                  ? () => ContactUnlock.openContact(context, offer)
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: matchBtnColor,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: const Color(0xFFE2E8F0),
                                disabledForegroundColor: const Color(0xFF94A3B8),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                              icon: const Icon(Icons.handshake_rounded, size: 15),
                              label: Text(_tr('match', 'Accept Offer', 'قبول العرض'), style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ),
                        ),
                      ] else if (offer.status.toLowerCase() == 'accepted') ...[
                        const SizedBox(width: 8),
                        Expanded(child: ContactUnlock.matchedBadge()),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: contentColor),
          const SizedBox(width: 4),
          Text(
            _tr(label, label, label),
            style: GoogleFonts.cairo(color: contentColor, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
