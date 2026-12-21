import 'package:dio/dio.dart';
import '../services/offer_api_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/network/api_result.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/utils/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/contact_unlock.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/offers_controller.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../requests/controllers/requests_controller.dart';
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
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _processingOfferIds = <String>{};

  String _searchQuery = '';
  String _sortBy = 'best'; // best | price_asc | price_desc | newest
  String _selectedCondition = 'all'; // all | new | used | alternative
  String _selectedStatus = 'all'; // all | pending | matched
  String _selectedCity = 'all';
  bool _deliveryOnly = false;
  bool _exchangeOnly = false;
  double? _minPrice;
  double? _maxPrice;

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  int get _activeFilterCount {
    var count = 0;
    if (_sortBy != 'best') count++;
    if (_selectedCondition != 'all') count++;
    if (_selectedStatus != 'all') count++;
    if (_selectedCity != 'all') count++;
    if (_deliveryOnly) count++;
    if (_exchangeOnly) count++;
    if (_minPrice != null || _maxPrice != null) count++;
    return count;
  }

  bool get _hasAnyFilter =>
      _searchQuery.trim().isNotEmpty || _activeFilterCount > 0;

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  bool _isMostlyLtr(String text) {
    final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final hasLatinOrDigits = RegExp(r'[A-Za-z0-9]').hasMatch(text);
    return !hasArabic && hasLatinOrDigits;
  }

  @override
  void initState() {
    super.initState();
    _offersController = Get.isRegistered<OffersController>()
        ? Get.find<OffersController>()
        : Get.put(OffersController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAllData();
    });
  }

  Future<void> _refreshAllData() async {
    final futures = <Future<void>>[
      _offersController.fetchOffersForCustomerRequests(),
    ];
    if (Get.isRegistered<RequestsController>()) {
      futures.add(Get.find<RequestsController>().fetchMyRequests());
    }
    if (Get.isRegistered<NotificationsController>()) {
      futures.add(Get.find<NotificationsController>().fetchMyMatches());
    }
    await Future.wait(futures);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAllFilters() {
    HapticFeedback.selectionClick();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _sortBy = 'best';
      _selectedCondition = 'all';
      _selectedStatus = 'all';
      _selectedCity = 'all';
      _deliveryOnly = false;
      _exchangeOnly = false;
      _minPrice = null;
      _maxPrice = null;
    });
  }

  bool _matchesCondition(Offer offer, String conditionFilter) {
    if (conditionFilter == 'all') return true;
    final c = offer.condition.trim().toLowerCase();
    switch (conditionFilter) {
      case 'new':
        return c == 'new' || c.contains('جديد');
      case 'used':
        return c == 'used' || c.contains('مستعمل');
      case 'alternative':
        return c == 'alternative' ||
            c == 'refurbished' ||
            c.contains('بديل') ||
            c.contains('مجدد');
      default:
        return true;
    }
  }

  List<Offer> _filterAndSortOffers(
    List<Offer> source, {
    String? searchQuery,
    String? sortBy,
    String? condition,
    String? status,
    String? city,
    bool? deliveryOnly,
    bool? exchangeOnly,
    double? minPrice,
    double? maxPrice,
    bool useOverridePrices = false,
  }) {
    final q = (searchQuery ?? _searchQuery).trim().toLowerCase();
    final sort = sortBy ?? _sortBy;
    final cond = condition ?? _selectedCondition;
    final stat = status ?? _selectedStatus;
    final selectedCity = city ?? _selectedCity;
    final delOnly = deliveryOnly ?? _deliveryOnly;
    final exchOnly = exchangeOnly ?? _exchangeOnly;
    final minP = useOverridePrices ? minPrice : _minPrice;
    final maxP = useOverridePrices ? maxPrice : _maxPrice;

    final filtered = source.where((offer) {
      if (!_matchesCondition(offer, cond)) return false;

      if (stat == 'matched' && !ContactUnlock.isMatched(offer)) return false;
      if (stat == 'pending' && ContactUnlock.isMatched(offer)) return false;

      if (selectedCity != 'all') {
        final cityName = _resolveCityName(offer);
        if (cityName.toLowerCase() != selectedCity.toLowerCase()) return false;
      }

      if (delOnly && !offer.deliveryAvailable) return false;
      if (exchOnly && !offer.exchangeAvailable) return false;

      if (minP != null && offer.price < minP) return false;
      if (maxP != null && offer.price > maxP) return false;

      if (q.isNotEmpty) {
        final cityName = _resolveCityName(offer);
        final supplierName = offer.locked
            ? ''
            : '${offer.supplier?.companyName ?? ''} ${offer.supplier?.fullName ?? ''}';
        final haystack = [
          supplierName,
          offer.description,
          offer.notes ?? '',
          offer.condition,
          offer.condition.tr,
          offer.category ?? '',
          offer.request?.category ?? '',
          offer.vehicleBrand ?? '',
          offer.vehicleModel ?? '',
          offer.vehicleYear ?? '',
          offer.request?.vehicleBrand ?? '',
          offer.request?.vehicleModel ?? '',
          offer.request?.vehicleYear ?? '',
          cityName,
          offer.deliveryTime,
          offer.deliveryTime.tr,
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) return false;
      }

      return true;
    }).toList();

    switch (sort) {
      case 'price_asc':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      default:
        break;
    }

    return filtered;
  }

  String _sortLabel(String sort) {
    switch (sort) {
      case 'price_asc':
        return _isAr ? 'الأقل سعراً' : 'Lowest price';
      case 'price_desc':
        return _isAr ? 'الأعلى سعراً' : 'Highest price';
      case 'newest':
        return _isAr ? 'الأحدث' : 'Newest';
      default:
        return _isAr ? 'الأفضل' : 'Best';
    }
  }

  Future<void> _openFilterSheet(List<Offer> baseOffers) async {
    HapticFeedback.selectionClick();
    final cities = <String>{};
    for (final offer in baseOffers) {
      final c = _resolveCityName(offer);
      if (c.isNotEmpty) cities.add(c);
    }
    final sortedCities = cities.toList()..sort();

    final result = await showModalBottomSheet<_OffersFilterSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _OffersFilterSheet(
        isAr: _isAr,
        initial: _OffersFilterSelection(
          sortBy: _sortBy,
          condition: _selectedCondition,
          status: _selectedStatus,
          city: _selectedCity,
          deliveryOnly: _deliveryOnly,
          exchangeOnly: _exchangeOnly,
          minPrice: _minPrice,
          maxPrice: _maxPrice,
        ),
        availableCities: sortedCities,
        countPreview: (sel) => _filterAndSortOffers(
          baseOffers,
          sortBy: sel.sortBy,
          condition: sel.condition,
          status: sel.status,
          city: sel.city,
          deliveryOnly: sel.deliveryOnly,
          exchangeOnly: sel.exchangeOnly,
          minPrice: sel.minPrice,
          maxPrice: sel.maxPrice,
          useOverridePrices: true,
        ).length,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _sortBy = result.sortBy;
        _selectedCondition = result.condition;
        _selectedStatus = result.status;
        _selectedCity = result.city;
        _deliveryOnly = result.deliveryOnly;
        _exchangeOnly = result.exchangeOnly;
        _minPrice = result.minPrice;
        _maxPrice = result.maxPrice;
      });
    }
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
        // Observe match & request lists so cards reactively update immediately after accept/confirm
        if (Get.isRegistered<NotificationsController>()) {
          Get.find<NotificationsController>().myMatches.length;
        }
        if (Get.isRegistered<RequestsController>()) {
          Get.find<RequestsController>().myRequests.length;
        }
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

        // Matched offers list with search & filters
        final baseOffers = offers.toList();
        final filteredOffers = _filterAndSortOffers(baseOffers);
        final bestOfferId = baseOffers.isNotEmpty
            ? baseOffers
                .reduce((a, b) => a.price <= b.price ? a : b)
                .id
            : null;

        final rows = CardRows(context, filteredOffers.length);

        return Column(
          children: [
            _buildFilterHeader(baseOffers, filteredOffers.length),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFFFF7A00),
                onRefresh: _refreshAllData,
                child: filteredOffers.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                        children: [_buildNoFilterMatchState()],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: rows.length,
                        itemBuilder: rows.builder((context, index) {
                          final offer = filteredOffers[index];
                          final isBestPrice = offer.id == bestOfferId;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildOfferCard(
                              context,
                              offer,
                              isBestPrice: isBestPrice,
                            ),
                          );
                        }),
                      ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFilterHeader(List<Offer> baseOffers, int filteredCount) {
    final activeCount = _activeFilterCount;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Title + Count + Clear + Filter Sheet Button
          Row(
            children: [
              Container(
                width: 3.5,
                height: 15,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _tr('available_offers', 'Available Offers', 'العروض المتاحة'),
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _hasAnyFilter
                      ? '$filteredCount / ${baseOffers.length}'
                      : '$filteredCount',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              if (_hasAnyFilter) ...[
                InkWell(
                  onTap: _clearAllFilters,
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: Text(
                      _tr('filter_clear_all', 'Clear', 'مسح الكل'),
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEA580C),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Material(
                color: activeCount > 0
                    ? const Color(0xFFFFF7ED)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: BorderSide(
                    color: activeCount > 0
                        ? const Color(0xFFFF7A00)
                        : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                ),
                child: InkWell(
                  onTap: () => _openFilterSheet(baseOffers),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 15,
                          color: activeCount > 0
                              ? const Color(0xFFFF7A00)
                              : const Color(0xFF334155),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _isAr ? 'تصفية' : 'Filter',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: activeCount > 0
                                ? const Color(0xFFFF7A00)
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        if (activeCount > 0) ...[
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 0.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF7A00),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$activeCount',
                              style: GoogleFonts.cairo(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Compact Search Bar
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              textAlignVertical: TextAlignVertical.center,
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: _isAr
                    ? 'ابحث بالقطعة، السيارة، المتجر، أو المدينة...'
                    : 'Search by part, vehicle, store, or city...',
                hintStyle: GoogleFonts.cairo(
                  color: const Color(0xFF94A3B8),
                  fontSize: 12,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: Color(0xFF94A3B8),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 38,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 38,
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: Color(0xFF64748B),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
            ),
          ),
          const SizedBox(height: 9),

          // Row 3: Quick Horizontal Filter Strip (crisp 6px buttons)
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildQuickChip(
                  icon: Icons.swap_vert_rounded,
                  label: _isAr
                      ? 'الترتيب: ${_sortLabel(_sortBy)}'
                      : 'Sort: ${_sortLabel(_sortBy)}',
                  isSelected: _sortBy != 'best',
                  onTap: () => _openFilterSheet(baseOffers),
                ),
                const SizedBox(width: 6),
                _buildQuickChip(
                  label: _isAr ? 'الكل' : 'All',
                  isSelected: _selectedCondition == 'all' &&
                      _selectedStatus == 'all' &&
                      !_deliveryOnly &&
                      !_exchangeOnly,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedCondition = 'all';
                      _selectedStatus = 'all';
                      _deliveryOnly = false;
                      _exchangeOnly = false;
                    });
                  },
                ),
                const SizedBox(width: 6),
                _buildQuickChip(
                  icon: Icons.verified_outlined,
                  label: _isAr ? 'جديد' : 'New',
                  isSelected: _selectedCondition == 'new',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCondition =
                        _selectedCondition == 'new' ? 'all' : 'new');
                  },
                ),
                const SizedBox(width: 6),
                _buildQuickChip(
                  icon: Icons.history_rounded,
                  label: _isAr ? 'مستعمل' : 'Used',
                  isSelected: _selectedCondition == 'used',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCondition =
                        _selectedCondition == 'used' ? 'all' : 'used');
                  },
                ),
                const SizedBox(width: 6),
                _buildQuickChip(
                  icon: Icons.local_shipping_outlined,
                  label: _isAr ? 'توصيل متاح' : 'Delivery',
                  isSelected: _deliveryOnly,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _deliveryOnly = !_deliveryOnly);
                  },
                ),
                const SizedBox(width: 6),
                _buildQuickChip(
                  icon: Icons.swap_horiz_rounded,
                  label: _isAr ? 'استبدال متاح' : 'Exchange',
                  isSelected: _exchangeOnly,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _exchangeOnly = !_exchangeOnly);
                  },
                ),
                const SizedBox(width: 6),
                _buildQuickChip(
                  icon: Icons.check_circle_outline_rounded,
                  label: _isAr ? 'تم القبول' : 'Accepted',
                  isSelected: _selectedStatus == 'matched',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedStatus =
                        _selectedStatus == 'matched' ? 'all' : 'matched');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickChip({
    IconData? icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? const Color(0xFFFF7A00) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13.5,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoFilterMatchState() {
    return Container(
      width: double.infinity,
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
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
            ),
            child: const Icon(
              Icons.filter_list_off_rounded,
              color: Color(0xFFFF7A00),
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _isAr ? 'لا توجد عروض مطابقة للفلاتر' : 'No matching offers found',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isAr
                ? 'جرّب تعديل خيارات التصفية أو مسح الفلاتر لعرض جميع العروض المتاحة.'
                : 'Try adjusting your search or clearing the active filters to view all offers.',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 12.5,
              color: const Color(0xFF64748B),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _clearAllFilters,
            icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
            label: Text(
              _tr('filter_clear_all', 'Clear filters', 'مسح الفلاتر'),
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveCityName(Offer offer) {
    final raw = offer.city.trim();
    if (raw.isEmpty) return '';
    if (Get.isRegistered<LibyaLocationRepository>()) {
      final resolved = Get.find<LibyaLocationRepository>()
          .getCityName(offer.region, offer.city)
          .trim();
      if (resolved.isNotEmpty) return resolved;
    }
    return raw;
  }

  String _formatRelativeTime(DateTime dt) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return isAr ? 'الآن' : 'Just now';
    if (diff.inMinutes < 60) return isAr ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return isAr ? 'منذ ${diff.inHours} س' : '${diff.inHours}h ago';
    return isAr ? 'منذ ${diff.inDays} ي' : '${diff.inDays}d ago';
  }

  Widget _buildOfferCard(BuildContext context, Offer offer, {required bool isBestPrice}) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final supplierName = offer.locked
        ? 'store_hidden'.tr
        : (offer.supplier?.companyName ?? offer.supplier?.fullName ?? _tr('certified_supplier', 'Certified Supplier', 'مورد معتمد'));
    final rawCategory = offer.request?.category ?? offer.category;
    final requestCategory = (rawCategory != null && rawCategory.isNotEmpty)
        ? _tr(rawCategory, rawCategory, rawCategory)
        : _tr('spare_part', 'Spare Part', 'قطع غيار');
    final brand = offer.request?.vehicleBrand ?? offer.vehicleBrand ?? '';
    final model = offer.request?.vehicleModel ?? offer.vehicleModel ?? '';
    final year = offer.request?.vehicleYear ?? offer.vehicleYear ?? '';
    final vehicleParts = [brand, model, year].where((e) => e.trim().isNotEmpty).join(' ');
    final requestVehicle = vehicleParts.isNotEmpty
        ? vehicleParts
        : _tr('compatibility_specified', 'Compatible Specs', 'مواصفات متوافقة');

    final cityName = _resolveCityName(offer);
    final hasPartPhoto = (offer.imageUrl ?? '').trim().isNotEmpty;
    final priceText = offer.price.toInt() == offer.price
        ? '${offer.price.toInt()}'
        : offer.price.toStringAsFixed(2);

    final accentGradient = isBestPrice
        ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
        : const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF3B82F6)]);

    final avatarBgColors = [
      const Color(0xFF2563EB),
      const Color(0xFF7C3AED),
      const Color(0xFF059669),
      const Color(0xFF0284C7),
      const Color(0xFFD97706),
      const Color(0xFF475569),
    ];
    final colorHash = (offer.supplier?.id ?? offer.id).hashCode.abs();
    final avatarBgColor = isBestPrice
        ? const Color(0xFF059669)
        : avatarBgColors[colorHash % avatarBgColors.length];

    // Deduplicate description and notes into one clean preview block
    final descText = offer.description.trim();
    final notesText = (offer.notes ?? '').trim();
    final combinedNote = [
      if (descText.isNotEmpty) descText,
      if (notesText.isNotEmpty && notesText.toLowerCase() != descText.toLowerCase()) notesText,
    ].join(' · ');

    void openDetails() {
      HapticFeedback.selectionClick();
      Get.toNamed(AppRoutes.offerDetails, arguments: offer);
    }

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: isBestPrice ? const Color(0xFF10B981).withOpacity(0.45) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openDetails,
        borderRadius: BorderRadius.circular(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top accent strip
            Container(
              height: 3.5,
              decoration: BoxDecoration(gradient: accentGradient),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header: Leading photo/badge + Store & Vehicle + Hero Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasPartPhoto)
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SafeNetworkImage(
                              url: offer.imageUrl,
                              fit: BoxFit.cover,
                              fallbackIcon: Icons.inventory_2_outlined,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: avatarBgColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: offer.locked
                              ? const Icon(Icons.storefront_rounded, color: Colors.white, size: 22)
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: SafeNetworkAvatar(
                                    url: offer.supplier?.avatar,
                                    radius: 22,
                                    fallbackIcon: Icons.storefront_rounded,
                                    iconColor: Colors.white,
                                    iconSize: 22,
                                  ),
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
                                    supplierName,
                                    textDirection: _isMostlyLtr(supplierName)
                                        ? TextDirection.ltr
                                        : null,
                                    textAlign: _isMostlyLtr(supplierName)
                                        ? (isAr ? TextAlign.right : TextAlign.left)
                                        : TextAlign.start,
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: const Color(0xFF0F172A),
                                      height: 1.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  offer.locked ? Icons.lock_outline_rounded : Icons.verified_rounded,
                                  size: 14,
                                  color: offer.locked ? const Color(0xFF94A3B8) : const Color(0xFF2563EB),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(Icons.directions_car_filled_rounded, size: 12.5, color: Color(0xFF64748B)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '$requestVehicle · $requestCategory',
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFF475569),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      height: 1.25,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(
                                  offer.locked ? Icons.visibility_off_outlined : Icons.schedule_rounded,
                                  size: 11,
                                  color: const Color(0xFF94A3B8),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    offer.locked
                                        ? (isAr
                                            ? 'يُكشف بعد قبول العرض · ${_formatRelativeTime(offer.createdAt)}'
                                            : 'Revealed after accepting · ${_formatRelativeTime(offer.createdAt)}')
                                        : _formatRelativeTime(offer.createdAt),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      color: const Color(0xFF94A3B8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Price & Best Deal Badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: priceText,
                                  style: GoogleFonts.cairo(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: isBestPrice ? const Color(0xFF059669) : const Color(0xFF0F172A),
                                    height: 1.1,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${isAr ? 'د.ل' : 'LYD'}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: isBestPrice ? const Color(0xFF059669) : const Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isBestPrice) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bolt_rounded, size: 11.5, color: Colors.white),
                                  const SizedBox(width: 2),
                                  Text(
                                    _tr('best_deal', 'Best Deal', 'أفضل صفقة'),
                                    style: GoogleFonts.cairo(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 11),

                  // 2. Clean structured spec & perk pills
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _buildSpecChip(Icons.verified_outlined, offer.condition.tr),
                      if (offer.deliveryTime.trim().isNotEmpty)
                        _buildSpecChip(
                          offer.deliveryTime == 'Pickup from store'
                              ? Icons.storefront_outlined
                              : Icons.local_shipping_outlined,
                          offer.deliveryTime.tr,
                        ),
                      if (cityName.isNotEmpty)
                        _buildSpecChip(Icons.location_on_outlined, cityName, isLocation: true),
                      if (offer.deliveryAvailable)
                        _buildSpecChip(
                          Icons.delivery_dining_rounded,
                          isAr ? 'توصيل متاح' : 'Delivery',
                          customBg: const Color(0xFFEFF6FF),
                          customBorder: const Color(0xFFBFDBFE),
                          customColor: const Color(0xFF1D4ED8),
                        ),
                      if (offer.exchangeAvailable)
                        _buildSpecChip(
                          Icons.swap_horiz_rounded,
                          isAr ? 'استبدال متاح' : 'Exchange',
                          customBg: const Color(0xFFF5F3FF),
                          customBorder: const Color(0xFFDDD6FE),
                          customColor: const Color(0xFF6D28D9),
                        ),
                    ],
                  ),

                  // 3. Compact notes/description box (deduplicated)
                  if (combinedNote.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.notes_rounded, size: 13.5, color: Color(0xFF94A3B8)),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              combinedNote,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                color: const Color(0xFF475569),
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // 3b. Direct Phone Contact Bar (shown directly on card once unlocked / confirmed)
                  if (!offer.locked) _buildDirectPhoneBar(offer, isAr),
                ],
              ),
            ),

            // 4. Grounded Footer Action Strip
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFAFBFC),
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: openDetails,
                            icon: const Icon(Icons.visibility_outlined, size: 15, color: Color(0xFF334155)),
                            label: Text(
                              _tr('view_proposal', 'View Proposal', 'عرض المقترح'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: const Color(0xFF334155),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF334155),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.1),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                          ),
                        ),
                      ),
                      if (!ContactUnlock.isMatched(offer)) ...[
                        const SizedBox(width: 10),
                        if (ContactUnlock.hasPendingMatch(offer))
                          Expanded(flex: 5, child: ContactUnlock.pendingMatchBadge())
                        else
                          Expanded(
                            flex: 5,
                            child: SizedBox(
                              height: 40,
                              child: ElevatedButton.icon(
                                onPressed: offer.locked
                                    ? () {
                                        HapticFeedback.lightImpact();
                                        ContactUnlock.openContact(context, offer);
                                      }
                                    : null,
                                icon: Icon(
                                  Icons.handshake_rounded,
                                  size: 16,
                                  color: offer.locked ? Colors.white : const Color(0xFF94A3B8),
                                ),
                                label: Text(
                                  _tr('match', 'Accept Offer', 'قبول العرض'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                    color: offer.locked ? Colors.white : const Color(0xFF94A3B8),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF7A00),
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: const Color(0xFFE2E8F0),
                                  disabledForegroundColor: const Color(0xFF94A3B8),
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  elevation: 0,
                                ),
                              ),
                            ),
                          ),
                      ] else if (offer.status.toLowerCase() == 'accepted' ||
                          offer.completedAt != null) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 5,
                          child: ContactUnlock.matchedBadge(
                            completed: offer.completedAt != null,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (offer.requestId != null && !offer.locked) _buildDealActions(offer),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Direct store phone strip inside the card once the offer is unlocked/confirmed
  Widget _buildDirectPhoneBar(Offer offer, bool isAr) {
    final phone = (offer.supplier?.phoneNumber ?? offer.phoneNumber ?? '').trim();
    if (phone.isEmpty) return const SizedBox.shrink();
    final whatsapp = (offer.supplier?.whatsapp?.trim().isNotEmpty == true)
        ? offer.supplier!.whatsapp!.trim()
        : phone;
    final cleanWa = whatsapp.replaceAll(RegExp(r'[^0-9]'), '');

    Future<void> launchExternal(Uri uri) async {
      try {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!ok) {
          AppSnackbar.error(
            isAr ? 'تعذر فتح التطبيق المطلوب' : 'Unable to open app',
          );
        }
      } catch (_) {
        AppSnackbar.error(
          isAr ? 'تعذر فتح التطبيق المطلوب' : 'Unable to open app',
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFA7F3D0), width: 1.1),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: const Icon(
                Icons.phone_in_talk_rounded,
                size: 15,
                color: Color(0xFF059669),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tr('phone_number_label', 'Store Phone', 'رقم الهاتف'),
                    style: GoogleFonts.cairo(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF047857),
                      height: 1.15,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      phone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F172A),
                        letterSpacing: 0.25,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            // Copy
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
                side: const BorderSide(color: Color(0xFFA7F3D0)),
              ),
              child: InkWell(
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: phone));
                  HapticFeedback.lightImpact();
                  AppSnackbar.success(
                    isAr ? 'تم نسخ رقم الهاتف' : 'Phone number copied',
                  );
                },
                borderRadius: BorderRadius.circular(5),
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    Icons.copy_rounded,
                    size: 15,
                    color: Color(0xFF047857),
                  ),
                ),
              ),
            ),
            if (cleanWa.isNotEmpty) ...[
              const SizedBox(width: 6),
              // WhatsApp
              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                  side: const BorderSide(color: Color(0xFF86EFAC)),
                ),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    launchExternal(Uri.parse('https://wa.me/$cleanWa'));
                  },
                  borderRadius: BorderRadius.circular(5),
                  child: const SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      Icons.chat_rounded,
                      size: 15,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 6),
            // Direct Call
            Material(
              color: const Color(0xFF059669),
              borderRadius: BorderRadius.circular(5),
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  launchExternal(Uri.parse('tel:$phone'));
                },
                borderRadius: BorderRadius.circular(5),
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    Icons.call_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // After unlocking: confirm the purchase, then rate (client doc §8).
  Widget _buildDealActions(Offer offer) {
    final api = Get.find<OfferApiService>();
    final isBusy = _processingOfferIds.contains(offer.id);

    Future<void> run(Future<void> Function() call, String successKey) async {
      if (_processingOfferIds.contains(offer.id)) return;
      setState(() => _processingOfferIds.add(offer.id));
      try {
        await call();
        AppSnackbar.success(successKey.tr);
        await Future.wait([
          _refreshAllData(),
          if (Get.isRegistered<AuthController>())
            Get.find<AuthController>().refreshProfile(),
        ]);
      } on DioException catch (e) {
        AppSnackbar.error(dioErrorMessage(e));
      } finally {
        if (mounted) {
          setState(() => _processingOfferIds.remove(offer.id));
        }
      }
    }

    if (offer.rating != null) {
      final stars = offer.rating!.clamp(0, 5);
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${'your_rating'.tr}: ',
                style: GoogleFonts.cairo(
                  color: const Color(0xFF92400E),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 16,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final completed = offer.completedAt != null;
    final accent = completed ? const Color(0xFFD97706) : const Color(0xFF059669);
    final softBg = completed ? const Color(0xFFFFFBEB) : const Color(0xFFECFDF5);
    final borderColor = completed ? const Color(0xFFFDE68A) : const Color(0xFFA7F3D0);
    final textColor = completed ? const Color(0xFF92400E) : const Color(0xFF065F46);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        width: double.infinity,
        height: 40,
        child: OutlinedButton.icon(
          icon: isBusy
              ? SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accent,
                  ),
                )
              : Icon(
                  completed ? Icons.star_rounded : Icons.verified_rounded,
                  size: 16,
                  color: accent,
                ),
          label: Text(
            completed
                ? _tr('rate_experience', 'Rate your experience', 'قيّم تجربتك')
                : _tr('confirm_purchase', 'I bought from this store',
                    'اشتريت من هذا المتجر'),
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: textColor,
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: softBg,
            foregroundColor: textColor,
            side: BorderSide(color: borderColor, width: 1.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          onPressed: isBusy
              ? null
              : () async {
                  if (!completed) {
                    final ok = await Get.dialog<bool>(
                      Dialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        insetPadding:
                            const EdgeInsets.symmetric(horizontal: 24),
                        backgroundColor: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFFA7F3D0),
                                      width: 1.2),
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF059669),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _tr('confirm_purchase',
                                    'I bought from this store',
                                    'اشتريت من هذا المتجر'),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _tr(
                                  'confirm_purchase_desc',
                                  'Confirm that you completed the purchase with this store through Spurgo.',
                                  'أكد أنك أتممت الشراء من هذا المتجر عبر سبورجو.',
                                ),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  color: const Color(0xFF475569),
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => Get.back(result: false),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 44),
                                        side: const BorderSide(
                                            color: Color(0xFFE2E8F0)),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                      ),
                                      child: Text(
                                        _tr('cancel', 'Cancel', 'إلغاء'),
                                        style: GoogleFonts.cairo(
                                          color: const Color(0xFF64748B),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => Get.back(result: true),
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 44),
                                        backgroundColor:
                                            const Color(0xFF059669),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                      ),
                                      child: Text(
                                        _tr('confirm', 'Confirm', 'تأكيد'),
                                        style: GoogleFonts.cairo(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    if (ok == true) {
                      await run(() => api.completeOffer(offer.id),
                          'purchase_confirmed');
                    }
                    return;
                  }
                  final rating = await _askRating();
                  if (rating != null) {
                    await run(
                      () => api.rateOffer(offer.id, rating.$1,
                          comment: rating.$2),
                      'rating_thanks',
                    );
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

  Widget _buildSpecChip(
    IconData icon,
    String label, {
    bool isLocation = false,
    Color? customBg,
    Color? customBorder,
    Color? customColor,
  }) {
    if (label.isEmpty) return const SizedBox.shrink();

    Color bgColor = customBg ?? const Color(0xFFF8FAFC);
    Color borderColor = customBorder ?? const Color(0xFFE2E8F0);
    Color contentColor = customColor ?? const Color(0xFF475569);

    if (customBg == null) {
      final lower = label.toLowerCase();
      if (isLocation || icon == Icons.location_on_outlined) {
        bgColor = const Color(0xFFF5F3FF);
        borderColor = const Color(0xFFDDD6FE);
        contentColor = const Color(0xFF6D28D9);
      } else if (icon == Icons.local_shipping_outlined ||
          icon == Icons.storefront_outlined ||
          lower.contains('day') ||
          lower.contains('يوم') ||
          lower.contains('أسبوع') ||
          lower.contains('المحل')) {
        bgColor = const Color(0xFFEFF6FF);
        borderColor = const Color(0xFFDBEAFE);
        contentColor = const Color(0xFF1D4ED8);
      } else if (lower.contains('used') || lower.contains('مستعمل')) {
        bgColor = const Color(0xFFFFFBEB);
        borderColor = const Color(0xFFFDE68A);
        contentColor = const Color(0xFF92400E);
      } else if (icon == Icons.verified_outlined || lower.contains('new') || lower.contains('جديد')) {
        bgColor = const Color(0xFFECFDF5);
        borderColor = const Color(0xFFA7F3D0);
        contentColor = const Color(0xFF065F46);
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: contentColor),
          const SizedBox(width: 4),
          Text(
            _tr(label, label, label),
            style: GoogleFonts.cairo(
              color: contentColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _OffersFilterSelection {
  final String sortBy;
  final String condition;
  final String status;
  final String city;
  final bool deliveryOnly;
  final bool exchangeOnly;
  final double? minPrice;
  final double? maxPrice;

  const _OffersFilterSelection({
    required this.sortBy,
    required this.condition,
    required this.status,
    required this.city,
    required this.deliveryOnly,
    required this.exchangeOnly,
    this.minPrice,
    this.maxPrice,
  });
}

class _OffersFilterSheet extends StatefulWidget {
  final bool isAr;
  final _OffersFilterSelection initial;
  final List<String> availableCities;
  final int Function(_OffersFilterSelection selection) countPreview;

  const _OffersFilterSheet({
    required this.isAr,
    required this.initial,
    required this.availableCities,
    required this.countPreview,
  });

  @override
  State<_OffersFilterSheet> createState() => _OffersFilterSheetState();
}

class _OffersFilterSheetState extends State<_OffersFilterSheet> {
  late String _sortBy;
  late String _condition;
  late String _status;
  late String _city;
  late bool _deliveryOnly;
  late bool _exchangeOnly;
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;

  @override
  void initState() {
    super.initState();
    _sortBy = widget.initial.sortBy;
    _condition = widget.initial.condition;
    _status = widget.initial.status;
    _city = widget.initial.city;
    _deliveryOnly = widget.initial.deliveryOnly;
    _exchangeOnly = widget.initial.exchangeOnly;
    _minCtrl = TextEditingController(
      text: widget.initial.minPrice != null
          ? (widget.initial.minPrice!.toInt() == widget.initial.minPrice
              ? '${widget.initial.minPrice!.toInt()}'
              : widget.initial.minPrice!.toString())
          : '',
    );
    _maxCtrl = TextEditingController(
      text: widget.initial.maxPrice != null
          ? (widget.initial.maxPrice!.toInt() == widget.initial.maxPrice
              ? '${widget.initial.maxPrice!.toInt()}'
              : widget.initial.maxPrice!.toString())
          : '',
    );
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  _OffersFilterSelection _currentSelection() {
    final minVal = double.tryParse(_minCtrl.text.trim());
    final maxVal = double.tryParse(_maxCtrl.text.trim());
    return _OffersFilterSelection(
      sortBy: _sortBy,
      condition: _condition,
      status: _status,
      city: _city,
      deliveryOnly: _deliveryOnly,
      exchangeOnly: _exchangeOnly,
      minPrice: minVal,
      maxPrice: maxVal,
    );
  }

  void _reset() {
    HapticFeedback.selectionClick();
    _minCtrl.clear();
    _maxCtrl.clear();
    setState(() {
      _sortBy = 'best';
      _condition = 'all';
      _status = 'all';
      _city = 'all';
      _deliveryOnly = false;
      _exchangeOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isAr;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final previewCount = widget.countPreview(_currentSelection());

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: Color(0xFFFF7A00),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isAr ? 'تصفية وترتيب العروض' : 'Filter & Sort Offers',
                      style: GoogleFonts.cairo(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

            // Scrollable Controls
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Sort By
                    _buildSectionTitle(isAr ? 'ترتيب حسب' : 'Sort by'),
                    const SizedBox(height: 8),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 3.6,
                      children: [
                        _buildOptionTile(
                          label: isAr ? 'الأفضل' : 'Best match',
                          icon: Icons.bolt_rounded,
                          selected: _sortBy == 'best',
                          onTap: () => setState(() => _sortBy = 'best'),
                        ),
                        _buildOptionTile(
                          label: isAr ? 'الأقل سعراً' : 'Lowest price',
                          icon: Icons.arrow_downward_rounded,
                          selected: _sortBy == 'price_asc',
                          onTap: () => setState(() => _sortBy = 'price_asc'),
                        ),
                        _buildOptionTile(
                          label: isAr ? 'الأعلى سعراً' : 'Highest price',
                          icon: Icons.arrow_upward_rounded,
                          selected: _sortBy == 'price_desc',
                          onTap: () => setState(() => _sortBy = 'price_desc'),
                        ),
                        _buildOptionTile(
                          label: isAr ? 'الأحدث' : 'Newest',
                          icon: Icons.schedule_rounded,
                          selected: _sortBy == 'newest',
                          onTap: () => setState(() => _sortBy = 'newest'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. Condition
                    _buildSectionTitle(isAr ? 'حالة القطعة' : 'Condition'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'الكل' : 'All',
                            selected: _condition == 'all',
                            onTap: () => setState(() => _condition = 'all'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'جديد' : 'New',
                            selected: _condition == 'new',
                            onTap: () => setState(() => _condition = 'new'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'مستعمل' : 'Used',
                            selected: _condition == 'used',
                            onTap: () => setState(() => _condition = 'used'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'مجدد' : 'Refurb.',
                            selected: _condition == 'alternative',
                            onTap: () =>
                                setState(() => _condition = 'alternative'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3. Offer Status
                    _buildSectionTitle(isAr ? 'حالة العرض' : 'Offer Status'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'الكل' : 'All',
                            selected: _status == 'all',
                            onTap: () => setState(() => _status = 'all'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'متاح للقبول' : 'Open',
                            selected: _status == 'pending',
                            onTap: () => setState(() => _status = 'pending'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'تم القبول' : 'Accepted',
                            selected: _status == 'matched',
                            onTap: () => setState(() => _status = 'matched'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 4. Additional Services
                    _buildSectionTitle(
                        isAr ? 'الخدمات الإضافية' : 'Additional Services'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOptionTile(
                            label: isAr ? 'التوصيل متاح' : 'Delivery available',
                            icon: Icons.local_shipping_outlined,
                            selected: _deliveryOnly,
                            onTap: () =>
                                setState(() => _deliveryOnly = !_deliveryOnly),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildOptionTile(
                            label:
                                isAr ? 'الاستبدال متاح' : 'Exchange available',
                            icon: Icons.swap_horiz_rounded,
                            selected: _exchangeOnly,
                            onTap: () =>
                                setState(() => _exchangeOnly = !_exchangeOnly),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 5. Price Range
                    _buildSectionTitle(
                        isAr ? 'نطاق السعر (د.ل)' : 'Price Range (LYD)'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildPriceField(
                            controller: _minCtrl,
                            hint: isAr ? 'الحد الأدنى' : 'Min price',
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            '—',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ),
                        Expanded(
                          child: _buildPriceField(
                            controller: _maxCtrl,
                            hint: isAr ? 'الحد الأقصى' : 'Max price',
                          ),
                        ),
                      ],
                    ),

                    // 6. City (dynamic from available offers)
                    if (widget.availableCities.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildSectionTitle(isAr ? 'المدينة' : 'City'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildCityChip(
                            label: isAr ? 'الكل' : 'All',
                            selected: _city == 'all',
                            onTap: () => setState(() => _city = 'all'),
                          ),
                          ...widget.availableCities.map(
                            (cityName) => _buildCityChip(
                              label: cityName,
                              selected: _city == cityName,
                              onTap: () => setState(() => _city = cityName),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Footer Actions
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, safeBottom + 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: OutlinedButton(
                      onPressed: _reset,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        side: const BorderSide(
                          color: Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        isAr ? 'إعادة تعيين' : 'Reset',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop(_currentSelection());
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        backgroundColor: const Color(0xFFFF7A00),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        isAr
                            ? 'تطبيق الفلتر ($previewCount)'
                            : 'Apply Filters ($previewCount)',
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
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
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF0F172A),
      ),
    );
  }

  Widget _buildOptionTile({
    required String label,
    IconData? icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: selected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected
                      ? const Color(0xFFFF7A00)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? const Color(0xFFEA580C)
                        : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? const Color(0xFFFF7A00) : const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: selected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != (widget.isAr ? 'الكل' : 'All')) ...[
                Icon(
                  Icons.location_on_outlined,
                  size: 13,
                  color: selected ? Colors.white : const Color(0xFF64748B),
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? Colors.white : const Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      style: GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        hintText: hint,
        hintStyle: GoogleFonts.cairo(
          fontSize: 12,
          color: const Color(0xFF94A3B8),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
        ),
      ),
    );
  }
}
