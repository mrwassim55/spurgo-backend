import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/web/web_shell.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final look = AuthLook.of(context);
    return Scaffold(
      backgroundColor: look.page,
      body: Stack(
        children: [
          // ── Background Brand Accent Watermark ────────────────────────────────
          if (!look.minimal) Positioned(
            top: -20,
            right: -30,
            child: Opacity(
              opacity: 0.03,
              child: Image.asset(
                'lib/assets/spurgoLogo.png',
                width: 220,
                height: 220,
              ),
            ),
          ),

          SafeArea(
            child: _frame(context, look, Column(
              children: [
                // ── Top Header: Spurgo Brand & Skip Button ────────────────────
                if (!look.minimal) Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Spurgo Logo Emblem Box (Border radius 5px)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF7A00).withOpacity(0.18),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.asset(
                                'lib/assets/spurgo_mark_tile.png',
                                width: 38,
                                height: 38,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Spurgo',
                                style: GoogleFonts.cairo(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF0F172A),
                                  letterSpacing: 0.3,
                                ),
                              ),
                              Text(
                                'منصة قطع الغيار الأولى',
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Skip Button
                      TextButton(
                        onPressed: () => controller.skip(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          backgroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Text(
                          'skip'.tr,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            color: const Color(0xFFFF7A00),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Main Page View Carousel ───────────────────────────────────
                // Index 0 (rightmost in RTL): Role selection.
                // Indexes 1..3: Tailored slides based on selectedRole ('customer' or 'supplier').
                Expanded(
                  child: PageView(
                    controller: controller.pageController,
                    onPageChanged: controller.onPageChanged,
                    clipBehavior: look.minimal ? Clip.none : Clip.hardEdge, // the cards' shadow
                    physics: look.minimal ? const ClampingScrollPhysics() : const BouncingScrollPhysics(),
                    children: const [
                      OnboardingPageFour(),
                      OnboardingRoleSlideOne(),
                      OnboardingRoleSlideTwo(),
                      OnboardingRoleSlideThree(),
                    ],
                  ),
                ),

                // ── Footer CTA & Indicators (Fixed height across all pages for zero layout shift) ──
                Padding(
                  padding: look.minimal
                      ? EdgeInsets.symmetric(horizontal: math.max(20, (look.width - 556) / 2), vertical: 8)
                      : const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Indicator dots
                      Obx(() => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              controller.totalPages,
                              (index) => _buildIndicator(index == controller.currentPage.value, look.accent),
                            ),
                          )),
                      const SizedBox(height: 12),

                      // Primary Action Button
                      Obx(() {
                        final page = controller.currentPage.value;
                        final isFirstPage = page == 0;
                        final isLastPage = page == controller.totalPages - 1;
                        final isSupplier = controller.selectedRole.value == 'supplier';
                        final isRtl = Get.locale?.languageCode == 'ar';

                        final String ctaText = isFirstPage
                            ? 'continue'.tr
                            : isLastPage
                                ? (isSupplier ? 'ابدأ كتاجر - مجانًا' : 'ابدأ كعميل - مجانًا')
                                : 'التالي';

                        final button = SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () => controller.next(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7A00),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(look.minimal ? 28 : 6),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  ctaText,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Icon(
                                  isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        );
                        if (!look.minimal) return button;
                        // The space for the back button is always there, so the main one never moves.
                        return Row(children: [
                          SizedBox(
                            width: 52,
                            height: 52,
                            child: isFirstPage
                                ? null
                                : IconButton.outlined(
                                    tooltip: 'back'.tr,
                                    onPressed: controller.previous,
                                    icon: const Icon(Icons.arrow_back_rounded, size: 20), // mirrors itself in Arabic
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: look.accent,
                                      side: BorderSide(color: look.line),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: button),
                          const SizedBox(width: 68),
                        ]);
                      }),

                      const SizedBox(height: 10),

                      // Trust Guarantee (always visible, fixed height)
                      if (!look.minimal) Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(Icons.verified_user_outlined, size: 12, color: Color(0xFF64748B)),
                            const SizedBox(width: 5),
                            Text(
                              'تسجيل مجاني 100% • بدون أي رسوم خفية',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF64748B),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Login Link (always rendered so footer never jumps between slides)
                      SizedBox(
                        height: 28,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'already_have_account'.tr,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF64748B),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => controller.skip(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                child: Text(
                                  'login_link'.tr,
                                  style: GoogleFonts.cairo(
                                    color: look.accent,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    height: 1.2,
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
              ],
            )),
          ),
        ],
      ),
    );
  }

  /// Phones: the page fills the screen. Wide browser window: as wide as the navbar and always the same height, so
  /// nothing moves or gets cut with the window's height; a short window scrolls.
  Widget _frame(BuildContext context, AuthLook look, Widget page) {
    if (!look.minimal) return page;
    const height = 590.0; // the button still shows on a 1366×768 laptop
    final window = MediaQuery.sizeOf(context).height - AuthLook.navSpace;
    return SingleChildScrollView(
      padding: EdgeInsets.only(top: AuthLook.navSpace + ((window - height) / 2).clamp(4.0, 100.0)),
      child: Center(
        child: SizedBox(
          width: look.width,
          // Grows with the browser's own text size setting.
          height: math.max(height, MediaQuery.textScalerOf(context).scale(height)),
          child: page,
        ),
      ),
    );
  }

  Widget _buildIndicator(bool isActive, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 3),
      height: 5,
      width: isActive ? 22 : 5,
      decoration: BoxDecoration(
        color: isActive ? color : const Color(0xFFCBD5E1),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

/// One step in a wide browser window: heading, then [child] in the space left. Every step has the same frame, so
/// only the content changes between them.
class _WebStep extends StatelessWidget {
  final String title;
  final String text;
  final Widget child;
  const _WebStep({required this.title, required this.text, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              style: GoogleFonts.cairo(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, maxLines: 1, style: GoogleFonts.cairo(fontSize: 16, color: const Color(0xFF64748B))),
          ),
          const SizedBox(height: 28),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A slide in a wide browser window: the phone's app preview, enlarged, beside a picture.
class _WebSlide extends StatelessWidget {
  final String title;
  final String text;
  final Widget panel;
  final double panelWidth;
  final String picture;
  const _WebSlide({
    required this.title,
    required this.text,
    required this.panel,
    required this.panelWidth,
    required this.picture,
  });

  @override
  Widget build(BuildContext context) {
    return _WebStep(
      title: title,
      text: text,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: AuthLook.webCard,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 54,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: LayoutBuilder(
                  builder: (context, box) => FittedBox(
                    child: SizedBox(width: math.min(panelWidth, math.max(330, box.maxWidth)), child: panel),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 46,
              child: ClipRRect(borderRadius: BorderRadius.circular(20), child: WebPhoto(picture)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 1: Supplier Quotes & High Conversion Value Prop
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingPageOne extends StatelessWidget {
  const OnboardingPageOne({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'احصل على عروض من موردين متعددين';
    const text = 'قارن عروض الأسعار من البائعين المعتمدين فوراً ووفر حتى 30% مع اختيار الصفقة الأنسب لمركبتك.';
    final web = AuthLook.of(context).minimal;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFFFEDD5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.build_circle_rounded, color: Colors.white, size: 13),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'طلب: فحمات فرامل تويوتا كوريلا',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF9A3412),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  widthFactor: 1.0,
                  heightFactor: 1.0,
                  child: Text(
                    '3 عروض حية',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _buildSupplierRow(
          name: 'مؤسسة السرعة والأداء',
          price: '1,180',
          unit: 'د.ل',
          badge: 'أفضل سعر',
          detail: 'شحن مجاني • توصيل 24 ساعة',
          accentColor: const Color(0xFFFF7A00),
          badgeBg: const Color(0xFFFFF7ED),
          badgeText: const Color(0xFFC2410C),
          icon: Icons.star_rounded,
          isHighlighted: true,
        ),
        const SizedBox(height: 10),
        _buildSupplierRow(
          name: 'مورد المدار لقطع الغيار',
          price: '1,240',
          unit: 'د.ل',
          badge: 'معتمد',
          detail: 'ضمان سنة • توصيل يومين',
          accentColor: const Color(0xFF2563EB),
          badgeBg: const Color(0xFFEFF6FF),
          badgeText: const Color(0xFF1D4ED8),
          icon: Icons.verified_rounded,
          isHighlighted: false,
        ),
        const SizedBox(height: 10),
        _buildSupplierRow(
          name: 'الشركة المتقدمة للمحركات',
          price: '1,350',
          unit: 'د.ل',
          badge: 'قطع أصلية',
          detail: 'قطع أصلية 100% OEM',
          accentColor: const Color(0xFF16A34A),
          badgeBg: const Color(0xFFF0FDF4),
          badgeText: const Color(0xFF15803D),
          icon: Icons.workspace_premium_rounded,
          isHighlighted: false,
        ),
      ],
    );
    if (web) return _WebSlide(title: title, text: text, panel: panel, panelWidth: 437, picture: 'slide_quotes.jpg');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: panel,
          ),

          const SizedBox(height: 10),

          // Full-width image card. fitWidth always fills the width; on short screens it trims the
          // JPG's white top/bottom margins, and on tall ones the white card fills the extra height.
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 4),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white, // same as the image background, so the edges never show
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Image.asset(
                'lib/assets/onboarding_compare_quotes.jpg',
                fit: BoxFit.fitWidth,
              ),
            ),
          ),

          const SizedBox(height: 8),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildSupplierRow({
    required String name,
    required String price,
    required String unit,
    required String badge,
    required String detail,
    required Color accentColor,
    required Color badgeBg,
    required Color badgeText,
    required IconData icon,
    required bool isHighlighted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: isHighlighted ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          width: isHighlighted ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, size: 14, color: accentColor),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        widthFactor: 1.0,
                        heightFactor: 1.0,
                        child: Text(
                          badge,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: badgeText,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: const Color(0xFF64748B),
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isHighlighted ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                  height: 1.1,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: GoogleFonts.cairo(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF64748B),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 2: Instant Search Dashboard
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingPageTwo extends StatelessWidget {
  const OnboardingPageTwo({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'اعثر على أي قطعة غيار فوراً وبسهولة';
    const text = 'أكبر سوق لقطع غيار السيارات والمتاجر المتخصصة في متناول يدك مع ضمان المطابقة الدقيقة.';
    final web = AuthLook.of(context).minimal;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ابحث باسم القطعة أو رقم الشاسيه (VIN)...',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: const Color(0xFF64748B),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.qr_code_scanner_rounded, size: 12, color: Colors.white),
                    const SizedBox(width: 5),
                    Text(
                      'مسح VIN',
                      style: GoogleFonts.cairo(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            children: [
              const Icon(Icons.directions_car_rounded, size: 15, color: Color(0xFF2563EB)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'المركبة: تويوتا كورولا 2020 • مطابقة 100%',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1D4ED8),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Text(
          'أقسام قطع الغيار الأكثر طلباً',
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(child: _buildCategoryTile('فرامل وهيكل', '1,200+ قطعة', Icons.build_circle_rounded, const Color(0xFFFF7A00), const Color(0xFFFFF7ED))),
            const SizedBox(width: 8),
            Expanded(child: _buildCategoryTile('محركات وزيوت', '850+ قطعة', Icons.tune_rounded, const Color(0xFF2563EB), const Color(0xFFEFF6FF))),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildCategoryTile('إضاءة وكهرباء', '640+ قطعة', Icons.bolt_rounded, const Color(0xFF16A34A), const Color(0xFFF0FDF4))),
            const SizedBox(width: 8),
            Expanded(child: _buildCategoryTile('هيكل وزينة', '420+ قطعة', Icons.shield_rounded, const Color(0xFF9333EA), const Color(0xFFFAF5FF))),
          ],
        ),
        const SizedBox(height: 14),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF16A34A)),
              const SizedBox(width: 8),
              Text(
                'أكثر من 5,000+ قطعة غيار جاهزة للشحن',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF15803D),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    if (web) return _WebSlide(title: title, text: text, panel: panel, panelWidth: 540, picture: 'slide_parts.jpg');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: panel,
          ),

          const Spacer(),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),

          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(String title, String count, IconData icon, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, size: 13, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  count,
                  style: GoogleFonts.cairo(
                    fontSize: 9,
                    color: const Color(0xFF64748B),
                    height: 1.1,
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

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 3: Enhanced Stable Logistics Dashboard UI
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingPageThree extends StatelessWidget {
  const OnboardingPageThree({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'توصيل سريع ومباشر إلى باب منزلك';
    const text = 'تضمن شبكتنا اللوجستية شحن وتوصيل القطع بدقة وسرعة إلى باب منزلك أو ورشتك.';
    final web = AuthLook.of(context).minimal;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'تتبع الشحنة: #SP-8842 • تويوتا كورولا',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Text(
                  'في الطريق',
                  style: GoogleFonts.cairo(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF16A34A),
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (!web) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 210,
              width: double.infinity,
              child: Image.asset(
                'lib/assets/Delivery.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(child: _buildTimelineStep('تم التأكيد', '10:30 ص', Icons.check_circle_rounded, const Color(0xFF16A34A), true)),
              _buildTimelineConnector(true),
              Expanded(child: _buildTimelineStep('جاري الشحن', 'في الطريق', Icons.local_shipping_rounded, const Color(0xFFFF7A00), true)),
              _buildTimelineConnector(false),
              Expanded(child: _buildTimelineStep('التوصيل', 'خلال 24 س', Icons.home_rounded, const Color(0xFF94A3B8), false)),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFFFEDD5)),
          ),
          child: Center(
            child: Text(
              'توصيل آمن ومباشر إلى باب منزلك أو ورشتك',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF9A3412),
                height: 1.1,
              ),
            ),
          ),
        ),
      ],
    );
    if (web) return _WebSlide(title: title, text: text, panel: panel, panelWidth: 390, picture: 'slide_delivery.jpg');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: panel,
          ),

          const Spacer(),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),

          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(String title, String time, IconData icon, Color color, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 3),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isActive ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
            height: 1.1,
          ),
          maxLines: 1,
        ),
        Text(
          time,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: 9,
            color: const Color(0xFF64748B),
            height: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineConnector(bool isCompleted) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16),
      color: isCompleted ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 4: 100% Un-truncated & Spacious Executive Role Selection Cards
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingPageFour extends GetView<OnboardingController> {
  const OnboardingPageFour({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'انضم إلى سبورجو واختر نوع حسابك';
    const text = 'اختر طبيعة استخدامك للمنصة للبدء فوراً';
    final web = AuthLook.of(context).minimal;
    final customer = Obx(() => (web ? _buildWebRoleCard : _buildHorizontalRoleCard)(
          role: 'customer',
          title: 'حساب عميل',
          subtitle: 'لأصحاب المركبات والسائقين والورش الفنية',
          badge: 'الأكثر اختياراً',
          features: [
            'طلب قطع الغيار وتلقي عروض أسعار منافسة',
            'تتبع حالة الشحن والتوصيل المباشر إلى بابك',
          ],
          icon: Icons.directions_car_rounded,
          themeColor: const Color(0xFFFF7A00),
          isSelected: controller.selectedRole.value == 'customer',
          onTap: () => controller.selectRole('customer'),
        ));
    final supplier = Obx(() => (web ? _buildWebRoleCard : _buildHorizontalRoleCard)(
          role: 'supplier',
          title: 'حساب مورد (تاجر)',
          subtitle: 'لتجار ومتاجر قطع الغيار المعتمدين',
          badge: 'للتجار والشركات',
          features: [
            'استلام طلبات المشتريات من العملاء فوراً',
            'عرض المنتجات وإدارة المخزون في متجرك',
          ],
          icon: Icons.storefront_rounded,
          themeColor: const Color(0xFFFF7A00),
          isSelected: controller.selectedRole.value == 'supplier',
          onTap: () => controller.selectRole('supplier'),
        ));

    if (web) {
      for (final picture in const ['quotes', 'parts', 'delivery', 'orders', 'inventory', 'verified']) {
        WebPhoto.preload(context, 'slide_$picture.jpg');
      }
      return _WebStep(
        title: title,
        text: text,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Expanded(child: customer), const SizedBox(width: 24), Expanded(child: supplier)],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 22),

          customer,
          const SizedBox(height: 16),
          supplier,
          const Spacer(),
        ],
      ),
    );
  }

  /// Wide browser window: a photo beside the same text, the two cards next to each other.
  Widget _buildWebRoleCard({
    required String role,
    required String title,
    required String subtitle,
    required String badge,
    required List<String> features,
    required IconData icon,
    required Color themeColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const ink = Color(0xFF16130F);
    const sand = Color(0xFFF6F2EB);
    Text text(String value, double size, FontWeight weight, Color color) =>
        Text(value, style: GoogleFonts.cairo(fontSize: size, fontWeight: weight, color: color, height: 1.35));

    return Semantics(
      selected: isSelected,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: AuthLook.webCard.boxShadow),
        child: Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          // Drawn over the card, not around it, so picking a card moves nothing.
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: isSelected
                ? BorderSide(color: themeColor.withValues(alpha: 0.55), width: 1.5)
                : const BorderSide(color: Color(0xFFE7E0D4)),
          ),
          child: InkWell(
            onTap: onTap,
            hoverColor: const Color(0x80FBF9F6),
            child: LayoutBuilder(
              builder: (context, box) => Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 26, 28, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFFFF1E3) : sand,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(icon, size: 28, color: isSelected ? themeColor : ink),
                              ),
                              Icon(
                                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                size: 28,
                                color: isSelected ? themeColor : const Color(0xFFD9D0C2),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: sand, borderRadius: BorderRadius.circular(20)),
                            child: text(badge, 12, FontWeight.w700, const Color(0xFF5E574E)),
                          ),
                          const SizedBox(height: 10),
                          text(title, 26, FontWeight.w900, const Color(0xFF0F172A)),
                          const SizedBox(height: 4),
                          text(subtitle, 15, FontWeight.w600, const Color(0xFF64748B)),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Divider(height: 1, color: Color(0xFFE7E0D4)),
                          ),
                          for (final feature in features)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF8A8073)),
                                  const SizedBox(width: 8),
                                  Expanded(child: text(feature, 14.5, FontWeight.w600, const Color(0xFF334155))),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  // Narrower, the text would wrap and the two titles stop lining up.
                  if (box.maxWidth >= 600)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(width: 220, child: WebPhoto('role_$role.jpg')),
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

  Widget _buildHorizontalRoleCard({
    required String role,
    required String title,
    required String subtitle,
    required String badge,
    required List<String> features,
    required IconData icon,
    required Color themeColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? themeColor : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? themeColor.withOpacity(0.12)
                  : Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Icon Avatar + Title & Subtitle + Active Checkmark Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icon Avatar
                Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: isSelected ? themeColor : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(width: 12),

                // Title and Subtitle Column (100% full text visible!)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: isSelected ? themeColor : const Color(0xFF0F172A),
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Selection Checkmark Pill / Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: isSelected ? themeColor : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected ? themeColor : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        size: 13,
                        color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        badge,
                        style: GoogleFonts.cairo(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : const Color(0xFF64748B),
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Divider Line
            Container(
              height: 1,
              width: double.infinity,
              color: isSelected ? themeColor.withOpacity(0.18) : const Color(0xFFF1F5F9),
            ),
            const SizedBox(height: 14),

            // Features List
            ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: isSelected ? themeColor : const Color(0xFF16A34A),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: const Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ROLE-AWARE SLIDE WRAPPERS (Pages 1, 2, 3 react to selectedRole)
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingRoleSlideOne extends GetView<OnboardingController> {
  const OnboardingRoleSlideOne({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => controller.selectedRole.value == 'supplier'
        ? const OnboardingSupplierPageOne()
        : const OnboardingPageOne());
  }
}

class OnboardingRoleSlideTwo extends GetView<OnboardingController> {
  const OnboardingRoleSlideTwo({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => controller.selectedRole.value == 'supplier'
        ? const OnboardingSupplierPageTwo()
        : const OnboardingPageTwo());
  }
}

class OnboardingRoleSlideThree extends GetView<OnboardingController> {
  const OnboardingRoleSlideThree({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => controller.selectedRole.value == 'supplier'
        ? const OnboardingSupplierPageThree()
        : const OnboardingPageThree());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUPPLIER SLIDE 1: Receive Live Customer Part Requests Instantly
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingSupplierPageOne extends StatelessWidget {
  const OnboardingSupplierPageOne({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'استلم طلبات العملاء الجادين فوراً';
    const text = 'تصل طلبات قطع الغيار في تخصصك ومدينتك مباشرة إلى متجرك لتقديم عروض أسعارك بضغطة زر.';
    final web = AuthLook.of(context).minimal;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFFFEDD5)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 13),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'طلبات عملاء جديدة لمتجرك الآن',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF9A3412),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'مباشر',
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildIncomingRequestRow(
          part: 'فحمات فرامل أمامية • تويوتا كورولا 2021',
          meta: 'طرابلس • منذ دقيقتين',
          cta: 'أرسل عرضك',
          accentColor: const Color(0xFFFF7A00),
          isHighlighted: true,
        ),
        const SizedBox(height: 10),
        _buildIncomingRequestRow(
          part: 'كمبروسر مكيف • هيونداي سوناتا 2020',
          meta: 'بنغازي • منذ 5 دقائق',
          cta: 'أرسل عرضك',
          accentColor: const Color(0xFF2563EB),
          isHighlighted: false,
        ),
        const SizedBox(height: 10),
        _buildIncomingRequestRow(
          part: 'مصباح أمامي LED • مرسيدس C200',
          meta: 'مصراتة • منذ 9 دقائق',
          cta: 'أرسل عرضك',
          accentColor: const Color(0xFF16A34A),
          isHighlighted: false,
        ),
      ],
    );
    if (web) return _WebSlide(title: title, text: text, panel: panel, panelWidth: 454, picture: 'slide_orders.jpg');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: panel,
          ),

          const SizedBox(height: 12),

          // Matching 3D Isometric Storefront & Live Orders Illustration
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset(
                  'lib/assets/supplier_orders.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildIncomingRequestRow({
    required String part,
    required String meta,
    required String cta,
    required Color accentColor,
    required bool isHighlighted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: isHighlighted ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          width: isHighlighted ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(Icons.directions_car_rounded, size: 15, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part,
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    height: 1.15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: const Color(0xFF64748B),
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isHighlighted ? const Color(0xFFFF7A00) : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: isHighlighted ? const Color(0xFFFF7A00) : const Color(0xFFCBD5E1),
              ),
            ),
            child: Text(
              cta,
              style: GoogleFonts.cairo(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isHighlighted ? Colors.white : const Color(0xFF0F172A),
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUPPLIER SLIDE 2: Manage Inventory, Offers & Grow Sales
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingSupplierPageTwo extends StatelessWidget {
  const OnboardingSupplierPageTwo({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'اعرض مخزونك وضاعف مبيعات متجرك';
    const text = 'اعرض قطعك المتوفرة بالمتجر، أرسل عروض أسعار منافسة، وابنِ سمعة قوية بتقييمات العملاء.';
    final web = AuthLook.of(context).minimal;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 15),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'لوحة متجرك • إدارة القطع والعروض',
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Text(
                  'نشط الآن',
                  style: GoogleFonts.cairo(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF15803D),
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Text(
          'أدوات ذكية لنمو متجرك',
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(child: _buildToolTile('إدارة المخزون', 'أضف قطعك بالصور', Icons.inventory_2_rounded, const Color(0xFFFF7A00), const Color(0xFFFFF7ED))),
            const SizedBox(width: 8),
            Expanded(child: _buildToolTile('عروض فورية', 'تسعير سريع ومرن', Icons.local_offer_rounded, const Color(0xFF2563EB), const Color(0xFFEFF6FF))),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildToolTile('تقييمات العملاء', 'ابنِ ثقة متجرك', Icons.stars_rounded, const Color(0xFF16A34A), const Color(0xFFF0FDF4))),
            const SizedBox(width: 8),
            Expanded(child: _buildToolTile('تواصل مباشر', 'اتصال وواتساب فوري', Icons.chat_rounded, const Color(0xFF9333EA), const Color(0xFFFAF5FF))),
          ],
        ),
        const SizedBox(height: 14),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.trending_up_rounded, size: 14, color: Color(0xFF16A34A)),
              const SizedBox(width: 8),
              Text(
                'اعرض قطعك لآلاف السائقين والورش الفنية يومياً',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF15803D),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    if (web) return _WebSlide(title: title, text: text, panel: panel, panelWidth: 490, picture: 'slide_inventory.jpg');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: panel,
          ),

          const SizedBox(height: 12),

          // Matching 3D Isometric Inventory & Sales Growth Illustration
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset(
                  'lib/assets/supplier_inventory.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildToolTile(String title, String subtitle, IconData icon, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, size: 13, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.cairo(
                    fontSize: 9,
                    color: const Color(0xFF64748B),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUPPLIER SLIDE 3: Verified Badge & Direct Deal Closing
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingSupplierPageThree extends StatelessWidget {
  const OnboardingSupplierPageThree({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'توثيق معتمد وصفقات أسرع وأكثر أماناً';
    const text = 'احصل على شارة المورد المعتمد لزيادة ثقة العملاء، وتواصل معهم مباشرة لإتمام صفقاتك بسهولة.';
    final web = AuthLook.of(context).minimal;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.verified_rounded, color: Colors.white, size: 15),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'متجر معتمد على منصة سبورجو',
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, size: 11, color: Color(0xFFFF7A00)),
                    const SizedBox(width: 2),
                    Text(
                      '5.0',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFFF7A00),
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Performance Highlights Grid
        Row(
          children: [
            Expanded(
              child: _buildStatBox(
                value: '0%',
                label: 'عمولة خفية',
                color: const Color(0xFF16A34A),
                bg: const Color(0xFFF0FDF4),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatBox(
                value: '+3x',
                label: 'فرص بيع أسرع',
                color: const Color(0xFFFF7A00),
                bg: const Color(0xFFFFF7ED),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatBox(
                value: '24/7',
                label: 'استقبال الطلبات',
                color: const Color(0xFF2563EB),
                bg: const Color(0xFFEFF6FF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 3-Step Merchant Journey Timeline
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(child: _buildJourneyStep('توثيق المتجر', 'شارة معتمد', Icons.verified_user_rounded, const Color(0xFF16A34A))),
              Container(width: 20, height: 2, margin: const EdgeInsets.only(bottom: 14), color: const Color(0xFF16A34A)),
              Expanded(child: _buildJourneyStep('إرسال العرض', 'خلال ثوانٍ', Icons.send_rounded, const Color(0xFFFF7A00))),
              Container(width: 20, height: 2, margin: const EdgeInsets.only(bottom: 14), color: const Color(0xFFFF7A00)),
              Expanded(child: _buildJourneyStep('إتمام البيع', 'تقييم العميل', Icons.handshake_rounded, const Color(0xFF2563EB))),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFFFEDD5)),
          ),
          child: Center(
            child: Text(
              'انضم لشبكة أفضل متاجر وموردي قطع الغيار في ليبيا',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF9A3412),
                height: 1.1,
              ),
            ),
          ),
        ),
      ],
    );
    if (web) return _WebSlide(title: title, text: text, panel: panel, panelWidth: 482, picture: 'slide_verified.jpg');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: panel,
          ),

          const SizedBox(height: 12),

          // Matching 3D Isometric Verified Merchant & Deals Illustration
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset(
                  'lib/assets/supplier_verified.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0F172A),
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String value,
    required String label,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF334155),
              height: 1.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyStep(String title, String subtitle, IconData icon, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 3),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
            height: 1.1,
          ),
          maxLines: 1,
        ),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: 9,
            color: const Color(0xFF64748B),
            height: 1.1,
          ),
          maxLines: 1,
        ),
      ],
    );
  }
}
