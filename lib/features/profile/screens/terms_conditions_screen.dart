import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spurgo/core/config/api_endpoints.dart';
import 'package:spurgo/core/network/dio_client.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  bool _isLoading = true;
  String? _remoteContent;

  @override
  void initState() {
    super.initState();
    _fetchTermsOfService();
  }

  Future<void> _fetchTermsOfService() async {
    try {
      final dioClient = Get.find<DioClient>();
      final lang = Get.locale?.languageCode ?? 'ar';
      final res = await dioClient.get(
        ApiEndpoints.legalTermsOfService,
        queryParameters: {'lang': lang.startsWith('ar') ? 'ar' : 'en'},
      );
      if (res.statusCode == 200 && res.data != null) {
        final terms = res.data['terms']?.toString().trim();
        if (terms != null && terms.isNotEmpty) {
          if (mounted) {
            setState(() {
              _remoteContent = terms;
              _isLoading = false;
            });
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching remote terms of service: $e');
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                ),
                child: const Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(Icons.chevron_right_rounded, color: Color(0xFF0F172A), size: 20),
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          _tr('terms_conditions', 'Terms & Conditions', 'الشروط والأحكام'),
          style: GoogleFonts.cairo(
            color: const Color(0xFFFF7A00),
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: _isLoading && _remoteContent == null
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF7A00)),
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                children: [
                  if (_remoteContent != null && _remoteContent!.isNotEmpty)
                    ..._buildDynamicContent(_remoteContent!)
                  else ..._buildStaticCards(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  List<Widget> _buildDynamicContent(String raw) {
    final blocks = raw.split(RegExp(r'\n\s*\n+'));
    final widgets = <Widget>[];

    for (final block in blocks) {
      final trimmed = block.trim();
      if (trimmed.isEmpty) continue;

      final lines = trimmed.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      if (lines.isEmpty) continue;

      final cardChildren = <Widget>[];
      int startIndex = 0;

      // Check if first line is a title/header
      final firstLine = lines.first;
      final isHeader = RegExp(r'^(\d+[\.\-\)]|#+)\s+').hasMatch(firstLine) ||
          firstLine.endsWith(':') ||
          lines.length > 1;

      if (isHeader && lines.length > 1) {
        cardChildren.add(_buildSectionHeader(firstLine.replaceFirst(RegExp(r'^#+\s*'), '')));
        startIndex = 1;
      }

      for (int i = startIndex; i < lines.length; i++) {
        final line = lines[i];
        if (RegExp(r'^[-*•]\s+').hasMatch(line)) {
          cardChildren.add(_buildBulletPoint(line.replaceFirst(RegExp(r'^[-*•]\s*'), '')));
        } else {
          cardChildren.add(_buildParagraph(line));
        }
      }

      if (cardChildren.isNotEmpty) {
        widgets.add(_buildLegalCard(cardChildren));
        widgets.add(const SizedBox(height: 12));
      }
    }

    return widgets;
  }

  List<Widget> _buildStaticCards() {
    return [
      _buildLegalCard([
        _buildSectionHeader(_tr('terms_sec1_title', '1. Acceptance of Terms', '1. الموافقة على الشروط')),
        _buildParagraph(_tr('terms_sec1_p1', '', 'تشكل هذه الشروط والأحكام اتفاقية ملزمة قانوناً مبرمة بينك، سواء بصفتك الشخصية أو نيابة عن كيان ("أنت") وبين Spurgo ("نحن" أو "إننا" أو "خاصتنا")، فيما يتعلق بالوصول إلى تطبيق Spurgo للهاتف المحمول واستخدامه. أنت توافق على أنه من خلال الوصول إلى التطبيق، قد قرأت وفهمت ووافقت على الالتزام بجميع هذه الشروط والأحكام.')),
        _buildParagraph(_tr('terms_sec1_p2', '', 'إذا كنت لا توافق على جميع هذه الشروط، فإنك ممنوع صراحة من استخدام التطبيق ويجب عليك التوقف عن الاستخدام فوراً.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('terms_sec2_title', '2. Service Description', '2. وصف الخدمة')),
        _buildParagraph(_tr('terms_sec2_p1', '', 'توفر Spurgo منصة سوق رقمية تربط بين مشتري قطع غيار السيارات ("العملاء") وموردي قطع غيار ملحقات السيارات ("الموردين"). يتيح التطبيق للعملاء نشر طلبات الملحقات وللموردين تقديم عروض تتطابق مع تلك الطلبات.')),
        _buildParagraph(_tr('terms_sec2_p2', '', 'إشعار هام: نحن لا نشتري، أو نبيع، أو نملك، أو نتحكم، أو نفحص أي ملحقات سيارات مدرجة على المنصة. يتم إجراء أي معاملات، وتواصل، ودفع، وتسلّم مباشرة خارج المنصة بين العملاء والموردين. Spurgo ليست طرفاً في أي معاملة وتخلي مسؤوليتها عن أي تبعات.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('terms_sec3_title', '3. Wallet Points System', '3. نظام نقاط المحفظة والاشتراكات')),
        _buildParagraph(_tr('terms_sec3_p1', '', 'لضمان جودة القوائم ومنع البريد العشوائي، تستخدم Spurgo نظام تداول نقاط المحفظة:')),
        _buildBulletPoint(_tr('terms_sec3_b1', '', 'يتلقى المستخدمون الجدد المسجلون في الخطة المجانية مكافأة رصيد نقاط لمرة واحدة عند التسجيل.')),
        _buildBulletPoint(_tr('terms_sec3_b2', '', 'إنشاء طلب ملحقات أو تقديم مقترح عرض يستهلك نقاطاً بمعدل يحدد المسؤولون.')),
        _buildBulletPoint(_tr('terms_sec3_b3', '', 'لا تمتلك نقاط المحفظة أي قيمة نقدية، ولا يمكن استبدالها بعملات قانونية، وهي غير قابلة للتحويل.')),
        _buildBulletPoint(_tr('terms_sec3_b4', '', 'يمكن شراء نقاط إضافية أو الحصول عليها من خلال خطط الاشتراك المتاحة داخل التطبيق.')),
        _buildBulletPoint(_tr('terms_sec3_b5', '', 'جميع عمليات شراء النقاط والاشتراكات نهائية وغير قابلة للاسترداد.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('terms_sec4_title', '4. Acceptable Use', '4. الاستخدام المقبول والقيود')),
        _buildParagraph(_tr('terms_sec4_p1', '', 'أنت توافق على عدم استخدام المنصة لأي غرض غير قانوني أو غير مصرح به. ويُحظر صراحة ما يلي:')),
        _buildBulletPoint(_tr('terms_sec4_b1', '', 'إدراج أو طلب سلع غير قانونية أو مسروقة أو غير صالحة للاستخدام.')),
        _buildBulletPoint(_tr('terms_sec4_b2', '', 'تقديم معلومات كاذبة أو مضللة حول قطع الغيار أو حالتها أو أسعارها.')),
        _buildBulletPoint(_tr('terms_sec4_b3', '', 'الاحتيال أو إساءة استخدام نظام تداول النقاط بأي طريقة.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('terms_sec5_title', '5. Intellectual Property', '5. الملكية الفكرية')),
        _buildParagraph(_tr('terms_sec5_p1', '', 'جميع العلامات التجارية، والشعارات، والبرمجيات، والتصاميم الخاصة بتطبيق Spurgo هي ملكية حصرية لشركة Spurgo ومحمية بموجب قوانين الملكية الفكرية.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('terms_sec6_title', '6. Account Termination', '6. إنهاء الحسابات')),
        _buildParagraph(_tr('terms_sec6_p1', '', 'نحتفظ بالحق في تعليق أو إنهاء حسابك وحظر وصولك إلى التطبيق في أي وقت دون إشعار مسبق في حال انتهاكك لهذه الشروط والأحكام.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('terms_sec7_title', '7. Amendments & Updates', '7. التعديلات والتحديثات')),
        _buildParagraph(_tr('terms_sec7_p1', '', 'قد نقوم بتحديث هذه الشروط والأحكام من وقت لآخر. يُعد استمرارك في استخدام التطبيق بعد تاريخ نشر الشروط المعدلة بمثابة موافقة منك عليها.')),
      ]),
    ];
  }

  Widget _buildLegalCard(List<Widget> children) {
    return Container(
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
                    colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 3.5,
            height: 14,
            decoration: BoxDecoration(
              color: const Color(0xFFFF7A00),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParagraph(String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.cairo(
          fontSize: 12.5,
          height: 1.6,
          color: const Color(0xFF475569),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 7),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFFFF7A00),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(
                fontSize: 12,
                height: 1.5,
                color: const Color(0xFF475569),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
