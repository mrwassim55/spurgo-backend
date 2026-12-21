import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/requests_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../models/accessory_request_model.dart';
import '../../../core/widgets/common_widgets.dart';
import 'supplier_requests_search_screen.dart';
import 'package:flutter/services.dart';
import '../../../core/utils/car_data.dart';

import '../../../core/widgets/spurgo_top_bar.dart';
import '../../../core/services/libya_location_repository.dart';

class SupplierDemandsScreen extends StatelessWidget {
  const SupplierDemandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : Get.put(RequestsController());
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    // Fetch latest requests on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      requestsController.fetchAllRequests();
    });

    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: const SpurgoTopBar(
          backgroundColor: Colors.white,
          showBottomBorder: true,
        ),
        body: Column(
          children: [
            // Header Page Title + Search Bar & Filter CTA + Quick Filter Pills
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'demands'.tr,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF0F172A),
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      const Spacer(),
                      Obx(() {
                        final hasAnyFilter =
                            requestsController.activeFiltersCount > 0 ||
                                requestsController.demandsQuickFilter.value !=
                                    'all';
                        if (!hasAnyFilter) return const SizedBox.shrink();
                        return InkWell(
                          onTap: requestsController.clearFilters,
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              'filter_clear_all'.tr,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFFFF7A00),
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Get.to(
                              () => const SupplierRequestsSearchScreen()),
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: const Color(0xFFE2E8F0), width: 1.2),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search_rounded,
                                    color: Color(0xFF94A3B8), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'search_placeholder'.tr,
                                    style: GoogleFonts.cairo(
                                        color: const Color(0xFF94A3B8),
                                        fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(() {
                        final activeFilters =
                            requestsController.activeFiltersCount;
                        final hasActive = activeFilters > 0;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Material(
                              color: hasActive
                                  ? const Color(0xFFFFF7ED)
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                                side: BorderSide(
                                  color: hasActive
                                      ? const Color(0xFFFDBA74)
                                      : const Color(0xFFE2E8F0),
                                  width: 1.2,
                                ),
                              ),
                              child: InkWell(
                                onTap: () =>
                                    SupplierRequestsSearchScreen.showFilterSheet(
                                  context,
                                  requestsController,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(
                                    Icons.tune_rounded,
                                    color: Color(0xFFFF7A00),
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                            if (hasActive)
                              Positioned(
                                top: -5,
                                right: -5,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF7A00),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: Colors.white, width: 1.2),
                                  ),
                                  child: Text(
                                    '$activeFilters',
                                    style: GoogleFonts.cairo(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Quick Filter Pills Row
                  Obx(() {
                    final base = requestsController.filteredRequests
                        .where((r) =>
                            r.targetStatus != 'declined' &&
                            r.targetStatus != 'unavailable')
                        .toList();
                    final supplierCity =
                        authController.currentUser.value?.city?.toLowerCase().trim() ??
                            '';
                    final allCount = base.length;
                    final pendingCount = base
                        .where((r) =>
                            r.targetStatus == null || r.targetStatus == 'pending')
                        .length;
                    final offeredCount =
                        base.where((r) => r.targetStatus == 'offered').length;
                    final nearMeCount = supplierCity.isEmpty
                        ? 0
                        : base.where((r) {
                            final c = r.city.toLowerCase().trim();
                            return c.isNotEmpty &&
                                (c.contains(supplierCity) ||
                                    supplierCity.contains(c));
                          }).length;
                    final selected = requestsController.demandsQuickFilter.value;

                    return SizedBox(
                      height: 34,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildFilterPill(
                            label: isArabic ? 'الكل' : 'All',
                            count: allCount,
                            isSelected: selected == 'all',
                            onTap: () =>
                                requestsController.demandsQuickFilter.value = 'all',
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            label: isArabic ? 'بانتظار الرد' : 'Awaiting',
                            count: pendingCount,
                            isSelected: selected == 'pending',
                            onTap: () => requestsController
                                .demandsQuickFilter.value = 'pending',
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            label: isArabic ? 'تم إرسال عرضك' : 'Offered',
                            count: offeredCount,
                            isSelected: selected == 'offered',
                            onTap: () => requestsController
                                .demandsQuickFilter.value = 'offered',
                          ),
                          if (supplierCity.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _buildFilterPill(
                              label: isArabic ? 'قريبة مني' : 'Near me',
                              count: nearMeCount,
                              isSelected: selected == 'near_me',
                              onTap: () => requestsController
                                  .demandsQuickFilter.value = 'near_me',
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          
          // Specialization Matching Banner
          Container(
            color: Colors.white,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Obx(() {
              final user = authController.currentUser.value;
              final specs = getLocalizedSpecializations(user?.specializations);
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEFF6FF), Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFDBEAFE), width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDBEAFE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.verified_rounded, color: Color(0xFF2563EB), size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'relevant_demands_desc'.trParams({'specs': specs}),
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          color: const Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // List of demands
          Expanded(
            child: Obx(() {
              final matched = requestsController.filteredDemands;
              final isLoading = requestsController.isLoading.value;
              final hasFilters = requestsController.activeFiltersCount > 0 ||
                  requestsController.demandsQuickFilter.value != 'all';

              if (isLoading && matched.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
                );
              }

              if (matched.isEmpty) {
                return _buildEmptyState(
                  icon: hasFilters
                      ? Icons.filter_list_off_rounded
                      : Icons.inventory_2_outlined,
                  title: hasFilters
                      ? 'search_no_requests_found'.tr
                      : 'no_relevant_demands_title'.tr,
                  subtitle: hasFilters
                      ? (isArabic
                          ? 'جرّب تغيير الفلتر أو مسح جميع الفلاتر لعرض كل الطلبات.'
                          : 'Try changing or clearing your active filters.')
                      : 'no_relevant_demands_subtitle'.tr,
                  actionLabel: hasFilters
                      ? 'filter_clear_all'.tr
                      : (isArabic ? 'تحديث' : 'Refresh'),
                  onRefresh: () async {
                    if (hasFilters) {
                      requestsController.clearFilters();
                    } else {
                      await requestsController.fetchAllRequests();
                    }
                  },
                );
              }

              final rows = CardRows(context, matched.length);
              return RefreshIndicator(
                color: const Color(0xFFFF7A00),
                onRefresh: () => requestsController.fetchAllRequests(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: rows.length,
                  itemBuilder: rows.builder((context, index) {
                    final request = matched[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildRequestItem(context, request),
                    );
                  }),
                ),
              );
            }),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildFilterPill({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFF8FAFC),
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
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                  color: isSelected ? Colors.white : const Color(0xFF334155),
                  height: 1.2,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.22)
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$count',
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    required Future<void> Function() onRefresh,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFFFF7A00), size: 44),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.cairo(
                color: const Color(0xFF64748B),
                fontSize: 12,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(
                actionLabel ?? 'refresh'.tr,
                style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _resolveCityName(AccessoryRequest request) {
    final raw = request.city.trim();
    if (raw.isEmpty) return '';
    if (Get.isRegistered<LibyaLocationRepository>()) {
      final resolved = Get.find<LibyaLocationRepository>()
          .getCityName(request.region, request.city)
          .trim();
      if (resolved.isNotEmpty) return resolved;
    }
    return raw;
  }

  String _formatRelativeTime(DateTime createdAt, bool isArabic) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return isArabic ? 'الآن' : 'Just now';
    if (diff.inMinutes < 60) {
      return isArabic ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return isArabic ? 'منذ ${diff.inHours} س' : '${diff.inHours}h ago';
    }
    return isArabic ? 'منذ ${diff.inDays} ي' : '${diff.inDays}d ago';
  }

  IconData _categoryIcon(String category) {
    final c = category.toLowerCase();
    if (c.contains('transmission')) return Icons.settings_rounded;
    if (c.contains('engine')) return Icons.build_rounded;
    if (c.contains('electrical') || c.contains('lighting')) {
      return Icons.bolt_rounded;
    }
    if (c.contains('brake') || c.contains('tire') || c.contains('wheel')) {
      return Icons.tire_repair_rounded;
    }
    if (c.contains('body') || c.contains('suspension')) {
      return Icons.directions_car_filled_rounded;
    }
    return Icons.category_rounded;
  }

  Color _categoryColor(String category) {
    final c = category.toLowerCase();
    if (c.contains('transmission')) return const Color(0xFF7C3AED);
    if (c.contains('engine')) return const Color(0xFFEA580C);
    if (c.contains('electrical') || c.contains('lighting')) {
      return const Color(0xFFD97706);
    }
    if (c.contains('brake')) return const Color(0xFFDC2626);
    if (c.contains('body') || c.contains('suspension')) {
      return const Color(0xFF0284C7);
    }
    return const Color(0xFF2563EB);
  }

  Widget _buildRequestItem(BuildContext context, AccessoryRequest request) {
    const orange = Color(0xFFFF7A00);
    const ink = Color(0xFF0F172A);
    const muted = Color(0xFF64748B);
    const line = Color(0xFFE2E8F0);
    const green = Color(0xFF16A34A);

    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final vehicle = [
      request.vehicleBrand.trim(),
      request.vehicleModel.trim(),
      request.vehicleYear.trim(),
    ].where((s) => s.isNotEmpty).join(' ');
    final engine = request.vehicleEngine.trim();
    final categoryLabel = request.category.tr;
    final headline = vehicle.isNotEmpty ? vehicle : categoryLabel;
    final description = request.description.trim();
    final city = _resolveCityName(request);
    final timeStr = _formatRelativeTime(request.createdAt, isArabic);
    final hasPhoto = (request.imageUrl ?? '').trim().isNotEmpty;
    final hasOffered =
        request.targetStatus != null && request.targetStatus != 'pending';
    final catColor = _categoryColor(request.category);

    final metaParts = <String>[
      if (engine.isNotEmpty) engine,
      timeStr,
    ];

    Widget chevron() => Directionality(
          textDirection: TextDirection.ltr,
          child: Icon(
            isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            size: 15,
            color: muted,
          ),
        );

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: hasOffered ? const Color(0xFFBBF7D0) : line,
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
        splashColor: orange.withOpacity(0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Card Body
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasPhoto)
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: line, width: 1),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: SafeNetworkImage(
                          url: request.imageUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(5),
                          fallbackIcon: _categoryIcon(request.category),
                          iconColor: catColor,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: catColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        _categoryIcon(request.category),
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  const SizedBox(width: 11),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                headline,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: ink,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: catColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                categoryLabel,
                                style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (city.isNotEmpty) ...[
                              const Icon(
                                Icons.location_on_rounded,
                                size: 12.5,
                                color: orange,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  city,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFF475569),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                              if (metaParts.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5),
                                  child: Text(
                                    '·',
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFFCBD5E1),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      height: 1,
                                    ),
                                  ),
                                ),
                            ],
                            Flexible(
                              flex: 2,
                              child: Text(
                                metaParts.join('  ·  '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  color: const Color(0xFF94A3B8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF334155),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Grounded Footer Strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: hasOffered
                    ? const Color(0xFFF0FDF4)
                    : const Color(0xFFF8FAFC),
                border: Border(
                  top: BorderSide(
                    color: hasOffered
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFF1F5F9),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (hasOffered) ...[
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: green,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'target_status_offered'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '#${request.ref}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign:
                              isArabic ? TextAlign.right : TextAlign.left,
                          style: GoogleFonts.cairo(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isArabic ? 'التفاصيل' : 'Details',
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                        const SizedBox(width: 2),
                        chevron(),
                      ],
                    ),
                  ] else ...[
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            'view_request_details'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: muted,
                            ),
                          ),
                          const SizedBox(width: 2),
                          chevron(),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 34,
                      child: ElevatedButton.icon(
                        onPressed: () => Get.toNamed(
                          AppRoutes.createOfferStep4,
                          arguments: {
                            'requestId': request.id,
                            'request': request,
                          },
                        ),
                        icon: const Icon(Icons.send_rounded, size: 13),
                        label: Text(
                          'send_offer'.tr,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
