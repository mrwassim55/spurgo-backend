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
import '../../auth/controllers/auth_controller.dart';
import '../services/workshop_api_service.dart';

const _orange = Color(0xFFFF7A00);
const _orangeSoft = Color(0xFFFFF7ED);
const _orangeBorder = Color(0xFFFFEDD5);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _line = Color(0xFFE2E8F0);
const _bg = Color(0xFFF8FAFC);
const _green = Color(0xFF16A34A);

WorkshopApiService get _api => Get.isRegistered<WorkshopApiService>()
    ? Get.find<WorkshopApiService>()
    : Get.put(WorkshopApiService());

bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
String _t(String ar, String en) => _isAr ? ar : en;

String _resolveLocation(Map<String, dynamic> w) {
  final repo = Get.isRegistered<LibyaLocationRepository>()
      ? Get.find<LibyaLocationRepository>()
      : null;
  final rId = (w['region'] ?? '').toString().trim();
  final cId = (w['city'] ?? '').toString().trim();
  final addr = (w['address'] ?? '').toString().trim();

  String rName = rId;
  String cName = cId;
  if (repo != null) {
    if (rId.isNotEmpty) rName = repo.getRegionName(rId);
    if (rId.isNotEmpty && cId.isNotEmpty) cName = repo.getCityName(rId, cId);
  }
  return [addr, cName, rName].where((e) => e.isNotEmpty).join(' • ');
}

Future<void> _launch(String url) async {
  final uri = Uri.tryParse(url);
  if (uri != null && await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> _showMessageDialog(BuildContext context, Map<String, dynamic> workshop) async {
  final user = Get.find<AuthController>().currentUser.value;
  final nameCtrl = TextEditingController(text: user?.fullName ?? '');
  final phoneCtrl = TextEditingController(text: user?.phoneNumber ?? '');
  final msgCtrl = TextEditingController();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: Text(
        _t(
          'مراسلة ${workshop['companyName'] ?? workshop['fullName']}',
          'Message ${workshop['companyName'] ?? workshop['fullName']}',
        ),
        style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: _t('الاسم', 'Name'),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: _t('رقم الهاتف (اختياري)', 'Phone (optional)'),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: msgCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: _t('الرسالة', 'Message'),
                hintText: _t(
                  'اكتب تفاصيل العطل أو استفسارك...',
                  'Describe your issue or inquiry...',
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(_t('إلغاء', 'Cancel'), style: GoogleFonts.cairo()),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: _orange,
            foregroundColor: Colors.white,
          ),
          child: Text(
            _t('إرسال', 'Send'),
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  final senderName = nameCtrl.text.trim();
  final senderPhone = phoneCtrl.text.trim();
  final message = msgCtrl.text.trim();
  nameCtrl.dispose();
  phoneCtrl.dispose();
  msgCtrl.dispose();

  if (confirmed == true) {
    if (senderName.isEmpty || message.isEmpty) {
      AppSnackbar.error(
        _t('يرجى إدخال الاسم والرسالة', 'Please enter name and message'),
      );
      return;
    }
    final res = await _api.sendMessageToWorkshop(
      workshopId: workshop['id'].toString(),
      senderName: senderName,
      senderPhone: senderPhone,
      message: message,
    );
    if (res.isSuccess) {
      AppSnackbar.success(
        _t('تم إرسال رسالتك إلى الورشة بنجاح', 'Message sent to workshop'),
      );
    } else {
      AppSnackbar.error(
        res.error ?? _t('تعذر إرسال الرسالة', 'Failed to send message'),
      );
    }
  }
}

List<String> _specsOf(Map<String, dynamic> w) => (w['specializations'] ?? '')
    .toString()
    .split(',')
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty)
    .toList();

Widget _specChips(List<String> specs) => Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final s in specs)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _orangeSoft,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: _orangeBorder),
            ),
            child: Text(
              s,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFC2410C),
              ),
            ),
          ),
      ],
    );

Widget _verifiedBadge() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        _t('موثق ✓', 'Verified ✓'),
        style: GoogleFonts.cairo(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: _green,
        ),
      ),
    );

/// Call / WhatsApp / Map / Message: only the ones the workshop has data for.
List<Widget> _contactButtons(BuildContext context, Map<String, dynamic> w) {
  final phone = (w['phoneNumber'] ?? '').toString().trim();
  final whatsapp = (w['whatsapp'] ?? '').toString().trim();
  final waDigits = (whatsapp.isNotEmpty ? whatsapp : phone)
      .replaceAll(RegExp(r'[^\d]'), '');
  final lat = w['latitude'];
  final lng = w['longitude'];
  final hasCoords = lat != null && lng != null;

  return [
          if (phone.isNotEmpty)
            _actionBtn(
              icon: Icons.phone_outlined,
              label: _t('اتصال', 'Call'),
              bg: _orange,
              fg: Colors.white,
              onTap: () => _launch('tel:$phone'),
            ),
          if (waDigits.isNotEmpty)
            _actionBtn(
              icon: Icons.chat_rounded,
              label: _t('واتساب', 'WhatsApp'),
              bg: _green,
              fg: Colors.white,
              onTap: () => _launch('https://wa.me/$waDigits'),
            ),
          if (hasCoords)
            _actionBtn(
              icon: Icons.location_on_outlined,
              label: _t('الخريطة', 'Map'),
              bg: _bg,
              fg: _ink,
              border: _line,
              onTap: () => _launch(
                  'https://www.google.com/maps/search/?api=1&query=$lat,$lng'),
            ),
          _actionBtn(
            icon: Icons.mail_outline_rounded,
            label: _t('مراسلة', 'Message'),
            bg: _ink,
            fg: Colors.white,
            onTap: () => _showMessageDialog(context, w),
          ),
  ];
}

Widget _actionBtn({
  required IconData icon,
  required String label,
  required Color bg,
  required Color fg,
  Color? border,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: border != null ? Border.all(color: border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    ),
  );
}

PreferredSizeWidget _appBar(String title) => AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      leadingWidth: 56,
      leading: const SpurgoBackButton(),
      shape: const Border(bottom: BorderSide(color: _line, width: 1.2)),
      titleSpacing: 4,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.cairo(
          fontSize: 15.5,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
    );

class WorkshopsDirectoryScreen extends StatefulWidget {
  const WorkshopsDirectoryScreen({super.key});

  @override
  State<WorkshopsDirectoryScreen> createState() =>
      _WorkshopsDirectoryScreenState();
}

class _WorkshopsDirectoryScreenState extends State<WorkshopsDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _loading = true;
  String _selectedSpec = '';
  List<Map<String, dynamic>> _workshops = [];

  List<String> get _specialities => _isAr
      ? const [
          'ميكانيك عام',
          'كهرباء سيارات',
          'سمكرة ودهان',
          'تكييف سيارات',
          'فحص كمبيوتر',
          'عفشة وميزان',
          'ناقل حركة (جير)',
          'إطارات وزيوت',
        ]
      : const [
          'General Mechanics',
          'Auto Electrical',
          'Body & Paint',
          'Car A/C',
          'Computer Diagnostics',
          'Suspension & Alignment',
          'Transmission',
          'Tires & Oil',
        ];

  @override
  void initState() {
    super.initState();
    _loadWorkshops();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWorkshops() async {
    setState(() => _loading = true);
    final res = await _api.fetchWorkshops(
      search: _searchController.text.trim(),
      specialization: _selectedSpec,
    );
    if (!mounted) return;
    if (res.isSuccess && res.data != null) {
      setState(() {
        _workshops = res.data!;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      AppSnackbar.error(
        res.error ?? _t('تعذر تحميل قائمة الورش', 'Failed to load workshops'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar(_t('قائمة الورش', 'Workshops Directory')),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _loadWorkshops(),
                  decoration: InputDecoration(
                    hintText: _t('ابحث باسم الورشة، المدينة أو التخصص...',
                        'Search by name, city or speciality...'),
                    hintStyle: GoogleFonts.cairo(fontSize: 12.5, color: _muted),
                    prefixIcon: const Icon(Icons.search_rounded, color: _muted),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _loadWorkshops();
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    filled: true,
                    fillColor: _bg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: _line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: _line),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _filterChip('', _t('الكل', 'All')),
                      ..._specialities.map((s) => _filterChip(s, s)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: _line),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadWorkshops,
              color: _orange,
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: _orange))
                  : _workshops.isEmpty
                      ? ListView(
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
                                      color: _orangeSoft,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: _orangeBorder),
                                    ),
                                    child: const Icon(Icons.handyman_rounded,
                                        color: _orange, size: 26),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _t('لا توجد ورش مطابقة حالياً',
                                        'No matching workshops found'),
                                    style: GoogleFonts.cairo(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: _ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: CardRows(context, _workshops.length).length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: CardRows(context, _workshops.length)
                              .builder((_, i) => _buildWorkshopCard(_workshops[i])),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final active = _selectedSpec == value;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: () {
          setState(() => _selectedSpec = value);
          _loadWorkshops();
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? _orange : _bg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: active ? _orange : _line),
          ),
          child: Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : _ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWorkshopCard(Map<String, dynamic> w) {
    final name = (w['companyName'] ?? w['fullName'] ?? '').toString().trim();
    final location = _resolveLocation(w);
    final specs = _specsOf(w);
    void open() => Get.toNamed(AppRoutes.workshopDetails, arguments: w);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _orangeSoft,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _orangeBorder),
                ),
                child: const Icon(Icons.handyman_rounded,
                    color: _orange, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.cairo(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    if (location.isNotEmpty)
                      Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(fontSize: 11.5, color: _muted),
                      ),
                  ],
                ),
              ),
              if (w['verificationStatus'] == 'approved') _verifiedBadge(),
            ],
          ),
          if (specs.isNotEmpty) ...[
            const SizedBox(height: 10),
            _specChips(specs),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._contactButtons(context, w),
              _actionBtn(
                icon: Icons.info_outline_rounded,
                label: _t('التفاصيل', 'Details'),
                bg: _orangeSoft,
                fg: const Color(0xFFC2410C),
                border: _orangeBorder,
                onTap: open,
              ),
            ],
          ),
        ],
      ),
        ),
      ),
    );
  }
}

/// One workshop: who runs it, what it repairs, where it is and how to reach it.
class WorkshopDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> workshop;
  const WorkshopDetailsScreen({super.key, required this.workshop});

  Widget _card({String? title, required Widget child}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _line, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: _ink)),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      );

  Widget _row(IconData icon, String label, String value, {bool ltr = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: _orange),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: GoogleFonts.cairo(fontSize: 11.5, color: _muted)),
                  SelectableText(
                    value,
                    textDirection: ltr ? TextDirection.ltr : null,
                    style: GoogleFonts.cairo(fontSize: 13.5, fontWeight: FontWeight.w700, color: _ink),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final w = workshop;
    String field(String key) => (w[key] ?? '').toString().trim();
    final owner = field('fullName');
    final name = field('companyName').isEmpty ? owner : field('companyName');
    final phone = field('phoneNumber');
    final whatsapp = field('whatsapp');
    final location = _resolveLocation(w);
    final specs = _specsOf(w);

    final web = isDesktopWeb(context);
    final header = Row(
      children: [
        SafeNetworkImage(
          url: field('avatar'),
          width: web ? 96 : 72,
          height: web ? 96 : 72,
          borderRadius: BorderRadius.circular(10),
          fallbackIcon: Icons.handyman_rounded,
          iconSize: web ? 42 : 32,
          iconColor: _orange,
          backgroundColor: _orangeSoft,
        ),
        SizedBox(width: web ? 20 : 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: GoogleFonts.cairo(
                      fontSize: web ? 22 : 18, fontWeight: FontWeight.w900, color: _ink, height: 1.35)),
              if (field('verificationStatus') == 'approved') ...[
                const SizedBox(height: 6),
                _verifiedBadge(),
              ],
            ],
          ),
        ),
      ],
    );
    final contact = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (location.isNotEmpty) _row(Icons.location_on_outlined, _t('العنوان', 'Address'), location),
        if (owner.isNotEmpty && owner != name)
          _row(Icons.person_outline_rounded, _t('صاحب الورشة', 'Owner'), owner),
        if (phone.isNotEmpty) _row(Icons.phone_outlined, _t('الهاتف', 'Phone'), phone, ltr: true),
        if (whatsapp.isNotEmpty && whatsapp != phone)
          _row(Icons.chat_outlined, _t('واتساب', 'WhatsApp'), whatsapp, ltr: true),
        Wrap(spacing: 8, runSpacing: 8, children: _contactButtons(context, w)),
      ],
    );
    final title = _t('تفاصيل الورشة', 'Workshop details');
    final specsTitle = _t('التخصصات', 'Specialities');
    final contactTitle = _t('الموقع ومعلومات التواصل', 'Location and contact');

    if (web) {
      return WebPage(
        title: title,
        leading: const SpurgoBackButton(margin: EdgeInsets.zero),
        main: [
          WebSection(child: header),
          if (specs.isNotEmpty) WebSection(title: specsTitle, child: _specChips(specs)),
        ],
        side: [WebSection(title: contactTitle, child: contact)],
      );
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar(title),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(child: header),
          if (specs.isNotEmpty) _card(title: specsTitle, child: _specChips(specs)),
          _card(title: contactTitle, child: contact),
        ],
      ),
    );
  }
}
