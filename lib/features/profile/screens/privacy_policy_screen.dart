import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spurgo/core/config/api_endpoints.dart';
import 'package:spurgo/core/network/dio_client.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  bool _isLoading = true;
  String? _remoteContent;

  @override
  void initState() {
    super.initState();
    _fetchPrivacyPolicy();
  }

  Future<void> _fetchPrivacyPolicy() async {
    try {
      final dioClient = Get.find<DioClient>();
      final lang = Get.locale?.languageCode ?? 'ar';
      final res = await dioClient.get(
        ApiEndpoints.legalPrivacyPolicy,
        queryParameters: {'lang': lang.startsWith('ar') ? 'ar' : 'en'},
      );
      if (res.statusCode == 200 && res.data != null) {
        final policy = res.data['policy']?.toString().trim();
        if (policy != null && policy.isNotEmpty) {
          if (mounted) {
            setState(() {
              _remoteContent = policy;
              _isLoading = false;
            });
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching remote privacy policy: $e');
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
          _tr('privacy_policy', 'Privacy Policy', 'سياسة الخصوصية'),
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
        _buildSectionHeader(_tr('privacy_sec1_title', '1. Information We Collect', '1. المعلومات التي نجمعها')),
        _buildParagraph(_tr('privacy_sec1_p1', '', 'نحن نجمع المعلومات الشخصية التي تقدمها لنا عندما تسجل في التطبيق، أو تنشئ طلبات، أو تقدم عروضاً، أو تتواصل معنا.')),
        _buildParagraph(_tr('privacy_sec1_p2', '', 'قد تشمل هذه البيانات اسمك الكامل، وعنوان بريدك الإلكتروني، ورقم هاتفك، وموقعك الجغرافي، ومعلومات عن المركبات وقطع الغيار المطلوبة.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('privacy_sec2_title', '2. How We Use Your Information', '2. كيف نستخدم معلوماتك')),
        _buildParagraph(_tr('privacy_sec2_p1', '', 'نستخدم المعلومات لتقديم وتسهيل خدمات المنصة، بما في ذلك:')),
        _buildBulletPoint(_tr('privacy_sec2_b1', '', 'ربط طلبيات العملاء مع الموردين المناسبين.')),
        _buildBulletPoint(_tr('privacy_sec2_b2', '', 'إدارة وتتبع رصيد نقاط المحفظة والاشتراكات.')),
        _buildBulletPoint(_tr('privacy_sec2_b3', '', 'إرسال التنبيهات والإشعارات الهامة حول طلباتك وعروضك.')),
        _buildBulletPoint(_tr('privacy_sec2_b4', '', 'تحسين أمن وجودة الخدمة ومنع الاحتيال.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('privacy_sec3_title', '3. Sharing Your Information', '3. مشاركة معلوماتك')),
        _buildParagraph(_tr('privacy_sec3_p1', '', 'نحن لا نبيع أو نؤجر معلوماتك الشخصية لأطراف ثالثة. يتم مشاركة معلومات الاتصال والطلبات فقط بين العملاء والموردين المتطابقين لتسهيل المعاملات المباشرة.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('privacy_sec4_title', '4. Data Security', '4. أمان البيانات')),
        _buildParagraph(_tr('privacy_sec4_p1', '', 'نتخذ إجراءات أمنية وتقنية مناسبة لحماية معلوماتك الشخصية من الوصول غير المصرح به، أو التغيير، أو الإفصاح، أو الإتلاف.')),
      ]),
      const SizedBox(height: 12),
      _buildLegalCard([
        _buildSectionHeader(_tr('privacy_sec5_title', '5. Your Privacy Rights', '5. حقوق الخصوصية الخاصة بك')),
        _buildParagraph(_tr('privacy_sec5_p1', '', 'يحق لك تعديل أو تحديث معلوماتك الشخصية في أي وقت من خلال إعدادات حسابك داخل التطبيق أو بالتواصل مع فريق الدعم.')),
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
