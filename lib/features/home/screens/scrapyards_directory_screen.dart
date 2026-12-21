import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/web/web_card.dart';
import '../../../core/web/web_shell.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../../routes/app_routes.dart';
import '../../auth/models/user_model.dart';
import '../services/workshop_api_service.dart';
import 'scrapyard_car_form_screen.dart' show scrapyardParts, scrapyardPartLabel;

const _orange = Color(0xFFFF7A00);
const _orangeSoft = Color(0xFFFFF7ED);
const _orangeBorder = Color(0xFFFFEDD5);
const _purple = Color(0xFF7C3AED);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _line = Color(0xFFE2E8F0);
const _bg = Color(0xFFF8FAFC);
const _green = Color(0xFF16A34A);

bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
String _t(String ar, String en) => _isAr ? ar : en;

/// One scrapyard from the public directory, with its car posts.
class ScrapyardListing {
  ScrapyardListing(this.info, this.cars);

  factory ScrapyardListing.fromJson(Map<String, dynamic> json) => ScrapyardListing(
        json,
        (json['cars'] is List ? json['cars'] as List : const [])
            .whereType<Map>()
            .map((e) => ScrapyardCarPost.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  final Map<String, dynamic> info;
  final List<ScrapyardCarPost> cars;

  String _s(String key) => (info[key] ?? '').toString().trim();
  String get name => _s('companyName');
  String get phone => _s('phoneNumber');
  bool get verified => info['verificationStatus'] == 'approved';
  double? get lat => (info['latitude'] as num?)?.toDouble();
  double? get lng => (info['longitude'] as num?)?.toDouble();

  /// wa.me needs international digits; local Libyan numbers start with 0.
  String get whatsappDigits {
    var d = (_s('whatsapp').isNotEmpty ? _s('whatsapp') : phone).replaceAll(RegExp(r'[^\d]'), '');
    if (d.startsWith('00')) {
      d = d.substring(2);
    } else if (d.startsWith('0')) {
      d = '218${d.substring(1)}';
    }
    return d;
  }

  String get location {
    final repo = Get.isRegistered<LibyaLocationRepository>() ? Get.find<LibyaLocationRepository>() : null;
    final r = _s('region'), c = _s('city');
    final region = repo != null && r.isNotEmpty ? repo.getRegionName(r) : r;
    final city = repo != null && r.isNotEmpty && c.isNotEmpty ? repo.getCityName(r, c) : c;
    return [_s('address'), city, region].where((e) => e.isNotEmpty).toSet().join(' • ');
  }

  String get searchText => [name, _s('address'), _s('city'), _s('region')].join(' ').toLowerCase();
}

String _carText(ScrapyardCarPost c) =>
    [c.title, c.make, c.model, c.color, c.notes, '${c.year ?? ''}', ...c.parts, ...c.parts.map((p) => scrapyardParts[p] ?? '')]
        .join(' ')
        .toLowerCase();

/// Search + part filter. A yard whose name/address matches keeps all its cars (unless a part is
/// picked); otherwise only matching cars stay, and yards left with none are hidden.
List<ScrapyardListing> filterScrapyards(List<ScrapyardListing> yards, String query, String part) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty && part.isEmpty) return yards;
  final out = <ScrapyardListing>[];
  for (final y in yards) {
    final yardHit = q.isNotEmpty && y.searchText.contains(q);
    final cars = y.cars
        .where((c) => (part.isEmpty || c.parts.contains(part)) && (q.isEmpty || yardHit || _carText(c).contains(q)))
        .toList();
    if (cars.isNotEmpty || (yardHit && part.isEmpty)) out.add(ScrapyardListing(y.info, cars));
  }
  return out;
}

Future<void> _launch(String url) async {
  final uri = Uri.tryParse(url);
  if (uri != null && await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Widget _actionBtn({
  required IconData icon,
  required String label,
  required Color bg,
  required Color fg,
  Color? border,
  required VoidCallback onTap,
}) {
  return Material(
    color: bg,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
      side: border != null ? BorderSide(color: border) : BorderSide.none,
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w800, color: fg)),
          ],
        ),
      ),
    ),
  );
}

/// Call / WhatsApp / Map buttons for a yard (only the ones it has data for).
List<Widget> _contactButtons(ScrapyardListing y) => [
      if (y.phone.isNotEmpty)
        _actionBtn(
          icon: Icons.phone_outlined,
          label: _t('اتصال', 'Call'),
          bg: _orange,
          fg: Colors.white,
          onTap: () => _launch('tel:${y.phone}'),
        ),
      if (y.whatsappDigits.isNotEmpty)
        _actionBtn(
          icon: Icons.chat_rounded,
          label: _t('واتساب', 'WhatsApp'),
          bg: _green,
          fg: Colors.white,
          onTap: () => _launch('https://wa.me/${y.whatsappDigits}'),
        ),
      if (y.lat != null && y.lng != null)
        _actionBtn(
          icon: Icons.location_on_outlined,
          label: _t('الخريطة', 'Map'),
          bg: _bg,
          fg: _ink,
          border: _line,
          onTap: () => _launch('https://www.google.com/maps/search/?api=1&query=${y.lat},${y.lng}'),
        ),
    ];

Widget _detailsButton(VoidCallback onTap) => _actionBtn(
      icon: Icons.info_outline_rounded,
      label: _t('التفاصيل', 'Details'),
      bg: _orangeSoft,
      fg: const Color(0xFFC2410C),
      border: _orangeBorder,
      onTap: onTap,
    );

Widget _verifiedBadge() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: _green.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
      child: Text(_t('موثق ✓', 'Verified ✓'),
          style: GoogleFonts.cairo(fontSize: 10.5, fontWeight: FontWeight.w800, color: _green)),
    );

Widget _partChip(String part) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _orangeSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _orangeBorder),
      ),
      child: Text(scrapyardPartLabel(part),
          style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFFC2410C))),
    );

PreferredSizeWidget _appBar(String title) => AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      leadingWidth: 56,
      leading: const SpurgoBackButton(),
      shape: const Border(bottom: BorderSide(color: _line, width: 1.2)),
      titleSpacing: 4,
      title: Text(title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.cairo(fontSize: 15.5, fontWeight: FontWeight.w800, color: _ink)),
    );

// ─────────────────────────────────────────────────────────────────────────────

/// Customer-facing list of scrapyards (روابش) and the cars they are parting out.
class ScrapyardsDirectoryScreen extends StatefulWidget {
  const ScrapyardsDirectoryScreen({super.key});

  @override
  State<ScrapyardsDirectoryScreen> createState() => _ScrapyardsDirectoryScreenState();
}

class _ScrapyardsDirectoryScreenState extends State<ScrapyardsDirectoryScreen> {
  late final WorkshopApiService _api =
      Get.isRegistered<WorkshopApiService>() ? Get.find<WorkshopApiService>() : Get.put(WorkshopApiService());

  final _search = TextEditingController();
  bool _loading = true;
  String _part = '';
  List<ScrapyardListing> _yards = [];

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final res = await _api.fetchScrapyards();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res.isSuccess && res.data != null) _yards = res.data!.map(ScrapyardListing.fromJson).toList();
    });
    if (!res.isSuccess) {
      AppSnackbar.error(res.error ?? _t('تعذر تحميل قائمة الروابش', 'Failed to load scrapyards'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = filterScrapyards(_yards, _search.text, _part);
    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar(_t('قائمة الروابش', 'Scrapyards')),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: _ink),
                  decoration: InputDecoration(
                    hintText: _t('ابحث بالسيارة، الموديل، القطعة أو المدينة...',
                        'Search by car, model, part or city...'),
                    hintStyle: GoogleFonts.cairo(fontSize: 12.5, color: _muted),
                    prefixIcon: const Icon(Icons.search_rounded, color: _muted),
                    suffixIcon: _search.text.isNotEmpty
                        ? IconButton(onPressed: _search.clear, icon: const Icon(Icons.close_rounded, size: 18))
                        : null,
                    filled: true,
                    fillColor: _bg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: _line)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: _line)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: _orange, width: 1.5)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _filterChip('', _t('كل القطع', 'All parts')),
                      for (final p in scrapyardParts.keys) _filterChip(p, scrapyardPartLabel(p)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: _line),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              color: _orange,
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: _orange))
                  : visible.isEmpty
                      ? _emptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: CardRows(context, visible.length, max: 2).length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: CardRows(context, visible.length, max: 2).builder((_, i) => _yardCard(visible[i])),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final active = _part == value;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: () => setState(() => _part = value),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? _orange : _bg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: active ? _orange : _line),
          ),
          child: Text(label,
              style: GoogleFonts.cairo(
                  fontSize: 12, fontWeight: FontWeight.w700, color: active ? Colors.white : _ink)),
        ),
      ),
    );
  }

  Widget _emptyState() {
    final filtered = _search.text.trim().isNotEmpty || _part.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 60),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _line, width: 1.2),
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _purple.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.car_repair_rounded, color: _purple, size: 26),
              ),
              const SizedBox(height: 12),
              Text(
                filtered
                    ? _t('لا توجد نتائج مطابقة', 'No matching results')
                    : _t('لا توجد روابش حالياً', 'No scrapyards yet'),
                style: GoogleFonts.cairo(fontSize: 14.5, fontWeight: FontWeight.w800, color: _ink),
              ),
              if (filtered)
                Text(
                  _t('جرّب كلمة أخرى أو قطعة مختلفة.', 'Try another word or part.'),
                  style: GoogleFonts.cairo(fontSize: 12, color: _muted),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _yardCard(ScrapyardListing y) {
    final location = y.location;
    // A search may have hidden some of its cars; the details show them all.
    void open() => Get.toNamed(AppRoutes.scrapyardDetails,
        arguments: _yards.firstWhere((o) => identical(o.info, y.info), orElse: () => y));
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _purple.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _purple.withOpacity(0.18)),
                  ),
                  child: const Icon(Icons.car_repair_rounded, color: _purple, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(y.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(fontSize: 14.5, fontWeight: FontWeight.w800, color: _ink)),
                      Text(
                        [
                          if (location.isNotEmpty) location,
                          '${y.cars.length} ${_t('سيارة', y.cars.length == 1 ? 'car' : 'cars')}',
                        ].join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(fontSize: 11.5, color: _muted),
                      ),
                    ],
                  ),
                ),
                if (y.verified) _verifiedBadge(),
              ],
            ),
          ),
          if (y.cars.isNotEmpty)
            SizedBox(
              height: 158,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: y.cars.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => SizedBox(width: 160, child: _carTile(y, y.cars[i])),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(_t('لم يضف هذا الرابش سيارات بعد.', 'This scrapyard has not added cars yet.'),
                  style: GoogleFonts.cairo(fontSize: 12, color: _muted)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Wrap(spacing: 8, runSpacing: 8, children: [..._contactButtons(y), _detailsButton(open)]),
          ),
        ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

Widget _carTile(ScrapyardListing y, ScrapyardCarPost car) {
  final sub = [
    if (car.year != null) '${car.year}',
    if (car.parts.isNotEmpty) '${car.parts.length} ${_t('قطعة متوفرة', 'parts')}',
  ].join(' • ');
  return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => Get.toNamed(AppRoutes.scrapyardCar, arguments: {'yard': y, 'car': car}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.6,
                child: SafeNetworkImage(
                  url: car.images.isEmpty ? null : car.images.first,
                  borderRadius: BorderRadius.circular(6),
                  fallbackIcon: Icons.directions_car_rounded,
                  backgroundColor: _bg,
                ),
              ),
              if (car.images.length > 1)
                PositionedDirectional(
                  bottom: 6,
                  start: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                        color: _ink.withOpacity(0.7), borderRadius: BorderRadius.circular(20)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.photo_library_outlined, size: 11, color: Colors.white),
                      const SizedBox(width: 3),
                      Text('${car.images.length}',
                          style: GoogleFonts.cairo(
                              fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white, height: 1.3)),
                    ]),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(car.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w800, color: _ink, height: 1.3)),
          if (sub.isNotEmpty)
            Text(sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(fontSize: 10.5, color: _muted, height: 1.3)),
          Text(_t('عرض التفاصيل', 'View details'),
              style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w800, color: _orange, height: 1.5)),
        ],
      ),
    );
}

Widget _card({String? title, required Widget child}) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title, style: GoogleFonts.cairo(fontSize: 13.5, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 8),
          ],
          child,
        ],
      ),
    );

/// Titled boxes in one column on phones; on desktop [side] sits beside [main].
Widget _detailsPage(BuildContext context, String title, {required List<Widget> main, required List<Widget> side}) {
  if (isDesktopWeb(context)) {
    return WebPage(
      title: title,
      leading: const SpurgoBackButton(margin: EdgeInsets.zero),
      main: main,
      side: side,
    );
  }
  return Scaffold(
    backgroundColor: _bg,
    appBar: _appBar(title),
    body: ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: main.length + side.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => [...main, ...side][i],
    ),
  );
}

Widget _section(BuildContext context, {String? title, required Widget child}) =>
    isDesktopWeb(context) ? WebSection(title: title, child: child) : _card(title: title, child: child);

/// One scrapyard: who and where it is, how to reach it, and all its cars.
class ScrapyardDetailsScreen extends StatelessWidget {
  const ScrapyardDetailsScreen({super.key, required this.yard});

  final ScrapyardListing yard;

  @override
  Widget build(BuildContext context) {
    final y = yard;
    return _detailsPage(
      context,
      _t('تفاصيل الرابش', 'Scrapyard details'),
      main: [
        _section(
          context,
          title: '${_t('السيارات', 'Cars')} (${y.cars.length})',
          child: y.cars.isEmpty
              ? Text(_t('لم يضف هذا الرابش سيارات بعد.', 'This scrapyard has not added cars yet.'),
                  style: GoogleFonts.cairo(fontSize: 12, color: _muted))
              : LayoutBuilder(builder: (_, box) {
                  final columns = (box.maxWidth / 240).floor().clamp(2, 4);
                  final width = (box.maxWidth - 12 * (columns - 1)) / columns;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 16,
                    children: [for (final car in y.cars) SizedBox(width: width, child: _carTile(y, car))],
                  );
                }),
        ),
      ],
      side: [_section(context, title: _t('الرابش', 'Scrapyard'), child: _yardInfo(y))],
    );
  }
}

Widget _yardInfo(ScrapyardListing y) {
  final contacts = _contactButtons(y);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Icon(Icons.car_repair_rounded, size: 18, color: _purple),
          const SizedBox(width: 6),
          Expanded(
            child: Text(y.name, style: GoogleFonts.cairo(fontSize: 13.5, fontWeight: FontWeight.w800, color: _ink)),
          ),
          if (y.verified) _verifiedBadge(),
        ],
      ),
      if (y.location.isNotEmpty)
        Text(y.location, style: GoogleFonts.cairo(fontSize: 12, color: _muted, height: 1.4)),
      if (y.phone.isNotEmpty)
        SelectableText(y.phone,
            textDirection: TextDirection.ltr,
            style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: _ink, height: 1.8)),
      if (contacts.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: contacts),
      ],
    ],
  );
}

/// One car post: photos, details, parts, notes, and how to reach the yard.
class ScrapyardCarDetailsScreen extends StatefulWidget {
  const ScrapyardCarDetailsScreen({super.key, required this.yard, required this.car});

  final ScrapyardListing yard;
  final ScrapyardCarPost car;

  @override
  State<ScrapyardCarDetailsScreen> createState() => _ScrapyardCarDetailsScreenState();
}

class _ScrapyardCarDetailsScreenState extends State<ScrapyardCarDetailsScreen> {
  int _page = 0;

  /// One large photo; the small ones under it switch it.
  Widget _webPhotos() {
    final photos = widget.car.images;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SafeNetworkImage(
          url: photos.isEmpty ? null : photos[_page],
          width: double.infinity,
          height: 460,
          borderRadius: BorderRadius.circular(12),
          fallbackIcon: Icons.directions_car_rounded,
          backgroundColor: _line,
        ),
        if (photos.length > 1) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (var i = 0; i < photos.length; i++)
              InkWell(
                onTap: () => setState(() => _page = i),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: i == _page ? _orange : _line, width: 2),
                  ),
                  child: SafeNetworkImage(
                    url: photos[i],
                    width: 104,
                    height: 68,
                    borderRadius: BorderRadius.circular(5),
                    fallbackIcon: Icons.directions_car_rounded,
                  ),
                ),
              ),
          ]),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    final y = widget.yard;
    final d = car.createdAt.toLocal();
    final meta = [
      if (car.year != null) '${car.year}',
      if (car.color.isNotEmpty) car.color,
      '${_t('نُشرت', 'Posted')} ${d.day}/${d.month}/${d.year}',
    ].join('  •  ');
    final info = [
      if (car.parts.isNotEmpty)
        _section(
          context,
          title: _t('القطع المتوفرة', 'Parts available'),
          child: Wrap(spacing: 6, runSpacing: 6, children: car.parts.map(_partChip).toList()),
        ),
      if (car.notes.isNotEmpty)
        _section(
          context,
          title: _t('ملاحظات', 'Notes'),
          child: Text(car.notes,
              style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF334155), height: 1.5)),
        ),
    ];
    final yardBox = _section(context, title: _t('الرابش', 'Scrapyard'), child: _yardInfo(y));

    if (isDesktopWeb(context)) {
      return _detailsPage(context, car.title, main: [_webPhotos(), ...info], side: [
        _section(
          context,
          title: car.title,
          child: Text(meta, style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w600, color: _muted)),
        ),
        yardBox,
      ]);
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar(car.title),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  itemCount: car.images.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => SafeNetworkImage(
                    url: car.images[i],
                    fallbackIcon: Icons.directions_car_rounded,
                    backgroundColor: _line,
                  ),
                ),
                if (car.images.length > 1)
                  PositionedDirectional(
                    bottom: 10,
                    end: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                          color: _ink.withOpacity(0.7), borderRadius: BorderRadius.circular(20)),
                      child: Text('${_page + 1}/${car.images.length}',
                          style: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(car.title,
                    style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w900, color: _ink, height: 1.3)),
                Text(meta, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: _muted)),
                const SizedBox(height: 14),
                for (final box in info) ...[box, const SizedBox(height: 12)],
                yardBox,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
