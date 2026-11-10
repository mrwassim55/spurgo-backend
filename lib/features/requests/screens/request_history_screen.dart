import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../controllers/requests_controller.dart';
import '../models/accessory_request_model.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class RequestHistoryScreen extends GetView<RequestsController> {
  const RequestHistoryScreen({super.key});

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  String _formatCategoryLabel(String category) {
    switch (category) {
      case 'Accessories':
      case 'كماليات':
        return _tr('Accessories', 'Accessories & Extras', 'كماليات وإكسسوارات');
      case 'Engine Parts':
      case 'قطع المحرك':
        return _tr('Engine Parts', 'Engine Parts', 'قطع المحرك');
      case 'Body Parts':
      case 'قطع الهيكل':
        return _tr('Body Parts', 'Body Parts', 'قطع الهيكل والفيبر');
      case 'Brake System':
      case 'نظام المكابح':
        return _tr('Brake System', 'Brake System', 'نظام المكابح والفرامل');
      case 'Suspension':
      case 'نظام التعليق':
        return _tr('Suspension', 'Suspension', 'نظام التعليق والمساعدات');
      case 'Electrical':
      case 'الكهرباء':
        return _tr('Electrical', 'Electrical Parts', 'الكهرباء والحساسات');
      default:
        return _tr(category, category, category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dynamic rawArg = Get.arguments;
    final Map<String, dynamic>? arguments = rawArg is Map<String, dynamic>
        ? rawArg
        : (rawArg is Map ? Map<String, dynamic>.from(rawArg) : null);
    final filterStatus = arguments?['filterStatus'];
    final String titleText = filterStatus == 'pending'
        ? _tr('track_requests', 'Track Requests', 'متابعة الطلبات')
        : _tr('requests_history_title', 'Requests History', 'سجل الطلبات');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: SpurgoTopBar(
        showBackButton: Navigator.canPop(context),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Screen Title Bar
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Text(
              titleText,
              style: GoogleFonts.cairo(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w900,
                fontSize: 19,
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
        if (controller.isLoading.value && controller.myRequests.isEmpty) {
          return const LoadingWidget();
        }

        final filteredRequests = filterStatus == 'pending'
            ? controller.myRequests.where((req) => req.status == 'pending').toList()
            : controller.myRequests;

        if (filteredRequests.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchMyRequests(),
          color: const Color(0xFFFF7A00),
          child: Column(
            children: [
              // Top Summary Stat Pills Bar
              _buildStatsHeader(controller.myRequests),

              // Pro-Tip Banner Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: _buildProTipBannerCard(),
              ),

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredRequests.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final request = filteredRequests[index];
                    return _buildRequestCard(request);
                  },
                ),
              ),
            ],
          ),
        );
      }),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomCreateBar(),
    );
  }

  Widget _buildProTipBannerCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFCD34D)),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFD97706),
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('pro_tip', 'Pro Tip', 'نصيحة محترفة'),
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  _tr(
                    'pro_tip_history_desc',
                    'You can track incoming offers and chat directly with suppliers by tapping on the request details!',
                    'يمكنك متابعة العروض الواردة والتواصل المباشر مع الموردين بمجرد الضغط على تفاصيل الطلب!',
                  ),
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    color: const Color(0xFF78350F),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCreateBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Colors.white),
            label: Text(
              _tr('create_new_request_btn', 'Create New Request', 'طلب قطعة غيار جديدة الان'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader(List<AccessoryRequest> requests) {
    final totalCount = requests.length;
    final pendingCount = requests.where((r) => r.status == 'pending').length;
    final completedCount = requests.where((r) => r.status != 'pending').length;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          _buildStatTile(
            icon: Icons.history_rounded,
            iconBgColor: const Color(0xFFEFF6FF),
            iconColor: const Color(0xFF2563EB),
            title: _tr('total_requests', 'Total', 'إجمالي الطلبات'),
            count: '$totalCount',
          ),
          const SizedBox(width: 8),
          _buildStatTile(
            icon: Icons.hourglass_top_rounded,
            iconBgColor: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            title: _tr('pending_requests', 'Pending', 'قيد الانتظار'),
            count: '$pendingCount',
          ),
          const SizedBox(width: 8),
          _buildStatTile(
            icon: Icons.check_circle_rounded,
            iconBgColor: const Color(0xFFECFDF5),
            iconColor: const Color(0xFF059669),
            title: _tr('completed_requests', 'Offers', 'عروض وردت'),
            count: '$completedCount',
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String count,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(icon, size: 12, color: iconColor),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              count,
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  size: 48,
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _tr('no_active_requests', 'No Requests Found', 'لا توجد طلبات سابقة'),
                style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 6),
              Text(
                _tr('active_requests_empty_desc', 'You haven\'t posted any part requests yet. Create a request to start receiving supplier offers.', 'لم تقم بإنشاء أي طلبات لقطع الغيار حتى الآن. أنشئ طلبك الأول لبدء تلقي العروض.'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF64748B), height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Colors.white),
                  label: Text(
                    _tr('add_new_request', 'Create New Request', 'إضافة طلب جديد الان'),
                    style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard(AccessoryRequest request) {
    final formattedCategory = _formatCategoryLabel(request.category);
    final vehicleText = '${request.vehicleBrand} ${request.vehicleModel} ${request.vehicleYear.isNotEmpty ? "(${request.vehicleYear})" : ""}';

    final topGradient = request.status == 'completed'
        ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
        : const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF3B82F6)]);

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
                decoration: BoxDecoration(gradient: topGradient),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
                splashColor: const Color(0xFF2563EB).withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SafeNetworkImage(
                            url: request.imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            borderRadius: BorderRadius.circular(6),
                            fallbackIcon: Icons.directions_car_filled_rounded,
                            iconSize: 26,
                            iconColor: const Color(0xFF2563EB),
                            backgroundColor: const Color(0xFFEFF6FF),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formattedCategory,
                                  style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 15, color: const Color(0xFF0F172A)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  vehicleText,
                                  style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12.5, fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildStatusBadge(request),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => _confirmDelete(request),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 16),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 13, color: Color(0xFF94A3B8)),
                              const SizedBox(width: 6),
                              Text(
                                DateFormat('MMM dd, yyyy').format(request.createdAt),
                                style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11.5, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFDBEAFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _tr('view_details_offers', 'Details & Offers', 'التفاصيل والعروض'),
                                  style: GoogleFonts.cairo(color: const Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 11.5),
                                ),
                                const SizedBox(width: 4),
                                const Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Icon(Icons.chevron_left_rounded, size: 14, color: Color(0xFF2563EB)),
                                ),
                              ],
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
        ),
      ),
    );
  }

  void _confirmDelete(AccessoryRequest request) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444)),
            const SizedBox(width: 8),
            Text(
              _tr('delete_request_dialog_title', 'Delete Request', 'حذف الطلب'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Text(
          _tr('delete_request_dialog_desc', 'Are you sure you want to delete this request? This action cannot be undone.', 'هل أنت متأكد من رغبتك في حذف هذا الطلب؟ لا يمكن التراجع عن هذا الإجراء.'),
          style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF64748B), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              _tr('cancel', 'Cancel', 'إلغاء'),
              style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            onPressed: () async {
              Get.back();
              await controller.deleteRequest(request.id);
            },
            child: Text(
              _tr('delete', 'Delete', 'حذف'),
              style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(AccessoryRequest request) {
    final stat = request.status.toLowerCase();
    Color color = const Color(0xFF7C3AED);
    Color bgColor = const Color(0xFFF5F3FF);
    Color borderColor = const Color(0xFFDDD6FE);
    String label = _tr('pending', 'Pending', 'قيد الانتظار');

    if (stat == 'completed') {
      color = const Color(0xFF059669);
      bgColor = const Color(0xFFECFDF5);
      borderColor = const Color(0xFFA7F3D0);
      label = _tr('completed', 'Completed', 'مكتمل');
    } else if (stat == 'matched' || stat == 'accepted') {
      color = const Color(0xFF2563EB);
      bgColor = const Color(0xFFEFF6FF);
      borderColor = const Color(0xFFDBEAFE);
      label = _tr('matched', 'Matched', 'تمت المطابقة');
    } else {
      color = const Color(0xFF7C3AED);
      bgColor = const Color(0xFFF5F3FF);
      borderColor = const Color(0xFFDDD6FE);
      label = _tr('pending', 'Pending', 'قيد الانتظار');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(color: color, fontSize: 10.5, fontWeight: FontWeight.bold),
      ),
    );
  }
}
