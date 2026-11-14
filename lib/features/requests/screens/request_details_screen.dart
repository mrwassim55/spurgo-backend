import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../routes/app_routes.dart';
import '../models/accessory_request_model.dart';
import '../../auth/services/auth_api_service.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../offers/screens/recommended_offers_screen.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/app_snackbar.dart';
import '../controllers/requests_controller.dart';

class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({super.key});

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
    AccessoryRequest? req;
    if (rawArg is AccessoryRequest) {
      req = rawArg;
    } else if (rawArg is Map) {
      if (rawArg['request'] is AccessoryRequest) {
        req = rawArg['request'] as AccessoryRequest;
      } else {
        try {
          req = AccessoryRequest.fromJson(Map<String, dynamic>.from(rawArg));
        } catch (_) {}
      }
    }

    if (req == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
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
                  child: Center(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        ((Get.locale?.languageCode ?? 'ar').startsWith('ar'))
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                        color: const Color(0xFF0F172A),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            _tr('request_details', 'Request Details', 'تفاصيل الطلب'),
            style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Text(
            _tr('request_not_found', 'Request not found', 'تعذر العثور على معلومات الطلب'),
            style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF64748B)),
          ),
        ),
      );
    }

    final AccessoryRequest request = req;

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
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(
                      ((Get.locale?.languageCode ?? 'ar').startsWith('ar'))
                          ? Icons.chevron_right_rounded
                          : Icons.chevron_left_rounded,
                      color: const Color(0xFF0F172A),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          _tr('request_details', 'Request Details', 'تفاصيل الطلب'),
          style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined, color: Color(0xFF94A3B8), size: 20),
            tooltip: _tr('flag_as_suspicious', 'Report Issue', 'الإبلاغ عن الطلب'),
            onPressed: () => _showFlagDialog(context, 'request', request.id),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header
            _buildStatusHeader(request),
            const SizedBox(height: 16),

            if (request.imageUrl != null && request.imageUrl!.trim().isNotEmpty) ...[
              _buildSectionTitle(_tr('part_photos', 'Part Photo', 'صورة القطعة المطلوبة')),
              const SizedBox(height: 8),
              SafeNetworkImage(
                url: request.imageUrl,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(6),
                fallbackIcon: Icons.build_circle_rounded,
                iconColor: const Color(0xFFFF7A00),
              ),
              const SizedBox(height: 16),
            ],

            if (request.vehicleImageUrl != null && request.vehicleImageUrl!.trim().isNotEmpty) ...[
              _buildSectionTitle(_tr('car_photo', 'Car Photo', 'صورة السيارة')),
              const SizedBox(height: 8),
              SafeNetworkImage(
                url: request.vehicleImageUrl,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(6),
                fallbackIcon: Icons.directions_car_rounded,
                iconColor: const Color(0xFF2563EB),
              ),
              const SizedBox(height: 16),
            ],

            // Part Details
            _buildSectionTitle(_tr('part_required', 'Requested Part', 'القطعة المطلوبة')),
            const SizedBox(height: 8),
            _buildInfoCard(
              icon: Icons.settings_input_component_rounded,
              title: _formatCategoryLabel(request.category),
              subtitle: request.description.isNotEmpty ? request.description : _tr('no_description', 'No description provided', 'لا يوجد وصف إضافي'),
              isLarge: true,
            ),
            if (request.quantity > 1) _buildDetailRow('quantity'.tr, '${request.quantity}', icon: Icons.numbers_rounded),
            if ((request.partNumber ?? '').isNotEmpty) _buildDetailRow('part_number'.tr, request.partNumber!, icon: Icons.qr_code_rounded),
            if (request.offersDeadline != null && request.status == 'pending')
              _buildDetailRow('offers_until'.tr, DateFormat('dd/MM • hh:mm a').format(request.offersDeadline!.toLocal()), icon: Icons.timer_outlined),
            const SizedBox(height: 16),

            // Vehicle Specs
            _buildSectionTitle(_tr('vehicle_specs', 'Vehicle Specifications', 'مواصفات المركبة')),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              ),
              child: Column(
                children: [
                  _buildDetailRow(_tr('vehicle_type', 'Vehicle Type', 'نوع المركبة'), request.vehicleType.toLowerCase().tr, icon: Icons.directions_car_filled_rounded),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailRow(_tr('origin', 'Origin Country', 'بلد المنشأ'), request.manufactureCountry.tr, icon: Icons.public_rounded),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailRow(_tr('brand', 'Brand', 'العلامة التجارية'), request.vehicleBrand, icon: Icons.directions_car_rounded),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailRow(_tr('model', 'Model', 'الطراز'), request.vehicleModel, icon: Icons.minor_crash_rounded),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailRow(_tr('year', 'Year', 'سنة الصنع'), request.vehicleYear, icon: Icons.calendar_today_rounded),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailRow(_tr('engine', 'Engine Capacity', 'سعة المحرك'), request.vehicleEngine, icon: Icons.build_circle_rounded),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildDetailRow(
                    _tr('fuel', 'Fuel Type', 'نوع الوقود'),
                    request.fuelType == 'Hybrid/EV' ? _tr('hybrid_ev', 'Hybrid / EV', 'هايبرد / كهرباء') : request.fuelType.toLowerCase().tr,
                    icon: Icons.local_gas_station_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Logistics
            _buildSectionTitle(_tr('delivery_location', 'Delivery Location', 'موقع التوصيل')),
            const SizedBox(height: 8),
            (() {
              final locRepo = Get.find<LibyaLocationRepository>();
              final cityName = locRepo.getCityName(request.region, request.city);
              final regionName = locRepo.getRegionName(request.region);
              return _buildInfoCard(
                icon: Icons.location_on_rounded,
                title: cityName.isNotEmpty ? cityName : request.city,
                subtitle: regionName.isNotEmpty ? regionName : (request.region ?? ''),
              );
            })(),
            const SizedBox(height: 24),

            // Store actions: send an offer, decline, or mark not available (client doc §7)
            if (Get.find<AuthController>().currentUser.value?.role == 'supplier') ...[
              _buildSupplierActions(request),
              const SizedBox(height: 20),
            ],

            // Action Button for Customers
            if (Get.find<AuthController>().currentUser.value?.role != 'supplier') ...[
              Obx(() {
                final offersController = Get.find<OffersController>();
                final requestOffers = offersController.customerOffers
                    .where((o) => o.requestId == request.id)
                    .toList();
                final offersCount = requestOffers.length;
                return SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => Get.to(() => RecommendedOffersScreen(requestId: request.id)),
                    icon: const Icon(Icons.local_offer_rounded, size: 18, color: Colors.white),
                    label: Text(
                      offersCount > 0 
                          ? '${_tr('view_offers', 'View Offers', 'عرض العروض')} ($offersCount)' 
                          : _tr('view_offers', 'View Offers', 'عرض العروض'),
                      style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(AccessoryRequest request) {
    final shortId = request.id.length > 8 ? request.id.substring(0, 8).toUpperCase() : request.id.toUpperCase();
    final isPending = request.status == 'pending';
    final statusColor = isPending ? const Color(0xFFFF7A00) : const Color(0xFF059669);
    final statusBgColor = isPending ? const Color(0xFFFFF7ED) : const Color(0xFFECFDF5);
    final statusLabel = isPending ? _tr('pending', 'Pending', 'قيد الانتظار') : _tr('completed', 'Completed', 'مكتمل');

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
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_tr('id_prefix', 'Ref Code:', 'المعرف:')} $shortId',
                          style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          DateFormat('MMMM dd, yyyy • hh:mm a').format(request.createdAt),
                          style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      statusLabel,
                      style: GoogleFonts.cairo(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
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

  Widget _buildSupplierActions(AccessoryRequest request) {
    final answered = request.targetStatus != null && request.targetStatus != 'pending';
    if (answered || request.status != 'pending') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'target_status_${request.targetStatus ?? request.status}'.tr,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: const Color(0xFF334155)),
        ),
      );
    }

    Future<void> respond(String action) async {
      final ok = await Get.find<RequestsController>().respondToRequest(request.id, action);
      if (ok) {
        Get.back();
        AppSnackbar.success('response_sent'.tr);
      } else {
        AppSnackbar.error('response_failed'.tr);
      }
    }

    final outlined = OutlinedButton.styleFrom(
      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      minimumSize: const Size.fromHeight(42),
    );
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            onPressed: () => Get.toNamed(
              AppRoutes.createOfferStep4,
              arguments: {'requestId': request.id, 'request': request},
            ),
            icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
            label: Text(
              _tr('send_offer_part', 'Send Quote / Offer', 'تقديم عرض لهذا الطلب'),
              style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: outlined,
                onPressed: () => respond('unavailable'),
                child: Text('part_unavailable'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: outlined,
                onPressed: () => respond('decline'),
                child: Text('decline_request'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: const Color(0xFFDC2626))),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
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
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: const Color(0xFFFF7A00)),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.w600, fontSize: 12.5),
              ),
            ],
          ),
          Text(
            value,
            textAlign: TextAlign.end,
            style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: const Color(0xFF0F172A), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required IconData icon, required String title, required String subtitle, bool isLarge = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: isLarge ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFFEDD5)),
            ),
            child: Icon(icon, color: const Color(0xFFFF7A00), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF64748B), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFlagDialog(BuildContext context, String type, String id) {
    final descriptionController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          title: Row(
            children: [
              const Icon(Icons.flag_outlined, color: Color(0xFFEF4444), size: 22),
              const SizedBox(width: 8),
              Text(
                _tr('report_submission', 'Report Request', 'الإبلاغ عن الطلب'),
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tr('report_desc', 'Please enter a description for your report.', 'يرجى تقديم سبب أو وصف للإبلاغ عن هذا الطلب.'),
                style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF64748B), height: 1.4),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                style: GoogleFonts.cairo(fontSize: 13),
                decoration: InputDecoration(
                  hintText: _tr('report_hint', 'Describe the issue...', 'اكتب سبب الإبلاغ هنا...'),
                  hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                _tr('cancel', 'Cancel', 'إلغاء'),
                style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final desc = descriptionController.text.trim();
                Navigator.pop(context);
                
                final apiService = Get.find<AuthApiService>();
                final result = await apiService.submitReport(
                  targetType: type,
                  targetId: id,
                  description: desc.isNotEmpty ? desc : null,
                );

                if (result.isSuccess) {
                  Get.snackbar(
                    _tr('report_submitted_title', 'Report Sent', 'تم إرسال البلاغ'),
                    _tr('report_submitted_desc', 'Thank you. We will review this item shortly.', 'شكراً لك، سيتم مراجعة البلاغ من الفريق المختص.'),
                    backgroundColor: const Color(0xFFFF7A00),
                    colorText: Colors.white,
                  );
                } else {
                  Get.snackbar(
                    _tr('error', 'Error', 'خطأ'),
                    result.error ?? _tr('failed_submit_report', 'Failed to submit report', 'فشل في إرسال البلاغ'),
                    backgroundColor: const Color(0xFFEF4444),
                    colorText: Colors.white,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: Text(
                _tr('submit', 'Submit', 'إرسال البلاغ'),
                style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}
