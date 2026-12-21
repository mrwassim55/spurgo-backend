import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/web_card.dart';
import 'package:spurgo/core/web/web_shell.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/spurgo_top_bar.dart';
import '../../../routes/app_routes.dart';
import '../controllers/marketplace_controller.dart';
import '../models/marketplace_item_model.dart';

part 'marketplace_web.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  static const Color _brandOrange = Color(0xFFFF7A00);
  static const Color _brandOrangeDark = Color(0xFFEA580C);
  static const Color _brandOrangeSoft = Color(0xFFFFF7ED);
  static const Color _brandOrangeBorder = Color(0xFFFFEDD5);
  static const Color _canvasBg = Color(0xFFF8FAFC);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _inkPrimary = Color(0xFF0F172A);
  static const Color _inkSecondary = Color(0xFF475569);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _inkLight = Color(0xFF94A3B8);
  static const Color _emerald = Color(0xFF059669);
  static const Color _danger = Color(0xFFDC2626);

  bool _isMostlyLtr(String text) {
    final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final hasLatinOrDigits = RegExp(r'[A-Za-z0-9]').hasMatch(text);
    return !hasArabic && hasLatinOrDigits;
  }

  String _formatPrice(double price) {
    return price.toInt() == price
        ? NumberFormat('#,##0').format(price.toInt())
        : NumberFormat('#,##0.00').format(price);
  }

  String _sortLabel(String sort, bool isArabic) {
    switch (sort) {
      case 'price_asc':
        return isArabic ? 'الأقل سعراً' : 'Lowest price';
      case 'price_desc':
        return isArabic ? 'الأعلى سعراً' : 'Highest price';
      case 'discount':
        return isArabic ? 'أعلى خصم' : 'Biggest discount';
      case 'newest':
        return isArabic ? 'الأحدث' : 'Newest';
      default:
        return isArabic ? 'الافتراضي' : 'Default';
    }
  }

  String _conditionChipLabel(String key, bool isArabic) {
    switch (key) {
      case 'new':
        return isArabic ? 'جديد' : 'New';
      case 'oem':
        return isArabic ? 'أصلي وكالة' : 'OEM';
      case 'used':
        return isArabic ? 'مستعمل ممتاز' : 'Used';
      default:
        return isArabic ? 'الكل' : 'All';
    }
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    MarketplaceController controller,
    bool isArabic,
  ) async {
    HapticFeedback.selectionClick();
    final sheet = _MarketplaceFilterSheet(
      isArabic: isArabic,
      initialSort: controller.selectedSort.value,
      initialCondition: controller.selectedCondition.value,
      initialMake: controller.selectedMake.value,
      initialCity: controller.selectedCity.value,
      initialDiscountOnly: controller.discountOnly.value,
      initialMinPrice: controller.minPrice.value,
      initialMaxPrice: controller.maxPrice.value,
      makes: controller.makes.toList(),
      cities: controller.availableCities.toList(),
    );
    final result = isDesktopWeb(context)
        ? await showDialog<_MarketplaceFilterResult>(
            context: context,
            builder: (_) => Dialog(
              clipBehavior: Clip.antiAlias,
              constraints: const BoxConstraints.tightFor(width: 620),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: sheet,
            ),
          )
        : await showModalBottomSheet<_MarketplaceFilterResult>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => sheet,
          );

    if (result != null) {
      controller.applyFilters(
        sort: result.sort,
        condition: result.condition,
        make: result.make,
        city: result.city,
        onlyDiscounted: result.discountOnly,
        min: result.minPrice,
        max: result.maxPrice,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MarketplaceController>()
        ? Get.find<MarketplaceController>()
        : Get.put(MarketplaceController());

    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final web = isDesktopWeb(context);

    return Scaffold(
      backgroundColor: _canvasBg,
      appBar: SpurgoTopBar(
        showBackButton: Navigator.canPop(context),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: RefreshIndicator(
          onRefresh: () => controller.loadAll(isManualRefresh: true),
          color: _brandOrange,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // Subtle top loading progress line during filter refetches
              SliverToBoxAdapter(
                child: Obx(() {
                  if (controller.isLoading.value &&
                      controller.items.isNotEmpty) {
                    return const LinearProgressIndicator(
                      minHeight: 2.5,
                      color: _brandOrange,
                      backgroundColor: _brandOrangeSoft,
                    );
                  }
                  return SizedBox(height: web ? 2.5 : 0);
                }),
              ),

              // Top Header: Banner, Search + Filter, Single Category Bar, Active Chips, Featured, Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: web
                      ? _webHeader(context, controller, isArabic)
                      : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOilsBanner(controller, isArabic),
                      const SizedBox(height: 10),
                      _buildSearchAndFilterRow(context, controller, isArabic),
                      const SizedBox(height: 10),
                      _buildCategoryFilterBar(controller, isArabic),
                      _buildActiveFiltersStrip(controller, isArabic),
                      _buildFeaturedSection(context, controller, isArabic),
                      _buildSectionHeader(context, controller, isArabic),
                    ],
                  ),
                ),
              ),

              // Main Catalog Content (Skeleton / Error / Empty / Grid / List)
              Obx(() {
                final visible = controller.visibleItems;
                final isInitialLoading = controller.isLoading.value &&
                    controller.items.isEmpty &&
                    !controller.hasError.value;

                if (web && (isInitialLoading || visible.isNotEmpty)) {
                  final grid = controller.isGridView.value;
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    sliver: SliverGrid(
                      gridDelegate: _webGrid(context, rows: !grid),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => isInitialLoading
                            ? const WebCard()
                            : grid
                                ? _webGridCard(visible[i], controller, isArabic)
                                : _webRowCard(visible[i], controller, isArabic),
                        childCount: isInitialLoading ? _webColumns(context) : visible.length,
                      ),
                    ),
                  );
                }

                if (isInitialLoading) {
                  return _buildSkeletonGrid();
                }

                if (controller.hasError.value && visible.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: SizedBox(
                        width: web ? 520 : null,
                        child: _buildErrorState(controller, isArabic),
                      ),
                    ),
                  );
                }

                if (visible.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: SizedBox(
                        width: web ? 520 : null,
                        child: _buildEmptyState(controller, isArabic),
                      ),
                    ),
                  );
                }

                if (controller.isGridView.value) {
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        // Fixed vertical extent eliminates RenderFlex overflows across all device widths
                        mainAxisExtent: 266,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildGridCard(
                          context,
                          visible[index],
                          controller,
                          isArabic,
                        ),
                        childCount: visible.length,
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildListCard(
                          context,
                          visible[index],
                          controller,
                          isArabic,
                        ),
                      ),
                      childCount: visible.length,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. Interactive Oils & Lubricants Image Banner (taps directly into the الزيوت category)
  Widget _buildOilsBanner(
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Obx(() {
      final isOilsSelected = controller.selectedCategory.value == 'الزيوت';

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            controller.selectCategory(isOilsSelected ? 'الكل' : 'الزيوت');
          },
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: double.infinity,
            height: 104,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isOilsSelected ? _brandOrange : const Color(0xFF334155),
                width: isOilsSelected ? 1.8 : 1.2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'lib/assets/oils_banner.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                  ColoredBox(
                    color: const Color(0xFF0F172A).withOpacity(0.42),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  isArabic ? 'قسم الزيوت' : 'OILS & FLUIDS',
                                  style: GoogleFonts.cairo(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                isArabic ? 'زيوت المحركات والسوائل' : 'Engine Oils & Lubricants',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isArabic
                                    ? 'زيوت أصلية وتخليقية متوفرة للتسليم الفوري'
                                    : 'Genuine & synthetic oils ready for delivery',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: 10.5,
                                  color: const Color(0xFFE2E8F0),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isOilsSelected ? Colors.white : _brandOrange,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            isOilsSelected
                                ? (isArabic ? 'عرض الكل' : 'Show All')
                                : (isArabic ? 'تصفح' : 'Browse'),
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isOilsSelected ? _inkPrimary : Colors.white,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  /// 2. Unified Search Bar + Filter Trigger Button (replaces 3 stacked filter walls)
  Widget _buildSearchAndFilterRow(
    BuildContext context,
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _border, width: 1.2),
            ),
            child: Row(
              children: [
                const SizedBox(width: 11),
                const Icon(
                  Icons.search_rounded,
                  color: _brandOrange,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller.searchController,
                    onChanged: controller.onSearchChanged,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _inkPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: isArabic
                          ? 'ابحث بالقطعة، الماركة، أو رقم OEM...'
                          : 'Search by part, brand, or OEM #...',
                      hintStyle: GoogleFonts.cairo(
                        color: _inkLight,
                        fontSize: 12,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Obx(() {
                  if (controller.searchQuery.value.isNotEmpty) {
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 40,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: _inkMuted,
                      ),
                      onPressed: () {
                        controller.searchController.clear();
                        controller.onSearchChanged('');
                      },
                    );
                  }
                  return const SizedBox(width: 8);
                }),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Obx(() {
          final count = controller.activeFilterCount;
          final isActive = count > 0;
          return Material(
            color: isActive ? _brandOrangeSoft : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(
                color: isActive ? _brandOrange : _border,
                width: 1.2,
              ),
            ),
            child: InkWell(
              onTap: () => _openFilterSheet(context, controller, isArabic),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      size: 17,
                      color: isActive ? _brandOrange : const Color(0xFF334155),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isArabic ? 'تصفية' : 'Filter',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isActive ? _brandOrangeDark : _inkPrimary,
                      ),
                    ),
                    if (isActive) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 0.5,
                        ),
                        decoration: BoxDecoration(
                          color: _brandOrange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$count',
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  /// 3. Single Clean Horizontal Category Bar (no duplicate stacked rows)
  Widget _buildCategoryFilterBar(
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Obx(() {
      final cats = controller.categories;
      if (cats.length <= 1) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: cats.length,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (context, idx) {
            final cat = cats[idx];
            final isSelected = controller.selectedCategory.value == cat;
            final label = (!isArabic && cat == 'الكل') ? 'All' : cat;

            return Material(
              color: isSelected ? _brandOrange : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(
                  color: isSelected ? _brandOrange : _border,
                  width: 1.2,
                ),
              ),
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  controller.selectCategory(cat);
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 11.5,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? Colors.white : _inkSecondary,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  /// Removable active filter summary strip (only visible when secondary filters are applied)
  Widget _buildActiveFiltersStrip(
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Obx(() {
      final chips = <Widget>[];

      if (controller.selectedSort.value != 'default') {
        chips.add(
          _buildRemovableChip(
            label: _sortLabel(controller.selectedSort.value, isArabic),
            icon: Icons.swap_vert_rounded,
            onRemove: () => controller.selectSort('default'),
          ),
        );
      }
      if (controller.selectedCondition.value != 'all') {
        chips.add(
          _buildRemovableChip(
            label: _conditionChipLabel(
              controller.selectedCondition.value,
              isArabic,
            ),
            onRemove: () => controller.selectCondition('all'),
          ),
        );
      }
      if (controller.selectedMake.value != 'الكل') {
        chips.add(
          _buildRemovableChip(
            label: controller.selectedMake.value,
            icon: Icons.directions_car_outlined,
            onRemove: () => controller.selectMake('الكل'),
          ),
        );
      }
      if (controller.selectedCity.value != 'الكل') {
        chips.add(
          _buildRemovableChip(
            label: controller.selectedCity.value,
            icon: Icons.location_on_outlined,
            onRemove: () => controller.selectCity('الكل'),
          ),
        );
      }
      if (controller.discountOnly.value) {
        chips.add(
          _buildRemovableChip(
            label: isArabic ? 'خصومات فقط' : 'On sale',
            icon: Icons.local_offer_outlined,
            onRemove: controller.toggleDiscountOnly,
          ),
        );
      }
      if (controller.minPrice.value != null ||
          controller.maxPrice.value != null) {
        final minTxt = controller.minPrice.value != null
            ? _formatPrice(controller.minPrice.value!)
            : '0';
        final maxTxt = controller.maxPrice.value != null
            ? _formatPrice(controller.maxPrice.value!)
            : '∞';
        chips.add(
          _buildRemovableChip(
            label: '$minTxt - $maxTxt ${isArabic ? 'د.ل' : 'LYD'}',
            onRemove: controller.clearPriceRange,
          ),
        );
      }

      if (chips.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ...chips,
            InkWell(
              onTap: controller.clearFilters,
              borderRadius: BorderRadius.circular(4),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Text(
                  isArabic ? 'مسح الكل' : 'Clear all',
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: _danger,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRemovableChip({
    required String label,
    IconData? icon,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _brandOrangeSoft,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _brandOrangeBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: _brandOrangeDark),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: _brandOrangeDark,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onRemove();
            },
            child: const Icon(
              Icons.close_rounded,
              size: 13,
              color: _brandOrangeDark,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Featured Deals Carousel (automatically hidden during active search/filter so results appear immediately)
  Widget _buildFeaturedSection(
    BuildContext context,
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Obx(() {
      if (controller.featuredItems.isEmpty || controller.hasActiveFilters) {
        return const SizedBox.shrink();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3.5,
                height: 14,
                decoration: BoxDecoration(
                  color: _danger,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'عروض مميزة وحصرية' : 'Featured Deals',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _inkPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isArabic ? 'جاهزة للشحن' : 'Ready to ship',
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: _emerald,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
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

  /// 5. Section Header with Count, Quick Sort & View Switcher
  Widget _buildSectionHeader(
    BuildContext context,
    MarketplaceController controller,
    bool isArabic,
  ) {
    return Obx(() {
      final count = controller.visibleItems.length;
      final isGrid = controller.isGridView.value;

      return Row(
        children: [
          Container(
            width: 3.5,
            height: 15,
            decoration: BoxDecoration(
              color: _brandOrange,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(children: [
          Flexible(
            child: Text(
              isArabic ? 'قطع الغيار المتوفرة بالمخزن' : 'In-Stock Spare Parts',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: _inkPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: _border),
            ),
            child: Text(
              '$count',
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _inkSecondary,
              ),
            ),
          ),
            ]),
          ),
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: const BorderSide(color: _border, width: 1.2),
            ),
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                controller.toggleView();
              },
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 32,
                height: 32,
                child: Icon(
                  isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
                  size: 17,
                  color: _brandOrange,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  /// Featured Spotlight Card (directional corners, SafeNetworkImage, bidi-safe text)
  Widget _buildFeaturedCard(
    BuildContext context,
    MarketplaceItemModel item,
    MarketplaceController controller,
    bool isArabic,
  ) {
    final compat = item.compatibilityText(isArabic);
    final compatLtr = _isMostlyLtr(compat);
    final currency = item.displayCurrency(isArabic);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _brandOrangeBorder, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          Get.toNamed(AppRoutes.marketplaceDetails, arguments: item);
        },
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 274,
          height: 112,
          child: Row(
            children: [
              // Leading Image with optional Discount Badge
              SizedBox(
                width: 96,
                height: 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SafeNetworkImage(
                      url: item.primaryImage,
                      fit: BoxFit.cover,
                      fallbackIcon: Icons.car_repair_rounded,
                      iconColor: _inkLight,
                      iconSize: 28,
                    ),
                    if (item.hasDiscount)
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: _buildDiscountBadge(item.discountPercentage),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: _brandOrangeSoft,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: _brandOrangeBorder),
                                ),
                                child: Text(
                                  item.conditionLabel(isArabic),
                                  style: GoogleFonts.cairo(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: _brandOrangeDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (item.city.trim().isNotEmpty)
                                Expanded(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.location_on_rounded,
                                        size: 10,
                                        color: _inkLight,
                                      ),
                                      const SizedBox(width: 2),
                                      Flexible(
                                        child: Text(
                                          item.city,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.cairo(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: _inkMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.displayTitle(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _inkPrimary,
                              height: 1.25,
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              compat,
                              textDirection:
                                  compatLtr ? TextDirection.ltr : null,
                              textAlign: compatLtr
                                  ? (isArabic ? TextAlign.right : TextAlign.left)
                                  : TextAlign.start,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 10,
                                color: _inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildPriceRow(
                              price: item.price,
                              originalPrice: item.originalPrice,
                              hasDiscount: item.hasDiscount,
                              currency: currency,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            height: 28,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                controller.openWhatsApp(item);
                              },
                              icon: const Icon(
                                Icons.chat_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              label: Text(
                                isArabic ? 'شراء' : 'Buy',
                                style: GoogleFonts.cairo(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _emerald,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 9),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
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

  /// 2-Column Grid Card (Stable 266px extent, SafeNetworkImage, bidi-safe text & badges)
  Widget _buildGridCard(
    BuildContext context,
    MarketplaceItemModel item,
    MarketplaceController controller,
    bool isArabic,
  ) {
    final compat = item.compatibilityText(isArabic);
    final compatLtr = _isMostlyLtr(compat);
    final currency = item.displayCurrency(isArabic);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _border, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          Get.toNamed(AppRoutes.marketplaceDetails, arguments: item);
        },
        borderRadius: BorderRadius.circular(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Area (120px)
            SizedBox(
              height: 120,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SafeNetworkImage(
                    url: item.primaryImage,
                    fit: BoxFit.cover,
                    fallbackIcon: Icons.car_repair_rounded,
                    iconColor: _inkLight,
                    iconSize: 30,
                  ),
                  // Subtle bottom scrim for crisp badge legibility
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 36,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.45),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Condition Badge (top-start)
                  PositionedDirectional(
                    top: 6,
                    start: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _inkPrimary.withOpacity(0.84),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.conditionLabel(isArabic),
                        style: GoogleFonts.cairo(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                  // Discount Badge (top-end, LTR-safe "-18%")
                  if (item.hasDiscount)
                    PositionedDirectional(
                      top: 6,
                      end: 6,
                      child: _buildDiscountBadge(item.discountPercentage),
                    ),
                  // City Badge (bottom-start)
                  if (item.city.trim().isNotEmpty)
                    PositionedDirectional(
                      bottom: 6,
                      start: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 10,
                              color: _brandOrange,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              item.city,
                              style: GoogleFonts.cairo(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: _inkPrimary,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Card Content & CTA
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayTitle(isArabic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: _inkPrimary,
                        height: 1.28,
                      ),
                    ),
                    const SizedBox(height: 3),
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        compat,
                        textDirection: compatLtr ? TextDirection.ltr : null,
                        textAlign: compatLtr
                            ? (isArabic ? TextAlign.right : TextAlign.left)
                            : TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          color: _inkMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _buildPriceRow(
                      price: item.price,
                      originalPrice: item.originalPrice,
                      hasDiscount: item.hasDiscount,
                      currency: currency,
                      fontSize: 14,
                    ),
                    const SizedBox(height: 7),
                    SizedBox(
                      width: double.infinity,
                      height: 32,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          controller.openWhatsApp(item);
                        },
                        icon: const Icon(
                          Icons.chat_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        label: Text(
                          isArabic ? 'شراء عبر واتساب' : 'Buy via WhatsApp',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          backgroundColor: _emerald,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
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
    );
  }

  /// Full-Width Horizontal List Card (RTL/LTR-safe directional layout)
  Widget _buildListCard(
    BuildContext context,
    MarketplaceItemModel item,
    MarketplaceController controller,
    bool isArabic,
  ) {
    final compat = item.compatibilityText(isArabic);
    final compatLtr = _isMostlyLtr(compat);
    final currency = item.displayCurrency(isArabic);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _border, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          Get.toNamed(AppRoutes.marketplaceDetails, arguments: item);
        },
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 122,
          child: Row(
            children: [
              SizedBox(
                width: 110,
                height: 122,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SafeNetworkImage(
                      url: item.primaryImage,
                      fit: BoxFit.cover,
                      fallbackIcon: Icons.car_repair_rounded,
                      iconColor: _inkLight,
                      iconSize: 30,
                    ),
                    PositionedDirectional(
                      top: 6,
                      start: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: _inkPrimary.withOpacity(0.84),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.conditionLabel(isArabic),
                          style: GoogleFonts.cairo(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (item.hasDiscount)
                      PositionedDirectional(
                        bottom: 6,
                        start: 6,
                        child: _buildDiscountBadge(item.discountPercentage),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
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
                                    fontWeight: FontWeight.w800,
                                    color: _inkPrimary,
                                  ),
                                ),
                              ),
                              if (item.city.trim().isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      size: 10.5,
                                      color: _brandOrange,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      item.city,
                                      style: GoogleFonts.cairo(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: _inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              compat,
                              textDirection:
                                  compatLtr ? TextDirection.ltr : null,
                              textAlign: compatLtr
                                  ? (isArabic ? TextAlign.right : TextAlign.left)
                                  : TextAlign.start,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 10.5,
                                color: _inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildPriceRow(
                              price: item.price,
                              originalPrice: item.originalPrice,
                              hasDiscount: item.hasDiscount,
                              currency: currency,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            height: 30,
                            child: OutlinedButton(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                Get.toNamed(
                                  AppRoutes.marketplaceDetails,
                                  arguments: item,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                side: const BorderSide(
                                  color: Color(0xFFCBD5E1),
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              child: Text(
                                isArabic ? 'تفاصيل' : 'Details',
                                style: GoogleFonts.cairo(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF334155),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            height: 30,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                controller.openWhatsApp(item);
                              },
                              icon: const Icon(
                                Icons.chat_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              label: Text(
                                isArabic ? 'شراء' : 'Buy',
                                style: GoogleFonts.cairo(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                backgroundColor: _emerald,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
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

  Widget _buildDiscountBadge(int percent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 2),
      decoration: BoxDecoration(
        color: _danger,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          '-$percent%',
          style: GoogleFonts.cairo(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.15,
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRow({
    required double price,
    required double? originalPrice,
    required bool hasDiscount,
    required String currency,
    required double fontSize,
  }) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 5,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _formatPrice(price),
                style: GoogleFonts.cairo(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  color: _brandOrange,
                  height: 1.15,
                ),
              ),
              TextSpan(
                text: ' $currency',
                style: GoogleFonts.cairo(
                  fontSize: fontSize - 3.5,
                  fontWeight: FontWeight.w800,
                  color: _brandOrangeDark,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (hasDiscount && originalPrice != null)
          Text(
            _formatPrice(originalPrice),
            style: GoogleFonts.cairo(
              fontSize: fontSize - 4,
              color: _inkLight,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }

  /// Stable Skeleton Grid during initial load (no fake catalog flash)
  Widget _buildSkeletonGrid() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: 266,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, __) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _border, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 120,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(5)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 12,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 10,
                        width: 90,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        height: 14,
                        width: 65,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 32,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          childCount: 4,
        ),
      ),
    );
  }

  /// Network Error & Retry State
  Widget _buildErrorState(MarketplaceController controller, bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _border, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: const Icon(
                  Icons.wifi_off_rounded,
                  color: _danger,
                  size: 26,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isArabic ? 'تعذر تحميل المتجر' : 'Could not load store',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                controller.errorMessage.value.isNotEmpty
                    ? controller.errorMessage.value
                    : (isArabic
                        ? 'يرجى التحقق من اتصالك بالإنترنت والمحاولة مجدداً.'
                        : 'Please check your internet connection and try again.'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: _inkMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => controller.loadAll(),
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: Text(
                  isArabic ? 'إعادة المحاولة' : 'Try Again',
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brandOrange,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Empty / No Filter Match State
  Widget _buildEmptyState(MarketplaceController controller, bool isArabic) {
    final isFiltered = controller.hasActiveFilters;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _border, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: _brandOrangeSoft,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _brandOrangeBorder),
                ),
                child: Icon(
                  isFiltered
                      ? Icons.filter_list_off_rounded
                      : Icons.inventory_2_outlined,
                  color: _brandOrange,
                  size: 26,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isFiltered
                    ? (isArabic
                        ? 'لم نجد قطعاً مطابقة للفلاتر'
                        : 'No parts matched your filters')
                    : (isArabic
                        ? 'لا توجد قطع متوفرة حالياً'
                        : 'No parts available right now'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: _inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isFiltered
                    ? (isArabic
                        ? 'جرّب تعديل كلمات البحث أو مسح الفلاتر لعرض جميع القطع المتوفرة.'
                        : 'Try different keywords or clear filters to browse available parts.')
                    : (isArabic
                        ? 'يمكنك إنشاء طلب قطعة غيار ليتواصل معك الموردون مباشرة.'
                        : 'You can create a spare part request and suppliers will send offers.'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: _inkMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              if (isFiltered)
                ElevatedButton.icon(
                  onPressed: controller.clearFilters,
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    isArabic ? 'مسح الفلاتر' : 'Clear filters',
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brandOrange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    elevation: 0,
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    isArabic ? 'طلب قطعة غيار' : 'Request a part',
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brandOrange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    elevation: 0,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketplaceFilterResult {
  final String sort;
  final String condition;
  final String make;
  final String city;
  final bool discountOnly;
  final double? minPrice;
  final double? maxPrice;

  const _MarketplaceFilterResult({
    required this.sort,
    required this.condition,
    required this.make,
    required this.city,
    required this.discountOnly,
    this.minPrice,
    this.maxPrice,
  });
}

class _MarketplaceFilterSheet extends StatefulWidget {
  final bool isArabic;
  final String initialSort;
  final String initialCondition;
  final String initialMake;
  final String initialCity;
  final bool initialDiscountOnly;
  final double? initialMinPrice;
  final double? initialMaxPrice;
  final List<String> makes;
  final List<String> cities;

  const _MarketplaceFilterSheet({
    required this.isArabic,
    required this.initialSort,
    required this.initialCondition,
    required this.initialMake,
    required this.initialCity,
    required this.initialDiscountOnly,
    this.initialMinPrice,
    this.initialMaxPrice,
    required this.makes,
    required this.cities,
  });

  @override
  State<_MarketplaceFilterSheet> createState() =>
      _MarketplaceFilterSheetState();
}

class _MarketplaceFilterSheetState extends State<_MarketplaceFilterSheet> {
  late String _sort;
  late String _condition;
  late String _make;
  late String _city;
  late bool _discountOnly;
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;

  @override
  void initState() {
    super.initState();
    _sort = widget.initialSort;
    _condition = widget.initialCondition;
    _make = widget.initialMake;
    _city = widget.initialCity;
    _discountOnly = widget.initialDiscountOnly;
    _minCtrl = TextEditingController(
      text: widget.initialMinPrice != null
          ? (widget.initialMinPrice!.toInt() == widget.initialMinPrice
              ? '${widget.initialMinPrice!.toInt()}'
              : widget.initialMinPrice!.toString())
          : '',
    );
    _maxCtrl = TextEditingController(
      text: widget.initialMaxPrice != null
          ? (widget.initialMaxPrice!.toInt() == widget.initialMaxPrice
              ? '${widget.initialMaxPrice!.toInt()}'
              : widget.initialMaxPrice!.toString())
          : '',
    );
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    HapticFeedback.selectionClick();
    _minCtrl.clear();
    _maxCtrl.clear();
    setState(() {
      _sort = 'default';
      _condition = 'all';
      _make = 'الكل';
      _city = 'الكل';
      _discountOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: Color(0xFFFF7A00),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isAr ? 'تصفية وترتيب السوق' : 'Filter & Sort Store',
                      style: GoogleFonts.cairo(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Sort By
                    _sectionTitle(isAr ? 'ترتيب حسب' : 'Sort by'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _choiceChip(
                          label: isAr ? 'الافتراضي' : 'Default',
                          selected: _sort == 'default',
                          onTap: () => setState(() => _sort = 'default'),
                        ),
                        _choiceChip(
                          label: isAr ? 'الأقل سعراً' : 'Lowest price',
                          icon: Icons.arrow_downward_rounded,
                          selected: _sort == 'price_asc',
                          onTap: () => setState(() => _sort = 'price_asc'),
                        ),
                        _choiceChip(
                          label: isAr ? 'الأعلى سعراً' : 'Highest price',
                          icon: Icons.arrow_upward_rounded,
                          selected: _sort == 'price_desc',
                          onTap: () => setState(() => _sort = 'price_desc'),
                        ),
                        _choiceChip(
                          label: isAr ? 'أعلى خصم' : 'Biggest discount',
                          icon: Icons.local_offer_outlined,
                          selected: _sort == 'discount',
                          onTap: () => setState(() => _sort = 'discount'),
                        ),
                        _choiceChip(
                          label: isAr ? 'الأحدث' : 'Newest',
                          icon: Icons.schedule_rounded,
                          selected: _sort == 'newest',
                          onTap: () => setState(() => _sort = 'newest'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. Condition
                    _sectionTitle(isAr ? 'حالة القطعة' : 'Condition'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _optionBox(
                            label: isAr ? 'الكل' : 'All',
                            selected: _condition == 'all',
                            onTap: () => setState(() => _condition = 'all'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _optionBox(
                            label: isAr ? 'جديد' : 'New',
                            selected: _condition == 'new',
                            onTap: () => setState(() => _condition = 'new'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _optionBox(
                            label: isAr ? 'أصلي' : 'OEM',
                            selected: _condition == 'oem',
                            onTap: () => setState(() => _condition = 'oem'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _optionBox(
                            label: isAr ? 'مستعمل' : 'Used',
                            selected: _condition == 'used',
                            onTap: () => setState(() => _condition = 'used'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3. Makes / Car Brands
                    if (widget.makes.length > 1) ...[
                      _sectionTitle(isAr ? 'ماركة السيارة' : 'Vehicle Make'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.makes.map((m) {
                          final label = (!isAr && m == 'الكل') ? 'All' : m;
                          return _choiceChip(
                            label: label,
                            selected: _make == m,
                            darkSelected: true,
                            onTap: () => setState(() => _make = m),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 4. City
                    if (widget.cities.isNotEmpty) ...[
                      _sectionTitle(isAr ? 'المدينة' : 'City'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _choiceChip(
                            label: isAr ? 'الكل' : 'All',
                            selected: _city == 'الكل',
                            onTap: () => setState(() => _city = 'الكل'),
                          ),
                          ...widget.cities.map(
                            (c) => _choiceChip(
                              label: c,
                              icon: Icons.location_on_outlined,
                              selected: _city == c,
                              onTap: () => setState(() => _city = c),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 5. Offers / Discount Toggle
                    _optionBox(
                      label: isAr
                          ? 'عرض القطع المخفضة فقط'
                          : 'Show discounted items only',
                      icon: Icons.local_offer_outlined,
                      selected: _discountOnly,
                      onTap: () =>
                          setState(() => _discountOnly = !_discountOnly),
                    ),
                    const SizedBox(height: 16),

                    // 6. Price Range
                    _sectionTitle(
                      isAr ? 'نطاق السعر (د.ل)' : 'Price Range (LYD)',
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _priceField(
                            controller: _minCtrl,
                            hint: isAr ? 'الحد الأدنى' : 'Min price',
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            '—',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ),
                        Expanded(
                          child: _priceField(
                            controller: _maxCtrl,
                            hint: isAr ? 'الحد الأقصى' : 'Max price',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer Actions
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, safeBottom + 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: OutlinedButton(
                      onPressed: _reset,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        side: const BorderSide(
                          color: Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        isAr ? 'إعادة تعيين' : 'Reset',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop(
                          _MarketplaceFilterResult(
                            sort: _sort,
                            condition: _condition,
                            make: _make,
                            city: _city,
                            discountOnly: _discountOnly,
                            minPrice: double.tryParse(_minCtrl.text.trim()),
                            maxPrice: double.tryParse(_maxCtrl.text.trim()),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        backgroundColor: const Color(0xFFFF7A00),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        isAr ? 'تطبيق الفلتر' : 'Apply Filters',
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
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

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF0F172A),
      ),
    );
  }

  Widget _optionBox({
    required String label,
    IconData? icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: selected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected
                      ? const Color(0xFFFF7A00)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? const Color(0xFFEA580C)
                        : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choiceChip({
    required String label,
    IconData? icon,
    required bool selected,
    bool darkSelected = false,
    required VoidCallback onTap,
  }) {
    final activeBg =
        darkSelected ? const Color(0xFF0F172A) : const Color(0xFFFF7A00);
    return Material(
      color: selected ? activeBg : const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: selected ? activeBg : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13,
                  color: selected ? Colors.white : const Color(0xFF64748B),
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? Colors.white : const Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priceField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        hintText: hint,
        hintStyle: GoogleFonts.cairo(
          fontSize: 12,
          color: const Color(0xFF94A3B8),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
        ),
      ),
    );
  }
}
