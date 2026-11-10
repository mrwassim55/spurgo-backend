import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/offers_controller.dart';
import '../controllers/create_offer_controller.dart';
import '../models/offer_model.dart';
import '../widgets/offer_card.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';

class MyStoreScreen extends StatefulWidget {
  const MyStoreScreen({super.key});

  @override
  State<MyStoreScreen> createState() => _MyStoreScreenState();
}

class _MyStoreScreenState extends State<MyStoreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  String _tr(String key, String fallbackEn, String fallbackAr) {
    if (Get.locale?.languageCode == 'ar') return fallbackAr;
    final translation = key.tr;
    return translation != key ? translation : fallbackEn;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OffersController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 58,
        leading: Padding(
          padding: const EdgeInsets.only(right: 12, left: 12, top: 8, bottom: 8),
          child: InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFFFF7A00),
                size: 20,
              ),
            ),
          ),
        ),
        title: Text(
          _tr('my_store', 'My Store', 'متجري'),
          style: GoogleFonts.cairo(
            color: const Color(0xFFFF7A00),
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFF7A00)),
            onPressed: () => controller.fetchMyOffers(),
            tooltip: _tr('refresh', 'Refresh', 'تحديث'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: const Color(0xFFF1F5F9), height: 1.0),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: () {
            Get.delete<CreateOfferController>();
            Get.toNamed(AppRoutes.createOfferStep1);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF7A00),
            foregroundColor: Colors.white,
            elevation: 3,
            shadowColor: const Color(0xFFFF7A00).withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(
            'add_general_item'.tr,
            style: GoogleFonts.cairo(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.allOffers.isEmpty) {
          return const LoadingWidget();
        }

        final allInventory = controller.storeInventory;

        if (allInventory.isEmpty) {
          return _buildEmptyStoreState(context);
        }

        // Apply search query filtering
        final filteredInventory = allInventory.where((offer) {
          if (_searchQuery.trim().isEmpty) return true;
          final query = _searchQuery.toLowerCase();
          final titleMatch = offer.description.toLowerCase().contains(query);
          final cityMatch = offer.city.toLowerCase().contains(query);
          final brandMatch = (offer.vehicleBrand ?? '').toLowerCase().contains(query);
          return titleMatch || cityMatch || brandMatch;
        }).toList();

        final totalItems = allInventory.length;
        final totalStock = allInventory.fold<int>(0, (sum, o) => sum + o.quantity);

        return RefreshIndicator(
          onRefresh: () => controller.fetchMyOffers(),
          color: const Color(0xFFFF7A00),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              // Store Overview Header Banner
              _buildStoreStatsBanner(totalItems, totalStock),
              const SizedBox(height: 14),

              // Search Bar Field
              _buildSearchBar(),
              const SizedBox(height: 14),

              // Inventory List
              if (filteredInventory.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.search_off_rounded, size: 48, color: Color(0xFF94A3B8)),
                        const SizedBox(height: 12),
                        Text(
                          _tr('no_results_found', 'No items found matching your search', 'لم يتم العثور على عناصر تطابق البحث'),
                          style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredInventory.map((offer) {
                  return OfferCard(
                    offer: offer,
                    onTap: () => Get.toNamed(AppRoutes.offerDetails, arguments: offer),
                    footer: _buildStockControlFooter(controller, offer),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStoreStatsBanner(int totalItems, int totalStock) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF7A00).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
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
            child: const Icon(Icons.storefront_rounded, color: Color(0xFFFF7A00), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF16A34A),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _tr('store_active', 'Active Store Inventory', 'مخزون متجر نشط'),
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      '$totalItems ${_tr('items_count', 'Items', 'منتجات')}',
                      style: GoogleFonts.cairo(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      ' • ',
                      style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '$totalStock ${_tr('total_units', 'Total Stock Units', 'إجمالي القطع')}',
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFF7A00),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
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
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        style: GoogleFonts.cairo(fontSize: 13.5, color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: _tr('search_store_hint', 'Search items in store...', 'بحث في عناصر المتجر...'),
          hintStyle: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF94A3B8)),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        ),
      ),
    );
  }

  Widget _buildStockControlFooter(OffersController controller, Offer offer) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 17, color: Color(0xFFFF7A00)),
              const SizedBox(width: 8),
              Text(
                '${'stock_level'.tr}: ',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: const Color(0xFF475569),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: offer.quantity > 0 ? const Color(0xFFFFF7ED) : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: offer.quantity > 0 ? const Color(0xFFFFEDD5) : const Color(0xFFFEE2E2),
                  ),
                ),
                child: Text(
                  '${offer.quantity}',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: offer.quantity > 0 ? const Color(0xFFFF7A00) : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          // Stepper Buttons with LTR explicit ordering for [-] [Value] [+]
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decrement Button (-)
                InkWell(
                  onTap: offer.quantity > 0
                      ? () => controller.updateQuantity(offer.id, offer.quantity - 1)
                      : null,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: offer.quantity > 0 ? Colors.white : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: offer.quantity > 0 ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Icon(
                      Icons.remove_rounded,
                      color: offer.quantity > 0 ? const Color(0xFF334155) : const Color(0xFF94A3B8),
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Increment Button (+)
                InkWell(
                  onTap: () => controller.updateQuantity(offer.id, offer.quantity + 1),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7A00),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A00).withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStoreState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFEDD5), width: 2),
              ),
              child: const Icon(
                Icons.store_mall_directory_rounded,
                size: 56,
                color: Color(0xFFFF7A00),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'your_store_empty'.tr,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'your_store_empty_desc'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 13.5,
                color: const Color(0xFF64748B),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () {
                Get.delete<CreateOfferController>();
                Get.toNamed(AppRoutes.createOfferStep1);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(
                'add_general_item'.tr,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
