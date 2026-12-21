part of 'marketplace_screen.dart';

// Desktop layout of the market page. Phones never reach this file: every entry point in
// marketplace_screen.dart is behind isDesktopWeb().

typedef _M = MarketplaceScreen;

const double _webGap = 16;
const double _webCardHeight = 352;
const double _webRowHeight = 152;

extension _MarketplaceWeb on MarketplaceScreen {
  /// Space for the products after the sidebar, the page limit and the page padding.
  double _webWidth(BuildContext context) =>
      (MediaQuery.sizeOf(context).width - 248).clamp(0.0, 1600.0) - 32;

  /// Wide cards (photo beside the text) per row.
  int _webRowColumns(BuildContext context) => (_webWidth(context) / 440).floor().clamp(1, 3);

  int _webColumns(BuildContext context) => (_webWidth(context) / 270).floor().clamp(2, 5);

  SliverGridDelegate _webGrid(BuildContext context, {bool rows = false}) =>
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: rows ? _webRowColumns(context) : _webColumns(context),
        mainAxisSpacing: _webGap,
        crossAxisSpacing: _webGap,
        mainAxisExtent: rows ? _webRowHeight : _webCardHeight,
      );

  Widget _webHeader(BuildContext context, MarketplaceController controller, bool isArabic) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _webBanner(controller, isArabic),
          const SizedBox(height: _webGap),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: webBox(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchAndFilterRow(context, controller, isArabic),
                const SizedBox(height: 12),
                _webCategories(controller, isArabic),
              ],
            ),
          ),
          const SizedBox(height: _webGap),
          _buildActiveFiltersStrip(controller, isArabic),
          _webFeatured(context, controller, isArabic),
          _webSectionHeader(controller, isArabic),
          const SizedBox(height: 4),
        ],
      );

  /// Picture on the far side of the text. It has no lettering, so Arabic can mirror it.
  Widget _webBanner(MarketplaceController controller, bool isArabic) => Obx(() {
        const ink = Color(0xFF0B131B);
        final selected = controller.selectedCategory.value == 'الزيوت';
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Material(
            color: ink,
            child: InkWell(
              onTap: () => controller.selectCategory(selected ? 'الكل' : 'الزيوت'),
              child: SizedBox(
                height: 160,
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: 0,
                      top: 0,
                      bottom: 0,
                      width: 460,
                      child: Transform.flip(
                        flipX: isArabic,
                        child: const DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [ink, Color(0x000B131B)], stops: [0, .5]),
                          ),
                          child: Image(
                            image: AssetImage('lib/assets/oils_banner.jpg'),
                            fit: BoxFit.cover,
                            alignment: Alignment(0, .15),
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 32,
                      top: 0,
                      bottom: 0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isArabic ? 'زيوت المحركات والسوائل' : 'Engine Oils & Lubricants',
                              style: webText(24, Colors.white, FontWeight.w800, 1.3)),
                          const SizedBox(height: 4),
                          Text(
                              isArabic
                                  ? 'زيوت أصلية وتخليقية متوفرة للتسليم الفوري'
                                  : 'Genuine & synthetic oils ready for delivery',
                              style: webText(14, const Color(0xFFCBD5E1))),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                            decoration: BoxDecoration(
                              color: selected ? Colors.white : _M._brandOrange,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              selected
                                  ? (isArabic ? 'عرض كل القطع' : 'Show all parts')
                                  : (isArabic ? 'تصفح الزيوت' : 'Browse oils'),
                              style: webText(13, selected ? _M._inkPrimary : Colors.white, FontWeight.w800),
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

  /// All categories in view (they wrap), instead of a strip that has to be dragged.
  Widget _webCategories(MarketplaceController controller, bool isArabic) => Obx(() {
        final cats = controller.categories;
        final loading = cats.length <= 1 && controller.isLoading.value;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // ponytail: placeholder widths copied from today's categories; a changed list may wrap differently once loaded
            if (loading)
              for (final w in const <double>[50, 94, 99, 62, 151, 140, 145, 139, 133, 148, 137, 104])
                Container(
                  width: w,
                  height: 34,
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(17)),
                )
            else
              for (final cat in cats)
                Material(
                  color: controller.selectedCategory.value == cat ? _M._brandOrange : const Color(0xFFF1F5F9),
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => controller.selectCategory(cat),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Text(
                        !isArabic && cat == 'الكل' ? 'All' : cat,
                        style: webText(
                          12.5,
                          controller.selectedCategory.value == cat ? Colors.white : _M._inkSecondary,
                          FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        );
      });

  /// Stays in place while loading, so the products below don't get pushed down.
  Widget _webFeatured(BuildContext context, MarketplaceController controller, bool isArabic) => Obx(() {
        final items = controller.featuredItems;
        if (controller.hasActiveFilters || (items.isEmpty && !controller.isFeaturedLoading.value)) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: _WebFeaturedRow(
            title: isArabic ? 'عروض مميزة وحصرية' : 'Featured Deals',
            perPage: _webRowColumns(context),
            count: items.length,
            builder: (i) => _webRowCard(items[i], controller, isArabic),
          ),
        );
      });

  Widget _webSectionHeader(MarketplaceController controller, bool isArabic) => Obx(() {
        final grid = controller.isGridView.value;
        Widget view(IconData icon, bool on, String label) => Semantics(
              button: true,
              selected: on,
              label: label,
              child: InkWell(
                onTap: on ? null : controller.toggleView,
                child: Container(
                  width: 40,
                  height: 38,
                  color: on ? _M._brandOrangeSoft : Colors.white,
                  child: Icon(icon, size: 18, color: on ? _M._brandOrange : _M._inkLight),
                ),
              ),
            );
        return Row(
          children: [
            Text(isArabic ? 'قطع الغيار المتوفرة' : 'In-Stock Spare Parts',
                style: webText(18, _M._inkPrimary, FontWeight.w800)),
            const SizedBox(width: 10),
            if (controller.items.isNotEmpty)
              Text('${controller.visibleItems.length}', style: webText(14, _M._inkLight, FontWeight.w700)),
            const Spacer(),
            PopupMenuButton<String>(
              tooltip: '',
              position: PopupMenuPosition.under,
              color: Colors.white,
              initialValue: controller.selectedSort.value,
              onSelected: controller.selectSort,
              itemBuilder: (_) => [
                for (final sort in const ['default', 'newest', 'price_asc', 'price_desc', 'discount'])
                  PopupMenuItem(
                    value: sort,
                    height: 40,
                    child: Text(_sortLabel(sort, isArabic), style: webText(13, _M._inkPrimary)),
                  ),
              ],
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: webBox(radius: 8),
                child: Row(
                  children: [
                    const Icon(Icons.swap_vert_rounded, size: 18, color: _M._inkMuted),
                    const SizedBox(width: 6),
                    Text(
                      '${isArabic ? 'الترتيب' : 'Sort'}: ${_sortLabel(controller.selectedSort.value, isArabic)}',
                      style: webText(13, _M._inkPrimary, FontWeight.w700),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _M._inkMuted),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: webBox(radius: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Material(
                  child: Row(children: [
                    view(Icons.grid_view_rounded, grid, isArabic ? 'عرض شبكي' : 'Grid view'),
                    view(Icons.view_list_rounded, !grid, isArabic ? 'عرض قائمة' : 'List view'),
                  ]),
                ),
              ),
            ),
          ],
        );
      });

  Widget _webPhoto(MarketplaceItemModel item) => Stack(
        fit: StackFit.expand,
        children: [
          SafeNetworkImage(
            url: item.primaryImage,
            fallbackIcon: Icons.car_repair_rounded,
            iconColor: const Color(0xFFCBD5E1),
            backgroundColor: const Color(0xFFF1F5F9),
            iconSize: 44,
          ),
          if (item.hasDiscount)
            PositionedDirectional(
              top: 10,
              start: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: _M._danger, borderRadius: BorderRadius.circular(6)),
                child: Text('-${item.discountPercentage}%',
                    textDirection: TextDirection.ltr, style: webText(11.5, Colors.white, FontWeight.w800, 1.3)),
              ),
            ),
        ],
      );

  /// "New · Tripoli", title and the cars it fits.
  List<Widget> _webDetails(MarketplaceItemModel item, bool isArabic, {required int titleLines}) {
    final compat = item.compatibilityText(isArabic);
    return [
      Text(
        [item.conditionLabel(isArabic), if (item.city.trim().isNotEmpty) item.city.trim()].join('  •  '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: webText(11.5, _M._brandOrangeDark, FontWeight.w700),
      ),
      const SizedBox(height: 2),
      Text(
        item.displayTitle(isArabic),
        maxLines: titleLines,
        overflow: TextOverflow.ellipsis,
        style: webText(14.5, _M._inkPrimary, FontWeight.w800),
      ),
      const SizedBox(height: 2),
      Text(
        compat,
        textDirection: _isMostlyLtr(compat) ? TextDirection.ltr : null,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: webText(12, _M._inkMuted),
      ),
    ];
  }

  Widget _webPrice(MarketplaceItemModel item, bool isArabic) => _buildPriceRow(
        price: item.price,
        originalPrice: item.originalPrice,
        hasDiscount: item.hasDiscount,
        currency: item.displayCurrency(isArabic),
        fontSize: 18,
      );

  Widget _webBuy(MarketplaceItemModel item, MarketplaceController controller, String label) => SizedBox(
        height: 38,
        child: ElevatedButton.icon(
          onPressed: () => controller.openWhatsApp(item),
          icon: const Icon(Icons.chat_rounded, size: 15, color: Colors.white),
          label: Text(label, style: webText(12.5, Colors.white, FontWeight.w800)),
          style: ElevatedButton.styleFrom(
            backgroundColor: _M._emerald,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );

  void _webOpen(MarketplaceItemModel item) => Get.toNamed(AppRoutes.marketplaceDetails, arguments: item);

  Widget _webDetailsButton(MarketplaceItemModel item, bool isArabic) => SizedBox(
        height: 38,
        child: OutlinedButton(
          onPressed: () => _webOpen(item),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: Size.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(isArabic ? 'التفاصيل' : 'Details', style: webText(12.5, webInk, FontWeight.w700)),
        ),
      );

  Widget _webGridCard(MarketplaceItemModel item, MarketplaceController controller, bool isArabic) => WebCard(
        onTap: () => _webOpen(item),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _webPhoto(item)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ..._webDetails(item, isArabic, titleLines: 1),
                  const SizedBox(height: 8),
                  _webPrice(item, isArabic),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _webBuy(item, controller, isArabic ? 'شراء عبر واتساب' : 'WhatsApp')),
                    const SizedBox(width: 8),
                    _webDetailsButton(item, isArabic),
                  ]),
                ],
              ),
            ),
          ],
        ),
      );

  /// Photo beside the text: featured deals and the list view.
  Widget _webRowCard(MarketplaceItemModel item, MarketplaceController controller, bool isArabic) => WebCard(
        onTap: () => _webOpen(item),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 136, child: _webPhoto(item)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._webDetails(item, isArabic, titleLines: 2),
                    const Spacer(),
                    Row(children: [
                      Expanded(child: _webPrice(item, isArabic)),
                      _webBuy(item, controller, isArabic ? 'شراء' : 'Buy'),
                      const SizedBox(width: 8),
                      _webDetailsButton(item, isArabic),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

/// Featured deals in equal cards that fill the row, with arrows when there are more.
class _WebFeaturedRow extends StatefulWidget {
  final String title;
  final int perPage;
  final int count; // 0 while loading
  final Widget Function(int index) builder;
  const _WebFeaturedRow({required this.title, required this.perPage, required this.count, required this.builder});

  @override
  State<_WebFeaturedRow> createState() => _WebFeaturedRowState();
}

class _WebFeaturedRowState extends State<_WebFeaturedRow> {
  int _first = 0;

  @override
  Widget build(BuildContext context) {
    final last = (widget.count - widget.perPage).clamp(0, widget.count);
    final first = _first.clamp(0, last);
    final shown = widget.count == 0 ? widget.perPage : widget.count.clamp(widget.perPage.clamp(1, 2), widget.perPage);
    Widget arrow(IconData icon, int to) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: IconButton(
            onPressed: to == first ? null : () => setState(() => _first = to),
            icon: Icon(icon, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _M._inkPrimary,
              disabledForegroundColor: const Color(0xFFCBD5E1),
              fixedSize: const Size(36, 36),
              minimumSize: const Size(36, 36),
              padding: EdgeInsets.zero,
              side: const BorderSide(color: _M._border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        );
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: Row(children: [
            Text(widget.title, style: webText(18, _M._inkPrimary, FontWeight.w800)),
            const Spacer(),
            // These two icons flip by themselves in Arabic.
            if (last > 0) ...[
              arrow(Icons.arrow_back_rounded, (first - widget.perPage).clamp(0, last)),
              arrow(Icons.arrow_forward_rounded, (first + widget.perPage).clamp(0, last)),
            ],
          ]),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: _webRowHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = first; i < first + shown; i++) ...[
                if (i > first) const SizedBox(width: _webGap),
                Expanded(
                  child: widget.count == 0
                      ? const WebCard()
                      : i < widget.count
                          ? widget.builder(i)
                          : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
