import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../auth/controllers/auth_controller.dart';
import '../services/workshop_api_service.dart';

class WorkshopsDirectoryScreen extends StatefulWidget {
  const WorkshopsDirectoryScreen({super.key});

  @override
  State<WorkshopsDirectoryScreen> createState() =>
      _WorkshopsDirectoryScreenState();
}

class _WorkshopsDirectoryScreenState extends State<WorkshopsDirectoryScreen> {
  static const _orange = Color(0xFFFF7A00);
  static const _orangeSoft = Color(0xFFFFF7ED);
  static const _orangeBorder = Color(0xFFFFEDD5);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF16A34A);

  late final WorkshopApiService _api = Get.isRegistered<WorkshopApiService>()
      ? Get.find<WorkshopApiService>()
      : Get.put(WorkshopApiService());

  final TextEditingController _searchController = TextEditingController();
  bool _loading = true;
  String _selectedSpec = '';
  List<Map<String, dynamic>> _workshops = [];

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  String _t(String ar, String en) => _isAr ? ar : en;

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

  Future<void> _showMessageDialog(Map<String, dynamic> workshop) async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 56,
        leading: const SpurgoBackButton(),
        shape: const Border(bottom: BorderSide(color: _line, width: 1.2)),
        titleSpacing: 4,
        title: Text(
          _t('قائمة الورش', 'Workshops Directory'),
          style: GoogleFonts.cairo(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
      ),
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
                          itemCount: _workshops.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) =>
                              _buildWorkshopCard(_workshops[i]),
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
    final specs = (w['specializations'] ?? '')
        .toString()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final phone = (w['phoneNumber'] ?? '').toString().trim();
    final whatsapp = (w['whatsapp'] ?? '').toString().trim();
    final waDigits = (whatsapp.isNotEmpty ? whatsapp : phone)
        .replaceAll(RegExp(r'[^\d]'), '');
    final lat = w['latitude'];
    final lng = w['longitude'];
    final hasCoords = lat != null && lng != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _line, width: 1.2),
      ),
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
              if (w['verificationStatus'] == 'approved')
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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
                ),
            ],
          ),
          if (specs.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: specs
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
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
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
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
                onTap: () => _showMessageDialog(w),
              ),
            ],
          ),
        ],
      ),
    );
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
}
