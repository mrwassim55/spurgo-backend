import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/requests_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../models/accessory_request_model.dart';
import '../../../core/widgets/common_widgets.dart';

class SupplierRequestsSearchScreen extends StatelessWidget {
  const SupplierRequestsSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requestsController = Get.find<RequestsController>();

    // Reset search query when opening screen, unless an initialQuery argument is passed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dynamic rawArg = Get.arguments;
      final Map<String, dynamic>? args = rawArg is Map<String, dynamic>
          ? rawArg
          : (rawArg is Map ? Map<String, dynamic>.from(rawArg) : null);
      if (args != null && args.containsKey('initialQuery')) {
        final initialQuery = args['initialQuery'] as String;
        requestsController.supplierSearchController.text = initialQuery;
        requestsController.supplierSearchQuery.value = initialQuery;
        requestsController.debouncedSearchQuery.value = initialQuery;
      } else {
        requestsController.supplierSearchController.clear();
        requestsController.supplierSearchQuery.value = '';
        requestsController.debouncedSearchQuery.value = '';
      }
      requestsController.fetchAllRequests();
    });

    // Performance Optimization: Pre-calculate specsList & supplierCity once
    // instead of performing redundant string splits / map lookups inside ListView.builder builder.
    final user = Get.find<AuthController>().currentUser.value;
    final String specsString = user?.specializations ?? '';
    final specsList = specsString
        .toLowerCase()
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final supplierCity = (user?.city ?? '').toLowerCase().trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFFFF7A00)),
        title: TextField(
          controller: requestsController.supplierSearchController,
          autofocus: true,
          onChanged: (val) {
            requestsController.supplierSearchQuery.value = val;
          },
          decoration: InputDecoration(
            hintText: 'search_hint'.tr,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
            border: InputBorder.none,
            suffixIcon: Obx(() {
              final isQueryNotEmpty = requestsController.supplierSearchQuery.value.isNotEmpty;
              return isQueryNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                      onPressed: () {
                        requestsController.supplierSearchController.clear();
                        requestsController.supplierSearchQuery.value = '';
                        requestsController.debouncedSearchQuery.value = '';
                      },
                    )
                  : const SizedBox.shrink();
            }),
          ),
          style: const TextStyle(fontSize: 16, color: Color(0xFF1A1A1A)),
        ),
        actions: [
          Obx(() {
            final activeFilters = requestsController.activeFiltersCount;
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.tune_rounded, color: Color(0xFFFF7A00)),
                  onPressed: () => _showFilterBottomSheet(context, requestsController),
                ),
                if (activeFilters > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF7A00),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$activeFilters',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
      body: Obx(() {
        final isLoading = requestsController.isLoading.value;
        final filteredList = requestsController.filteredRequests;

        if (isLoading && filteredList.isEmpty) {
          return const LoadingWidget();
        }

        if (filteredList.isEmpty) {
          return _buildEmptyState(
            icon: Icons.search_off_rounded,
            title: 'search_no_requests_found'.tr,
            subtitle: requestsController.supplierSearchQuery.value.isEmpty
                ? 'search_empty_system_desc'.tr
                : 'search_no_results_matching'.tr + ' "' + requestsController.supplierSearchQuery.value + '". ' + 'search_try_keywords'.tr,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                requestsController.supplierSearchQuery.value.isEmpty
                    ? 'recent_customer_requests'.tr
                    : 'search_results_count'.tr + ' (' + filteredList.length.toString() + ')',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFFFF7A00),
                onRefresh: () => requestsController.fetchAllRequests(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final request = filteredList[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildRequestItem(context, request, specsList, supplierCity),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFFFF7A00), size: 48),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestItem(BuildContext context, AccessoryRequest request, List<String> specsList, String supplierCity) {
    bool isCategoryMatch = specsList.contains(request.category.toLowerCase().trim());
    bool isLocal = supplierCity.isNotEmpty && supplierCity.contains(request.city.toLowerCase().trim());

    return GestureDetector(
      onTap: () {
        Get.toNamed(
          AppRoutes.requestDetails,
          arguments: request,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SafeNetworkImage(
                  url: request.imageUrl,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(16),
                  fallbackIcon: Icons.build_circle_outlined,
                  iconSize: 28,
                ),
                const SizedBox(width: 16),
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
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A1A)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Status/Match Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isLocal 
                                  ? Colors.green.shade50 
                                  : (isCategoryMatch ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isLocal ? 'local_deal'.tr : (isCategoryMatch ? 'direct_match'.tr : 'suggested'.tr),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isLocal 
                                    ? Colors.green.shade800 
                                    : (isCategoryMatch ? Colors.green.shade700 : const Color(0xFFFF7A00)),
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${request.vehicleBrand} ${request.vehicleModel} (${request.vehicleYear})',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Request Specs & Description preview
            Text(
              request.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13, height: 1.4),
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade400),
                const SizedBox(width: 4),
                Text(
                  request.city,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
                const Spacer(),
                Text(
                  'engine'.tr + ': ' + request.vehicleEngine,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.toNamed(
                        AppRoutes.createOfferStep4,
                        arguments: {
                          'requestId': request.id,
                          'request': request,
                        },
                      );
                    },
                    icon: const Icon(Icons.send_rounded, size: 14),
                    label: Text('send_offer'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF7A00),
                      side: const BorderSide(color: Color(0xFFFF7A00)),
                      minimumSize: const Size(0, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.toNamed(
                        AppRoutes.requestDetails,
                        arguments: request,
                      );
                    },
                    icon: const Icon(Icons.visibility_rounded, size: 16),
                    label: Text('view_request_details'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context, RequestsController controller) {
    controller.resetTempFilters();
    final isBrandsExpanded = false.obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  // Handle bar
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'filter_title'.tr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () {
                                controller.clearFilters();
                              },
                              child: Text(
                                'filter_clear_all'.tr,
                                style: const TextStyle(
                                  color: Color(0xFFFF7A00),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded, color: Colors.grey),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Scrollable Content
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Sort Order
                        _buildSectionHeader('filter_sort_order'.tr),
                        const SizedBox(height: 10),
                        Obx(() {
                          final currentSort = controller.tempSortOrder.value;
                          return Row(
                            children: [
                              _buildChoiceChip(
                                label: 'filter_newest_first'.tr,
                                isSelected: currentSort == 'newest',
                                onTap: () => controller.tempSortOrder.value = 'newest',
                              ),
                              const SizedBox(width: 12),
                              _buildChoiceChip(
                                label: 'filter_oldest_first'.tr,
                                isSelected: currentSort == 'oldest',
                                onTap: () => controller.tempSortOrder.value = 'oldest',
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: 24),

                        // Near Me & Locations
                        _buildSectionHeader('delivery_location'.tr),
                        const SizedBox(height: 12),
                        // Near Me Row
                        Obx(() {
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.my_location_rounded, color: Color(0xFFFF7A00), size: 20),
                                    const SizedBox(width: 12),
                                    Text(
                                      'filter_near_me'.tr,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                  ],
                                ),
                                Switch.adaptive(
                                  value: controller.tempNearMe.value,
                                  activeColor: const Color(0xFFFF7A00),
                                  activeTrackColor: const Color(0xFFFF7A00).withOpacity(0.5),
                                  onChanged: (val) {
                                    controller.tempNearMe.value = val;
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 16),

                        // City Dropdown
                        Obx(() {
                          final cities = controller.availableCities;
                          final selectedCity = controller.tempCity.value;
                          final value = cities.contains(selectedCity) ? selectedCity : '';
                          return InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'filter_city'.tr,
                              labelStyle: const TextStyle(color: Color(0xFFFF7A00), fontSize: 13, fontWeight: FontWeight.bold),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: value.isEmpty ? null : value,
                                isExpanded: true,
                                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFFF7A00)),
                                items: [
                                  DropdownMenuItem<String>(
                                    value: '',
                                    child: Text('all_cities'.tr, style: TextStyle(color: Colors.grey.shade600)),
                                  ),
                                  ...cities.map((city) => DropdownMenuItem<String>(
                                        value: city,
                                        child: Text(city),
                                      )),
                                ],
                                onChanged: (val) {
                                  controller.tempCity.value = val ?? '';
                                },
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 16),

                        // Manufacture Country Dropdown
                        Obx(() {
                          final countries = controller.availableManufactureCountries;
                          final selectedCountry = controller.tempManufactureCountries.isNotEmpty
                              ? controller.tempManufactureCountries.first
                              : '';
                          final value = countries.contains(selectedCountry) ? selectedCountry : '';
                          return InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'filter_manufactured_in'.tr,
                              labelStyle: const TextStyle(color: Color(0xFFFF7A00), fontSize: 13, fontWeight: FontWeight.bold),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: value.isEmpty ? null : value,
                                isExpanded: true,
                                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFFF7A00)),
                                items: [
                                  DropdownMenuItem<String>(
                                    value: '',
                                    child: Text('all_countries'.tr, style: TextStyle(color: Colors.grey.shade600)),
                                  ),
                                  ...countries.map((country) => DropdownMenuItem<String>(
                                        value: country,
                                        child: Text(country),
                                      )),
                                ],
                                onChanged: (val) {
                                  if (val == null || val.isEmpty) {
                                    controller.tempManufactureCountries.clear();
                                  } else {
                                    controller.tempManufactureCountries.assignAll([val]);
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 24),

                        // Brand Origin Checkboxes
                        _buildSectionHeader('filter_brand_origin'.tr),
                        const SizedBox(height: 12),
                        Obx(() {
                          final origins = controller.availableBrandOrigins;
                          if (origins.isEmpty) {
                            return Text('search_empty_system_desc'.tr, style: TextStyle(color: Colors.grey.shade400, fontSize: 13));
                          }
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: origins.map((origin) {
                              final isSelected = controller.tempBrandOrigins.contains(origin);
                              return InkWell(
                                onTap: () {
                                  if (isSelected) {
                                    controller.tempBrandOrigins.remove(origin);
                                  } else {
                                    controller.tempBrandOrigins.add(origin);
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFFFF7A00).withOpacity(0.06) : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade300,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isSelected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                                        color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade400,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        origin,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                          color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        }),
                        const SizedBox(height: 24),

                        // Brand Name Checkboxes
                        _buildSectionHeader('filter_brand_name'.tr),
                        const SizedBox(height: 12),
                        Obx(() {
                          final allBrands = controller.availableBrandNames;
                          if (allBrands.isEmpty) {
                            return Text('search_empty_system_desc'.tr, style: TextStyle(color: Colors.grey.shade400, fontSize: 13));
                          }
                          
                          // Curated list of popular brands to show by default
                          final popularBrands = [
                            'Toyota', 'BMW', 'Mercedes-Benz', 'Audi', 'Nissan', 'Hyundai', 'Kia', 'Ford', 'Chevrolet', 'Honda', 'Lexus', 'Jeep', 'Land Rover'
                          ];
                          
                          // Show popular brands + any currently selected brand by default, show all if expanded
                          final brandsToShow = isBrandsExpanded.value
                              ? allBrands
                              : allBrands.where((brand) => popularBrands.contains(brand) || controller.tempBrands.contains(brand)).toList();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: brandsToShow.map((brand) {
                                  final isSelected = controller.tempBrands.contains(brand);
                                  return InkWell(
                                    onTap: () {
                                      if (isSelected) {
                                        controller.tempBrands.remove(brand);
                                      } else {
                                        controller.tempBrands.add(brand);
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isSelected ? const Color(0xFFFF7A00).withOpacity(0.06) : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade300,
                                          width: isSelected ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            isSelected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                                            color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade400,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            brand,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                              color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 12),
                              InkWell(
                                onTap: () {
                                  isBrandsExpanded.value = !isBrandsExpanded.value;
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isBrandsExpanded.value ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                        color: const Color(0xFFFF7A00),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isBrandsExpanded.value ? 'see_less'.tr : 'see_all'.tr,
                                        style: const TextStyle(
                                          color: Color(0xFFFF7A00),
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                  // Apply Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    child: ElevatedButton(
                      onPressed: () {
                        controller.applyFilters();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: Text(
                        'filter_apply'.tr,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A1A1A),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFFFF7A00) : Colors.grey.shade300,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }
}
