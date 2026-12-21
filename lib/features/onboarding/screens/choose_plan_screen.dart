import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/web/web_card.dart';
import '../../../core/web/web_shell.dart';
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

    if (isDesktopWeb(context) && !isSupplier) return _web(context, controller, isArabic);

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
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 56,
          leadingWidth: 64,
          centerTitle: false,
          shape: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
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
                          : (isArabic ? 'كشف بيانات العرض' : 'See the offer'),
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

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _title(isArabic),
                        style: webText(21, webInk, FontWeight.w900, 1.2),
                      ),
                      const SizedBox(height: 5),
                      Text(_subtitle(controller, isArabic), style: webText(12.5, webMuted, FontWeight.w600, 1.5)),
                      const SizedBox(height: 16),
                      _box(_offer(controller, isArabic)),
                      const SizedBox(height: 12),
                      _box(_steps(controller, isArabic)),
                    ],
                  ),
                ),
              ),

              // Fixed Sticky Bottom Action Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withOpacity(0.06),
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
                                controller.name(isArabic),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ),
                            Text(
                              '${controller.priceLabel} ${_lyd(isArabic)}',
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFFF7A00),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => controller.openCheckout(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7A00),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Text(
                              isArabic ? 'تأكيد ومتابعة الدفع' : 'Proceed to Payment',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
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

  static String _title(bool ar) => ar ? 'اكشف بيانات العرض' : 'See the store behind the offer';

  static String _lyd(bool ar) => ar ? 'د.ل' : 'LYD';

  static String _subtitle(ChoosePlanController c, bool ar) => ar
      ? 'ادفع ${c.priceLabel} د.ل لإظهار اسم المتجر ورقم هاتفه والتواصل معه مباشرة.'
      : 'Pay ${c.priceLabel} LYD to see the store name and phone number and contact it directly.';

  static Widget _box(Widget child) => Container(
        padding: const EdgeInsets.all(16),
        decoration: webBox(radius: 6),
        child: child,
      );

  /// What is being bought: name, price, and the lines the admin wrote.
  Widget _offer(ChoosePlanController c, bool ar) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: const Color(0xFFFF7A00), borderRadius: BorderRadius.circular(6)),
                child: const Icon(Icons.lock_open_rounded, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name(ar), style: webText(15, webInk, FontWeight.w800, 1.3)),
                    Text(ar ? 'كشف بيانات العرض المختار' : 'Unlocks the offer you choose', style: webText(11.5, webMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: webInk, borderRadius: BorderRadius.circular(6)),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: c.priceLabel, style: webText(18, Colors.white, FontWeight.w800, 1.2)),
                    TextSpan(text: ' ${_lyd(ar)}', style: webText(12, const Color(0xFFFF7A00), FontWeight.w800, 1.2)),
                  ]),
                ),
              ),
            ],
          ),
          const Divider(height: 29, color: webSoft),
          for (final line in c.features(ar))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.check_circle_outline_rounded, size: 17, color: Color(0xFF059669)),
                  ),
                  const SizedBox(width: 9),
                  Expanded(child: Text(line, style: webText(12.5, const Color(0xFF334155)))),
                ],
              ),
            ),
        ],
      );

  Widget _steps(ChoosePlanController c, bool ar) {
    final steps = ar
        ? [
            ('أرسل طلبك مجاناً', 'تصلك عروض المتاجر بأسعارها.'),
            ('اختر العرض المناسب', 'قارن السعر والحالة والمدينة قبل الدفع.'),
            ('ادفع ${c.priceLabel} د.ل', 'يظهر اسم المتجر ورقم هاتفه فوراً.'),
          ]
        : [
            ('Send your request for free', 'Stores reply with their prices.'),
            ('Pick the offer you like', 'Compare price, condition and city before paying.'),
            ('Pay ${c.priceLabel} LYD', 'The store name and phone number appear at once.'),
          ];
    Widget step(int i) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Color(0xFFFFF7ED), shape: BoxShape.circle),
                  child: Text('${i + 1}', style: webText(12.5, const Color(0xFFFF7A00), FontWeight.w800, 1.2)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i].$1, style: webText(13, webInk, FontWeight.w700)),
                      Text(steps[i].$2, style: webText(12, webMuted)),
                    ],
                  ),
                ),
              ],
            );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(ar ? 'كيف يعمل؟' : 'How it works', style: webText(13.5, webInk, FontWeight.w800)),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (_, box) => box.maxWidth >= 640
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (var i = 0; i < steps.length; i++) Expanded(child: step(i))],
                )
              : Column(children: [
                  for (var i = 0; i < steps.length; i++)
                    Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 14), child: step(i)),
                ]),
        ),
      ],
    );
  }

  /// Desktop: the offer and the steps on one side, the price and the pay button on the other.
  Widget _web(BuildContext context, ChoosePlanController c, bool ar) => Obx(() {
        if (c.isLoading.value) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8FAFC),
            body: Center(child: CircularProgressIndicator(color: Color(0xFFFF7A00))),
          );
        }
        return WebPage(
          title: _title(ar),
          main: [WebSection(child: _offer(c, ar)), WebSection(child: _steps(c, ar))],
          side: [
            WebSection(
              title: ar ? 'ملخص الدفع' : 'Payment summary',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_subtitle(c, ar), style: webText(13, webMuted, FontWeight.w600, 1.6)),
                  const Divider(height: 33, color: webSoft),
                  Row(children: [
                    Expanded(child: Text(ar ? 'الإجمالي' : 'Total', style: webText(14, webInk, FontWeight.w700))),
                    Text('${c.priceLabel} ${_lyd(ar)}', style: webText(24, const Color(0xFFFF7A00), FontWeight.w900, 1.2)),
                  ]),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => c.openCheckout(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(ar ? 'تأكيد ومتابعة الدفع' : 'Proceed to Payment',
                          style: webText(14.5, Colors.white, FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.canPop(context) ? Navigator.pop(context) : c.skip(),
                    child: Text('skip'.tr, style: webText(13, webMuted, FontWeight.w700)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ar ? 'دفع آمن بالدينار الليبي عبر إدفع لي، سداد، وتداول' : 'Secure payment in LYD via Edfaly, Sadad and Tadawul',
                    textAlign: TextAlign.center,
                    style: webText(11.5, webMuted),
                  ),
                ],
              ),
            ),
          ],
        );
      });
}
