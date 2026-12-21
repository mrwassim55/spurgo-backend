import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/requests_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../models/accessory_request_model.dart';
import '../../../core/widgets/common_widgets.dart';

class SupplierRequestsSearchScreen extends StatelessWidget {
  const SupplierRequestsSearchScreen({super.key});

  static void showFilterSheet(
    BuildContext context,
    RequestsController controller,
  ) {
    const SupplierRequestsSearchScreen()
        ._showFilterBottomSheet(context, controller);
  }

  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _blue = Color(0xFF2563EB);

  bool get _isArabic => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  String _formatRelativeTime(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return _isArabic ? 'الآن' : 'Just now';
    if (diff.inMinutes < 60) {
      return _isArabic ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return _isArabic ? 'منذ ${diff.inHours} س' : '${diff.inHours}h ago';
    }
    return _isArabic ? 'منذ ${diff.inDays} ي' : '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final requestsController = Get.find<RequestsController>();

    // Reset search query when opening screen, unless an initialQuery argument is passed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dynamic rawArg = Get.arguments;
      final Map<String, dynamic>? args = rawArg is Map<String, dynamic>
          ? rawArg
          : (rawArg is Map ? Map<String, dynamic>.from(rawArg) : null);
      if (args != null && args.containsKey('initialQuery')) {
        final initialQuery = args['initialQuery'] as String;
        requestsController.supplierSearchController.text = initialQuery;
        requestsController.supplierSearchQuery.value = initialQuery;
        requestsController.debouncedSearchQuery.value = initialQuery;
      } else {
        requestsController.supplierSearchController.clear();
        requestsController.supplierSearchQuery.value = '';
        requestsController.debouncedSearchQuery.value = '';
      }
      requestsController.fetchAllRequests();
    });

    final user = Get.find<AuthController>().currentUser.value;
    final String specsString = user?.specializations ?? '';
    final specsList = specsString
        .toLowerCase()
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final supplierCity = (user?.city ?? '').toLowerCase().trim();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            statusBarBrightness: Brightness.light,
            statusBarIconBrightness: Brightness.dark,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 62,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1.2),
            child: Divider(height: 1.2, thickness: 1.2, color: _line),
          ),
          titleSpacing: 16,
          title: Row(
            children: [
              // Back Button (Spurgo 38x38 boxed style)
              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: _line, width: 1.2),
                ),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        _isArabic
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                        size: 20,
                        color: const Color(0xFF334155),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Search Box (Spurgo 40px height, 6px radius, slate border)
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _line, width: 1.2),
                  ),
                  child: TextField(
                    controller: requestsController.supplierSearchController,
                    autofocus: true,
                    onChanged: (val) {
                      requestsController.supplierSearchQuery.value = val;
                    },
                    textAlignVertical: TextAlignVertical.center,
                    style: GoogleFonts.cairo(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'search_hint'.tr,
                      hintStyle: GoogleFonts.cairo(
                        color: const Color(0xFF94A3B8),
                        fontSize: 12.5,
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
                      suffixIcon: Obx(() {
                        final isQueryNotEmpty = requestsController
                            .supplierSearchQuery.value.isNotEmpty;
                        return isQueryNotEmpty
                            ? IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 34,
                                  minHeight: 38,
                                ),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 17,
                                  color: _muted,
                                ),
                                onPressed: () {
                                  requestsController.supplierSearchController
                                      .clear();
                                  requestsController.supplierSearchQuery.value =
                                      '';
                                  requestsController
                                      .debouncedSearchQuery.value = '';
                                },
                              )
                            : const SizedBox.shrink();
                      }),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Filter Button (Spurgo 38x38 boxed style with badge)
              Obx(() {
                final activeFilters = requestsController.activeFiltersCount;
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
                              : _line,
                          width: 1.2,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => _showFilterBottomSheet(
                          context,
                          requestsController,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        child: const SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(
                            Icons.tune_rounded,
                            size: 19,
                            color: _orange,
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
                            color: _orange,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 1.2),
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
        ),
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: Obx(() {
            final isLoading = requestsController.isLoading.value;
            final filteredList = requestsController.filteredRequests;
            final activeFilters = requestsController.activeFiltersCount;

            if (isLoading && filteredList.isEmpty) {
              return const LoadingWidget();
            }

            if (filteredList.isEmpty) {
              return _buildEmptyState(
                icon: Icons.search_off_rounded,
                title: 'search_no_requests_found'.tr,
                subtitle: requestsController.supplierSearchQuery.value.isEmpty
                    ? 'search_empty_system_desc'.tr
                    : '${'search_no_results_matching'.tr} "${requestsController.supplierSearchQuery.value}". ${'search_try_keywords'.tr}',
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section Header Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Row(
                    children: [
                      Container(
                        width: 3.5,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _orange,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                requestsController
                                        .supplierSearchQuery.value.isEmpty
                                    ? 'recent_customer_requests'.tr
                                    : 'search_results_count'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: _ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFFED7AA),
                                ),
                              ),
                              child: Text(
                                '${filteredList.length}',
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: _orange,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (activeFilters > 0)
                        InkWell(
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
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: _orange,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    color: _orange,
                    onRefresh: () => requestsController.fetchAllRequests(),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: CardRows(context, filteredList.length).length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: CardRows(context, filteredList.length).builder((context, index) {
                        final request = filteredList[index];
                        return _buildRequestItem(
                          context,
                          request,
                          specsList,
                          supplierCity,
                        );
                      }),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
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
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _line, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Icon(icon, color: _orange, size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: GoogleFonts.cairo(
                  color: _muted,
                  fontSize: 12.5,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestItem(
    BuildContext context,
    AccessoryRequest request,
    List<String> specsList,
    String supplierCity,
  ) {
    final bool isCategoryMatch =
        specsList.contains(request.category.toLowerCase().trim());
    final bool isLocal = supplierCity.isNotEmpty &&
        supplierCity.contains(request.city.toLowerCase().trim());

    final Color badgeBg = isLocal || isCategoryMatch
        ? const Color(0xFFDCFCE7)
        : const Color(0xFFFFEDD5);
    final Color badgeBorder = isLocal || isCategoryMatch
        ? const Color(0xFF86EFAC)
        : const Color(0xFFFDBA74);
    final Color badgeText = isLocal || isCategoryMatch
        ? const Color(0xFF15803D)
        : const Color(0xFFC2410C);
    final String badgeLabel = isLocal
        ? 'local_deal'.tr
        : (isCategoryMatch ? 'direct_match'.tr : 'suggested'.tr);

    final vehicle = [
      request.vehicleBrand.trim(),
      request.vehicleModel.trim(),
      if (request.vehicleYear.trim().isNotEmpty) '(${request.vehicleYear.trim()})',
    ].where((s) => s.isNotEmpty).join(' ');

    final city = request.city.trim();
    final engine = request.vehicleEngine.trim();

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
        splashColor: _orange.withOpacity(0.06),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _line, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: SafeNetworkImage(
                        url: request.imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        borderRadius: BorderRadius.circular(5),
                        fallbackIcon: Icons.build_circle_rounded,
                        iconColor: _blue,
                        iconSize: 28,
                      ),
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
                                request.category.tr,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                  color: _ink,
                                  height: 1.25,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: badgeBorder, width: 1),
                              ),
                              child: Text(
                                badgeLabel,
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: badgeText,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            if (vehicle.isNotEmpty)
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.directions_car_outlined,
                                        size: 12,
                                        color: Color(0xFF475569),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          vehicle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.cairo(
                                            color: const Color(0xFF334155),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            height: 1.2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              _formatRelativeTime(request.createdAt),
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF94A3B8),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (request.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            request.description.trim(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              color: _muted,
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              if (city.isNotEmpty || engine.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (city.isNotEmpty) ...[
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: _muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (engine.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: _line),
                        ),
                        child: Text(
                          '${'engine'.tr}: $engine',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFF475569),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ),
                  ],
                ),
              ],

              if (request.targetStatus == 'offered') ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Text(
                    '#${request.ref} · ${'target_status_offered'.tr}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF059669),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 10),

              // Action Buttons (Primary: Send Offer, Secondary: View Details)
              Builder(
                builder: (_) {
                  final hasOffered = request.targetStatus != null &&
                      request.targetStatus != 'pending';
                  return Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: ElevatedButton.icon(
                            onPressed: hasOffered
                                ? null
                                : () {
                                    Get.toNamed(
                                      AppRoutes.createOfferStep4,
                                      arguments: {
                                        'requestId': request.id,
                                        'request': request,
                                      },
                                    );
                                  },
                            icon: Icon(
                              hasOffered
                                  ? Icons.check_circle_rounded
                                  : Icons.send_rounded,
                              size: 13,
                            ),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                hasOffered
                                    ? 'target_status_offered'.tr
                                    : 'send_offer'.tr,
                                maxLines: 1,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _orange,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFFE2E8F0),
                              disabledForegroundColor: const Color(0xFF94A3B8),
                              elevation: 0,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Get.toNamed(
                                AppRoutes.requestDetails,
                                arguments: request,
                              );
                            },
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 15,
                            ),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'view_request_details'.tr,
                                maxLines: 1,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF334155),
                              backgroundColor: const Color(0xFFF8FAFC),
                              side: const BorderSide(color: _line, width: 1.2),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterBottomSheet(
    BuildContext context,
    RequestsController controller,
  ) {
    controller.resetTempFilters();
    final isBrandsExpanded = false.obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 3.5,
                          height: 16,
                          decoration: BoxDecoration(
                            color: _orange,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'filter_title'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: controller.clearFilters,
                          child: Text(
                            'filter_clear_all'.tr,
                            style: GoogleFonts.cairo(
                              color: _orange,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        Material(
                          color: const Color(0xFFF8FAFC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: const BorderSide(color: _line),
                          ),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(6),
                            child: const SizedBox(
                              width: 32,
                              height: 32,
                              child: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: _muted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, thickness: 1, color: _line),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Sort Order
                        _buildSectionHeader('filter_sort_order'.tr),
                        const SizedBox(height: 10),
                        Obx(() {
                          final currentSort = controller.tempSortOrder.value;
                          return Row(
                            children: [
                              _buildChoiceChip(
                                label: 'filter_newest_first'.tr,
                                isSelected: currentSort == 'newest',
                                onTap: () =>
                                    controller.tempSortOrder.value = 'newest',
                              ),
                              const SizedBox(width: 10),
                              _buildChoiceChip(
                                label: 'filter_oldest_first'.tr,
                                isSelected: currentSort == 'oldest',
                                onTap: () =>
                                    controller.tempSortOrder.value = 'oldest',
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: 20),

                        // Near Me & Locations
                        _buildSectionHeader('delivery_location'.tr),
                        const SizedBox(height: 10),
                        Obx(() {
                          return Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _line, width: 1.2),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.my_location_rounded,
                                      color: _orange,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'filter_near_me'.tr,
                                      style: GoogleFonts.cairo(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch.adaptive(
                                  value: controller.tempNearMe.value,
                                  activeColor: _orange,
                                  activeTrackColor: _orange.withOpacity(0.4),
                                  onChanged: (val) {
                                    controller.tempNearMe.value = val;
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 14),

                        // City Dropdown
                        Obx(() {
                          final cities = controller.availableCities;
                          final selectedCity = controller.tempCity.value;
                          final value =
                              cities.contains(selectedCity) ? selectedCity : '';
                          return InputDecorator(
                            decoration: _filterInputDecoration('filter_city'.tr),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: value.isEmpty ? null : value,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: _orange,
                                ),
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                                items: [
                                  DropdownMenuItem<String>(
                                    value: '',
                                    child: Text(
                                      'all_cities'.tr,
                                      style: GoogleFonts.cairo(color: _muted),
                                    ),
                                  ),
                                  ...cities.map(
                                    (city) => DropdownMenuItem<String>(
                                      value: city,
                                      child: Text(city),
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  controller.tempCity.value = val ?? '';
                                },
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 14),

                        // Manufacture Country Dropdown
                        Obx(() {
                          final countries =
                              controller.availableManufactureCountries;
                          final selectedCountry =
                              controller.tempManufactureCountries.isNotEmpty
                                  ? controller.tempManufactureCountries.first
                                  : '';
                          final value = countries.contains(selectedCountry)
                              ? selectedCountry
                              : '';
                          return InputDecorator(
                            decoration: _filterInputDecoration(
                              'filter_manufactured_in'.tr,
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: value.isEmpty ? null : value,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: _orange,
                                ),
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                                items: [
                                  DropdownMenuItem<String>(
                                    value: '',
                                    child: Text(
                                      'all_countries'.tr,
                                      style: GoogleFonts.cairo(color: _muted),
                                    ),
                                  ),
                                  ...countries.map(
                                    (country) => DropdownMenuItem<String>(
                                      value: country,
                                      child: Text(country),
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val == null || val.isEmpty) {
                                    controller.tempManufactureCountries.clear();
                                  } else {
                                    controller.tempManufactureCountries
                                        .assignAll([val]);
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 20),

                        // Brand Origin Checkboxes
                        _buildSectionHeader('filter_brand_origin'.tr),
                        const SizedBox(height: 10),
                        Obx(() {
                          final origins = controller.availableBrandOrigins;
                          if (origins.isEmpty) {
                            return Text(
                              'search_empty_system_desc'.tr,
                              style: GoogleFonts.cairo(
                                color: _muted,
                                fontSize: 12.5,
                              ),
                            );
                          }
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: origins.map((origin) {
                              final isSelected =
                                  controller.tempBrandOrigins.contains(origin);
                              return _buildSelectableFilterChip(
                                label: origin,
                                isSelected: isSelected,
                                onTap: () {
                                  if (isSelected) {
                                    controller.tempBrandOrigins.remove(origin);
                                  } else {
                                    controller.tempBrandOrigins.add(origin);
                                  }
                                },
                              );
                            }).toList(),
                          );
                        }),
                        const SizedBox(height: 20),

                        // Brand Name Checkboxes
                        _buildSectionHeader('filter_brand_name'.tr),
                        const SizedBox(height: 10),
                        Obx(() {
                          final allBrands = controller.availableBrandNames;
                          if (allBrands.isEmpty) {
                            return Text(
                              'search_empty_system_desc'.tr,
                              style: GoogleFonts.cairo(
                                color: _muted,
                                fontSize: 12.5,
                              ),
                            );
                          }

                          const popularBrands = [
                            'Toyota',
                            'BMW',
                            'Mercedes-Benz',
                            'Audi',
                            'Nissan',
                            'Hyundai',
                            'Kia',
                            'Ford',
                            'Chevrolet',
                            'Honda',
                            'Lexus',
                            'Jeep',
                            'Land Rover',
                          ];

                          final brandsToShow = isBrandsExpanded.value
                              ? allBrands
                              : allBrands
                                  .where(
                                    (brand) =>
                                        popularBrands.contains(brand) ||
                                        controller.tempBrands.contains(brand),
                                  )
                                  .toList();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: brandsToShow.map((brand) {
                                  final isSelected =
                                      controller.tempBrands.contains(brand);
                                  return _buildSelectableFilterChip(
                                    label: brand,
                                    isSelected: isSelected,
                                    onTap: () {
                                      if (isSelected) {
                                        controller.tempBrands.remove(brand);
                                      } else {
                                        controller.tempBrands.add(brand);
                                      }
                                    },
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () {
                                  isBrandsExpanded.value =
                                      !isBrandsExpanded.value;
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 6,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isBrandsExpanded.value
                                            ? Icons.keyboard_arrow_up_rounded
                                            : Icons.keyboard_arrow_down_rounded,
                                        color: _orange,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isBrandsExpanded.value
                                            ? 'see_less'.tr
                                            : 'see_all'.tr,
                                        style: GoogleFonts.cairo(
                                          color: _orange,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // Apply Button Footer
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: _line, width: 1.2),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            onPressed: () {
                              controller.applyFilters();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _orange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'filter_apply'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _filterInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.cairo(
        color: _muted,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: _line, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: _line, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: _orange, width: 1.5),
      ),
    );
  }

  Widget _buildSelectableFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? _orange : _line,
            width: isSelected ? 1.4 : 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: isSelected ? _orange : const Color(0xFF94A3B8),
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? _orange : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: _orange,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? _orange : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? _orange : _line,
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }
}
