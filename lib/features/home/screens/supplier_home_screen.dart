import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../requests/screens/supplier_requests_search_screen.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/controllers/offers_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../../../core/widgets/spurgo_top_bar.dart';
import '../../../core/widgets/promo_banner.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import 'supplier_workspace_setup_screen.dart';
import 'workshop_share_screen.dart';
import 'workshop_messages_screen.dart';

class SupplierHomeScreen extends StatelessWidget {
  const SupplierHomeScreen({super.key});

  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _blue = Color(0xFF2563EB);
  static const _purple = Color(0xFF7C3AED);
  static const _green = Color(0xFF16A34A);

  static String senderRoleLabel(String? role) {
    if (role == 'supplier') return 'certified_supplier'.tr;
    return 'customer_role'.tr;
  }

  bool get _isArabic => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  // Forward chevron: points left in Arabic RTL, right in English LTR.
  Widget _chevron({double size = 15, Color color = _muted}) => Directionality(
        textDirection: TextDirection.ltr,
        child: Icon(
          _isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          size: size,
          color: color,
        ),
      );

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
    final requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : Get.put(RequestsController());
    final offersController = Get.isRegistered<OffersController>()
        ? Get.find<OffersController>()
        : Get.put(OffersController());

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
        body: SafeArea(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  requestsController.fetchAllRequests(),
                  offersController.fetchMyOffers(),
                ]);
              },
              color: _orange,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Supplier Dark Promo Banner
                    PromoBanner(
                      assetPath: PromoBanner.supplierAsset,
                      onTap: () {
                        if (Get.isRegistered<DashboardController>()) {
                          Get.find<DashboardController>().changeIndex(1);
                        } else {
                          Get.toNamed(AppRoutes.myStore);
                        }
                      },
                    ),
                    const SizedBox(height: 14),

                    // 1b. Connected Workshop / Scrapyard setup prompt (shown if incomplete)
                    Obx(() {
                      final user = Get.isRegistered<AuthController>()
                          ? Get.find<AuthController>().currentUser.value
                          : null;
                      final sType = user?.supplierType ?? 'shop';
                      if (sType != 'workshop' && sType != 'scrapyard') {
                        return const SizedBox.shrink();
                      }
                      final isWorkshop = sType == 'workshop';
                      final needsSetup = isWorkshop
                          ? (user?.latitude == null)
                          : (user?.latitude == null || ((user?.scrapyardCars.isEmpty ?? true) && (user?.scrapyardCarImages.isEmpty ?? true)));
                      if (!needsSetup) return const SizedBox.shrink();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Material(
                          color: const Color(0xFFFFF7ED),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: const BorderSide(color: Color(0xFFFED7AA), width: 1.2),
                          ),
                          child: InkWell(
                            onTap: () => Get.to(() => const SupplierWorkspaceSetupScreen()),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: _orange,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Icon(
                                      isWorkshop
                                          ? Icons.location_on_rounded
                                          : Icons.camera_alt_rounded,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isWorkshop
                                              ? (_isArabic
                                                  ? 'أكمل موقع الورشة على الخريطة'
                                                  : 'Pin your workshop on the map')
                                              : (_isArabic
                                                  ? 'أضف موقع الرابش وارفع صور السيارات'
                                                  : 'Add scrapyard location & car photos'),
                                          style: GoogleFonts.cairo(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: _ink,
                                          ),
                                        ),
                                        Text(
                                          isWorkshop
                                              ? (_isArabic
                                                  ? 'ليظهر موقعك وتخصصك للسائقين'
                                                  : 'Help drivers find your workshop')
                                              : (_isArabic
                                                  ? 'اعرض السيارات المتوفرة للتشليح الآن'
                                                  : 'Showcase available salvage cars'),
                                          style: GoogleFonts.cairo(
                                            fontSize: 11,
                                            color: _muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _chevron(size: 18, color: _orange),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    Obx(() {
                      final sType = Get.find<AuthController>().currentUser.value?.supplierType ?? 'shop';
                      if (sType != 'workshop') return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Material(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  side: const BorderSide(color: Color(0xFFFFEDD5), width: 1.2),
                                ),
                                child: InkWell(
                                  onTap: () => Get.to(() => const WorkshopShareScreen()),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: _orange,
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            _isArabic ? 'مشاركة الورشة' : 'Share Workshop',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.cairo(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: _ink,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Material(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                                ),
                                child: InkWell(
                                  onTap: () => Get.to(() => const WorkshopMessagesScreen()),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF0F172A),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: const Icon(Icons.mark_email_unread_rounded, color: Colors.white, size: 18),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            _isArabic ? 'رسائل الورشة' : 'Messages',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.cairo(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: _ink,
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
                        ),
                      );
                    }),

                    // 2. Symmetrical KPI Overview
                    Obx(() {
                      final totalAvailable = requestsController.totalAvailableCount;
                      final todaysRequests = requestsController.todaysRequestsCount;
                      final activeOffers = offersController.activeOffersCount;
                      final completedThisMonth = offersController.completedThisMonthCount;

                      return Column(
                        children: [
                          _buildTodayRequestsCard(
                            totalAvailable,
                            todaysCount: todaysRequests,
                          ),
                          const SizedBox(height: 10),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _buildKpiTile(
                                    title: 'active_offers'.tr,
                                    value: '$activeOffers',
                                    caption: _isArabic ? 'قيد المتابعة' : 'In progress',
                                    icon: Icons.local_offer_outlined,
                                    color: _purple,
                                    onTap: () {
                                      if (Get.isRegistered<DashboardController>()) {
                                        Get.find<DashboardController>().changeIndex(2);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildKpiTile(
                                    title: 'completed'.tr,
                                    value: '$completedThisMonth',
                                    caption: 'this_month'.tr,
                                    icon: Icons.check_circle_outline_rounded,
                                    color: _green,
                                    onTap: () => Get.toNamed(AppRoutes.manageOffers),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),

                    const SizedBox(height: 18),

                    // 3. New Customer Requests Feed
                    _buildNewRequestsSection(requestsController),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayRequestsCard(int count, {required int todaysCount}) {
    final subtitle = count > 0
        ? (_isArabic ? 'طلبات جاهزة لتقديم عروضك الآن' : 'Requests ready for your offer')
        : (_isArabic ? 'لا توجد طلبات جديدة حالياً' : 'No new requests right now');

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      child: InkWell(
        onTap: () {
          if (Get.isRegistered<DashboardController>()) {
            Get.find<DashboardController>().changeIndex(1);
          }
        },
        splashColor: _blue.withOpacity(0.08),
        highlightColor: _blue.withOpacity(0.04),
        child: Stack(
          children: [
            const PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: SizedBox(
                height: 3,
                child: ColoredBox(color: _blue),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 15, 14, 13),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _blue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                _isArabic ? 'الطلبات المتاحة' : 'Available Requests',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  color: _ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            if (todaysCount > 0) ...[
                              const SizedBox(width: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: _green,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _isArabic ? '+$todaysCount اليوم' : '+$todaysCount today',
                                  style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: _muted,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$count',
                    style: GoogleFonts.cairo(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1E3A8A),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      shape: BoxShape.circle,
                      border: Border.all(color: _line),
                    ),
                    child: _chevron(size: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiTile({
    required String title,
    required String value,
    required String caption,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        splashColor: color.withOpacity(0.08),
        highlightColor: color.withOpacity(0.04),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: Container(height: 3, color: color),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 13, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(icon, size: 18, color: Colors.white),
                      ),
                      const Spacer(),
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          shape: BoxShape.circle,
                          border: Border.all(color: _line),
                        ),
                        child: _chevron(size: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: GoogleFonts.cairo(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: color,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: _muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      color: _ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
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

  Widget _buildNewRequestsSection(RequestsController requestsController) {
    return Obx(() {
      if (requestsController.isLoading.value &&
          requestsController.availableRequests.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: CircularProgressIndicator(color: _orange),
          ),
        );
      }

      final requests = requestsController.availableRequests;
      final displayRequests = requests.take(4).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              Text(
                'new_requests'.tr,
                style: GoogleFonts.cairo(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              if (requests.isNotEmpty) ...[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFFED7AA)),
                  ),
                  child: Text(
                    '${requests.length}',
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _orange,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              InkWell(
                onTap: () => Get.to(() => const SupplierRequestsSearchScreen()),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'see_all'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          color: _muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      _chevron(size: 16, color: _muted),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (displayRequests.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _line, width: 1.2),
              ),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                      border: Border.all(color: _line),
                    ),
                    child: const Icon(
                      Icons.inbox_outlined,
                      size: 22,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isArabic ? 'لا توجد طلبات جديدة حالياً' : 'No new requests right now',
                    style: GoogleFonts.cairo(
                      color: _ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _isArabic
                        ? 'اسحب للأسفل للتحديث فور وصول طلبات جديدة من العملاء.'
                        : 'Pull down to refresh when new customer requests arrive.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: _muted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayRequests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _buildRequestCard(displayRequests[index]),
            ),
        ],
      );
    });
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

  Widget _buildRequestCard(AccessoryRequest request) {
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
    final timeStr = _formatRelativeTime(request.createdAt);
    final hasPhoto = (request.imageUrl ?? '').trim().isNotEmpty;
    final hasOffered =
        request.targetStatus != null && request.targetStatus != 'pending';
    final urgent = _isUrgent(request);
    final catColor = _categoryColor(request.category);

    final metaParts = <String>[
      if (engine.isNotEmpty) engine,
      timeStr,
    ];

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: hasOffered ? const Color(0xFFBBF7D0) : _line,
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
        splashColor: _orange.withOpacity(0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Card Body
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo thumbnail OR intentional solid 4px category icon box
                  if (hasPhoto)
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _line, width: 1),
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

                  // Clean Typography Hierarchy: Car → Meta → Part Description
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
                                  color: _ink,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (urgent && !hasOffered)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDC2626),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _isArabic ? 'عاجل' : 'Urgent',
                                  style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                              )
                            else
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
                        // Single clean inline meta row: City · Engine · Relative time
                        Row(
                          children: [
                            if (city.isNotEmpty) ...[
                              const Icon(
                                Icons.location_on_rounded,
                                size: 12.5,
                                color: _orange,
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

            // Grounded Footer Strip (Single Clear State + Direct Action)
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
                      color: _green,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'target_status_offered'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isArabic ? 'التفاصيل' : 'Details',
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _muted,
                          ),
                        ),
                        const SizedBox(width: 2),
                        _chevron(size: 15, color: _muted),
                      ],
                    ),
                  ] else ...[
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            _isArabic ? 'عرض التفاصيل' : 'View details',
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: _muted,
                            ),
                          ),
                          const SizedBox(width: 2),
                          _chevron(size: 15, color: _muted),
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
                          backgroundColor: _orange,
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

  bool _isUrgent(AccessoryRequest request) {
    final desc = request.description.toLowerCase();
    return desc.contains('urgent') ||
        desc.contains('asap') ||
        desc.contains('emergency') ||
        desc.contains('fast') ||
        desc.contains('broken') ||
        desc.contains('عاجل') ||
        desc.contains('مستعجل');
  }
}
