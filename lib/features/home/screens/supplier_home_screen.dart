import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../requests/screens/supplier_requests_search_screen.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/controllers/offers_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class SupplierHomeScreen extends StatelessWidget {
  const SupplierHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.isRegistered<AuthController>() ? Get.find<AuthController>() : Get.put(AuthController());
    final requestsController = Get.isRegistered<RequestsController>() ? Get.find<RequestsController>() : Get.put(RequestsController());
    final offersController = Get.isRegistered<OffersController>() ? Get.find<OffersController>() : Get.put(OffersController());

    // Fetch latest requests and offers on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      requestsController.fetchAllRequests();
      offersController.fetchMyOffers();
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: _buildAppBar(context),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await requestsController.fetchAllRequests();
              await offersController.fetchMyOffers();
            },
          color: const Color(0xFFFF7A00),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                
                // Hero Supplier Welcome Banner
                Obx(() {
                  final user = authController.currentUser.value;
                  final name = user?.fullName ?? 'Gearhead Pro';
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: const Color(0xFFA7F3D0)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.verified_rounded, size: 12, color: Color(0xFF059669)),
                                        const SizedBox(width: 4),
                                        Text(
                                          user?.companyName ?? (senderRoleLabel(user?.role)),
                                          style: GoogleFonts.cairo(
                                            color: const Color(0xFF059669),
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0FDF4),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: const Color(0xFFBBF7D0)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 5,
                                          height: 5,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF16A34A),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'متصل الان',
                                          style: GoogleFonts.cairo(
                                            color: const Color(0xFF16A34A),
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${'hello'.tr}$name',
                                style: GoogleFonts.cairo(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'welcome_back_comma'.tr,
                                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
                          ),
                          child: const Center(
                            child: Icon(Icons.storefront_rounded, color: Color(0xFF2563EB), size: 28),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 14),
                // Categories Horizontal Chips
                _buildCategoryChips(),

                const SizedBox(height: 16),
                // Analytics Section
                Obx(() {
                  final totalAvailableRequests = requestsController.totalAvailableCount;
                  final todaysRequestsCount = requestsController.todaysRequestsCount;
                  final activeOffersCount = offersController.activeOffersCount;
                  final completedCount = offersController.completedOffersCount;

                  return Column(
                    children: [
                      _buildLargeStatsCard(totalAvailableRequests, todaysRequestsCount),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildSmallStatsCard(
                            title: 'active_offers'.tr,
                            value: '$activeOffersCount',
                            icon: Icons.local_offer_outlined,
                            iconColor: const Color(0xFF7C3AED),
                            iconBg: const Color(0xFFF5F3FF),
                            hasProgress: true,
                            onTap: () {
                              if (Get.isRegistered<DashboardController>()) {
                                Get.find<DashboardController>().changeIndex(2); // Track screen
                              }
                            },
                          ),
                          const SizedBox(width: 12),
                          _buildSmallStatsCard(
                            title: 'completed'.tr,
                            value: '$completedCount',
                            icon: Icons.check_circle_outline_rounded,
                            iconColor: const Color(0xFF16A34A),
                            iconBg: const Color(0xFFF0FDF4),
                            subtext: 'this_month'.tr,
                            subtextColor: const Color(0xFF16A34A),
                            onTap: () {
                              Get.toNamed(AppRoutes.manageOffers); // History of offers
                            },
                          ),
                        ],
                      ),
                    ],
                  );
                }),

                const SizedBox(height: 20),
                _buildNewRequestsSection(requestsController),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

  static String senderRoleLabel(String? role) {
    if (role == 'supplier') return 'certified_supplier'.tr;
    return 'customer_role'.tr;
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return const SpurgoTopBar(
      backgroundColor: Colors.white,
      showBottomBorder: true,
    );
  }

  Widget _buildCategoryChips() {
    final categories = [
      {
        'key': 'category_suspension',
        'icon': Icons.swap_vert_rounded,
        'color': const Color(0xFF0284C7),
        'bg': const Color(0xFFF0F9FF),
      },
      {
        'key': 'category_brake_systems',
        'icon': Icons.disc_full_rounded,
        'color': const Color(0xFFEF4444),
        'bg': const Color(0xFFFEF2F2),
      },
      {
        'key': 'category_engine_parts',
        'icon': Icons.settings_input_component_rounded,
        'color': const Color(0xFFFF7A00),
        'bg': const Color(0xFFFFF7ED),
      },
      {
        'key': 'category_transmission',
        'icon': Icons.tune_rounded,
        'color': const Color(0xFF8B5CF6),
        'bg': const Color(0xFFF5F3FF),
      },
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: categories.map((cat) {
          final keyStr = cat['key'] as String;
          final iconData = cat['icon'] as IconData;
          final color = cat['color'] as Color;
          final bg = cat['bg'] as Color;

          return GestureDetector(
            onTap: () {
              Get.to(
                () => const SupplierRequestsSearchScreen(),
                arguments: {'initialQuery': keyStr.tr},
              );
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.015),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(iconData, size: 14, color: color),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    keyStr.tr,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF334155),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLargeStatsCard(int count, int todaysCount) {
    return GestureDetector(
      onTap: () {
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().changeIndex(1); // Navigates to Demands screen
        }
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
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
                decoration: const BoxDecoration(
                  color: Color(0xFF2563EB),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFBFDBFE)),
                              ),
                              child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF2563EB), size: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'todays_requests'.tr,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF0F172A),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (count > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: const Color(0xFFBBF7D0)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF16A34A),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+$count طلب',
                                      style: GoogleFonts.cairo(
                                        color: const Color(0xFF16A34A),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        // Left Action Chevron
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF64748B), size: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1E3A8A),
                        fontFamily: GoogleFonts.cairo().fontFamily,
                        fontFamilyFallback: const ['Roboto', 'Arial', 'sans-serif'],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmallStatsCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    bool hasProgress = false,
    String? subtext,
    Color? subtextColor,
    VoidCallback? onTap,
  }) {
    final bgGradient = LinearGradient(
      colors: [iconBg.withOpacity(0.45), const Color(0xFFFFFFFF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final borderColor = iconColor.withOpacity(0.2);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: bgGradient,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: iconColor.withOpacity(0.04),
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
                    color: iconColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(3.2)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: iconBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: iconColor.withOpacity(0.2), width: 1),
                            ),
                            child: Icon(icon, size: 16, color: iconColor),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: iconBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: iconColor.withOpacity(0.25), width: 1),
                            ),
                            child: Icon(Icons.arrow_forward_ios_rounded, color: iconColor, size: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF334155),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: iconColor,
                          fontFamily: GoogleFonts.cairo().fontFamily,
                          fontFamilyFallback: const ['Roboto', 'Arial', 'sans-serif'],
                        ),
                      ),
                      if (hasProgress) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: 0.7,
                            backgroundColor: const Color(0xFFF1F5F9),
                            valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                            minHeight: 5,
                          ),
                        ),
                      ],
                      if (subtext != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Text(
                            subtext,
                            style: GoogleFonts.cairo(
                              color: subtextColor ?? const Color(0xFF16A34A),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNewRequestsSection(RequestsController requestsController) {
    return Obx(() {
      if (requestsController.isLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
          ),
        );
      }

      final requests = requestsController.availableRequests;
      if (requests.isEmpty) {
        return const SizedBox.shrink();
      }

      final displayRequests = requests.take(4).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                'new_requests'.tr,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Get.to(() => const SupplierRequestsSearchScreen()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'see_all'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 9, color: Color(0xFF64748B)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayRequests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final request = displayRequests[index];
              return _buildRequestCard(request);
            },
          ),
        ],
      );
    });
  }

  Widget _buildRequestCard(AccessoryRequest request) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          children: [
            // Top Accent Border Bar
            Container(
              height: 3,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF3B82F6),
                borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image Thumbnail Container
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: SafeNetworkImage(
                            url: request.imageUrl,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            borderRadius: BorderRadius.circular(4),
                            fallbackIcon: Icons.build_circle_rounded,
                            iconColor: const Color(0xFF3B82F6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Details Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    request.category.tr,
                                    style: GoogleFonts.cairo(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xFF0F172A),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _buildUrgencyBadge(request),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${request.vehicleBrand} ${request.vehicleModel} ${request.vehicleYear}',
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFF475569),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (request.description.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '• ${request.description}',
                                      style: GoogleFonts.cairo(
                                        color: const Color(0xFF64748B),
                                        fontSize: 11.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.person_outline_rounded, size: 13, color: Color(0xFF94A3B8)),
                                const SizedBox(width: 4),
                                Text(
                                  '${'requested_by'.tr}: ',
                                  style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 11),
                                ),
                                Expanded(
                                  child: Text(
                                    request.user?.fullName ?? 'Customer',
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFF334155),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () => Get.toNamed(AppRoutes.requestDetails, arguments: request),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.send_rounded, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            'view_respond'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildUrgencyBadge(AccessoryRequest request) {
    final urgent = _isUrgent(request);
    final label = urgent ? 'URGENT' : 'STANDARD';
    final textColor = urgent ? const Color(0xFFDC2626) : const Color(0xFF0284C7);
    final bgColor = urgent ? const Color(0xFFFEF2F2) : const Color(0xFFF0F9FF);
    final borderColor = urgent ? const Color(0xFFFECACA) : const Color(0xFFBAE6FD);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          color: textColor,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  bool _isUrgent(AccessoryRequest request) {
    final desc = request.description.toLowerCase();
    if (desc.contains('urgent') || desc.contains('asap') || desc.contains('emergency') || desc.contains('fast') || desc.contains('broken')) {
      return true;
    }
    return request.id.hashCode % 3 == 0;
  }
}
