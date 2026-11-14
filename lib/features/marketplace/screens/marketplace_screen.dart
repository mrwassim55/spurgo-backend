import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/marketplace_controller.dart';
import '../models/marketplace_item_model.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MarketplaceController>()
        ? Get.find<MarketplaceController>()
        : Get.put(MarketplaceController());

    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: SpurgoTopBar(
        showBackButton: Navigator.canPop(context),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.loadAll(),
        color: const Color(0xFFFF7A00),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            // Top Section: Hero Card, Search & Filters
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Hero Market Banner (Spurgo standard: 6px border radius, slate border)
                    _buildHeroHeader(isArabic),
                    const SizedBox(height: 12),

                    // 2. Search Bar (Spurgo standard: 44px height, 6px radius, slate border)
                    _buildSearchBar(controller, isArabic),
                    const SizedBox(height: 10),

                    // 3. Condition Filters (Clean 6px buttons)
                    _buildConditionFilterTabs(controller, isArabic),
                    const SizedBox(height: 8),

                    // 4. Category Filters (Managed from Admin Dashboard)
                    _buildCategoryFilterTabs(controller, isArabic),

                    // 5. Makes / Brands Horizontal Scroll Bar (Only if multiple brands)
                    _buildMakesFilterBar(controller),

                    // 6. Featured Deals Carousel (if available)
                    _buildFeaturedSection(context, controller, isArabic),

                    // 7. Section Header with vertical bar indicator & View Toggle
                    _buildSectionHeader(controller, isArabic),
                  ],
                ),
              ),
            ),

            // Pieces Content (Grid or List or Empty State)
            Obx(() {
              if (controller.isLoading.value && controller.items.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFFF7A00), strokeWidth: 2.5),
                  ),
                );
              }

              if (controller.items.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(controller, isArabic),
                );
              }

              // 80px bottom padding to stay completely clear of the floating lock action button
              if (controller.isGridView.value) {
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 85),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.69,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = controller.items[index];
                        return _buildGridCard(context, item, controller, isArabic);
                      },
                      childCount: controller.items.length,
                    ),
                  ),
                );
              } else {
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 85),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = controller.items[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildListCard(context, item, controller, isArabic),
                        );
                      },
                      childCount: controller.items.length,
                    ),
                  ),
                );
              }
            }),
          ],
        ),
      ),
    );
  }

  /// 1. Hero Header Card matching Spurgo's other screen headers
  Widget _buildHeroHeader(bool isArabic) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isArabic ? 'سوق سبورجو للقطع' : 'Spurgo Marketplace',
                      style: GoogleFonts.cairo(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isArabic ? 'فوري' : 'IN STOCK',
                        style: GoogleFonts.cairo(
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  isArabic
                      ? 'قطع غيار متوفرة بالمخزن وجاهزة للتسليم والمعاينة فوراً'
                      : 'In-stock parts ready for inspection and instant delivery',
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Search Bar matching Spurgo standard (44px height, 6px radius)
  Widget _buildSearchBar(MarketplaceController controller, bool isArabic) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
              style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: isArabic
                    ? 'ابحث باسم القطعة، الماركة، أو رقم OEM...'
                    : 'Search by part name, brand, or OEM #...',
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Obx(() {
            if (controller.searchQuery.value.isNotEmpty) {
              return GestureDetector(
                onTap: () {
                  controller.searchController.clear();
                  controller.onSearchChanged('');
                },
                child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  /// 3. Condition Tabs: Clean 6px buttons (NOT 20px pill chips)
  Widget _buildConditionFilterTabs(MarketplaceController controller, bool isArabic) {
    final conditions = [
      {'key': 'all', 'label': isArabic ? 'الكل' : 'All'},
      {'key': 'new', 'label': isArabic ? 'جديد (New)' : 'New'},
      {'key': 'oem', 'label': isArabic ? 'أصلي (OEM)' : 'OEM'},
      {'key': 'used', 'label': isArabic ? 'مستعمل مميز' : 'Used'},
    ];

    return Obx(() {
      final current = controller.selectedCondition.value;
      return Row(
        children: conditions.map((c) {
          final isSelected = current == c['key'];
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: InkWell(
                onTap: () => controller.selectCondition(c['key']!),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFF7A00) : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    c['label']!,
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  /// 4. Category Filter Tabs (Dynamically managed from admin dashboard)
  Widget _buildCategoryFilterTabs(MarketplaceController controller, bool isArabic) {
    return Obx(() {
      final cats = controller.categories;
      if (cats.length <= 1) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        height: 32,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: cats.length,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (context, idx) {
            final cat = cats[idx];
            final isSelected = controller.selectedCategory.value == cat;
            return InkWell(
              onTap: () => controller.selectCategory(cat),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFF7A00) : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  cat,
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  /// 5. Makes / Brands Bar (Only if multiple brands available)
  Widget _buildMakesFilterBar(MarketplaceController controller) {
    return Obx(() {
      if (controller.makes.length <= 1) return const SizedBox.shrink();
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 30,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: controller.makes.length,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (context, idx) {
            final make = controller.makes[idx];
            final isSelected = controller.selectedMake.value == make;
            return InkWell(
              onTap: () => controller.selectMake(make),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0F172A) : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  make,
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  /// 5. Featured Deals Carousel
  Widget _buildFeaturedSection(BuildContext context, MarketplaceController controller, bool isArabic) {
    return Obx(() {
      if (controller.featuredItems.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3.5,
                height: 14,
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'عروض مميزة وحصرية' : 'Featured Deals',
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              Text(
                isArabic ? 'جاهزة للشحن' : 'Ready to ship',
                style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  color: const Color(0xFF059669),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.featuredItems.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final item = controller.featuredItems[idx];
                return _buildFeaturedCard(context, item, controller, isArabic);
              },
            ),
          ),
          const SizedBox(height: 14),
        ],
      );
    });
  }

  /// 6. Section Header with vertical bar indicator & View Toggle
  Widget _buildSectionHeader(MarketplaceController controller, bool isArabic) {
    return Obx(() {
      final count = controller.items.length;
      final hasActiveFilters = controller.selectedCategory.value != 'الكل' ||
          controller.selectedMake.value != 'الكل' ||
          controller.selectedCondition.value != 'all' ||
          controller.searchQuery.value.isNotEmpty;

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
            isArabic ? 'قطع الغيار المتوفرة بالمخزن' : 'In-Stock Spare Parts',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              '$count',
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF475569),
              ),
            ),
          ),
          const Spacer(),
          if (hasActiveFilters) ...[
            GestureDetector(
              onTap: controller.clearFilters,
              child: Text(
                isArabic ? 'إعادة الضبط' : 'Reset',
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          // View Switcher (Grid vs List)
          InkWell(
            onTap: controller.toggleView,
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Icon(
                controller.isGridView.value ? Icons.view_list_rounded : Icons.grid_view_rounded,
                size: 16,
                color: const Color(0xFFFF7A00),
              ),
            ),
          ),
        ],
      );
    });
  }

  /// Featured Spotlight Card (Clean 110px height, fixed 260px width)
  Widget _buildFeaturedCard(
    BuildContext context,
    MarketplaceItemModel item,
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Container(
      width: 260,
      height: 110,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.toNamed(AppRoutes.marketplaceDetails, arguments: item),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(5)),
                child: Image.network(
                  item.primaryImage,
                  width: 90,
                  height: 110,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 90,
                    height: 110,
                    color: const Color(0xFFF1F5F9),
                    child: const Icon(Icons.car_repair_rounded, color: Color(0xFF94A3B8), size: 28),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              item.conditionLabel(isArabic),
                              style: GoogleFonts.cairo(
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFEA580C),
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.displayTitle(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            item.compatibilityText(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 9.5,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item.price.toStringAsFixed(0)} ${item.currency}',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFFFF7A00),
                            ),
                          ),
                          SizedBox(
                            height: 24,
                            child: ElevatedButton.icon(
                              onPressed: () => controller.openWhatsApp(item),
                              icon: const Icon(Icons.chat_bubble_rounded, size: 10, color: Colors.white),
                              label: Text(
                                isArabic ? 'شراء' : 'Buy',
                                style: GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 2-Column Grid Piece Card (Fixed 110px image, stable contents, fully visible WhatsApp button)
  Widget _buildGridCard(
    BuildContext context,
    MarketplaceItemModel item,
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.toNamed(AppRoutes.marketplaceDetails, arguments: item),
          borderRadius: BorderRadius.circular(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fixed-height Image Container (110px) with Badges
              SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                      child: Image.network(
                        item.primaryImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF1F5F9),
                          child: const Center(
                            child: Icon(Icons.car_repair_rounded, color: Color(0xFF94A3B8), size: 30),
                          ),
                        ),
                      ),
                    ),
                    // Condition badge
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A).withOpacity(0.85),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          item.conditionLabel(isArabic),
                          style: GoogleFonts.cairo(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Discount badge
                    if (item.hasDiscount)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            '-${item.discountPercentage}%',
                            style: GoogleFonts.cairo(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    // City badge
                    Positioned(
                      bottom: 5,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on_rounded, size: 9, color: Color(0xFFFF7A00)),
                            const SizedBox(width: 2),
                            Text(
                              item.city,
                              style: GoogleFonts.cairo(
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Item Details & Action Button
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.displayTitle(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.compatibilityText(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 9.5,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Price
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${item.price.toStringAsFixed(0)} ',
                                style: GoogleFonts.cairo(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFFFF7A00),
                                ),
                              ),
                              Text(
                                item.currency,
                                style: GoogleFonts.cairo(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFFF7A00),
                                ),
                              ),
                              if (item.hasDiscount) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '${item.originalPrice?.toStringAsFixed(0)}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 9,
                                    color: const Color(0xFF94A3B8),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),

                      // Stable Full-Width WhatsApp Purchase Button
                      SizedBox(
                        width: double.infinity,
                        height: 28,
                        child: ElevatedButton.icon(
                          onPressed: () => controller.openWhatsApp(item),
                          icon: const Icon(Icons.chat_bubble_rounded, size: 12, color: Colors.white),
                          label: Text(
                            isArabic ? 'شراء عبر واتساب' : 'Buy via WhatsApp',
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: const Color(0xFF059669),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            elevation: 0,
                          ),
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
    );
  }

  /// Full-Width Horizontal List Card (Spacious, elegant, matching Spurgo offer cards)
  Widget _buildListCard(
    BuildContext context,
    MarketplaceItemModel item,
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Container(
      height: 116,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.toNamed(AppRoutes.marketplaceDetails, arguments: item),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            children: [
              // Image with Badges
              SizedBox(
                width: 105,
                height: 116,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(5)),
                      child: Image.network(
                        item.primaryImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF1F5F9),
                          child: const Icon(Icons.car_repair_rounded, color: Color(0xFF94A3B8), size: 32),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A).withOpacity(0.85),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          item.conditionLabel(isArabic),
                          style: GoogleFonts.cairo(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (item.hasDiscount)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            '-${item.discountPercentage}%',
                            style: GoogleFonts.cairo(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Content & Actions
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.displayTitle(isArabic),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_rounded, size: 10, color: Color(0xFFFF7A00)),
                                  const SizedBox(width: 2),
                                  Text(
                                    item.city,
                                    style: GoogleFonts.cairo(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.compatibilityText(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${item.price.toStringAsFixed(0)} ',
                                style: GoogleFonts.cairo(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFFFF7A00),
                                ),
                              ),
                              Text(
                                item.currency,
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFFF7A00),
                                ),
                              ),
                              if (item.hasDiscount) ...[
                                const SizedBox(width: 6),
                                Text(
                                  '${item.originalPrice?.toStringAsFixed(0)}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: const Color(0xFF94A3B8),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),

                          Row(
                            children: [
                              SizedBox(
                                height: 28,
                                child: OutlinedButton(
                                  onPressed: () => Get.toNamed(AppRoutes.marketplaceDetails, arguments: item),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  ),
                                  child: Text(
                                    isArabic ? 'تفاصيل' : 'Details',
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF334155),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                height: 28,
                                child: ElevatedButton.icon(
                                  onPressed: () => controller.openWhatsApp(item),
                                  icon: const Icon(Icons.chat_bubble_rounded, size: 11, color: Colors.white),
                                  label: Text(
                                    isArabic ? 'شراء' : 'Buy',
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    backgroundColor: const Color(0xFF059669),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Empty State matching Spurgo standards
  Widget _buildEmptyState(MarketplaceController controller, bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              ),
              child: const Icon(Icons.search_off_rounded, color: Color(0xFF94A3B8), size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              isArabic ? 'لم نجد قطعاً مطابقة لبحثك' : 'No parts matched your search',
              style: GoogleFonts.cairo(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isArabic
                  ? 'جرب البحث بكلمات مختلفة أو قم بإلغاء الفلاتر لرؤية القطع المتوفرة'
                  : 'Try different keywords or reset filters to browse parts',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 11.5,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: controller.clearFilters,
              icon: const Icon(Icons.refresh_rounded, size: 15, color: Colors.white),
              label: Text(
                isArabic ? 'إعادة ضبط البحث' : 'Reset search',
                style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
