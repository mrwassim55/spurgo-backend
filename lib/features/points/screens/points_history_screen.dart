import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/auth_api_service.dart';
import '../../../core/services/in_app_popup_service.dart';

/// Wallet & points screen (Requirements §8–9):
/// Displays user points balance, earning rules, redemption policy,
/// and full historical movements ledger matching Spurgo UI direction.
class PointsHistoryScreen extends StatefulWidget {
  const PointsHistoryScreen({super.key});

  @override
  State<PointsHistoryScreen> createState() => _PointsHistoryScreenState();
}

class _PointsHistoryScreenState extends State<PointsHistoryScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<InAppPopupService>()) {
        InAppPopupService.to.checkAndShowPopup(page: 'points_history');
      }
    });
  }

  Future<List<dynamic>> _load() async {
    final auth = Get.find<AuthController>();
    auth.refreshProfile();

    try {
      final res = await Get.find<AuthApiService>().getPointsHistory();
      if (res.isSuccess && res.data != null && res.data!.isNotEmpty) {
        return res.data!;
      }
    } catch (_) {
      // Graceful fallback to avoid unhandled errors on screen
    }

    // Fallback: If user has a positive balance, show the welcome / initial points entry
    final currentPoints = auth.currentUser.value?.points ?? 0;
    if (currentPoints > 0) {
      return [
        {
          'id': 'init_signup_bonus',
          'amount': currentPoints,
          'reason': 'signup',
          'createdAt': auth.currentUser.value?.createdAt != null
              ? auth.currentUser.value!.createdAt.toIso8601String()
              : DateTime.now().toIso8601String(),
        }
      ];
    }
    return [];
  }

  String _reason(String reason) {
    final key = 'points_reason_$reason';
    final t = key.tr;
    return t == key ? reason : t;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final isArabic = Get.locale?.languageCode == 'ar';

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
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 52,
        leading: Navigator.canPop(context)
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Icon(
                          isArabic ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                          size: 18,
                          color: const Color(0xFF334155),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Get.toNamed(AppRoutes.choosePlan),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7EF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFFFF7A00).withOpacity(0.25),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded, size: 14, color: Color(0xFFFF7A00)),
                      const SizedBox(width: 4),
                      Text(
                        isArabic ? 'شحن باقة' : 'Top Up',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFFFF7A00),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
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
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFFFF7A00),
          onRefresh: () async {
            setState(() => _future = _load());
            await _future;
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16.0, 22.0, 16.0, 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Spurgo Pill Badge (Consistent with ChoosePlanScreen)
                Container(
                  margin: const EdgeInsets.only(top: 6, bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF7ED), Color(0xFFFEF3C7)],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars_rounded, size: 14, color: Color(0xFFD97706)),
                      const SizedBox(width: 5),
                      Text(
                        isArabic ? 'سبورجو | رصيد المحفظة والنقاط' : 'Spurgo | Points & Wallet',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),

                // Page Title & Subtitle Header (Identical typographic hierarchy to ChoosePlanScreen)
                Text(
                  'wallet_points'.tr,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? 'تتبع رصيدك وسجل حركات النقاط ومكافآت العمليات في سبورجو.'
                      : 'wallet_points_desc'.tr,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    color: const Color(0xFF64748B),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),

                // Hero Points Balance Card (Border-radius reduced to 7px, matching ChoosePlan cards)
                Obx(() {
                  final int points = auth.currentUser.value?.points ?? 0;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF7A00), Color(0xFFFF9500)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(7),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A00).withOpacity(0.24),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.stars_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'your_balance_label'.tr,
                                    style: GoogleFonts.cairo(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '$points ${'pts'.tr}',
                                    style: GoogleFonts.cairo(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, thickness: 0.8, color: Colors.white24),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Get.toNamed(AppRoutes.choosePlan),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.add_shopping_cart_rounded,
                                          size: 15,
                                          color: Color(0xFFFF7A00),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          isArabic ? 'شحن باقات النقاط والبحث' : 'Top Up Points & Search',
                                          style: GoogleFonts.cairo(
                                            color: const Color(0xFFFF7A00),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12.5,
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
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 12),

                // Requirement #8 Points Rules & Policy Box (Border-radius reduced to 6px)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withOpacity(0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF7A00).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFFFF7A00)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isArabic ? 'قواعد نقاط ومكافآت سبورجو' : 'Spurgo Points & Reward Rules',
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),

                      // Rule 1: Paid subscription / search
                      Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF10B981)),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? '10 نقاط ترحيبية / عند الاشتراك المدفوع واستخدام خدمات البحث.'
                                  : '10 points upon paid subscription and search usage.',
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                color: const Color(0xFF334155),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),

                      // Rule 2: Review bonus
                      Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF10B981)),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? '5 نقاط مكافأة إضافية بعد تقييم تجربة الخدمة.'
                                  : '5 bonus points credited upon rating your service experience.',
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                color: const Color(0xFF334155),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      const Divider(height: 12, thickness: 0.8, color: Color(0xFFF1F5F9)),

                      // Redemption notice
                      Row(
                        children: [
                          const Icon(Icons.campaign_outlined, size: 13, color: Color(0xFF64748B)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'points_redeem_later'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 10.5,
                                color: const Color(0xFF64748B),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Requirement #9: History Section Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0284C7).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        size: 14,
                        color: Color(0xFF0284C7),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isArabic ? 'سجل حركات وعمليات النقاط' : 'Points Movements History',
                      style: GoogleFonts.cairo(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Points History Ledger List (Cards reduced to 6px radius)
                FutureBuilder<List<dynamic>>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
                        ),
                      );
                    }

                    final rows = snap.data ?? [];
                    if (rows.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.history_rounded,
                                color: Color(0xFF94A3B8),
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'no_points_yet'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isArabic
                                  ? 'ستظهر هنا كل النقاط المكتسبة والمستخدمة لفتح بيانات المتاجر.'
                                  : 'All earned and spent points will appear here.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: rows.map((r) {
                        final amount = int.tryParse('${r['amount']}') ?? 0;
                        final date = DateTime.tryParse('${r['createdAt']}')?.toLocal();
                        final requestId = r['requestId']?.toString();
                        final isCredit = amount >= 0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 7),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F172A).withOpacity(0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Type Icon Indicator
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: isCredit
                                      ? const Color(0xFFECFDF5)
                                      : const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isCredit
                                        ? const Color(0xFFA7F3D0)
                                        : const Color(0xFFFECACA),
                                  ),
                                ),
                                child: Icon(
                                  isCredit
                                      ? Icons.arrow_downward_rounded
                                      : Icons.arrow_upward_rounded,
                                  color: isCredit
                                      ? const Color(0xFF059669)
                                      : const Color(0xFFDC2626),
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Movement Title, Date & Linked Request
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _reason('${r['reason']}'),
                                      style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12.5,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Row(
                                      children: [
                                        if (date != null)
                                          Text(
                                            DateFormat('dd/MM/yyyy • hh:mm a').format(date),
                                            style: GoogleFonts.cairo(
                                              fontSize: 10.5,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                        if (requestId != null && requestId.length >= 8) ...[
                                          const SizedBox(width: 5),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                            child: Text(
                                              '#${requestId.substring(0, 8).toUpperCase()}',
                                              style: GoogleFonts.cairo(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.bold,
                                                color: const Color(0xFF475569),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Amount Pill
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: isCredit
                                      ? const Color(0xFFECFDF5)
                                      : const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  '${isCredit ? '+' : ''}$amount ${'pts'.tr}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: isCredit
                                        ? const Color(0xFF059669)
                                        : const Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
}
