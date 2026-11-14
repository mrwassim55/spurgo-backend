import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../controllers/home_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../offers/models/offer_model.dart';
import '../../offers/screens/customer_offers_search_screen.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../offers/screens/recommended_offers_screen.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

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
    final requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : Get.put(RequestsController());
    final dashboardController = Get.isRegistered<DashboardController>()
        ? Get.find<DashboardController>()
        : Get.put(DashboardController());
    final offersController = Get.isRegistered<OffersController>()
        ? Get.find<OffersController>()
        : Get.put(OffersController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: () async {
          await requestsController.fetchMyRequests();
          await offersController.fetchOffersForCustomerRequests();
        },
        color: const Color(0xFFFF7A00),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header (Location, Notifications, Profile Avatar)
                _buildHeader(context),
                const SizedBox(height: 16),

                // 2. Search Bar
                _buildSearchBar(),
                const SizedBox(height: 12),

                // Free trial status (client doc §1)
                _buildTrialBanner(),

                // Upgrade / Plans Promo Banner
                _buildUpgradeBanner(),
                const SizedBox(height: 14),

                // 3. Quick Category Shortcuts Bar (4 Columns)
                _buildQuickCategoriesBar(),
                const SizedBox(height: 14),

                // Spurgo Marketplace Spotlight Banner
                _buildMarketplaceBanner(),
                const SizedBox(height: 18),

                // 4. Active Request / Hero Empty State
                Obx(() {
                  if (requestsController.myRequests.isEmpty) {
                    return _buildEmptyState(dashboardController);
                  }
                  final activeRequest = requestsController.myRequests.firstWhereOrNull(
                    (r) => r.status.toLowerCase() != 'completed'
                  ) ?? requestsController.myRequests.first;
                  return _buildActiveRequestCard(activeRequest);
                }),

                const SizedBox(height: 22),

                // 5. Recent Requests Section Header
                _buildSectionHeader(
                  _tr('my_recent_requests', 'My Recent Requests', 'طلباتي الأخيرة'),
                  onSeeAll: () => Get.toNamed(AppRoutes.requestHistory),
                ),
                const SizedBox(height: 12),

                // Recent Requests List
                Obx(() {
                  if (requestsController.isLoading.value || offersController.isLoading.value) {
                    return const LoadingWidget();
                  }

                  if (requestsController.recentRequests.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.history_toggle_off_rounded, size: 28, color: Color(0xFF94A3B8)),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _tr('no_requests_found', 'No requests found', 'لم يتم العثور على طلبات'),
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF64748B),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: requestsController.recentRequests.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final request = requestsController.recentRequests[index];
                      return _buildRecentRequestItem(request);
                    },
                  );
                }),

                const SizedBox(height: 18),

                // 6. Pro-Tip Banner Card
                _buildProTipBannerCard(),

                const SizedBox(height: 24),

                // Branding Footer
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.directions_car_filled_rounded,
                          size: 22,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Spurgo Elite v1.0',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF94A3B8),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickCategoriesBar() {
    return Row(
      children: [
        Expanded(
          child: _buildCategoryChip(
            icon: Icons.settings_input_component_rounded,
            color: const Color(0xFFFF7A00),
            bgColor: const Color(0xFFFFF7ED),
            label: _tr('engine_parts', 'Engine', 'قطع المحرك'),
            onTap: () => Get.to(() => const CustomerOffersSearchScreen()),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildCategoryChip(
            icon: Icons.disc_full_rounded,
            color: const Color(0xFFEF4444),
            bgColor: const Color(0xFFFEF2F2),
            label: _tr('brake_parts', 'Brakes', 'المكابح'),
            onTap: () => Get.to(() => const CustomerOffersSearchScreen()),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildCategoryChip(
            icon: Icons.car_repair_rounded,
            color: const Color(0xFF3B82F6),
            bgColor: const Color(0xFFEFF6FF),
            label: _tr('body_parts', 'Body', 'الهيكل'),
            onTap: () => Get.to(() => const CustomerOffersSearchScreen()),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildCategoryChip(
            icon: Icons.electrical_services_rounded,
            color: const Color(0xFF8B5CF6),
            bgColor: const Color(0xFFF3E8FF),
            label: _tr('electrical_parts', 'Electrical', 'الكهرباء'),
            onTap: () => Get.to(() => const CustomerOffersSearchScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        splashColor: color.withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(DashboardController dashboardController) {
    return Container(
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
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFDBEAFE)),
                    ),
                    child: const Icon(Icons.build_circle_rounded, size: 36, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _tr('no_active_requests_header', 'No Active Requests', 'لا توجد طلبات نشطة'),
                    style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _tr('need_spare_part_desc', 'Need a spare part? Start a request and get offers from local suppliers.', 'هل تحتاج إلى قطعة غيار؟ ابدأ طلباً واحصل على عروض من الموردين المحليين.'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12.5, height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  Builder(builder: (context) {
                    return SizedBox(
                      height: 42,
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
                        icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                        label: Text(
                          _tr('start_request', 'Start Request', 'ابدأ الطلب'),
                          style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A00),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return const SpurgoTopBar(
      padding: EdgeInsets.zero,
    );
  }

  // Active (shop hours) / waiting for shop hours / ended → points to the paid searches.
  Widget _buildTrialBanner() {
    return Obx(() {
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null || user.role != 'customer' || user.trialEndsAt == null) return const SizedBox.shrink();
      final ended = user.trialExpired;
      final String text;
      final Color color;
      if (ended) {
        text = 'trial_ended'.tr;
        color = const Color(0xFF64748B);
      } else if (user.trialActiveNow) {
        text = 'trial_active_until'.trParams({'time': DateFormat('hh:mm a').format(user.trialEndsAt!)});
        color = const Color(0xFF059669);
      } else {
        text = 'trial_waiting_hours'.trParams({'open': '${user.shopOpenHour}', 'close': '${user.shopCloseHour}'});
        color = const Color(0xFFD97706);
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: ended ? () => Get.toNamed(AppRoutes.choosePlan) : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(ended ? Icons.timer_off_outlined : Icons.card_giftcard_rounded, color: color, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(text, style: GoogleFonts.cairo(color: color, fontWeight: FontWeight.bold, fontSize: 12.5))),
                if (ended) Icon(Icons.chevron_right_rounded, color: color),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildUpgradeBanner() {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.choosePlan),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFAF5FF), Color(0xFFEFF6FF)],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDDD6FE), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _tr('upgrade_plans_title', 'Upgrade & Get More Points', 'ترقية الحساب وباقات النقاط'),
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    _tr('upgrade_plans_subtitle', 'View all subscription plans and pricing', 'تصفح خطط الاشتراك والأسعار المتاحة'),
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _tr('upgrade_btn_label', 'Upgrade', 'ترقية'),
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketplaceBanner() {
    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF334155), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Get.toNamed(AppRoutes.marketplace),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              isArabic ? 'سوق سبورجو للقطع' : 'Spurgo Marketplace',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isArabic ? 'جديد' : 'NEW',
                                style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isArabic
                              ? 'قطع غيار متوفرة بالمخزن وجاهزة للبيع والتسليم فوراً'
                              : 'In-stock spare parts ready for immediate delivery',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFF94A3B8),
                            fontSize: 10.5,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7A00),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isArabic ? 'تصفح' : 'Browse',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 10),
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

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () => Get.to(() => const CustomerOffersSearchScreen()),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: Color(0xFF3B82F6), size: 19),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _tr('search_spare_parts_placeholder', 'Search spare parts or services...', 'البحث عن قطع غيار أو خدمات...'),
                style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveRequestCard(AccessoryRequest request) {
    final offersController = Get.find<OffersController>();
    final requestOffers = offersController.customerOffers
        .where((o) => o.requestId == request.id)
        .toList();
    final offersCount = requestOffers.length;

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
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
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _tr('active_request', 'Active Request', 'طلب نشط'),
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        _buildStatusBadge(request.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${request.vehicleBrand} ${request.vehicleModel} ${_tr(request.category, request.category, request.category)}',
                      style: GoogleFonts.cairo(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF334155),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        if (offersCount > 0) {
                          Get.to(() => RecommendedOffersScreen(requestId: request.id));
                        } else {
                          Get.toNamed(AppRoutes.requestDetails, arguments: request);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: offersCount > 0 ? const Color(0xFFF0FDF4) : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: offersCount > 0 ? const Color(0xFFBBF7D0) : const Color(0xFFDBEAFE),
                          ),
                        ),
                        child: Row(
                          children: [
                            if (offersCount > 0) ...[
                              _buildAvatarStack(requestOffers),
                              const SizedBox(width: 10),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2563EB),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.person_search_rounded, size: 14, color: Colors.white),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Text(
                                offersCount == 0
                                    ? _tr('checking_for_matches', 'Checking for matches...', 'جاري البحث عن عروض...')
                                    : (offersCount == 1
                                        ? _tr('offer_received', '1 Offer Received', 'تم استلام عرض 1')
                                        : _tr('offers_received', '$offersCount Offers Received', 'تم استلام $offersCount عروض')),
                                style: GoogleFonts.cairo(
                                  color: offersCount > 0 ? const Color(0xFF15803D) : const Color(0xFF2563EB),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Icon(
                                Icons.chevron_left_rounded,
                                size: 16,
                                color: offersCount > 0 ? const Color(0xFF16A34A) : const Color(0xFF2563EB),
                              ),
                            ),
                          ],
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
    );
  }

  Widget _buildAvatarStack(List<Offer> requestOffers) {
    final suppliers = requestOffers.map((o) => o.supplier).where((s) => s != null).toSet().toList();
    final count = suppliers.length;
    final visibleCount = count > 2 ? 2 : count;

    return SizedBox(
      width: visibleCount * 18.0 + (count > visibleCount ? 22.0 : 8.0),
      height: 26,
      child: Stack(
        children: [
          for (int i = 0; i < visibleCount; i++)
            Positioned(
              left: i * 16.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: SafeNetworkAvatar(
                  url: suppliers[i]!.avatar,
                  radius: 11,
                  fallbackIcon: Icons.person_rounded,
                  iconColor: Colors.white,
                ),
              ),
            ),
          if (count > visibleCount)
            Positioned(
              left: visibleCount * 16.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: CircleAvatar(
                  radius: 11,
                  backgroundColor: const Color(0xFFFF7A00),
                  child: Text(
                    '+${count - visibleCount}',
                    style: GoogleFonts.cairo(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {required VoidCallback onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 3.5,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
            ),
          ],
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            _tr('view_all', 'View All', 'عرض الكل'),
            style: GoogleFonts.cairo(color: const Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 12.5),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentRequestItem(AccessoryRequest request) {
    final offersController = Get.find<OffersController>();
    final requestOffers = offersController.customerOffers
        .where((o) => o.requestId == request.id)
        .toList();

    double? lowestOfferPrice;
    if (requestOffers.isNotEmpty) {
      lowestOfferPrice = requestOffers.map((o) => o.price).reduce((a, b) => a < b ? a : b);
    }

    final displayId = request.id.length >= 5 ? request.id.substring(0, 5).toUpperCase() : request.id.toUpperCase();

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
      child: Container(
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
                height: 3,
                child: Container(color: const Color(0xFF3B82F6)),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2A2D32), Color(0xFF1E2022)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: () {
                          if (request.imageUrl != null && request.imageUrl!.trim().isNotEmpty) {
                            return SafeNetworkImage(
                              url: request.imageUrl,
                              width: 54,
                              height: 54,
                              fit: BoxFit.cover,
                              borderRadius: BorderRadius.circular(6),
                              fallbackIcon: Icons.build_circle_outlined,
                            );
                          }
                          final cat = request.category.toLowerCase();
                          final desc = request.description.toLowerCase();
                          if (cat.contains('brake') || desc.contains('brake')) {
                            return Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Image.asset('lib/assets/brake_pads.png', fit: BoxFit.contain),
                            );
                          } else if (cat.contains('filter') || desc.contains('filter') || cat.contains('oil') || desc.contains('oil')) {
                            return Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Image.asset('lib/assets/oil_filter.png', fit: BoxFit.contain),
                            );
                          } else if (cat.contains('light') || desc.contains('light') || cat.contains('headlight') || desc.contains('headlight') || cat.contains('led') || desc.contains('led')) {
                            return Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Image.asset('lib/assets/headlight.png', fit: BoxFit.contain),
                            );
                          } else {
                            return Icon(
                              _getCategoryIcon(request.category),
                              color: Colors.white70,
                              size: 24,
                            );
                          }
                        }(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  request.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildStatusBadge(request.status),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Order #SP-$displayId • ${DateFormat('MMM dd').format(request.createdAt)}',
                            style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                lowestOfferPrice != null
                                    ? '\$${lowestOfferPrice.toStringAsFixed(2)}'
                                    : _tr('awaiting_offers', 'Awaiting offers', 'في انتظار العروض'),
                                style: GoogleFonts.cairo(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: lowestOfferPrice != null ? const Color(0xFF16A34A) : const Color(0xFF2563EB),
                                ),
                              ),
                              Row(
                                children: [
                                  _buildActionPill(request),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: const Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Icon(Icons.chevron_left_rounded, size: 13, color: Color(0xFF64748B)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProTipBannerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFCD34D)),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFD97706),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('pro_tip', 'Pro Tip', 'نصيحة محترفة'),
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _tr(
                    'pro_tip_desc_home',
                    'Checking incoming offers and responding quickly increases your chance of getting the best price by 40%!',
                    'متابعة العروض الواردة والرد السريع يزيد من فرصة الحصول على أفضل سعر بنسبة 40%!',
                  ),
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: const Color(0xFF78350F),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('engine')) return Icons.settings_input_component_rounded;
    if (cat.contains('body')) return Icons.car_repair_rounded;
    if (cat.contains('brake')) return Icons.disc_full_rounded;
    if (cat.contains('suspension')) return Icons.swap_vert_rounded;
    if (cat.contains('electrical')) return Icons.electrical_services_rounded;
    return Icons.build_circle_outlined;
  }

  Widget _buildActionPill(AccessoryRequest request) {
    final stat = request.status.toLowerCase();
    String label = 'details';
    Color bgColor = const Color(0xFFF1F5F9);
    Color textColor = const Color(0xFF475569);
    VoidCallback? onTap;

    if (stat == 'completed') {
      label = 'reorder';
      bgColor = const Color(0xFFF1F5F9);
      textColor = const Color(0xFF475569);
      onTap = () => Get.toNamed(AppRoutes.createRequestStep1, arguments: request);
    } else if (stat == 'matched' || stat == 'accepted') {
      label = 'track';
      bgColor = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF2563EB);
      onTap = () => Get.toNamed(AppRoutes.requestDetails, arguments: request);
    } else {
      label = 'details';
      bgColor = const Color(0xFFF1F5F9);
      textColor = const Color(0xFF475569);
      onTap = () => Get.toNamed(AppRoutes.requestDetails, arguments: request);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          _tr(label, label, label == 'track' ? 'تتبع' : (label == 'reorder' ? 'إعادة طلب' : 'التفاصيل')),
          style: GoogleFonts.cairo(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final stat = status.toLowerCase();
    Color bgColor = const Color(0xFFF5F3FF);
    Color textColor = const Color(0xFF7C3AED);
    Color borderColor = const Color(0xFFDDD6FE);
    String label = 'pending';

    if (stat == 'completed') {
      bgColor = const Color(0xFFECFDF5);
      borderColor = const Color(0xFFA7F3D0);
      textColor = const Color(0xFF059669);
      label = 'completed';
    } else if (stat == 'matched' || stat == 'accepted') {
      bgColor = const Color(0xFFEFF6FF);
      borderColor = const Color(0xFFDBEAFE);
      textColor = const Color(0xFF2563EB);
      label = 'shipped';
    } else {
      bgColor = const Color(0xFFF5F3FF);
      borderColor = const Color(0xFFDDD6FE);
      textColor = const Color(0xFF7C3AED);
      label = 'pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        _tr(label, label.toUpperCase(), label == 'completed' ? 'مكتمل' : (label == 'shipped' ? 'تم الشحن' : 'قيد الانتظار')),
        style: GoogleFonts.cairo(
          color: textColor,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
