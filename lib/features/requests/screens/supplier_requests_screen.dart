import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/requests_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../models/accessory_request_model.dart';
import 'supplier_requests_search_screen.dart';
import '../../../core/widgets/common_widgets.dart';

class SupplierRequestsScreen extends StatelessWidget {
  const SupplierRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : Get.put(RequestsController());

    // Fetch on screen mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      requestsController.fetchAllRequests();
      requestsController.fetchMyRequests();
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Text(
          'requests_hub'.tr,
          style: GoogleFonts.cairo(
            color: const Color(0xFFFF7A00),
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar CTA
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: GestureDetector(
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
                    const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 18),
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
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Live Content Area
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
                  icon: Icons.explore_off_outlined,
                  title: 'no_relevant_requests'.tr,
                  subtitle: 'relevant_requests_empty_desc'.tr,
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
                      child: _buildRequestItem(context, request, isMatchedType: true),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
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
          ],
        ),
      ),
    );
  }

  Widget _buildRequestItem(BuildContext context, AccessoryRequest request, {required bool isMatchedType}) {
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

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    fallbackIcon: Icons.build_circle_outlined,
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        if (isMatchedType)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isLocal
                                  ? const Color(0xFFF0FDF4)
                                  : (isCategoryMatch ? const Color(0xFFF0FDF4) : const Color(0xFFFFF7ED)),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: isLocal
                                    ? const Color(0xFFBBF7D0)
                                    : (isCategoryMatch ? const Color(0xFFBBF7D0) : const Color(0xFFFFEDD5)),
                              ),
                            ),
                            child: Text(
                              isLocal ? 'local_deal'.tr : (isCategoryMatch ? 'direct_match'.tr : 'suggested'.tr),
                              style: GoogleFonts.cairo(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: isLocal
                                    ? const Color(0xFF16A34A)
                                    : (isCategoryMatch ? const Color(0xFF16A34A) : const Color(0xFFFF7A00)),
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
              const Icon(Icons.location_on_rounded, size: 13, color: Color(0xFFFF7A00)),
              const SizedBox(width: 4),
              Text(
                request.city,
                style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              if (request.vehicleEngine.isNotEmpty) ...[
                Text(
                  '${'engine'.tr}: ${request.vehicleEngine}',
                  style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ],
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Action Buttons
          isMatchedType
              ? Builder(
                  builder: (_) {
                    final hasOffered = request.targetStatus != null &&
                        request.targetStatus != 'pending';
                    return Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: hasOffered
                                ? null
                                : () {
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
                              disabledBackgroundColor: const Color(0xFFE2E8F0),
                              disabledForegroundColor: const Color(0xFF94A3B8),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              minimumSize: const Size(0, 36),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    hasOffered
                                        ? 'target_status_offered'.tr
                                        : 'send_offer'.tr,
                                    style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11.5),
                                    maxLines: 1,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  hasOffered
                                      ? Icons.check_circle_rounded
                                      : Icons.send_rounded,
                                  size: 13,
                                ),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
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
                );
              },
            )
              : OutlinedButton(
                  onPressed: () {
                    Get.toNamed(
                      AppRoutes.requestDetails,
                      arguments: request,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF475569),
                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                    minimumSize: const Size(double.infinity, 38),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: Text('view_request_details'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
        ],
      ),
    );
  }
}
