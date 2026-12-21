import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/web_shell.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../controllers/requests_controller.dart';
import '../models/accessory_request_model.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class RequestHistoryScreen extends GetView<RequestsController> {
  const RequestHistoryScreen({super.key});

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  String _formatCategoryLabel(String category) {
    switch (category) {
      case 'Accessories':
      case 'كماليات':
        return _tr('Accessories', 'Accessories & Extras', 'كماليات وإكسسوارات');
      case 'Engine Parts':
      case 'قطع المحرك':
        return _tr('Engine Parts', 'Engine Parts', 'قطع المحرك');
      case 'Body Parts':
      case 'قطع الهيكل':
        return _tr('Body Parts', 'Body Parts', 'قطع الهيكل والفيبر');
      case 'Brake System':
      case 'نظام المكابح':
        return _tr('Brake System', 'Brake System', 'نظام المكابح والفرامل');
      case 'Suspension':
      case 'نظام التعليق':
        return _tr('Suspension', 'Suspension', 'نظام التعليق والمساعدات');
      case 'Electrical':
      case 'الكهرباء':
        return _tr('Electrical', 'Electrical Parts', 'الكهرباء والحساسات');
      default:
        return _tr(category, category, category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dynamic rawArg = Get.arguments;
    final Map<String, dynamic>? arguments = rawArg is Map<String, dynamic>
        ? rawArg
        : (rawArg is Map ? Map<String, dynamic>.from(rawArg) : null);
    final filterStatus = arguments?['filterStatus'];
    final String titleText = filterStatus == 'pending'
        ? _tr('track_requests', 'Track Requests', 'متابعة الطلبات')
        : _tr('requests_history_title', 'Requests History', 'سجل الطلبات');

    // Apply initial filter argument once when opened with filterStatus=pending
    if (filterStatus == 'pending' && controller.historyFilter.value == 'all') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.historyFilter.value = 'pending';
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: SpurgoTopBar(
        showBackButton: Navigator.canPop(context),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.myRequests.isEmpty) {
          return const LoadingWidget();
        }

        final allRequests = controller.myRequests;
        if (allRequests.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderWithFilters(
                titleText: titleText,
                totalCount: 0,
                pendingCount: 0,
                offersCount: 0,
                activeFilter: 'all',
                showFilters: false,
              ),
              Expanded(child: _buildEmptyState()),
            ],
          );
        }

        final offerRequestIds = Get.isRegistered<OffersController>()
            ? Get.find<OffersController>()
                .customerOffers
                .map((o) => o.requestId)
                .whereType<String>()
                .toSet()
            : <String>{};

        bool hasOffers(AccessoryRequest r) =>
            r.status != 'pending' || offerRequestIds.contains(r.id);

        bool isPendingOnly(AccessoryRequest r) =>
            r.status == 'pending' && !offerRequestIds.contains(r.id);

        final pendingCount = allRequests.where(isPendingOnly).length;
        final offersCount = allRequests.where(hasOffers).length;

        final activeFilter = controller.historyFilter.value;
        final filteredRequests = switch (activeFilter) {
          'pending' => allRequests.where(isPendingOnly).toList(),
          'offers' => allRequests.where(hasOffers).toList(),
          _ => allRequests.toList(),
        };

        return RefreshIndicator(
          onRefresh: () async {
            await controller.fetchMyRequests();
            if (Get.isRegistered<OffersController>()) {
              await Get.find<OffersController>().fetchOffersForCustomerRequests();
            }
          },
          color: const Color(0xFFFF7A00),
          child: Column(
            children: [
              // Unified Header + Sleek Segmented Filter Pills
              _buildHeaderWithFilters(
                titleText: titleText,
                totalCount: allRequests.length,
                pendingCount: pendingCount,
                offersCount: offersCount,
                activeFilter: activeFilter,
                showFilters: true,
              ),

              // Pro-Tip Banner Card
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: _buildProTipBannerCard(),
              ),

              Expanded(
                child: filteredRequests.isEmpty
                    ? _buildFilteredEmptyState(activeFilter)
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        itemCount: CardRows(context, filteredRequests.length).length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: CardRows(context, filteredRequests.length).builder((context, index) {
                          final request = filteredRequests[index];
                          return _buildRequestCard(
                            request,
                            hasIncomingOffers: offerRequestIds.contains(request.id),
                          );
                        }),
                      ),
              ),
            ],
          ),
        );
      }),
      bottomNavigationBar: isDesktopWeb(context) ? null : _buildBottomCreateBar(),
    );
  }

  Widget _buildProTipBannerCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFCD34D)),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFD97706),
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('pro_tip', 'Pro Tip', 'نصيحة محترفة'),
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  _tr(
                    'pro_tip_history_desc',
                    'You can track incoming offers and chat directly with suppliers by tapping on the request details!',
                    'يمكنك متابعة العروض الواردة والتواصل المباشر مع الموردين بمجرد الضغط على تفاصيل الطلب!',
                  ),
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    color: const Color(0xFF78350F),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCreateBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Colors.white),
            label: Text(
              _tr('create_new_request_btn', 'Create New Request', 'طلب قطعة غيار جديدة الان'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderWithFilters({
    required String titleText,
    required int totalCount,
    required int pendingCount,
    required int offersCount,
    required String activeFilter,
    required bool showFilters,
  }) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        ),
        padding: EdgeInsets.fromLTRB(16, 12, 16, showFilters ? 12 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 3.5,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7A00),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  titleText,
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w900,
                    fontSize: 17.5,
                    height: 1.2,
                  ),
                ),
                if (totalCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFFED7AA)),
                    ),
                    child: Text(
                      '$totalCount',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFFF7A00),
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (showFilters) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildFilterPill(
                      filterKey: 'all',
                      label: isAr ? 'الكل' : 'All',
                      count: totalCount,
                      isSelected: activeFilter == 'all',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterPill(
                      filterKey: 'pending',
                      label: isAr ? 'قيد الانتظار' : 'Pending',
                      count: pendingCount,
                      isSelected: activeFilter == 'pending',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterPill(
                      filterKey: 'offers',
                      label: isAr ? 'عروض وردت' : 'Offers',
                      count: offersCount,
                      isSelected: activeFilter == 'offers',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required String filterKey,
    required String label,
    required int count,
    required bool isSelected,
  }) {
    const orange = Color(0xFFFF7A00);

    return SizedBox(
      height: 38,
      child: Material(
        color: isSelected ? orange : const Color(0xFFF8FAFC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: isSelected ? orange : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            controller.historyFilter.value = filterKey;
          },
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  constraints: const BoxConstraints(minWidth: 20, minHeight: 19),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '$count',
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: isSelected ? orange : const Color(0xFF334155),
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilteredEmptyState(String activeFilter) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final label = activeFilter == 'pending'
        ? (isAr ? 'لا توجد طلبات قيد الانتظار حالياً' : 'No pending requests right now')
        : (isAr ? 'لم تصل عروض بعد على طلباتك' : 'No offers received yet');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.filter_list_off_rounded, size: 34, color: Color(0xFF94A3B8)),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => controller.historyFilter.value = 'all',
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF7A00),
                  side: const BorderSide(color: Color(0xFFFF7A00), width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                ),
                child: Text(
                  isAr ? 'عرض جميع الطلبات' : 'Show All Requests',
                  style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  size: 48,
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _tr('no_active_requests', 'No Requests Found', 'لا توجد طلبات سابقة'),
                style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 6),
              Text(
                _tr('active_requests_empty_desc', 'You haven\'t posted any part requests yet. Create a request to start receiving supplier offers.', 'لم تقم بإنشاء أي طلبات لقطع الغيار حتى الآن. أنشئ طلبك الأول لبدء تلقي العروض.'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF64748B), height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Colors.white),
                  label: Text(
                    _tr('add_new_request', 'Create New Request', 'إضافة طلب جديد الان'),
                    style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _resolveCityName(AccessoryRequest request) {
    final raw = request.city.trim();
    if (raw.isEmpty) return '';
    if (Get.isRegistered<LibyaLocationRepository>()) {
      final resolved = Get.find<LibyaLocationRepository>()
          .getCityName(request.region ?? '', request.city)
          .trim();
      if (resolved.isNotEmpty) return resolved;
    }
    return raw;
  }

  String _formatDate(DateTime dt) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    if (isAr) {
      const months = [
        'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
        'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    }
    return DateFormat('MMM dd, yyyy').format(dt);
  }

  Widget _buildRequestCard(AccessoryRequest request, {bool hasIncomingOffers = false}) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final formattedCategory = _formatCategoryLabel(request.category);
    final vehicleText = [
      request.vehicleBrand,
      request.vehicleModel,
      if (request.vehicleYear.isNotEmpty) request.vehicleYear,
    ].where((s) => s.trim().isNotEmpty).join(' ');
    final cityName = _resolveCityName(request);
    final dateText = _formatDate(request.createdAt);

    final isPositive = request.status == 'completed' || hasIncomingOffers;
    final topGradient = isPositive
        ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
        : const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF3B82F6)]);
    final primaryBtnColor = isPositive ? const Color(0xFF059669) : const Color(0xFF2563EB);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: isPositive ? const Color(0xFF10B981).withOpacity(0.35) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
        splashColor: primaryBtnColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top accent stripe
            Container(
              height: 3.5,
              decoration: BoxDecoration(gradient: topGradient),
            ),

            // Header section: Thumbnail | Vehicle & Metadata | Single Status Badge
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SafeNetworkImage(
                    url: request.imageUrl,
                    width: 54,
                    height: 54,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(6),
                    fallbackIcon: Icons.directions_car_filled_rounded,
                    iconSize: 26,
                    iconColor: Colors.white,
                    backgroundColor: primaryBtnColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                vehicleText.isNotEmpty ? vehicleText : formattedCategory,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                  color: const Color(0xFF0F172A),
                                  height: 1.25,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildStatusBadge(request, hasIncomingOffers: hasIncomingOffers),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.category_outlined, size: 12.5, color: Color(0xFF64748B)),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                formattedCategory,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  color: const Color(0xFF475569),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            if (cityName.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                child: Text('·', style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontWeight: FontWeight.bold)),
                              ),
                              const Icon(Icons.location_on_outlined, size: 12.5, color: Color(0xFF64748B)),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  cityName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFF64748B),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 11.5, color: Color(0xFF94A3B8)),
                            const SizedBox(width: 5),
                            Text(
                              dateText,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF94A3B8),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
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

            // Grounded Footer Strip: Equal-height CTA + Delete action
            Container(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              decoration: const BoxDecoration(
                color: Color(0xFFFAFBFC),
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton(
                        onPressed: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBtnColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _tr('view_details_offers', 'Details & Offers', 'التفاصيل والعروض'),
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Icon(
                                isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 38,
                    height: 38,
                    child: Material(
                      color: const Color(0xFFC94A4A),
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _confirmDelete(request);
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: const Center(
                          child: Icon(Icons.delete_outline_rounded, color: Colors.white, size: 18),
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

  void _confirmDelete(AccessoryRequest request) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444)),
            const SizedBox(width: 8),
            Text(
              _tr('delete_request_dialog_title', 'Delete Request', 'حذف الطلب'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Text(
          _tr('delete_request_dialog_desc', 'Are you sure you want to delete this request? This action cannot be undone.', 'هل أنت متأكد من رغبتك في حذف هذا الطلب؟ لا يمكن التراجع عن هذا الإجراء.'),
          style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF64748B), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              _tr('cancel', 'Cancel', 'إلغاء'),
              style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            onPressed: () async {
              Get.back();
              await controller.deleteRequest(request.id);
            },
            child: Text(
              _tr('delete', 'Delete', 'حذف'),
              style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(AccessoryRequest request, {bool hasIncomingOffers = false}) {
    final stat = request.status.toLowerCase();
    Color bgColor = const Color(0xFF7C3AED);
    String label = _tr('pending', 'Pending', 'قيد الانتظار');

    if (stat == 'completed') {
      bgColor = const Color(0xFF059669);
      label = _tr('completed', 'Completed', 'مكتمل');
    } else if (stat == 'matched' || stat == 'accepted') {
      bgColor = const Color(0xFF2563EB);
      label = _tr('matched', 'Matched', 'تمت المطابقة');
    } else if (hasIncomingOffers) {
      bgColor = const Color(0xFF059669);
      label = _tr('completed_requests', 'Offers Received', 'عروض وردت');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
    );
  }
}
