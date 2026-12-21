import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/common_widgets.dart';
import 'package:intl/intl.dart';
import '../controllers/moderator_controller.dart';

class ModeratorFlagsTab extends StatelessWidget {
  final ModeratorController controller;

  const ModeratorFlagsTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => controller.loadReports(),
      color: const Color(0xFFFF7A00),
      child: Obx(() {
        if (controller.isReportsLoading.value && controller.reports.isEmpty) {
          return const LoadingWidget();
        }

        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: CardRows(context, controller.reports.isEmpty ? 2 : controller.reports.length + 1, header: 1, max: controller.reports.isEmpty ? 1 : 3).length,
          itemBuilder: CardRows(context, controller.reports.isEmpty ? 2 : controller.reports.length + 1, header: 1, max: controller.reports.isEmpty ? 1 : 3).builder((context, index) {
            if (index == 0) {
              // Top Header Card
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFEE2E2)),
                      ),
                      child: const Icon(Icons.report_gmailerrorred_rounded, color: Color(0xFFEF4444), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'البلاغات والانتهاكات',
                            style: GoogleFonts.cairo(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'مراجعة بلاغات المستخدمين، تذاكر الدعم الفني، والتعامل مع المحتوى المخالف',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: const Color(0xFF64748B),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            if (controller.reports.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF0FDF4),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 36),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'لا يوجد بلاغات نشطة',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'النظام سليم، لا توجد شكاوى أو بلاغات انتهاك معلقة في الوقت الحالي.',
                      style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            final report = controller.reports[index - 1];
            final reporter = report['reporter'] ?? {};
            final String targetType = (report['targetType'] ?? 'request').toString().toLowerCase();
            final String description = report['description'] ?? 'لا يوجد تفاصيل إضافية';
            final String rawDate = report['createdAt'] ?? '';
            final targetDetails = report['targetDetails'];

            String formattedDate = '';
            try {
              if (rawDate.isNotEmpty) {
                final date = DateTime.parse(rawDate);
                formattedDate = DateFormat('yyyy-MM-dd • h:mm a').format(date.toLocal());
              }
            } catch (_) {}

            final isSupport = targetType == 'support';
            final hasValidEmail = _isValidEmail(reporter['email']);
            final hasValidPhone = _isValidPhone(reporter['phoneNumber']);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Type Badge & Date Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _getBadgeBgColor(targetType),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: _getBadgeBorderColor(targetType)),
                        ),
                        child: Text(
                          _getBadgeLabel(targetType),
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _getBadgeTextColor(targetType),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 4),
                          Text(
                            formattedDate,
                            style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 12),

                  // Reporter Information Block
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSupport ? const Color(0xFFE0F2FE) : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          isSupport ? Icons.support_agent_rounded : Icons.report_problem_rounded,
                          color: isSupport ? const Color(0xFF0284C7) : const Color(0xFFEF4444),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'المُبَلِّغ: ${reporter['fullName'] ?? 'زائر'}',
                              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF0F172A)),
                            ),
                            if (hasValidEmail || hasValidPhone) ...[
                              const SizedBox(height: 2),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  if (hasValidEmail)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.email_outlined, size: 11, color: Color(0xFF64748B)),
                                          const SizedBox(width: 4),
                                          Text(
                                            reporter['email'].toString().trim(),
                                            style: GoogleFonts.cairo(fontSize: 10, color: const Color(0xFF475569)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (hasValidPhone)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.phone_outlined, size: 11, color: Color(0xFF64748B)),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatPhone(reporter['phoneNumber'].toString()),
                                            style: GoogleFonts.cairo(fontSize: 10, color: const Color(0xFF475569), fontWeight: FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Description / Message Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSupport ? const Color(0xFFF0F9FF) : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: isSupport ? const Color(0xFFBAE6FD) : const Color(0xFFFEE2E2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isSupport ? Icons.chat_bubble_outline_rounded : Icons.warning_amber_rounded,
                              size: 14,
                              color: isSupport ? const Color(0xFF0284C7) : const Color(0xFFEF4444),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isSupport ? 'الاتصال بالدعم الفني:' : 'سبب الإبلاغ عن المحتوى:',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSupport ? const Color(0xFF0284C7) : const Color(0xFFEF4444),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '"$description"',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSupport ? const Color(0xFF0369A1) : const Color(0xFF991B1B),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Reported Content Details Box (if targetType != 'support')
                  if (!isSupport) ...[
                    const SizedBox(height: 12),
                    if (targetDetails != null) ...[
                      Text(
                        'تفاصيل المنشور المبلغ عنه:',
                        style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (targetType == 'request') ...[
                              Text(
                                'المركبة: ${_cleanVehicleTitle(targetDetails)}',
                                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF0F172A)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'المطلب: ${_cleanCategoryText(targetDetails['category'])} - ${targetDetails['description'] ?? ''}',
                                style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
                              ),
                            ] else ...[
                              Text(
                                'العرض: ${_formatPrice(targetDetails['price'])} (${_getOfferConditionArabic(targetDetails['condition'])})',
                                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF0F172A)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'الوصف: ${targetDetails['description'] ?? ''}',
                                style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
                              ),
                            ],
                            const SizedBox(height: 8),
                            const Divider(height: 1, color: Color(0xFFE2E8F0)),
                            const SizedBox(height: 6),
                            Text(
                              'تم التقديم بواسطة: ${_cleanSubmittedBy(targetDetails['user'])}',
                              style: GoogleFonts.cairo(fontSize: 10, color: const Color(0xFF94A3B8)),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Center(
                          child: Text(
                            'ملاحظة: تم حذف المنشور الأصلي بالفعل من النظام.',
                            style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF94A3B8)),
                          ),
                        ),
                      ),
                    ],
                  ],

                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 12),

                  // Bottom Action Buttons Row
                  if (isSupport) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => controller.dismissReport(report['id']),
                        icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
                        label: Text(
                          'حل التذكرة وتحديدها كمكتملة',
                          style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => controller.dismissReport(report['id']),
                            icon: const Icon(Icons.done_all_rounded, color: Color(0xFF64748B), size: 16),
                            label: Text(
                              'تجاهل البلاغ',
                              style: GoogleFonts.cairo(color: const Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              backgroundColor: const Color(0xFFF8FAFC),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _confirmDeleteFlaggedItem(context, report['id'], targetType),
                            icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 16),
                            label: Text(
                              'حذف العنصر المخالف',
                              style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEF4444),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
        );
      }),
    );
  }

  bool _isValidEmail(dynamic email) {
    if (email == null) return false;
    final str = email.toString().trim();
    return str.isNotEmpty && str != 'test' && str != 'null' && str.contains('@');
  }

  bool _isValidPhone(dynamic phone) {
    if (phone == null) return false;
    final str = phone.toString().trim();
    if (str.isEmpty || str == 'test' || str == 'null') return false;
    final digits = str.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 6;
  }

  String _formatPhone(String raw) {
    if (raw.isEmpty) return '';
    final cleaned = raw.replaceAll('+', '').trim();
    if (cleaned.startsWith('218')) {
      return '0${cleaned.substring(3)}';
    }
    return cleaned;
  }

  String _cleanVehicleTitle(dynamic targetDetails) {
    if (targetDetails == null) return 'مركبة';
    final brand = (targetDetails['vehicleBrand'] ?? '').toString().trim();
    final model = (targetDetails['vehicleModel'] ?? '').toString().trim();
    if (brand.isEmpty && model.isEmpty) return 'مركبة';
    if (brand.toLowerCase() == model.toLowerCase()) {
      return brand.toUpperCase();
    }
    return '$brand $model'.trim();
  }

  String _cleanCategoryText(dynamic category) {
    final cat = (category ?? '').toString().trim();
    if (cat.contains('Body Parts') || cat.contains('أجزاء الهيكل')) return 'قطع وإكسسوارات الهيكل';
    if (cat.contains('Engine') || cat.contains('المحرك')) return 'قطع المحرك';
    if (cat.contains('Brakes') || cat.contains('Brake System') || cat.contains('الفرامل')) return 'نظام الفرامل';
    return cat.isEmpty ? 'قطع غيار' : cat;
  }

  String _cleanSubmittedBy(dynamic user) {
    if (user == null) return 'غير معروف';
    final name = (user['fullName'] ?? '').toString().trim();
    final email = (user['email'] ?? '').toString().trim();
    final cleanEmail = _isValidEmail(email) ? ' ($email)' : '';
    final cleanName = name.replaceAll('(test)', '').replaceAll('test', '').trim();
    return '${cleanName.isEmpty ? 'غير معروف' : cleanName}$cleanEmail';
  }

  String _formatPrice(dynamic priceVal) {
    if (priceVal == null) return '0 د.ل';
    final numVal = double.tryParse(priceVal.toString()) ?? 0;
    if (numVal == 0) return '0 د.ل';
    if (numVal == numVal.toInt()) {
      return '${numVal.toInt()} د.ل';
    }
    return '${numVal.toStringAsFixed(2)} د.ل';
  }

  Color _getBadgeBgColor(String targetType) {
    switch (targetType) {
      case 'support':
        return const Color(0xFFE0F2FE);
      case 'request':
        return const Color(0xFFFEF2F2);
      default:
        return const Color(0xFFFFF7ED);
    }
  }

  Color _getBadgeBorderColor(String targetType) {
    switch (targetType) {
      case 'support':
        return const Color(0xFFBAE6FD);
      case 'request':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFFFEDD5);
    }
  }

  Color _getBadgeTextColor(String targetType) {
    switch (targetType) {
      case 'support':
        return const Color(0xFF0284C7);
      case 'request':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFFF7A00);
    }
  }

  String _getBadgeLabel(String targetType) {
    switch (targetType) {
      case 'support':
        return 'تذكرة دعم فني';
      case 'request':
        return 'طلب مبلغ عنه';
      case 'offer':
        return 'عرض مبلغ عنه';
      default:
        return 'بلاغ مخالفة';
    }
  }

  String _getOfferConditionArabic(dynamic condition) {
    switch (condition?.toString().toLowerCase()) {
      case 'new':
        return 'جديد';
      case 'used':
        return 'مستعمل';
      default:
        return condition?.toString() ?? 'جديد';
    }
  }

  void _confirmDeleteFlaggedItem(BuildContext context, String reportId, String targetType) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 22),
              ),
              const SizedBox(width: 10),
              Text(
                'حذف المنشور المخالف',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          content: Text(
            'هل أنت تأكد من حذف هذا المنشور نهائياً من التطبيق بسبب المخالفة؟',
            style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF475569), height: 1.4),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      backgroundColor: const Color(0xFFF8FAFC),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'إلغاء',
                      style: GoogleFonts.cairo(color: const Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      controller.deleteReportedItem(reportId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text(
                      'تأكيد الحذف',
                      style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
