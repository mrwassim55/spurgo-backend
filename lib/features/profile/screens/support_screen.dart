import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../core/web/web_card.dart';
import '../../../core/web/web_shell.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/auth_api_service.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  static const _orange = Color(0xFFFF7A00);
  static const _emerald = Color(0xFF10B981);
  static const _blue = Color(0xFF2563EB);
  static const _slate = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _border = Color(0xFFE2E8F0);
  static const _supportEmail = 'support@spurgo.com';

  final _formKey = GlobalKey<FormState>();
  final _messageCtrl = TextEditingController();

  int _selectedTopicIndex = 0;
  int? _expandedFaqIndex = 0;
  bool _isSubmitting = false;
  bool _submittedBannerVisible = false;

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  bool get _isSupplier {
    if (!Get.isRegistered<AuthController>()) return false;
    final role = (Get.find<AuthController>().currentUser.value?.role ?? '').toLowerCase();
    return role == 'store' || role == 'supplier';
  }

  String _tr(String key, String en, String ar) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    return _isAr ? ar : en;
  }

  List<String> get _topics {
    if (_isSupplier) {
      return _isAr
          ? const [
              'طلبات العملاء',
              'العروض والتسعير',
              'الحساب والتوثيق',
              'الدفع والاشتراك',
              'مشكلة تقنية',
              'أخرى',
            ]
          : const [
              'Customer Requests',
              'Offers & Pricing',
              'Account & Verification',
              'Payments',
              'Technical Issue',
              'Other',
            ];
    }
    return _isAr
        ? const [
            'طلب قطعة غيار',
            'العروض والموردين',
            'الحساب والملف',
            'الدفع والاشتراك',
            'مشكلة تقنية',
            'أخرى',
          ]
        : const [
            'Part Request',
            'Offers & Suppliers',
            'Account & Profile',
            'Payments',
            'Technical Issue',
            'Other',
          ];
  }

  List<_FaqItem> get _faqs {
    if (_isSupplier) {
      return _isAr
          ? const [
              _FaqItem(
                question: 'كيف أرد على طلبات العملاء وأرسل عرضاً؟',
                answer:
                    'انتقل إلى تبويب «الطلبات» أو اضغط على زر «الرد على الطلبات» في الشريط العلوي، اختر الطلب المناسب، ثم اضغط «إرسال العرض» وأدخل حالة القطعة والسعر وخيارات التوصيل.',
              ),
              _FaqItem(
                question: 'كيف أضمن وصول إشعارات الطلبات الجديدة فوراً؟',
                answer:
                    'تأكد من تفعيل الإشعارات لتطبيق سبورجو في إعدادات هاتفك، وتأكد من تحديث فئات السيارات والماركات التي تعمل بها داخل ملفك الشخصي لتصلك الطلبات المطابقة لخبرتك.',
              ),
              _FaqItem(
                question: 'كيف يتم توثيق حساب المورد (مورد معتمد)؟',
                answer:
                    'أكمل بيانات متجرك وأرفق مستندات التوثيق من صفحة الملف الشخصي، وسيقوم فريق سبورجو بمراجعة الطلب وتفعيل شارة «مورد معتمد» فور التحقق.',
              ),
              _FaqItem(
                question: 'ماذا أفعل إذا واجهت مشكلة في تواصل مع عميل؟',
                answer:
                    'يمكنك التواصل معنا مباشرة عبر نموذج الدعم في هذه الصفحة مع ذكر رقم الطلب أو العرض، وسيتابع فريقنا الحالة معك بأسرع وقت.',
              ),
            ]
          : const [
              _FaqItem(
                question: 'How do I respond to customer requests and send an offer?',
                answer:
                    'Open the Requests tab or tap "Respond to Demands" in the top bar, choose a request, tap "Send Offer", and enter the part condition, price, and delivery options.',
              ),
              _FaqItem(
                question: 'How do I make sure I receive instant request notifications?',
                answer:
                    'Enable notifications for Spurgo in your device settings and keep your supported car makes and categories updated in your profile.',
              ),
              _FaqItem(
                question: 'How do I get my supplier account verified?',
                answer:
                    'Complete your store details and upload your verification documents from your profile. Our team will review and activate the Verified Supplier badge.',
              ),
              _FaqItem(
                question: 'What if I have an issue with a customer order?',
                answer:
                    'Send us a message using the form above and include the request or offer ID so our support team can assist you promptly.',
              ),
            ];
    }

    return _isAr
        ? const [
            _FaqItem(
              question: 'كيف أطلب قطعة غيار لسيارتي؟',
              answer:
                  'من الصفحة الرئيسية اضغط على «اطلب قطعة الآن»، اختر بيانات سيارتك والفئة المناسبة وأضف صورة أو وصفاً للقطعة، ليصل طلبك إلى الموردين المعتمدين فوراً.',
            ),
            _FaqItem(
              question: 'متى أدفع، ومقابل ماذا؟',
              answer:
                  'إرسال الطلب ومشاهدة أسعار العروض مجاني. عندما يعجبك عرض تدفع السعر الظاهر أمامك مرة واحدة، فيظهر اسم المتجر ورقم هاتفه لتتواصل معه مباشرة.',
            ),
            _FaqItem(
              question: 'كيف أتواصل مع المورد بعد قبول العرض؟',
              answer:
                  'بمجرد قبول العرض وفتح بيانات التواصل، يمكنك الاتصال بالمورد مباشرة أو مراسلته عبر واتساب أو متابعة الحالة من صفحة التتبع.',
            ),
            _FaqItem(
              question: 'هل تشمل العروض التوصيل أو الاستلام من المحل؟',
              answer:
                  'يوضح كل مورد في عرضه خيارات التوصيل المتاحة، إمكانية الاستلام من المحل، وإمكانية الاستبدال لتختار العرض الأنسب لك قبل القبول.',
            ),
          ]
        : const [
            _FaqItem(
              question: 'How do I request a spare part for my car?',
              answer:
                  'Tap "Request a Part" on the home screen, select your car details and part category, and add a photo or note to receive offers from verified suppliers.',
            ),
            _FaqItem(
              question: 'When do I pay, and for what?',
              answer:
                  'Sending a request and seeing the prices is free. When you like an offer, you pay the price shown once and the store name and phone number appear.',
            ),
            _FaqItem(
              question: 'How do I contact the supplier after accepting an offer?',
              answer:
                  'Once you accept and unlock the offer, you can call the supplier directly, message on WhatsApp, or follow progress in the Track screen.',
            ),
            _FaqItem(
              question: 'Do offers include delivery or store pickup?',
              answer:
                  'Each offer clearly shows whether delivery, store pickup, and exchange are available so you can compare before choosing.',
            ),
          ];
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitSupportTicket() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _submittedBannerVisible = false;
    });

    final topic = _topics[_selectedTopicIndex.clamp(0, _topics.length - 1)];
    final rawMessage = _messageCtrl.text.trim();
    final description = '[$topic] $rawMessage';

    try {
      final apiService = Get.find<AuthApiService>();
      final result = await apiService.submitReport(
        targetType: 'support',
        targetId: 'support',
        description: description,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (result.isSuccess) {
        _messageCtrl.clear();
        setState(() => _submittedBannerVisible = true);
        AppSnackbar.success(_tr(
          'support_submitted_success',
          'Your support message has been sent successfully. We will contact you soon!',
          'تم إرسال رسالة الدعم الخاصة بك بنجاح. سنتصل بك قريباً!',
        ));
      } else {
        AppSnackbar.error(result.error ?? _tr('unknown_error', 'Something went wrong', 'حدث خطأ غير متوقع'));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppSnackbar.error(_tr('unknown_error', 'Something went wrong', 'حدث خطأ غير متوقع'));
    }
  }

  Future<void> _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': _isAr ? 'طلب دعم - تطبيق سبورجو' : 'Spurgo Support Request',
      },
    );
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await _copyEmail();
      }
    } catch (_) {
      await _copyEmail();
    }
  }

  Future<void> _copyEmail() async {
    await Clipboard.setData(const ClipboardData(text: _supportEmail));
    HapticFeedback.lightImpact();
    AppSnackbar.success(_isAr ? 'تم نسخ البريد الإلكتروني: $_supportEmail' : 'Email copied: $_supportEmail');
  }

  @override
  Widget build(BuildContext context) {
    if (isDesktopWeb(context)) return _web();
    final isRtl = Directionality.of(context) == TextDirection.rtl;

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
                  border: Border.all(color: _border, width: 1.2),
                ),
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(
                      isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                      color: _slate,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          _tr('support', 'Help & Support', 'الدعم والمساعدة'),
          style: GoogleFonts.cairo(
            color: _orange,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: _border, height: 1),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Hero Support Card
              _buildHeroCard(),
              const SizedBox(height: 20),

              // 2. Send a Message Form
              _buildSectionHeader(_isAr ? 'إرسال رسالة للدعم' : 'Send a Support Message'),
              const SizedBox(height: 10),
              _buildTicketCard(),
              const SizedBox(height: 22),

              // 3. FAQs Section
              _buildSectionHeader(_isAr ? 'الأسئلة الشائعة' : 'Frequently Asked Questions'),
              const SizedBox(height: 10),
              _buildFaqList(),
              const SizedBox(height: 22),

              // 4. Direct Contact & Policies
              _buildSectionHeader(_isAr ? 'التواصل والسياسات' : 'Contact & Policies'),
              const SizedBox(height: 10),
              _buildContactAndLegalCard(isRtl),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  /// Desktop: the form beside the other ways to reach us, and every answer already open.
  Widget _web() {
    final faqs = _faqs;
    Widget faq(int i) => Expanded(
          child: i >= faqs.length
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(faqs[i].question, style: webText(14, webInk, FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(faqs[i].answer, style: webText(13, webMuted, FontWeight.w500, 1.7)),
                  ],
                ),
        );
    return WebPage(
      title: _tr('support', 'Help & Support', 'الدعم والمساعدة'),
      main: [
        WebSection(
          title: _isAr ? 'إرسال رسالة للدعم' : 'Send a Support Message',
          child: _buildTicketCard(web: true),
        ),
        WebSection(
          title: _isAr ? 'الأسئلة الشائعة' : 'Frequently Asked Questions',
          child: Column(
            children: [
              for (var i = 0; i < faqs.length; i += 2) ...[
                if (i > 0) const Divider(height: 41, color: webSoft),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [faq(i), const SizedBox(width: 32), faq(i + 1)]),
              ],
            ],
          ),
        ),
      ],
      side: [
        WebSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.support_agent_rounded, size: 40, color: _orange),
              const SizedBox(height: 12),
              Text(_isAr ? 'كيف يمكننا مساعدتك؟' : 'How can we help you?', style: webText(16, webInk, FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                _isAr
                    ? 'فريق دعم سبورجو جاهز لمساعدتك والرد على استفساراتك في أسرع وقت.'
                    : 'Our Spurgo support team is here to help and respond to your inquiries promptly.',
                style: webText(13, webMuted, FontWeight.w500, 1.7),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 16, color: _emerald),
                const SizedBox(width: 6),
                Text(_isAr ? 'متوسط الرد خلال 24 ساعة' : 'Typical response within 24h',
                    style: webText(12.5, const Color(0xFF047857), FontWeight.w700)),
              ]),
            ],
          ),
        ),
        WebLinkCard(Icons.email_outlined, _isAr ? 'البريد الإلكتروني للدعم' : 'Support Email', _supportEmail, _launchEmail),
        WebLinkCard(Icons.description_outlined, _tr('terms_and_conditions', 'Terms & Conditions', 'الشروط والأحكام'),
            _isAr ? 'قواعد استخدام المنصة' : 'The rules for using Spurgo', () => Get.toNamed(AppRoutes.terms)),
        WebLinkCard(Icons.shield_outlined, _tr('privacy_policy', 'Privacy Policy', 'سياسة الخصوصية'),
            _isAr ? 'كيف نستخدم بياناتك' : 'How your data is used', () => Get.toNamed(AppRoutes.privacy)),
      ],
    );
  }

  Widget _buildHeroCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _emerald.withOpacity(0.35), width: 1.2),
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
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _emerald,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAr ? 'كيف يمكننا مساعدتك؟' : 'How can we help you?',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _slate,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isAr
                              ? 'فريق دعم سبورجو جاهز لمساعدتك والرد على استفساراتك في أسرع وقت.'
                              : 'Our Spurgo support team is here to help and respond to your inquiries promptly.',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: _muted,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _emerald,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.schedule_rounded, size: 12, color: Colors.white),
                              const SizedBox(width: 5),
                              Text(
                                _isAr ? 'متوسط الرد خلال 24 ساعة' : 'Typical response within 24h',
                                style: GoogleFonts.cairo(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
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
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3.5,
          height: 14,
          decoration: BoxDecoration(
            color: _orange,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: _slate,
          ),
        ),
      ],
    );
  }

  /// [web]: inside the desktop section, which already has the box and the title.
  Widget _buildTicketCard({bool web = false}) {
    final topics = _topics;
    return Container(
      padding: web ? EdgeInsets.zero : const EdgeInsets.all(14),
      decoration: web ? null : BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _border, width: 1.2),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_submittedBannerVisible) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _emerald.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _emerald,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _isAr
                            ? 'تم استلام رسالتك بنجاح! سيتواصل معك فريق الدعم قريباً.'
                            : 'Message received! Our support team will get back to you soon.',
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF065F46),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              _isAr ? 'اختر الموضوع' : 'Select a Topic',
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _slate,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(topics.length, (i) {
                final selected = _selectedTopicIndex == i;
                return InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedTopicIndex = i);
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? _orange : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: selected ? _orange : _border,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      topics[i],
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : const Color(0xFF475569),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            Text(
              _tr('issue_description_label', 'Issue Description', 'تفاصيل المشكلة أو الاستفسار'),
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _slate,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _messageCtrl,
              minLines: 4,
              maxLines: 6,
              style: GoogleFonts.cairo(fontSize: 13, color: _slate),
              decoration: InputDecoration(
                hintText: _tr(
                  'issue_description_hint',
                  'Write your question or describe the issue in detail...',
                  'اكتب استفسارك أو صف المشكلة بالتفصيل ليتمكن فريقنا من مساعدتك...',
                ),
                hintStyle: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF94A3B8)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: _orange, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFEF4444)),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return _tr(
                    'issue_empty_error',
                    'Please describe your issue before submitting',
                    'يرجى كتابة تفاصيل المشكلة أو الاستفسار أولاً',
                  );
                }
                if (value.trim().length < 6) {
                  return _isAr
                      ? 'يرجى كتابة تفاصيل أوضح (6 أحرف على الأقل)'
                      : 'Please enter at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: web ? 220 : double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitSupportTicket,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  disabledBackgroundColor: _orange.withOpacity(0.6),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.send_rounded, size: 17, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            _isAr ? 'إرسال إلى الدعم' : 'Send to Support',
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqList() {
    final faqs = _faqs;
    return Column(
      children: List.generate(faqs.length, (i) {
        final item = faqs[i];
        final isExpanded = _expandedFaqIndex == i;
        return Padding(
          padding: EdgeInsets.only(bottom: i == faqs.length - 1 ? 0 : 8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isExpanded ? _orange.withOpacity(0.45) : _border,
                width: 1.2,
              ),
            ),
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _expandedFaqIndex = isExpanded ? null : i);
              },
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: isExpanded ? _orange : _blue,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.question,
                            style: GoogleFonts.cairo(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w800,
                              color: _slate,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 160),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: isExpanded ? _orange : _muted,
                          ),
                        ),
                      ],
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsetsDirectional.only(top: 10, start: 36),
                        child: Text(
                          item.answer,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: _muted,
                            height: 1.55,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      crossFadeState:
                          isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 180),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildContactAndLegalCard(bool isRtl) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _border, width: 1.2),
      ),
      child: Column(
        children: [
          // Email Support Row
          InkWell(
            onTap: _launchEmail,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _blue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.email_outlined, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAr ? 'البريد الإلكتروني للدعم' : 'Support Email',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _slate,
                            height: 1.25,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            _supportEmail,
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              color: _muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: _copyEmail,
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.copy_rounded, size: 13, color: _slate),
                          const SizedBox(width: 4),
                          Text(
                            _isAr ? 'نسخ' : 'Copy',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _slate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          _buildNavRow(
            icon: Icons.shield_outlined,
            iconColor: const Color(0xFF6366F1),
            title: _tr('privacy_policy', 'Privacy Policy', 'سياسة الخصوصية'),
            isRtl: isRtl,
            onTap: () => Get.toNamed(AppRoutes.privacy),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          _buildNavRow(
            icon: Icons.article_outlined,
            iconColor: const Color(0xFF0EA5E9),
            title: _tr('terms_and_conditions', 'Terms & Conditions', 'الشروط والأحكام'),
            isRtl: isRtl,
            isLast: true,
            onTap: () => Get.toNamed(AppRoutes.terms),
          ),
        ],
      ),
    );
  }

  Widget _buildNavRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool isRtl,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: isLast ? const BorderRadius.vertical(bottom: Radius.circular(6)) : BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _slate,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
                border: Border.all(color: _border),
              ),
              child: Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    size: 16,
                    color: _muted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({
    required this.question,
    required this.answer,
  });
}
