import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/choose_plan_controller.dart';
import '../widgets/supplier_plans_view.dart';

class ChoosePlanScreen extends StatelessWidget {
  const ChoosePlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ChoosePlanController>()
        ? Get.find<ChoosePlanController>()
        : Get.put(ChoosePlanController());

    final isArabic = Get.locale?.languageCode == 'ar';
    final isSupplier = Get.isRegistered<AuthController>() &&
        Get.find<AuthController>().currentUser.value?.role == 'supplier';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            statusBarBrightness: Brightness.light,
            statusBarIconBrightness: Brightness.dark,
          ),
          backgroundColor: const Color(0xFFF8FAFC),
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 54,
          leadingWidth: 64,
          centerTitle: false,
          titleSpacing: Navigator.canPop(context) ? 0 : 16,
          // One clean header row: brand on the start side, skip on the end side.
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset('lib/assets/spurgo_mark_tile.png', width: 34, height: 34, fit: BoxFit.cover),
              ),
              const SizedBox(width: 9),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(isArabic ? 'سبورجو' : 'Spurgo',
                        style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A), height: 1.15)),
                    Text(
                      isSupplier
                          ? (isArabic ? 'باقات اشتراك الموردين' : 'Supplier subscription plans')
                          : (isArabic ? 'خطط البحث وشحن المحفظة' : 'Search & points plans'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF64748B), height: 1.2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          leading: Navigator.canPop(context)
              ? Center(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 16),
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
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
                              isArabic ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                              size: 20,
                              color: const Color(0xFF334155),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Material(
                  color: Colors.white, // quiet: skipping is the secondary action here
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: BorderSide(
                      color: const Color(0xFFE2E8F0),
                      width: 1.2,
                    ),
                  ),
                  child: InkWell(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        controller.skip();
                      }
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      child: Text(
                        'skip'.tr,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: isSupplier
                ? const SupplierPlansView()
                : Obx(() {
          if (controller.isLoading.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFFFF7A00)),
                  const SizedBox(height: 16),
                  Text(
                    isArabic ? 'جاري تحميل باقات وخدمات سبورجو...' : 'Loading Spurgo services & plans...',
                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 14),
                  ),
                ],
              ),
            );
          }

          if (controller.errorMessage.value != null && controller.plans.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off_rounded, color: Colors.grey.shade400, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      'failed_to_load_plans'.tr,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: controller.fetchPlans,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text('retry'.tr, style: GoogleFonts.cairo()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Currently selected plan map
          final selectedPlan = controller.plans.firstWhere(
            (p) => (p['planId'] ?? '').toString() == controller.selectedPlanId.value,
            orElse: () => controller.plans.isNotEmpty ? controller.plans[0] : {},
          );

          final List<String> selectedFeatures = controller.getPlanFeatures(selectedPlan, isArabic);

          final visiblePlans = controller.currentCategoryPlans;
          final double currentPrice = (selectedPlan['price'] is num) ? (selectedPlan['price'] as num).toDouble() : 10.0;
          final String priceFormatted = (currentPrice % 1 == 0) ? currentPrice.toInt().toString() : currentPrice.toStringAsFixed(1);
          final String currencySymbol = isArabic ? 'د.ل' : 'LYD';

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16.0, 6.0, 16.0, 20.0),
                  child: Column(
                    children: [
                      // Page Title & Subtitle Header
                      Text(
                        'choose_your_plan'.tr,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          isArabic
                              ? 'اختر بين خدمات البحث المباشر في شبكة المتاجر أو باقات شحن المحفظة بالنقاط لإظهار بيانات التواصل.'
                              : 'choose_plan_desc'.tr,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: const Color(0xFF64748B),
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Category Selector Toggle (Search Services vs Points Packages)
                      _buildCategoryToggle(controller, isArabic),
                      const SizedBox(height: 14),

                      // Compact Selectable Plan Cards List
                      Column(
                        children: visiblePlans.map((plan) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: _buildStablePlanCard(
                              controller: controller,
                              plan: plan,
                              isArabic: isArabic,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 4),

                      // Difference between Normal & Smart Search (Requirement #2 Mandatory Clarification)
                      if (controller.selectedCategory.value == 'search') ...[
                        _buildSearchComparisonBox(controller, isArabic),
                        const SizedBox(height: 12),
                        _buildUnavailablePartBanner(controller, isArabic),
                        const SizedBox(height: 12),
                      ] else ...[
                        _buildPointsPolicyCard(isArabic),
                        const SizedBox(height: 12),
                      ],

                      // Selected Plan Feature Details Box
                      if (selectedFeatures.isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Icon(
                                      Icons.verified_rounded,
                                      color: Color(0xFF10B981),
                                      size: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'included_features'.tr,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7ED),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: const Color(0xFFFFEDD5)),
                                    ),
                                    child: Text(
                                      isArabic
                                          ? (selectedPlan['nameAr'] ?? selectedPlan['nameEn'] ?? '').toString()
                                          : (selectedPlan['nameEn'] ?? selectedPlan['nameAr'] ?? '').toString(),
                                      style: GoogleFonts.cairo(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFFFF7A00),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Clean structured feature rows
                              Column(
                                children: selectedFeatures.map((feat) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 18,
                                          height: 18,
                                          margin: const EdgeInsets.only(top: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFECFDF5),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: const Color(0xFFA7F3D0)),
                                          ),
                                          child: const Center(
                                            child: Icon(
                                              Icons.check,
                                              size: 11,
                                              color: Color(0xFF059669),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                            feat,
                                            style: GoogleFonts.cairo(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF334155),
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),

                              const SizedBox(height: 2),
                              const Divider(height: 16, thickness: 1, color: Color(0xFFF1F5F9)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.shield_outlined, size: 13, color: Color(0xFF94A3B8)),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      isArabic
                                          ? 'حماية بيانات المتاجر • تظهر بيانات المتجر المختار للتواصل فور استيفاء الدفع أو النقاط'
                                          : 'Store contact details unlock instantly after payment or point redemption',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.cairo(
                                        fontSize: 10,
                                        color: const Color(0xFF94A3B8),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Fixed Sticky Bottom Action Bar
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0D0F172A),
                      blurRadius: 12,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF7A00), Color(0xFFFF9500)],
                              ),
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF7A00).withOpacity(0.26),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () => controller.openCheckout(context, selectedPlan),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.bolt_rounded, color: Colors.white, size: 19),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      isArabic
                                          ? 'تأكيد ومتابعة الدفع ($priceFormatted $currencySymbol)'
                                          : 'Proceed to Payment ($priceFormatted $currencySymbol)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.lock_outline_rounded, size: 11, color: Color(0xFF94A3B8)),
                            const SizedBox(width: 4),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  isArabic
                                      ? 'دفع آمن 100% بالدينار الليبي عبر إدفع لي (Edfaly)، سداد، وتداول'
                                      : '100% Secure Payment in LYD via Edfaly, Sadad, & Tadawul',
                                  maxLines: 1,
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: const Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w600,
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
              ),
            ],
          );
        }),
      ),
    ),
  ),
);
}

  // Category Selector Toggle (Search Services vs Points Top-Up Packages)
  Widget _buildCategoryToggle(ChoosePlanController controller, bool isArabic) {
    final isSearch = controller.selectedCategory.value == 'search';

    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          // Search Services Tab
          Expanded(
            child: GestureDetector(
              onTap: () => controller.setCategory('search'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSearch ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: isSearch
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withOpacity(0.06),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : const [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 15,
                      color: isSearch ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'search_services'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          fontWeight: isSearch ? FontWeight.w800 : FontWeight.w600,
                          color: isSearch ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Points Packages Tab
          Expanded(
            child: GestureDetector(
              onTap: () => controller.setCategory('points'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !isSearch ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: !isSearch
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withOpacity(0.06),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : const [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 15,
                      color: !isSearch ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'points_packages'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          fontWeight: !isSearch ? FontWeight.w800 : FontWeight.w600,
                          color: !isSearch ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Stable Plan Card Widget (Supports Search Services and Points Packages in Libyan Dinars)
  Widget _buildStablePlanCard({
    required ChoosePlanController controller,
    required Map<String, dynamic> plan,
    required bool isArabic,
  }) {
    final planId = (plan['planId'] ?? 'basic').toString();
    final bool isSelected = controller.selectedPlanId.value == planId;
    final bool isSearchPlan = planId.startsWith('search_');
    final bool isSmartSearch = planId == 'search_smart';
    final bool isPopular = plan['isPopular'] == true || isSmartSearch || planId == 'pro';
    final bool isElite = planId == 'elite';

    final String name = isArabic
        ? (plan['nameAr'] ?? plan['nameEn'] ?? 'basic_plan'.tr).toString()
        : (plan['nameEn'] ?? 'basic_plan'.tr).toString();

    final double rawPrice = (plan['price'] is num) ? (plan['price'] as num).toDouble() : 10.0;
    final int rawPoints = (plan['points'] is num) ? (plan['points'] as num).toInt() : 0;

    final Color themeColor = isPopular
        ? const Color(0xFFFF7A00)
        : (isElite ? const Color(0xFF1E293B) : const Color(0xFF0284C7));

    final IconData tierIcon = isSearchPlan
        ? (isSmartSearch ? Icons.auto_awesome_rounded : Icons.search_rounded)
        : (isElite ? Icons.diamond_rounded : (isPopular ? Icons.stars_rounded : Icons.bolt_rounded));

    final Color borderColor = isSelected
        ? const Color(0xFFFF7A00)
        : const Color(0xFFE2E8F0);

    final String currencySymbol = isArabic ? 'د.ل' : 'LYD';
    final String priceFormatted = (rawPrice % 1 == 0) ? rawPrice.toInt().toString() : rawPrice.toStringAsFixed(1);
    final String priceSubLabel = isSearchPlan
        ? (isArabic ? 'لكل بحث' : 'per search')
        : 'one_time_payment'.tr;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => controller.selectPlanId(planId),
        borderRadius: BorderRadius.circular(6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFFAF4) : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.6 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFFFF7A00).withOpacity(0.10)
                    : const Color(0xFF0F172A).withOpacity(0.03),
                blurRadius: isSelected ? 10 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Radio selection indicator
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFFFF7A00), Color(0xFFFF9500)],
                        )
                      : null,
                  color: isSelected ? null : Colors.transparent,
                  border: isSelected
                      ? null
                      : Border.all(
                          color: const Color(0xFFCBD5E1),
                          width: 1.8,
                        ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 12, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 10),

              // Fixed-size Icon Container
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  // Selected: solid colour, so it stands out on the cream card.
                  // Unselected: same light shade for every hue (a flat opacity turns blue greyish, orange washed out).
                  color: isSelected ? themeColor : HSLColor.fromColor(themeColor).withLightness(0.93).toColor(),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: isSelected ? themeColor : themeColor.withOpacity(0.18), width: 1),
                ),
                child: Icon(tierIcon, color: isSelected ? Colors.white : themeColor, size: 19),
              ),
              const SizedBox(width: 10),

              // Title & Badges Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                              height: 1.25,
                            ),
                          ),
                        ),
                        if (isPopular) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isSmartSearch ? (isArabic ? 'الأكثر طلباً' : 'RECOMMENDED') : 'most_popular'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                          ),
                        ] else if (isElite) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0F172A), Color(0xFF334155)],
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'best_value'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),

                    // Secondary Subtitle / Points Badge
                    if (isSearchPlan)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSmartSearch ? Icons.bolt_rounded : Icons.lock_open_rounded,
                            color: themeColor,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              isSmartSearch
                                  ? (isArabic ? 'كشف العرض + تدقيق التوافق' : 'Unlock Offer + Compatibility Match')
                                  : (isArabic ? 'كشف بيانات العرض المختار' : 'Unlock Selected Store Offer'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: themeColor,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.stars_rounded, color: themeColor, size: 13),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '+$rawPoints ${'points_credited_badge'.tr}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: themeColor,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Stable Price Block in Libyan Dinars (LYD)
              Container(
                constraints: const BoxConstraints(minWidth: 66),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          priceFormatted,
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          currencySymbol,
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFFF7A00),
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      priceSubLabel,
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.2,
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

  // Requirement #2: Difference Between Normal and Smart Search Explanation Box (Dynamically reflecting Admin Dashboard settings)
  Widget _buildSearchComparisonBox(ChoosePlanController controller, bool isArabic) {
    final normal = controller.normalSearchPlan;
    final smart = controller.smartSearchPlan;

    final String normalName = isArabic
        ? (normal?['nameAr'] ?? normal?['nameEn'] ?? 'البحث العادي').toString()
        : (normal?['nameEn'] ?? 'Normal Search').toString();
    final double normalPrice = (normal?['price'] is num) ? (normal?['price'] as num).toDouble() : 10.0;
    final String normalPriceStr = (normalPrice % 1 == 0) ? normalPrice.toInt().toString() : normalPrice.toStringAsFixed(1);
    final List<String> normalFeatures = controller.getPlanFeatures(normal, isArabic);

    final String smartName = isArabic
        ? (smart?['nameAr'] ?? smart?['nameEn'] ?? 'البحث الذكي').toString()
        : (smart?['nameEn'] ?? 'Smart Search').toString();
    final double smartPrice = (smart?['price'] is num) ? (smart?['price'] as num).toDouble() : 20.0;
    final String smartPriceStr = (smartPrice % 1 == 0) ? smartPrice.toInt().toString() : smartPrice.toStringAsFixed(1);
    final List<String> smartFeatures = controller.getPlanFeatures(smart, isArabic);

    final String currencySymbol = isArabic ? 'د.ل' : 'LYD';

    Widget bulletRow(String text, Color dotColor) => Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  text,
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    color: const Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3.5,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'search_diff_title'.tr,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Normal Search Summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0284C7),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        normalName,
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          height: 1.2,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$normalPriceStr $currencySymbol',
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0369A1),
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (normalFeatures.isNotEmpty) ...[
                  for (final feat in normalFeatures)
                    bulletRow(feat, const Color(0xFF0284C7)),
                ] else ...[
                  bulletRow('search_diff_normal_desc'.tr, const Color(0xFF0284C7)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Smart Search Summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFAF4),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFED7AA), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF7A00),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        smartName,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7A00),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isArabic ? 'الأكثر طلباً' : 'RECOMMENDED',
                        style: GoogleFonts.cairo(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDD5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$smartPriceStr $currencySymbol',
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFC2410C),
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (smartFeatures.isNotEmpty) ...[
                  for (final feat in smartFeatures)
                    bulletRow(feat, const Color(0xFFFF7A00)),
                ] else ...[
                  bulletRow('search_diff_smart_desc'.tr, const Color(0xFFFF7A00)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Requirement #2 & #4: Missing Part Request Banner
  Widget _buildUnavailablePartBanner(ChoosePlanController controller, bool isArabic) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706).withOpacity(0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.car_crash_rounded, color: Color(0xFFB45309), size: 17),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'request_missing_part_banner_title'.tr,
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF92400E),
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'request_missing_part_banner_sub'.tr,
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              color: const Color(0xFF78350F),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton.icon(
              onPressed: controller.openMissingPartRequest,
              icon: const Icon(Icons.send_rounded, size: 15, color: Color(0xFFB45309)),
              label: Text(
                'request_missing_part_btn'.tr,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF92400E),
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFF59E0B), width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Requirement #8: Points Rules and Redemption Policy Card
  Widget _buildPointsPolicyCard(bool isArabic) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFFFF7A00), size: 16),
              const SizedBox(width: 6),
              Text(
                isArabic ? 'قواعد نقاط العميل' : 'Customer Points Rules',
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'customer_points_rule'.tr,
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              color: const Color(0xFF475569),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          const Divider(height: 12, thickness: 1, color: Color(0xFFF1F5F9)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.info_outline, size: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'points_redeem_policy'.tr,
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    color: const Color(0xFF64748B),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
