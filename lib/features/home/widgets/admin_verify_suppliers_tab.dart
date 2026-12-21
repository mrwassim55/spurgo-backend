import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_api_service.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/services/libya_location_repository.dart';

class AdminVerifySuppliersTab extends StatefulWidget {
  const AdminVerifySuppliersTab({super.key});

  @override
  State<AdminVerifySuppliersTab> createState() => _AdminVerifySuppliersTabState();
}

class _AdminVerifySuppliersTabState extends State<AdminVerifySuppliersTab> {
  final AuthApiService _apiService = Get.find<AuthApiService>();
  final locRepo = Get.find<LibyaLocationRepository>();

  bool _isLoading = false;
  String? _errorMessage;
  List<UserModel> _pendingSuppliers = [];

  @override
  void initState() {
    super.initState();
    _fetchPendingSuppliers();
  }

  Future<void> _fetchPendingSuppliers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final result = await _apiService.getPendingSuppliers();
      if (result.isSuccess && result.data != null) {
        final list = (result.data as List).map((json) => UserModel.fromJson(json)).toList();
        if (mounted) setState(() { _pendingSuppliers = list; _isLoading = false; });
      } else {
        final is401 = result.statusCode == 401;
        if (mounted) setState(() {
          _isLoading = false;
          if (!is401) _errorMessage = result.error ?? 'فشل في تحميل حسابات الموردين المعلقة.';
        });
      }
    } catch (e) {
      if (mounted) setState(() {
        _isLoading = false;
        _errorMessage = 'حدث خطأ غير متوقع. اسحب للأسفل لإعادة المحاولة.';
      });
    }
  }

  Future<void> _approveSupplier(UserModel supplier) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF16A34A), size: 22),
            ),
            const SizedBox(width: 10),
            Text(
              'اعتماد حساب المورد',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF0F172A)),
            ),
          ],
        ),
        content: Text(
          'هل أنت تأكد من اعتماد حساب المورد "${supplier.fullName}" (${supplier.companyName ?? "مورد"})؟ سيتمكن من تسجيل الدخول وتقديم العروض للعملاء.',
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
                  onPressed: () => Get.back(result: false),
                  child: Text(
                    'إلغاء',
                    style: GoogleFonts.cairo(color: const Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => Get.back(result: true),
                  child: Text(
                    'اعتماد الحساب',
                    style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final result = await _apiService.approveSupplier(supplier.id);
      if (result.isSuccess) {
        AppSnackbar.success('تم اعتماد وتوثيق حساب المورد بنجاح');
        if (mounted) {
          setState(() {
            _pendingSuppliers.removeWhere((s) => s.id == supplier.id);
          });
        }
      } else {
        AppSnackbar.error(result.error ?? 'فشل في اعتماد حساب المورد');
      }
    } catch (e) {
      AppSnackbar.error('فشلت العملية: $e');
    }
  }

  Future<void> _rejectSupplier(UserModel supplier) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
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
              child: const Icon(Icons.cancel_outlined, color: Color(0xFFEF4444), size: 22),
            ),
            const SizedBox(width: 10),
            Text(
              'رفض حساب المورد',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF0F172A)),
            ),
          ],
        ),
        content: Text(
          'هل أنت تأكد من رفض طلب حساب المورد "${supplier.fullName}"؟ سيبقى الحساب معطلاً.',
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
                  onPressed: () => Get.back(result: false),
                  child: Text(
                    'إلغاء',
                    style: GoogleFonts.cairo(color: const Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => Get.back(result: true),
                  child: Text(
                    'رفض الحساب',
                    style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final result = await _apiService.rejectSupplier(supplier.id);
      if (result.isSuccess) {
        AppSnackbar.success('تم رفض حساب المورد');
        if (mounted) {
          setState(() {
            _pendingSuppliers.removeWhere((s) => s.id == supplier.id);
          });
        }
      } else {
        AppSnackbar.error(result.error ?? 'فشل في رفض حساب المورد');
      }
    } catch (e) {
      AppSnackbar.error('فشلت العملية: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingWidget();
    }

    return RefreshIndicator(
      onRefresh: _fetchPendingSuppliers,
      color: const Color(0xFFFF7A00),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header stats container
            Container(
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
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: const Icon(Icons.verified_user_rounded, color: Color(0xFFFF7A00), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'التحقق من حسابات الموردين',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'مراجعة مستندات التوثيق لـ ${_pendingSuppliers.length} حساب مورد بانتظار الاعتماد',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: const Color(0xFF64748B),
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (_errorMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFEE2E2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton(
                      onPressed: _fetchPendingSuppliers,
                      child: Text(
                        'إعادة المحاولة',
                        style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            if (_pendingSuppliers.isEmpty && _errorMessage == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF16A34A), size: 52),
                    const SizedBox(height: 12),
                    Text(
                      'جميع حسابات الموردين موثوقة ومكتملة!',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'لا يوجد حالياً أي طلبات معلقة بانتظار مراجعة السجل التجاري والوثائق الضريبية.',
                      style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: CardRows(context, _pendingSuppliers.length).length,
                separatorBuilder: (context, index) => const SizedBox(height: 14),
                itemBuilder: CardRows(context, _pendingSuppliers.length).builder((context, index) {
                  final supplier = _pendingSuppliers[index];
                  final locationStr = [
                    locRepo.getCityName(supplier.region, supplier.city),
                    locRepo.getRegionName(supplier.region),
                  ].where((s) => s.isNotEmpty).join(', ');

                  final String phoneClean = (supplier.phoneNumber ?? '').replaceAll('+', '').trim();

                  return Container(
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
                        // Top info row: Avatar + Name + Status Badge inline
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFF16A34A).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFF16A34A).withOpacity(0.2)),
                              ),
                              child: const Icon(Icons.storefront_rounded, color: Color(0xFF16A34A), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      Text(
                                        supplier.fullName,
                                        style: GoogleFonts.cairo(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF7ED),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: const Color(0xFFFFEDD5)),
                                        ),
                                        child: Text(
                                          'بانتظار التوثيق',
                                          style: GoogleFonts.cairo(
                                            color: const Color(0xFFFF7A00),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    supplier.companyName ?? 'غير محدد اسم المحل / الشركة',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: const Color(0xFF64748B),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 12),

                        // Structured Key-Value Table Container
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              _buildDetailRow(Icons.mail_outline_rounded, 'البريد الإلكتروني', supplier.email),
                              if (phoneClean.isNotEmpty) ...[
                                const Divider(height: 12, color: Color(0xFFE2E8F0)),
                                _buildDetailRow(Icons.phone_outlined, 'رقم الهاتف', phoneClean),
                              ],
                              if (supplier.taxId != null && supplier.taxId!.isNotEmpty) ...[
                                const Divider(height: 12, color: Color(0xFFE2E8F0)),
                                _buildDetailRow(Icons.badge_outlined, 'الرقم الضريبي', supplier.taxId!),
                              ],
                              if (locationStr.isNotEmpty) ...[
                                const Divider(height: 12, color: Color(0xFFE2E8F0)),
                                _buildDetailRow(Icons.location_on_outlined, 'العنوان والمدينة', locationStr),
                              ],
                              const Divider(height: 12, color: Color(0xFFE2E8F0)),
                              _buildDetailRow(
                                Icons.calendar_today_outlined,
                                'تاريخ التسجيل',
                                DateFormat('yyyy-MM-dd').format(supplier.createdAt),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Tax & Verification Documents Section
                        Text(
                          'مستندات التوثيق والسجل التجاري:',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 8),

                        if (supplier.verificationDocuments.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFFEE2E2)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  'لم يتم رفع مستندات توثيق ضريبية حتى الآن.',
                                  style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFFEF4444), fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          )
                        else
                          SizedBox(
                            height: 80,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: supplier.verificationDocuments.length,
                              separatorBuilder: (context, i) => const SizedBox(width: 8),
                              itemBuilder: (context, docIndex) {
                                final docUrl = supplier.verificationDocuments[docIndex];
                                return GestureDetector(
                                  onTap: () {
                                    Get.dialog(
                                      Dialog(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'مستند التوثيق رقم ${docIndex + 1}',
                                                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.close),
                                                    onPressed: () => Get.back(),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(6),
                                                child: SafeNetworkImage(
                                                  url: docUrl,
                                                  width: double.infinity,
                                                  height: 300,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: SafeNetworkImage(
                                        url: docUrl,
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        const SizedBox(height: 16),

                        // Action Buttons Row
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _rejectSupplier(supplier),
                                icon: const Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFEF4444)),
                                label: Text(
                                  'رفض الحساب',
                                  style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFEF4444)),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _approveSupplier(supplier),
                                icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                                label: Text(
                                  'اعتماد وتوثيق الحساب',
                                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  elevation: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFFFEDD5)),
          ),
          child: Icon(icon, size: 13, color: const Color(0xFFFF7A00)),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B), fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF0F172A), fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
