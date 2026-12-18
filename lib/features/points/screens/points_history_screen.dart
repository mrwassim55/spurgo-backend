import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_config.dart';
import '../../../core/services/in_app_popup_service.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/auth_api_service.dart';
import '../../requests/models/accessory_request_model.dart';

/// Wallet & points screen:
/// Displays user points balance, role-aware earning rules, redemption notice,
/// and full historical movements ledger matching Spurgo's 6px UI system.
class PointsHistoryScreen extends StatefulWidget {
  const PointsHistoryScreen({super.key});

  @override
  State<PointsHistoryScreen> createState() => _PointsHistoryScreenState();
}

class _PointsHistoryScreenState extends State<PointsHistoryScreen> {
  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF059669);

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
      // Graceful fallback
    }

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

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          leadingWidth: 56,
          leading: const SpurgoBackButton(),
          shape: const Border(bottom: BorderSide(color: _line, width: 1.2)),
          titleSpacing: 4,
          title: Text(
            'wallet_points'.tr,
            style: GoogleFonts.cairo(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Center(
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: const BorderSide(color: _line, width: 1.2),
                  ),
                  child: InkWell(
                    onTap: _refresh,
                    borderRadius: BorderRadius.circular(6),
                    child: const SizedBox(
                      width: 38,
                      height: 38,
                      child: Icon(Icons.refresh_rounded, size: 19, color: _ink),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: RefreshIndicator(
              color: _orange,
              onRefresh: _refresh,
              child: FutureBuilder<List<dynamic>>(
                future: _future,
                builder: (context, snap) {
                  final rows = snap.data ?? [];
                  int totalEarned = 0;
                  int totalSpent = 0;
                  for (final r in rows) {
                    final amt = int.tryParse('${r['amount']}') ?? 0;
                    if (amt >= 0) {
                      totalEarned += amt;
                    } else {
                      totalSpent += amt.abs();
                    }
                  }

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Hero Points Balance Card
                        Obx(() {
                          final user = auth.currentUser.value;
                          final int points = user?.points ?? 0;
                          final isSupplier = user?.role == 'supplier';
                          final ctaLabel = isSupplier
                              ? (isArabic
                                  ? 'إدارة باقة الاشتراك'
                                  : 'Manage Subscription Plan')
                              : (isArabic
                                  ? 'شحن باقات النقاط والبحث'
                                  : 'Top Up Points & Search');

                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [_orange, Color(0xFFEA580C)],
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                              ),
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: _orange.withOpacity(0.2),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.18),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Icon(
                                        Icons.stars_rounded,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'your_balance_label'.tr,
                                            style: GoogleFonts.cairo(
                                              color:
                                                  Colors.white.withOpacity(0.9),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              height: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.baseline,
                                            textBaseline:
                                                TextBaseline.alphabetic,
                                            children: [
                                              Text(
                                                '$points',
                                                style: GoogleFonts.cairo(
                                                  color: Colors.white,
                                                  fontSize: 30,
                                                  fontWeight: FontWeight.w900,
                                                  height: 1.05,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'pts'.tr,
                                                style: GoogleFonts.cairo(
                                                  color: Colors.white
                                                      .withOpacity(0.92),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (rows.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      _balanceStatChip(
                                        label:
                                            isArabic ? 'المكتسبة' : 'Earned',
                                        value: '+$totalEarned',
                                      ),
                                      const SizedBox(width: 8),
                                      _balanceStatChip(
                                        label: isArabic ? 'المستخدمة' : 'Used',
                                        value: '$totalSpent',
                                      ),
                                    ],
                                  ),
                                ],
                                if (AppConfig.allowInAppCheckout) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 40,
                                    child: Material(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      child: InkWell(
                                        onTap: () =>
                                            Get.toNamed(AppRoutes.choosePlan),
                                        borderRadius: BorderRadius.circular(6),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              isSupplier
                                                  ? Icons.layers_rounded
                                                  : Icons
                                                      .add_shopping_cart_rounded,
                                              size: 16,
                                              color: _orange,
                                            ),
                                            const SizedBox(width: 7),
                                            Text(
                                              ctaLabel,
                                              style: GoogleFonts.cairo(
                                                color: _orange,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 12),

                        // 2. Role-Aware Points Rules & Policy Card
                        Obx(() {
                          final isSupplier =
                              auth.currentUser.value?.role == 'supplier';
                          final rules = isSupplier
                              ? (isArabic
                                  ? const [
                                      'الاشتراك الربع سنوي: 10 نقاط · نصف سنوي: 20 نقطة · سنوي: 30 نقطة.',
                                      'الرد على طلب عميل: 5 نقاط · إتمام الطلب بنجاح: 10 نقاط.',
                                    ]
                                  : const [
                                      'Quarterly: 10 pts · Semi-annual: 20 pts · Yearly: 30 pts.',
                                      'Replying to a request: 5 pts · Completing an order: 10 pts.',
                                    ])
                              : (isArabic
                                  ? const [
                                      '10 نقاط ترحيبية / عند الاشتراك المدفوع واستخدام خدمات البحث.',
                                      '5 نقاط مكافأة إضافية بعد تقييم تجربة الخدمة.',
                                    ]
                                  : const [
                                      '10 points upon paid subscription and search usage.',
                                      '5 bonus points credited upon rating your service experience.',
                                    ]);

                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _line, width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: _orange.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Icon(
                                        Icons.info_outline_rounded,
                                        size: 15,
                                        color: _orange,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isArabic
                                          ? 'قواعد نقاط ومكافآت سبورجو'
                                          : 'Spurgo Points & Reward Rules',
                                      style: GoogleFonts.cairo(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                for (var i = 0; i < rules.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 3),
                                        child: Icon(
                                          Icons.check_circle_outline,
                                          size: 14,
                                          color: Color(0xFF10B981),
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Text(
                                          rules[i],
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            color: const Color(0xFF334155),
                                            fontWeight: FontWeight.w600,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 8),
                                const Divider(
                                  height: 12,
                                  thickness: 1,
                                  color: Color(0xFFF1F5F9),
                                ),
                                Text(
                                  'points_redeem_later'.tr,
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: _muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 16),

                        // 3. History Section Header
                        Row(
                          children: [
                            Container(
                              width: 3.5,
                              height: 15,
                              decoration: BoxDecoration(
                                color: _orange,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isArabic
                                  ? 'سجل حركات وعمليات النقاط'
                                  : 'Points Movements History',
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                            const Spacer(),
                            if (rows.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: _line),
                                ),
                                child: Text(
                                  '${rows.length}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: _muted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // 4. Ledger List
                        if (snap.connectionState != ConnectionState.done)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: CircularProgressIndicator(color: _orange),
                            ),
                          )
                        else if (rows.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 32,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _line, width: 1.2),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.history_rounded,
                                    color: Color(0xFF94A3B8),
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'no_points_yet'.tr,
                                  style: GoogleFonts.cairo(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isArabic
                                      ? 'ستظهر هنا كل النقاط المكتسبة والمستخدمة.'
                                      : 'All earned and spent points will appear here.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.5,
                                    color: _muted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          for (final r in rows)
                            _buildMovementRow(r),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _balanceStatChip({required String label, required String value}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovementRow(dynamic r) {
    final amount = int.tryParse('${r['amount']}') ?? 0;
    final date = DateTime.tryParse('${r['createdAt']}')?.toLocal();
    final requestId = r['requestId']?.toString();
    final isCredit = amount >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _line, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isCredit
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(5),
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
              color: isCredit ? _green : const Color(0xFFDC2626),
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _reason('${r['reason']}'),
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (date != null)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          DateFormat('dd/MM/yyyy • hh:mm a').format(date),
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: _muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (requestId != null && requestId.length >= 8) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '#${requestRef(requestId)}',
                          textDirection: TextDirection.ltr,
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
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
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isCredit
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: isCredit
                    ? const Color(0xFFA7F3D0)
                    : const Color(0xFFFECACA),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${isCredit ? '+' : ''}$amount',
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: isCredit ? _green : const Color(0xFFDC2626),
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  'pts'.tr,
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isCredit ? _green : const Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
