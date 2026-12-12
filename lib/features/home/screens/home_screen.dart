import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../controllers/home_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/user_model.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../offers/models/offer_model.dart';
import '../../points/screens/points_history_screen.dart';
import 'workshops_directory_screen.dart';
import '../../../routes/app_routes.dart';
import '../../profile/screens/support_screen.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../offers/screens/recommended_offers_screen.dart';
import '../../../core/widgets/spurgo_top_bar.dart';
import '../../../core/widgets/promo_banner.dart';

// Customer home, laid out per the client's UX doc ("الشاشة الأولى: الرئيسية"):
// top bar → promo banner → 4 service tiles → trial/plan banner → active request → recent requests.
enum PlanBanner { none, trial, upgrade, choosePlan }

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  bool get _isArabic => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  // "Forward" chevron: points left in Arabic, right in English.
  Widget _chevron({double size = 16, Color color = _muted}) => Directionality(
        textDirection: TextDirection.ltr,
        child: Icon(
            _isArabic
                ? Icons.chevron_left_rounded
                : Icons.chevron_right_rounded,
            size: size,
            color: color),
      );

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
          await Future.wait([
            requestsController.fetchMyRequests(),
            offersController.fetchOffersForCustomerRequests(),
            Get.find<AuthController>().refreshProfile(),
            controller.loadSearchPrices(),
          ]);
        },
        color: _orange,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top bar: request a part · plans · notifications · profile
                const SpurgoTopBar(padding: EdgeInsets.zero),
                const SizedBox(height: 12),

                // 2. Reserved promo banner
                const PromoBanner(),
                const SizedBox(height: 12),

                // 3. Service tiles
                _buildServiceTiles(context),
                const SizedBox(height: 12),

                // 4. Trial / upgrade / choose-plan banner (single non-repeating banner)
                _buildPlanBanner(),

                // 5. Active request
                Obx(() {
                  if (requestsController.myRequests.isEmpty) {
                    return _buildEmptyState(dashboardController);
                  }
                  final activeRequest =
                      requestsController.myRequests.firstWhereOrNull(
                            (r) => r.status.toLowerCase() != 'completed',
                          ) ??
                          requestsController.myRequests.first;
                  return _buildActiveRequestCard(activeRequest);
                }),
                const SizedBox(height: 12),

                // 6. Recent requests (unified card shell matching Plans & Active Request)
                _buildRecentRequestsSection(
                  requestsController,
                  offersController,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceTiles(BuildContext context) {
    const blue = Color(0xFF2563EB);
    const gold = Color(0xFFD97706);
    const green = Color(0xFF10B981);
    final history = _serviceTile(
      icon: Icons.history_rounded,
      color: blue,
      title: _tr('tile_history', 'Request history', 'سجل الطلبات'),
      subtitle: _tr('tile_history_desc',
          'Follow your requests and their status', 'متابعة الطلبات وحالتها'),
      onTap: () => Get.toNamed(AppRoutes.requestHistory),
    );
    final wallet = _serviceTile(
      icon: Icons.account_balance_wallet_outlined,
      color: gold,
      title: _tr('tile_wallet', 'Wallet & points', 'المحفظة والنقاط'),
      subtitle: _tr('tile_wallet_desc', 'Points balance and plans',
          'رصيد النقاط والباقات'),
      onTap: () => Get.to(() => const PointsHistoryScreen()),
    );
    final notifications = _serviceTile(
      icon: Icons.notifications_active_outlined,
      color: _orange,
      title: _tr('tile_notifications', 'Notifications', 'الإشعارات'),
      subtitle: _tr('tile_notifications_desc', 'Alerts and important updates',
          'تنبيهات وتحديثات هامة'),
      onTap: () => Get.toNamed(AppRoutes.notifications),
    );
    final support = _serviceTile(
      icon: Icons.headset_mic_outlined,
      color: green,
      title: _tr('tile_support', 'Help & support', 'الدعم والمساعدة'),
      subtitle: _tr('tile_support_desc', 'Help center and FAQs',
          'مركز المساعدة والأسئلة'),
      onTap: () => Get.to(() => const SupportScreen()),
    );
    final workshops = _serviceTile(
      icon: Icons.handyman_rounded,
      color: _ink,
      title: _tr('tile_workshops', 'Workshops directory', 'قائمة الورش'),
      subtitle: _tr('tile_workshops_desc',
          'Find and message nearby workshops', 'تصفح ورش الصيانة وتواصل معها'),
      onTap: () => Get.to(() => const WorkshopsDirectoryScreen()),
    );
    // Equal heights per row, and large accessibility fonts can't push a tile out of shape.
    Widget row(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: a),
              const SizedBox(width: 10),
              Expanded(child: b)
            ],
          ),
        );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Column(
        children: [
          row(history, wallet),
          const SizedBox(height: 10),
          row(notifications, support),
          const SizedBox(height: 10),
          workshops,
        ],
      ),
    );
  }

  Widget _serviceTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    // The shape paints its border on top of the content, so the accent stripe stays inside the
    // rounded corners instead of covering them.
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
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Icon(icon, color: Colors.white, size: 20),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                            height: 1.3),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                            fontSize: 10.5, color: _muted, height: 1.35),
                      ),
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

  // During the trial: its status. After it expires: "trial ended → upgrade" ONLY for the first
  // 3 days (if the customer never paid); after those 3 days (or once paid searches ran out),
  // show "choose the right plan". Nothing while unused paid searches remain.
  static PlanBanner planBannerFor(UserModel? user, {DateTime? now}) {
    if (user == null || user.role != 'customer') return PlanBanner.none;
    final current = now ?? DateTime.now();
    if (user.trialEndsAt != null && !current.isAfter(user.trialEndsAt!)) {
      return PlanBanner.trial;
    }
    if (user.searchCredits > 0) return PlanBanner.none;
    if (user.paidSearches > 0) return PlanBanner.choosePlan;
    if (user.trialEndsAt != null &&
        current.difference(user.trialEndsAt!) <= const Duration(days: 3)) {
      return PlanBanner.upgrade;
    }
    return PlanBanner.choosePlan;
  }

  Widget _buildPlanBanner() {
    return Obx(() {
      final user = Get.find<AuthController>().currentUser.value;
      final banner = planBannerFor(user);
      if (banner == PlanBanner.none) {
        return const SizedBox.shrink();
      }
      if (banner == PlanBanner.trial) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildTrialStatus(user!),
        );
      }
      if (banner == PlanBanner.choosePlan) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildChoosePlanBanner(),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient:
                const LinearGradient(colors: [Color(0xFFFF8A1F), _orange]),
            borderRadius: BorderRadius.circular(6),
          ),
          child: _trialOverContent(),
        ),
      );
    });
  }

  Widget _buildChoosePlanBanner() {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.08,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: _line, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(height: 3, color: _orange),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: _choosePlanContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trialOverContent() {
    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.choosePlan),
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, color: Colors.white, size: 26),
          Container(
              width: 1,
              height: 26,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: Colors.white54),
          Expanded(
            child: Text(
              _tr('free_trial_over', 'Free trial has ended',
                  'انتهت الفترة المجانية'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(6)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.workspace_premium_rounded,
                    color: _orange, size: 16),
                const SizedBox(width: 4),
                Text(
                  _tr('upgrade_account', 'Upgrade account', 'ترقية الحساب'),
                  style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _orange),
                ),
                _chevron(size: 14, color: _orange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _choosePlanContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Clean Section Header Row (consistent with Home Screen cards)
        InkWell(
          onTap: () => Get.toNamed(AppRoutes.choosePlan),
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: _orange,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: const CustomPaint(
                    painter: _CrownLayersPainter(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _tr('choose_right_plan', 'Choose the right plan',
                        'اختر الباقة المناسبة'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: _ink,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: const Color(0xFFFFEDD5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isArabic ? 'عرض الكل' : 'View all',
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: _orange,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(width: 2),
                      _chevron(size: 14, color: _orange),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Two Symmetrical Equal-Height Plan Cards (zero dead whitespace)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _planChip(
                  planId: 'search_normal',
                  icon: Icons.search_rounded,
                  label: _tr('search_normal_short', 'Normal search', 'بحث عادي'),
                  subtitle: _isArabic ? 'بحث مباشر للمتاجر' : 'Direct store search',
                  accent: _orange,
                  surface: const Color(0xFFFFFAF5),
                  borderColor: const Color(0xFFFED7AA),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _planChip(
                  planId: 'search_smart',
                  icon: Icons.auto_fix_high_rounded,
                  label: _tr('search_smart_short', 'Smart search', 'بحث ذكي'),
                  subtitle: _isArabic ? 'أولوية ومطابقة أسرع' : 'Priority smart match',
                  accent: const Color(0xFF2563EB),
                  surface: const Color(0xFFF5F9FF),
                  borderColor: const Color(0xFFBFDBFE),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _planChip({
    required String planId,
    required IconData icon,
    required String label,
    required String subtitle,
    required Color accent,
    required Color surface,
    required Color borderColor,
  }) {
    return Material(
      color: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
        side: BorderSide(color: borderColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Get.toNamed(AppRoutes.choosePlan, arguments: {'planId': planId}),
        borderRadius: BorderRadius.circular(5),
        splashColor: accent.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Start Side: Solid colored icon + Plan title & subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(icon, color: Colors.white, size: 16),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: _ink,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 9.8,
                            fontWeight: FontWeight.w600,
                            color: _muted,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // End Side: Full-Height Sleek Black Price Card (Big White Number + Warm Orange Currency)
              Obx(() {
                final price = controller.searchPrices[planId];
                final currency = _tr('lyd_short', 'LYD', 'د.ل');
                final amount = price == null
                    ? '…'
                    : '${price % 1 == 0 ? price.toInt() : price}';
                return Container(
                  width: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          amount,
                          style: GoogleFonts.cairo(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.05,
                          ),
                        ),
                      ),
                      if (price != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          currency,
                          maxLines: 1,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _orange,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // Trial still running: active until HH:MM, or waiting for shop hours.
  Widget _buildTrialStatus(UserModel user) {
    final String text;
    final Color color;
    if (user.trialActiveNow) {
      text = 'trial_active_until'
          .trParams({'time': DateFormat('hh:mm a').format(user.trialEndsAt!)});
      color = const Color(0xFF059669);
    } else {
      text = 'trial_waiting_hours'.trParams(
          {'open': '${user.shopOpenHour}', 'close': '${user.shopCloseHour}'});
      color = const Color(0xFFD97706);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.card_giftcard_rounded, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
                child: Text(text,
                    style: GoogleFonts.cairo(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5))),
          ],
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
                    child: const Icon(Icons.build_circle_rounded,
                        size: 36, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _tr('no_active_requests_header', 'No Active Requests',
                        'لا توجد طلبات نشطة'),
                    style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _tr(
                        'need_spare_part_desc',
                        'Need a spare part? Start a request and get offers from local suppliers.',
                        'هل تحتاج إلى قطعة غيار؟ ابدأ طلباً واحصل على عروض من الموردين المحليين.'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                        color: const Color(0xFF64748B),
                        fontSize: 12.5,
                        height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  Builder(builder: (context) {
                    return SizedBox(
                      height: 42,
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            Get.toNamed(AppRoutes.createRequestStep1),
                        icon: const Icon(Icons.add_rounded,
                            size: 16, color: Colors.white),
                        label: Text(
                          _tr('start_request', 'Start Request', 'ابدأ الطلب'),
                          style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A00),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6)),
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

  Widget _buildActiveRequestCard(AccessoryRequest request) {
    final offersController = Get.find<OffersController>();
    final requestOffers = offersController.offersOnMyRequests
        .where((o) => o.requestId == request.id)
        .toList();
    final offersCount = requestOffers.length;
    final hasOffers = offersCount > 0;

    final Color tone = hasOffers ? const Color(0xFF16A34A) : const Color(0xFF2563EB);
    final Color softBg = hasOffers ? const Color(0xFFF0FDF4) : const Color(0xFFEFF6FF);
    final Color softBorder = hasOffers ? const Color(0xFFBBF7D0) : const Color(0xFFBFDBFE);
    final Color badgeBg = hasOffers ? const Color(0xFFDCFCE7) : const Color(0xFFDBEAFE);
    final Color badgeText = hasOffers ? const Color(0xFF15803D) : const Color(0xFF1D4ED8);

    final shortId = request.id.length > 5
        ? request.id.substring(0, 5).toUpperCase()
        : request.id.toUpperCase();
    final partTitle = request.description.trim().isNotEmpty
        ? request.description.trim()
        : request.category.tr;
    final vehicleLabel = [
      request.vehicleBrand.trim(),
      request.vehicleModel.trim(),
      if (request.vehicleYear.trim().isNotEmpty) '(${request.vehicleYear.trim()})',
    ].where((s) => s.isNotEmpty).join(' ');

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      child: InkWell(
        onTap: () {
          if (hasOffers) {
            Get.to(() => RecommendedOffersScreen(requestId: request.id));
          } else {
            Get.toNamed(AppRoutes.requestDetails, arguments: request);
          }
        },
        splashColor: tone.withOpacity(0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Matching 3px top accent bar
            Container(height: 3, color: tone),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row: Solid icon tile + Title + Order ref + Matching status pill
                  Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: tone,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Icon(
                          hasOffers
                              ? Icons.local_offer_rounded
                              : Icons.radar_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _tr('active_request', 'Active Request', 'طلب نشط'),
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: _ink,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: _line),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '#SPG-$shortId',
                            style: GoogleFonts.cairo(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: _muted,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: softBorder),
                        ),
                        child: Text(
                          hasOffers
                              ? (_isArabic ? '$offersCount عروض' : '$offersCount offers')
                              : _tr('pending', 'Pending', 'قيد الانتظار'),
                          style: GoogleFonts.cairo(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: badgeText,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Request Context Summary: Part + Vehicle
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          partTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                            height: 1.25,
                          ),
                        ),
                      ),
                      if (vehicleLabel.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.directions_car_outlined,
                              size: 13,
                              color: _muted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              vehicleLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _muted,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Interactive Status Footer Strip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: softBg,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: softBorder, width: 1),
                    ),
                    child: Row(
                      children: [
                        if (hasOffers) ...[
                          _buildAvatarStack(requestOffers),
                          const SizedBox(width: 9),
                        ],
                        Expanded(
                          child: Text(
                            !hasOffers
                                ? _tr(
                                    'checking_for_matches',
                                    'Checking for matches...',
                                    'جاري التحقق من وجود تطابقات...')
                                : (offersCount == 1
                                    ? 'offer_received'.tr
                                    : 'offers_received'
                                        .trParams({'count': '$offersCount'})),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              color: badgeText,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: softBorder),
                          ),
                          child: _chevron(size: 14, color: badgeText),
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
    );
  }

  Widget _buildAvatarStack(List<Offer> requestOffers) {
    final suppliers = requestOffers
        .map((o) => o.supplier)
        .where((s) => s != null)
        .toSet()
        .toList();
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
                    style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentRequestsSection(
    RequestsController requestsController,
    OffersController offersController,
  ) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: _line, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Matching 3px top accent bar
            Container(height: 3, color: _orange),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionHeader(
                    _tr('my_recent_requests', 'My Recent Requests',
                        'طلباتي الأخيرة'),
                    onSeeAll: () => Get.toNamed(AppRoutes.requestHistory),
                  ),
                  const SizedBox(height: 10),
                  Obx(() {
                    if (requestsController.isLoading.value ||
                        offersController.isLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: LoadingWidget(),
                      );
                    }
                    if (requestsController.recentRequests.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: _line, width: 1),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.history_toggle_off_rounded,
                                size: 26, color: Color(0xFF94A3B8)),
                            const SizedBox(height: 6),
                            Text(
                              _tr('no_requests_found', 'No requests found',
                                  'لم يتم العثور على طلبات'),
                              style: GoogleFonts.cairo(
                                color: _muted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    final items = requestsController.recentRequests;
                    return Column(
                      children: [
                        for (int i = 0; i < items.length; i++) ...[
                          _buildRecentRequestItem(items[i]),
                          if (i < items.length - 1) const SizedBox(height: 8),
                        ],
                      ],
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

  Widget _buildSectionHeader(String title, {required VoidCallback onSeeAll}) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: _orange,
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Icon(
            Icons.history_rounded,
            size: 15,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: _ink,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: const Color(0xFFFFF7ED),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3),
            side: const BorderSide(color: Color(0xFFFFEDD5)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onSeeAll,
            splashColor: _orange.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _tr('view_all', 'View All', 'عرض الكل'),
                    style: GoogleFonts.cairo(
                      color: _orange,
                      fontWeight: FontWeight.w800,
                      fontSize: 10.5,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(width: 2),
                  _chevron(size: 14, color: _orange),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentRequestItem(AccessoryRequest request) {
    final offersCount = Get.find<OffersController>()
        .offersOnMyRequests
        .where((o) => o.requestId == request.id)
        .length;
    final hasOffers = offersCount > 0;
    final ref =
        (request.id.length >= 5 ? request.id.substring(0, 5) : request.id)
            .toUpperCase();
    final partTitle = request.description.trim().isNotEmpty
        ? request.description.trim()
        : request.category.tr;
    final vehicle = [
      '${request.vehicleBrand} ${request.vehicleModel}'.trim(),
      if (request.vehicleYear.trim().isNotEmpty) '(${request.vehicleYear.trim()})',
    ].where((s) => s.isNotEmpty).join(' ');

    final statusSpec = _recentStatusSpec(request.status, offersCount);

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
        side: const BorderSide(color: _line, width: 1),
      ),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
        splashColor: statusSpec.accent.withOpacity(0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Content Zone: Thumbnail + Ref + Part + Vehicle + Chevron
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: _line, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: (request.imageUrl ?? '').trim().isNotEmpty
                        ? SafeNetworkImage(
                            url: request.imageUrl,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            borderRadius: BorderRadius.circular(4),
                            fallbackIcon: Icons.directions_car_filled_rounded,
                          )
                        : const Icon(
                            Icons.directions_car_filled_rounded,
                            color: Color(0xFF64748B),
                            size: 24,
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: _line),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '#SPG-$ref',
                              style: GoogleFonts.cairo(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: _muted,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          partTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                            height: 1.25,
                          ),
                        ),
                        if (vehicle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.directions_car_outlined,
                                size: 12.5,
                                color: _muted,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  vehicle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: _muted,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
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

            // Structured Footer Strip: Soft Status Pill + Offers Counter Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                border: Border(top: BorderSide(color: _line, width: 1)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: statusSpec.bg,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: statusSpec.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusSpec.icon,
                            size: 12, color: statusSpec.text),
                        const SizedBox(width: 4),
                        Text(
                          statusSpec.label,
                          style: GoogleFonts.cairo(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: statusSpec.text,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color:
                          hasOffers ? const Color(0xFFFFF7ED) : Colors.white,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: hasOffers ? const Color(0xFFFED7AA) : _line,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasOffers
                              ? Icons.layers_rounded
                              : Icons.layers_outlined,
                          size: 12,
                          color:
                              hasOffers ? const Color(0xFFC2410C) : _muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'offers_so_far'.trParams({'n': '$offersCount'}),
                          style: GoogleFonts.cairo(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color:
                                hasOffers ? const Color(0xFFC2410C) : _muted,
                            height: 1.2,
                          ),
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
    );
  }

  ({
    Color accent,
    Color bg,
    Color border,
    Color text,
    IconData icon,
    String label,
  }) _recentStatusSpec(String status, int offersCount) {
    final stat = status.toLowerCase();
    if (stat == 'completed') {
      return (
        accent: const Color(0xFF16A34A),
        bg: const Color(0xFFDCFCE7),
        border: const Color(0xFFBBF7D0),
        text: const Color(0xFF15803D),
        icon: Icons.check_circle_rounded,
        label: _tr('completed', 'Completed', 'مكتمل'),
      );
    }
    if (stat == 'matched' || stat == 'accepted') {
      return (
        accent: const Color(0xFF2563EB),
        bg: const Color(0xFFDBEAFE),
        border: const Color(0xFFBFDBFE),
        text: const Color(0xFF1D4ED8),
        icon: Icons.verified_rounded,
        label: _tr('shipped', 'Matched', 'تمت المطابقة'),
      );
    }
    if (offersCount > 0) {
      return (
        accent: const Color(0xFF16A34A),
        bg: const Color(0xFFDCFCE7),
        border: const Color(0xFFBBF7D0),
        text: const Color(0xFF15803D),
        icon: Icons.local_offer_rounded,
        label: _isArabic ? 'عروض متاحة' : 'Offers available',
      );
    }
    return (
      accent: const Color(0xFF2563EB),
      bg: const Color(0xFFDBEAFE),
      border: const Color(0xFFBFDBFE),
      text: const Color(0xFF1D4ED8),
      icon: Icons.hourglass_top_rounded,
      label: _tr('awaiting_supplier', 'Awaiting supplier', 'بانتظار المورد'),
    );
  }
}

class _CrownLayersPainter extends CustomPainter {
  const _CrownLayersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final whiteStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Top rounded diamond layer
    final topLayer = Path()
      ..moveTo(w * 0.50, h * 0.05)
      ..lineTo(w * 0.92, h * 0.28)
      ..lineTo(w * 0.50, h * 0.51)
      ..lineTo(w * 0.08, h * 0.28)
      ..close();

    canvas.drawPath(topLayer, whiteFill);
    canvas.drawPath(
      topLayer,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06
        ..strokeJoin = StrokeJoin.round,
    );

    // Crown cutout in the center of the top diamond
    final crown = Path()
      ..moveTo(w * 0.34, h * 0.36)
      ..lineTo(w * 0.31, h * 0.21)
      ..lineTo(w * 0.42, h * 0.27)
      ..lineTo(w * 0.50, h * 0.18)
      ..lineTo(w * 0.58, h * 0.27)
      ..lineTo(w * 0.69, h * 0.21)
      ..lineTo(w * 0.66, h * 0.36)
      ..close();
    canvas.drawPath(
      crown,
      Paint()
        ..color = const Color(0xFFFF7A00)
        ..style = PaintingStyle.fill,
    );

    // Middle chevron layer
    final midLayer = Path()
      ..moveTo(w * 0.10, h * 0.50)
      ..lineTo(w * 0.50, h * 0.72)
      ..lineTo(w * 0.90, h * 0.50);
    canvas.drawPath(midLayer, whiteStroke);

    // Bottom chevron layer
    final bottomLayer = Path()
      ..moveTo(w * 0.10, h * 0.71)
      ..lineTo(w * 0.50, h * 0.93)
      ..lineTo(w * 0.90, h * 0.71);
    canvas.drawPath(bottomLayer, whiteStroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
