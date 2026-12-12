import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../profile/bindings/profile_binding.dart';
import '../../profile/screens/edit_profile_screen.dart';
import 'supplier_workspace_setup_screen.dart';
import 'workshop_messages_screen.dart';

class WorkshopShareScreen extends StatelessWidget {
  const WorkshopShareScreen({super.key});

  static const _orange = Color(0xFFFF7A00);
  static const _orangeSoft = Color(0xFFFFF7ED);
  static const _orangeBorder = Color(0xFFFFEDD5);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF16A34A);

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  String _t(String ar, String en) => _isAr ? ar : en;

  String _shareUrl(String userId) {
    final base = Get.find<DioClient>().dio.options.baseUrl;
    final uri = Uri.tryParse(base);
    if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
      final portPart =
          (uri.hasPort && uri.port != 80 && uri.port != 443) ? ':${uri.port}' : '';
      return '${uri.scheme}://${uri.host}$portPart/workshop/$userId';
    }
    return 'https://spurgo.io/workshop/$userId';
  }

  String _resolveLocationLabel(String? address, String? city, String? region) {
    final repo = Get.isRegistered<LibyaLocationRepository>()
        ? Get.find<LibyaLocationRepository>()
        : null;
    final rId = (region ?? '').trim();
    final cId = (city ?? '').trim();
    final addr = (address ?? '').trim();

    String regionName = rId;
    String cityName = cId;
    if (repo != null) {
      if (rId.isNotEmpty) {
        regionName = repo.getRegionName(rId);
      }
      if (rId.isNotEmpty && cId.isNotEmpty) {
        cityName = repo.getCityName(rId, cId);
      }
    }

    final parts = <String>[
      if (addr.isNotEmpty) addr,
      if (cityName.isNotEmpty) cityName,
      if (regionName.isNotEmpty) regionName,
    ];
    return parts.join(' • ');
  }

  String _buildShareMessage({
    required String name,
    required List<String> specs,
    required String location,
    required String phone,
    required String whatsapp,
    required String url,
  }) {
    final lines = <String>[
      '🔧 $name',
      if (specs.isNotEmpty) '🛠 التخصصات: ${specs.join(' • ')}',
      if (location.isNotEmpty) '📍 الموقع: $location',
      if (phone.isNotEmpty) '📞 الهاتف: $phone',
      if (whatsapp.isNotEmpty && whatsapp != phone) '💬 واتساب: $whatsapp',
      '🌐 رابط الورشة أونلاين:\n$url',
    ];
    return lines.join('\n');
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showShareSheet(BuildContext context, String shareText, String url) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _t('مشاركة الورشة أونلاين', 'Share Workshop Online'),
                style: GoogleFonts.cairo(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              _sheetAction(
                icon: Icons.chat_rounded,
                color: _green,
                title: _t('مشاركة عبر واتساب', 'Share via WhatsApp'),
                subtitle: _t(
                  'إرسال بطاقة الورشة والرابط مباشرة',
                  'Send workshop card & link directly',
                ),
                onTap: () {
                  Get.back();
                  _openUrl(
                      'https://wa.me/?text=${Uri.encodeComponent(shareText)}');
                },
              ),
              const SizedBox(height: 8),
              _sheetAction(
                icon: Icons.copy_all_rounded,
                color: _orange,
                title: _t('نسخ تفاصيل الورشة والرابط', 'Copy Details & Link'),
                subtitle: _t(
                  'نسخ الاسم والتخصصات والموقع والرابط',
                  'Copy name, specialities, location & link',
                ),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: shareText));
                  Get.back();
                  AppSnackbar.success(
                    _t('تم نسخ تفاصيل الورشة ورابطها بنجاح',
                        'Workshop details & link copied'),
                  );
                },
              ),
              const SizedBox(height: 8),
              _sheetAction(
                icon: Icons.open_in_browser_rounded,
                color: const Color(0xFF2563EB),
                title: _t('فتح صفحة الورشة في المتصفح', 'Open Online Page'),
                subtitle: url,
                onTap: () {
                  Get.back();
                  _openUrl(url);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetAction({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _line),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(fontSize: 11.5, color: _muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: _muted),
          ],
        ),
      ),
    );
  }

  Widget _editPill(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _orangeSoft,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: _orangeBorder),
        ),
        child: Text(
          _t('تعديل', 'Edit'),
          style: GoogleFonts.cairo(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: _orange,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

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
          _t('مشاركة الورشة أونلاين', 'Share Workshop Online'),
          style: GoogleFonts.cairo(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: IconButton(
              tooltip: _t('رسائل الورشة', 'Workshop Messages'),
              onPressed: () => Get.to(() => const WorkshopMessagesScreen()),
              icon: const Icon(Icons.mark_email_unread_outlined, color: _orange),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final user = auth.currentUser.value;
        if (user == null) {
          return const Center(child: CircularProgressIndicator(color: _orange));
        }

        final workshopName = (user.companyName?.trim().isNotEmpty ?? false)
            ? user.companyName!.trim()
            : user.fullName;
        final specs = (user.specializations ?? '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final locationStr =
            _resolveLocationLabel(user.address, user.city, user.region);
        final hasCoords = user.latitude != null && user.longitude != null;
        final mapUrl = hasCoords
            ? 'https://www.google.com/maps/search/?api=1&query=${user.latitude},${user.longitude}'
            : '';
        final shareUrl = _shareUrl(user.id);
        final phone = (user.phoneNumber ?? '').trim();
        final whatsapp = (user.whatsapp ?? '').trim();
        final shareText = _buildShareMessage(
          name: workshopName,
          specs: specs,
          location: locationStr,
          phone: phone,
          whatsapp: whatsapp,
          url: shareUrl,
        );

        return SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Workshop Header + Share Link Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _orangeBorder, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: _orangeSoft,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: _orangeBorder),
                                  ),
                                  child: const Icon(
                                    Icons.handyman_rounded,
                                    color: _orange,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        workshopName,
                                        style: GoogleFonts.cairo(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: _ink,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        user.fullName,
                                        style: GoogleFonts.cairo(
                                          fontSize: 12,
                                          color: _muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (user.verificationStatus == 'approved')
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: _green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      _t('موثق ✓', 'Verified ✓'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: _green,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: _bg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: _line),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.link_rounded,
                                      size: 17, color: _orange),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      shareUrl,
                                      textDirection: TextDirection.ltr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () async {
                                      await Clipboard.setData(
                                          ClipboardData(text: shareUrl));
                                      AppSnackbar.success(
                                        _t('تم نسخ رابط الورشة',
                                            'Workshop link copied'),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(5),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _orangeSoft,
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(color: _orangeBorder),
                                      ),
                                      child: Text(
                                        _t('نسخ', 'Copy'),
                                        style: GoogleFonts.cairo(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: _orange,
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

                      const SizedBox(height: 12),

                      // Specializations Card
                      _sectionCard(
                        icon: Icons.build_circle_outlined,
                        title: _t('التخصصات', 'Specialities'),
                        trailing: _editPill(() => Get.to(
                            () => const SupplierWorkspaceSetupScreen())),
                        child: specs.isEmpty
                            ? Text(
                                _t('لم يتم تحديد التخصصات بعد',
                                    'No specialities added yet'),
                                style: GoogleFonts.cairo(
                                    fontSize: 12.5, color: _muted),
                              )
                            : Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: specs
                                    .map((s) => Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: _orangeSoft,
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            border:
                                                Border.all(color: _orangeBorder),
                                          ),
                                          child: Text(
                                            s,
                                            style: GoogleFonts.cairo(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFFC2410C),
                                            ),
                                          ),
                                        ))
                                    .toList(),
                              ),
                      ),

                      const SizedBox(height: 12),

                      // Location Card
                      _sectionCard(
                        icon: Icons.location_on_outlined,
                        title: _t('الموقع على الخريطة والعنوان', 'Location'),
                        trailing: _editPill(() => Get.to(
                            () => const SupplierWorkspaceSetupScreen())),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              locationStr.isNotEmpty
                                  ? locationStr
                                  : _t('لم يتم تحديد العنوان بعد',
                                      'No address set yet'),
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: locationStr.isNotEmpty ? _ink : _muted,
                              ),
                            ),
                            if (hasCoords) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                height: 38,
                                child: OutlinedButton.icon(
                                  onPressed: () => _openUrl(mapUrl),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _ink,
                                    backgroundColor: _bg,
                                    side: const BorderSide(color: _line),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6)),
                                  ),
                                  icon: const Icon(Icons.map_outlined,
                                      size: 17, color: _orange),
                                  label: Text(
                                    _t('فتح الموقع في خرائط جوجل',
                                        'Open in Google Maps'),
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Contact Info Card
                      _sectionCard(
                        icon: Icons.contact_phone_outlined,
                        title: _t('معلومات التواصل', 'Contact Information'),
                        trailing: _editPill(() => Get.to(
                              () => const EditProfileScreen(),
                              binding: ProfileBinding(),
                            )),
                        child: Column(
                          children: [
                            _infoRow(
                              icon: Icons.phone_outlined,
                              label: _t('رقم الهاتف', 'Phone'),
                              value: phone.isNotEmpty
                                  ? phone
                                  : _t('غير محدد', 'N/A'),
                              ltr: true,
                            ),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _infoRow(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: _t('واتساب', 'WhatsApp'),
                              value: whatsapp.isNotEmpty
                                  ? whatsapp
                                  : (phone.isNotEmpty
                                      ? phone
                                      : _t('غير محدد', 'N/A')),
                              ltr: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sticky Action Footer
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: _line, width: 1.2)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _showShareSheet(context, shareText, shareUrl),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        icon: const Icon(Icons.share_rounded, size: 19),
                        label: Text(
                          _t('مشاركة الورشة أونلاين', 'Share Workshop Online'),
                          style: GoogleFonts.cairo(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 42,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Get.to(() => const WorkshopMessagesScreen()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _ink,
                          backgroundColor: _bg,
                          side: const BorderSide(color: _line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        icon: const Icon(Icons.mark_email_unread_outlined,
                            size: 18, color: _orange),
                        label: Text(
                          _t('فتح صفحة استقبال الرسائل',
                              'Open Received Messages'),
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _orangeSoft,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: _orangeBorder),
                ),
                child: Icon(icon, size: 16, color: _orange),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    bool ltr = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 17, color: _muted),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _muted,
          ),
        ),
        const Spacer(),
        Text(
          value,
          textDirection: ltr ? TextDirection.ltr : null,
          style: GoogleFonts.cairo(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
        ),
      ],
    );
  }
}
