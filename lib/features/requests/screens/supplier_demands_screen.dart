import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/requests_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../models/accessory_request_model.dart';
import '../../../core/widgets/common_widgets.dart';
import 'supplier_requests_search_screen.dart';
import 'package:flutter/services.dart';
import '../../../core/utils/car_data.dart';

import '../../../core/widgets/spurgo_top_bar.dart';

class SupplierDemandsScreen extends StatelessWidget {
  const SupplierDemandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : Get.put(RequestsController());
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    // Fetch latest requests on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      requestsController.fetchAllRequests();
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: const SpurgoTopBar(
          backgroundColor: Colors.white,
          showBottomBorder: true,
        ),
        body: Column(
          children: [
            // Header Page Title + Search Bar CTA
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'demands'.tr,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF0F172A),
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => Get.to(() => const SupplierRequestsSearchScreen()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, color: Color(0xFF3B82F6), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'search_placeholder'.tr,
                              style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          
          // Specialization Matching Banner
          Container(
            color: Colors.white,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Obx(() {
              final user = authController.currentUser.value;
              final specs = getLocalizedSpecializations(user?.specializations);
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEFF6FF), Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFDBEAFE), width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDBEAFE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF2563EB), size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'relevant_demands_desc'.trParams({'specs': specs}),
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          color: const Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // List of demands
          Expanded(
            child: Obx(() {
              final matched = requestsController.matchedRequests;
              final isLoading = requestsController.isLoading.value;

              if (isLoading && matched.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
                );
              }

              if (matched.isEmpty) {
                return _buildEmptyState(
                  icon: Icons.auto_awesome_motion_outlined,
                  title: 'no_relevant_demands_title'.tr,
                  subtitle: 'no_relevant_demands_subtitle'.tr,
                  onRefresh: () => requestsController.fetchAllRequests(),
                );
              }

              return RefreshIndicator(
                color: const Color(0xFFFF7A00),
                onRefresh: () => requestsController.fetchAllRequests(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: matched.length,
                  itemBuilder: (context, index) {
                    final request = matched[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildRequestItem(context, request),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required Future<void> Function() onRefresh,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFFFF7A00), size: 44),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.cairo(
                color: const Color(0xFF64748B),
                fontSize: 12,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(
                'refresh'.tr,
                style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestItem(BuildContext context, AccessoryRequest request) {
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());
    final user = authController.currentUser.value;
    final specsList = (user?.specializations ?? '')
        .toLowerCase()
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final isCategoryMatch = specsList.contains(request.category.toLowerCase().trim());
    final isLocal = (user?.city ?? '').toLowerCase().trim().contains(request.city.toLowerCase().trim());
    final accentColor = isLocal
        ? const Color(0xFF10B981)
        : (isCategoryMatch ? const Color(0xFF2563EB) : const Color(0xFF3B82F6));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          children: [
            // Top Accent Border Bar
            Container(
              height: 3,
              width: double.infinity,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3.2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Thumbnail Container
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SafeNetworkImage(
                    url: request.imageUrl,
                    width: 54,
                    height: 54,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(4),
                    fallbackIcon: Icons.build_circle_rounded,
                    iconColor: const Color(0xFF3B82F6),
                    iconSize: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            request.category.tr,
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isLocal
                                ? const Color(0xFFF0FDF4)
                                : (isCategoryMatch ? const Color(0xFFEFF6FF) : const Color(0xFFF5F3FF)),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: isLocal
                                  ? const Color(0xFFBBF7D0)
                                  : (isCategoryMatch ? const Color(0xFFBFDBFE) : const Color(0xFFDDD6FE)),
                            ),
                          ),
                          child: Text(
                            isLocal ? 'local_deal'.tr : (isCategoryMatch ? 'direct_match'.tr : 'suggested'.tr),
                            style: GoogleFonts.cairo(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: isLocal
                                  ? const Color(0xFF16A34A)
                                  : (isCategoryMatch ? const Color(0xFF2563EB) : const Color(0xFF7C3AED)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${request.vehicleBrand} ${request.vehicleModel} (${request.vehicleYear})',
                      style: GoogleFonts.cairo(
                        color: const Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          Text(
            request.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              color: const Color(0xFF475569),
              fontSize: 12,
              height: 1.3,
            ),
          ),
          
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 13, color: Color(0xFFEF4444)),
              const SizedBox(width: 4),
              Text(
                request.city,
                style: GoogleFonts.cairo(
                  color: const Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (request.vehicleEngine.isNotEmpty) ...[
                Text(
                  '${'engine'.tr}: ${request.vehicleEngine}',
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF94A3B8),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          
          const SizedBox(height: 12),
          if (request.targetStatus == 'offered') ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '#${request.ref} · ${'target_status_offered'.tr}',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(color: const Color(0xFF059669), fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Action Buttons Row
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Get.toNamed(
                      AppRoutes.createOfferStep4,
                      arguments: {
                        'requestId': request.id,
                        'request': request,
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'send_offer'.tr,
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 11.5),
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.send_rounded, size: 13),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Get.toNamed(
                      AppRoutes.requestDetails,
                      arguments: request,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF475569),
                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'view_request_details'.tr,
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 11.5),
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.visibility_rounded, size: 13),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ],
),
),
);
}
}
