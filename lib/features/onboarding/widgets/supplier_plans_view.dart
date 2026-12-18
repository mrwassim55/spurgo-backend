import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/config/app_config.dart';
import '../../points/widgets/payment_checkout_dialog.dart';

class _SupplierDuration {
  final String id;
  final String labelAr;
  final String labelEn;
  final String shortAr;
  final String shortEn;
  final int notifications;
  final int points;

  const _SupplierDuration({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.shortAr,
    required this.shortEn,
    required this.notifications,
    required this.points,
  });
}

/// Supplier subscription plans screen (باقات الموردين) built strictly to the client's spec:
/// Basic (150 / 300 / 450 LYD), Pro (350 / 700 / 1,000 LYD), promo notifications table, and points table.
class SupplierPlansView extends StatefulWidget {
  const SupplierPlansView({super.key});

  @override
  State<SupplierPlansView> createState() => _SupplierPlansViewState();
}

class _SupplierPlansViewState extends State<SupplierPlansView> {
  static const _orange = Color(0xFFFF7A00);
  static const _orangeSoft = Color(0xFFFFF7ED);
  static const _orangeBorder = Color(0xFFFFEDD5);
  static const _ink = Color(0xFF0F172A);
  static const _navy = Color(0xFF1E293B);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF16A34A);

  static const List<_SupplierDuration> _durations = [
    _SupplierDuration(
      id: '3m',
      labelAr: 'ربع سنوي – 3 أشهر',
      labelEn: 'Quarterly – 3 months',
      shortAr: '3 أشهر',
      shortEn: '3 mo',
      notifications: 2,
      points: 10,
    ),
    _SupplierDuration(
      id: '6m',
      labelAr: 'نصف سنوي – 6 أشهر',
      labelEn: 'Semi-Annual – 6 months',
      shortAr: '6 أشهر',
      shortEn: '6 mo',
      notifications: 4,
      points: 20,
    ),
    _SupplierDuration(
      id: '12m',
      labelAr: 'سنوي – 12 شهراً',
      labelEn: 'Yearly – 12 months',
      shortAr: '12 شهراً',
      shortEn: '12 mo',
      notifications: 6,
      points: 30,
    ),
  ];

  static const Map<String, Map<String, double>> _prices = {
    'basic': {'3m': 150, '6m': 300, '12m': 450},
    'pro': {'3m': 350, '6m': 700, '12m': 1000},
  };

  String _selectedTier = 'pro'; // 'basic' | 'pro'
  String _selectedDurationId = '3m'; // '3m' | '6m' | '12m'

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  String _t(String ar, String en) => _isAr ? ar : en;

  _SupplierDuration get _currentDuration =>
      _durations.firstWhere((d) => d.id == _selectedDurationId);

  double get _currentPrice =>
      _prices[_selectedTier]![_selectedDurationId] ?? 350;

  String _formatPrice(double value) {
    final intVal = value.toInt();
    final formatted = intVal >= 1000
        ? '${intVal ~/ 1000},${(intVal % 1000).toString().padLeft(3, '0')}'
        : '$intVal';
    return '$formatted ${_t('د.ل', 'LYD')}';
  }

  void _openCheckout() {
    if (!AppConfig.allowInAppCheckout) return;
    final tierName = _selectedTier == 'pro'
        ? _t('الباقة الاحترافية', 'Pro Plan')
        : _t('الباقة الأساسية', 'Basic Plan');
    final dur = _currentDuration;
    final durLabel = _t(dur.labelAr, dur.labelEn);

    PaymentCheckoutDialog.show(
      context,
      planId: 'supplier_${_selectedTier}_${dur.id}',
      planName: '$tierName ($durLabel)',
      amountLYD: _currentPrice,
      points: dur.points,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dur = _currentDuration;
    final tierName = _selectedTier == 'pro'
        ? _t('الباقة الاحترافية', 'Pro Plan')
        : _t('الباقة الأساسية', 'Basic Plan');

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Page Header
                Text(
                  _t('اختر باقة اشتراكك', 'Choose your subscription plan'),
                  style: GoogleFonts.cairo(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _t(
                    'عزّز ظهور نشاطك التجاري، واستفد من أدوات الترويج والتفاعل مع العملاء.',
                    'Boost your business visibility and unlock promotional tools and customer engagement.',
                  ),
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _muted,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 14),

                // 2. Duration Quick Selector (3m / 6m / 12m)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _line, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      for (final d in _durations)
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedDurationId = d.id),
                            behavior: HitTestBehavior.opaque,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _selectedDurationId == d.id
                                    ? _orange
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Center(
                                child: Text(
                                  _t(d.shortAr, d.shortEn),
                                  style: GoogleFonts.cairo(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: _selectedDurationId == d.id
                                        ? Colors.white
                                        : _muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 3. Plan 1: Basic Plan (الباقة الأساسية)
                _buildPlanCard(
                  tierId: 'basic',
                  title: _t('الباقة الأساسية', 'Basic Plan'),
                  subtitle: _t(
                    'كل ما تحتاجه لبدء نشاطك على سبورجو.',
                    'Everything you need to start your business on Spurgo.',
                  ),
                  accentColor: _navy,
                  isRecommended: false,
                  features: _isAr
                      ? const [
                          'إدراج بيانات النشاط داخل التطبيق.',
                          'صفحة تعريفية أساسية.',
                          'إشعارات ترويجية داخل التطبيق وفق مدة الاشتراك.',
                          'الاستفادة من نظام النقاط.',
                          'منشورات وقصص ترويجية عبر صفحات سبورجو.',
                        ]
                      : const [
                          'Business profile listing inside the app.',
                          'Basic business profile page.',
                          'In-app promotional notifications based on plan duration.',
                          'Access to the Spurgo points & rewards system.',
                          'Promotional posts and stories across Spurgo pages.',
                        ],
                ),

                const SizedBox(height: 12),

                // 4. Plan 2: Pro Plan (الباقة الاحترافية)
                _buildPlanCard(
                  tierId: 'pro',
                  title: _t('الباقة الاحترافية', 'Pro Plan'),
                  subtitle: _t(
                    'حضور أقوى وفرص ترويجية أكبر لنشاطك.',
                    'Stronger presence and greater promotional reach for your business.',
                  ),
                  accentColor: _orange,
                  isRecommended: true,
                  features: _isAr
                      ? const [
                          'جميع مميزات الباقة الأساسية.',
                          'صفحة تعريفية موسّعة.',
                          'عرض المنتجات والخدمات.',
                          'إبراز النشاط داخل التطبيق.',
                          'منشورات وقصص ترويجية عبر صفحات سبورجو.',
                          'مزايا ظهور وتسويق إضافية.',
                          'الاستفادة من نظام النقاط.',
                        ]
                      : const [
                          'All features of the Basic Plan.',
                          'Expanded business profile page.',
                          'Showcase products and services.',
                          'Featured business placement inside the app.',
                          'Promotional posts and stories across Spurgo pages.',
                          'Extra visibility and marketing benefits.',
                          'Access to the Spurgo points & rewards system.',
                        ],
                ),

                const SizedBox(height: 16),

                // 5. In-App Promotional Notifications Table
                _buildInfoTableCard(
                  icon: Icons.notifications_active_outlined,
                  iconColor: _orange,
                  title: _t(
                    'الإشعارات الترويجية داخل التطبيق',
                    'In-App Promotional Notifications',
                  ),
                  subtitle: _t(
                    'يحصل المشترك في أي من الباقتين على رصيد الإشعارات التالي وفق مدة الاشتراك:',
                    'Subscribers on either plan receive the following promotional notifications quota:',
                  ),
                  col1Header: _t('مدة الاشتراك', 'Duration'),
                  col2Header: _t('عدد الإشعارات', 'Notifications'),
                  rows: [
                    for (final d in _durations)
                      (_t(d.labelAr, d.labelEn), '${d.notifications}'),
                  ],
                  footnote: _t(
                    'الأعداد أعلاه هي إجمالي الإشعارات الترويجية طوال فترة الاشتراك.',
                    'The counts above represent total promotional notifications across the subscription period.',
                  ),
                ),

                const SizedBox(height: 12),

                // 6. Points & Rewards System Table
                _buildInfoTableCard(
                  icon: Icons.stars_rounded,
                  iconColor: _green,
                  title: _t('نظام النقاط والمكافآت', 'Points & Rewards System'),
                  col1Header: _t('النشاط', 'Activity'),
                  col2Header: _t('النقاط', 'Points'),
                  rows: _isAr
                      ? const [
                          ('الاشتراك الربع سنوي', '10 نقطة'),
                          ('الاشتراك نصف سنوي', '20 نقطة'),
                          ('الاشتراك السنوي', '30 نقطة'),
                          ('الرد على طلب', '5 نقاط'),
                          ('إتمام الطلب', '10 نقاط'),
                        ]
                      : const [
                          ('Quarterly subscription', '10 pts'),
                          ('Semi-annual subscription', '20 pts'),
                          ('Yearly subscription', '30 pts'),
                          ('Replying to a request', '5 pts'),
                          ('Completing an order', '10 pts'),
                        ],
                  footnote: _t(
                    'النقاط موحدة لجميع المشتركين في الباقتين. سيتم الإعلان لاحقاً عن آلية استبدال النقاط وشروطها.',
                    'Points are unified across both plans. Redemption rules and terms will be announced soon.',
                  ),
                ),
              ],
            ),
          ),
        ),

        // 7. Sticky Bottom Subscribe Bar
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(top: BorderSide(color: _line, width: 1.2)),
            boxShadow: [
              BoxShadow(
                color: _ink.withOpacity(0.06),
                blurRadius: 14,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$tierName · ${_t(dur.labelAr, dur.labelEn)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _muted,
                          ),
                        ),
                      ),
                      Text(
                        _formatPrice(_currentPrice),
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: _orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _openCheckout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        _t('ابدأ اشتراكك مع سبورجو',
                            'Start your Spurgo subscription'),
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String tierId,
    required String title,
    required String subtitle,
    required Color accentColor,
    required bool isRecommended,
    required List<String> features,
  }) {
    final isSelected = _selectedTier == tierId;
    final tierPrices = _prices[tierId]!;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: isSelected ? _orange : _line,
          width: isSelected ? 1.6 : 1.2,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedTier = tierId),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: Container(
                height: 3,
                color: isSelected ? _orange : accentColor,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plan Title + Badge + Selection Check
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  title,
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: _ink,
                                    height: 1.2,
                                  ),
                                ),
                                if (isRecommended) ...[
                                  const SizedBox(width: 7),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _orangeSoft,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: _orangeBorder),
                                    ),
                                    child: Text(
                                      _t('الأكثر تميزاً', 'Recommended'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: _orange,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? _orange : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? _orange : _line,
                            width: 1.5,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check_rounded,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Features list
                  for (final f in features)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Icon(
                              Icons.check_circle_rounded,
                              size: 15,
                              color: isRecommended ? _orange : _green,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              f,
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _ink,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 10),

                  // Clean Price Table (interactive rows select tier + duration)
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: _line),
                    ),
                    child: Column(
                      children: [
                        Container(
                          color: _navy,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _t('مدة الاشتراك', 'Duration'),
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Text(
                                _t('السعر', 'Price'),
                                style: GoogleFonts.cairo(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < _durations.length; i++) ...[
                          if (i > 0) const Divider(height: 1, color: _line),
                          InkWell(
                            onTap: () => setState(() {
                              _selectedTier = tierId;
                              _selectedDurationId = _durations[i].id;
                            }),
                            child: Container(
                              color: (isSelected &&
                                      _selectedDurationId == _durations[i].id)
                                  ? _orangeSoft
                                  : (i.isOdd ? _bg : Colors.white),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _t(_durations[i].labelAr,
                                          _durations[i].labelEn),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatPrice(
                                      tierPrices[_durations[i].id] ?? 0,
                                    ),
                                    style: GoogleFonts.cairo(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: (isSelected &&
                                              _selectedDurationId ==
                                                  _durations[i].id)
                                          ? _orange
                                          : _ink,
                                    ),
                                  ),
                                ],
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
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTableCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required String col1Header,
    required String col2Header,
    required List<(String, String)> rows,
    required String footnote,
  }) {
    return Container(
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
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _muted,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: _line),
            ),
            child: Column(
              children: [
                Container(
                  color: _navy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          col1Header,
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        col2Header,
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: _line),
                  Container(
                    color: i.isOdd ? _bg : Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            rows[i].$1,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                        ),
                        Text(
                          rows[i].$2,
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: iconColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            footnote,
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _muted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
