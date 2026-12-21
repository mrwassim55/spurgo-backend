import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/widgets/common_widgets.dart';
import '../controllers/staff_controller.dart';
import 'agent_requests_tab.dart';

class StaffMatchesTab extends StatelessWidget {
  final StaffController controller;

  const StaffMatchesTab({super.key, required this.controller});

  static const _orange = Color(0xFFFF7A00);
  static const _orangeSoft = Color(0xFFFFF7ED);
  static const _orangeBorder = Color(0xFFFFEDD5);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF16A34A);
  static const _greenSoft = Color(0xFFECFDF5);
  static const _blue = Color(0xFF2563EB);

  String _cleanMessageText(String message) {
    var cleaned = message.trim();
    if (cleaned.startsWith('"') &&
        cleaned.endsWith('"') &&
        cleaned.length > 2) {
      cleaned = cleaned.substring(1, cleaned.length - 1).trim();
    }
    return cleaned;
  }

  Color _statusColor(String status) => switch (status.toLowerCase()) {
        'accepted' => _green,
        'declined' => const Color(0xFFDC2626),
        _ => const Color(0xFF7C3AED),
      };

  String _statusLabel(String status) => switch (status.toLowerCase()) {
        'accepted' => 'مقبول',
        'declined' => 'مرفوض',
        _ => 'قيد المراجعة',
      };

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  String _roleLabel(dynamic role) => switch ('${role ?? ''}'.toLowerCase()) {
        'supplier' => 'role_supplier_title'.tr,
        'staff' => 'spurgo_agent'.tr,
        'admin' || 'moderator' => _isAr ? 'إدارة' : 'Admin',
        _ => 'role_customer_title'.tr,
      };

  IconData _roleIcon(dynamic role) => switch ('${role ?? ''}'.toLowerCase()) {
        'supplier' => Icons.storefront_rounded,
        'staff' => Icons.support_agent_rounded,
        'admin' || 'moderator' => Icons.admin_panel_settings_rounded,
        _ => Icons.person_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final locRepo = Get.find<LibyaLocationRepository>();

    return RefreshIndicator(
      onRefresh: () => controller.loadMatches(),
      color: _orange,
      child: Obx(() {
        if (controller.isMatchesLoading.value && controller.matches.isEmpty) {
          return const LoadingWidget();
        }

        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: CardRows(context, controller.matches.isEmpty ? 2 : controller.matches.length + 1, header: 1, max: controller.matches.isEmpty ? 1 : 3).length,
          itemBuilder: CardRows(context, controller.matches.isEmpty ? 2 : controller.matches.length + 1, header: 1, max: controller.matches.isEmpty ? 1 : 3).builder((context, index) {
            if (index == 0) {
              // Compact Section Header (matches Requests tab)
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Text(
                      'system_matches'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: _orangeSoft,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: _orangeBorder),
                      ),
                      child: Text(
                        '${controller.matches.length}',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _orange,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            if (controller.matches.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _line, width: 1.2),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _orangeSoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _orangeBorder),
                      ),
                      child: const Icon(
                        Icons.sync_alt_rounded,
                        color: _orange,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'no_matches_available_system'.tr,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: _ink,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ستظهر هنا جميع المطابقات المنفذة والعروض المقبولة في المنصة.',
                      style: GoogleFonts.cairo(color: _muted, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            final match = controller.matches[index - 1];
            final request = match['request'];
            final offer = match['offer'];
            final sender = match['sender'] ?? {};
            final receiver = match['receiver'] ?? {};

            final isSenderSupplier = sender['role'] == 'supplier';
            final String senderPhone = isSenderSupplier
                ? (offer?['phoneNumber']?.toString() ??
                    sender['phoneNumber']?.toString() ??
                    '')
                : (request?['phoneNumber']?.toString() ??
                    sender['phoneNumber']?.toString() ??
                    '');

            final String senderLoc = isSenderSupplier
                ? locRepo.getCityName(
                    offer?['region']?.toString(),
                    offer?['city']?.toString(),
                  )
                : locRepo.getCityName(
                    request?['region']?.toString(),
                    request?['city']?.toString(),
                  );

            final isReceiverSupplier = receiver['role'] == 'supplier';
            final String receiverPhone = isReceiverSupplier
                ? (offer?['phoneNumber']?.toString() ??
                    receiver['phoneNumber']?.toString() ??
                    '')
                : (request?['phoneNumber']?.toString() ??
                    receiver['phoneNumber']?.toString() ??
                    '');

            final String receiverLoc = isReceiverSupplier
                ? locRepo.getCityName(
                    offer?['region']?.toString(),
                    offer?['city']?.toString(),
                  )
                : locRepo.getCityName(
                    request?['region']?.toString(),
                    request?['city']?.toString(),
                  );

            final String message = _cleanMessageText(match['message'] ?? '');
            final String status =
                (match['status'] ?? 'pending').toString().toLowerCase();
            final String rawDate = match['createdAt'] ?? '';
            String formattedDate = '';
            try {
              if (rawDate.isNotEmpty) {
                final date = DateTime.parse(rawDate).toLocal();
                formattedDate = DateFormat('dd/MM • hh:mm a').format(date);
              }
            } catch (_) {}

            final statusColor = _statusColor(status);
            final sameParty = (sender['id'] != null &&
                    sender['id'].toString() == receiver['id']?.toString()) ||
                ((sender['fullName'] ?? '') == (receiver['fullName'] ?? '') &&
                    senderPhone == receiverPhone);
            final String? reqId =
                (request?['id'] ?? match['requestId'])?.toString();
            final canOpenRequest = reqId != null &&
                reqId.isNotEmpty &&
                controller.requestById(reqId) != null;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: _line, width: 1.2),
                ),
                child: InkWell(
                  onTap: canOpenRequest
                      ? () => Get.to(
                            () => AgentRequestDetail(
                              requestId: reqId,
                              controller: controller,
                            ),
                          )
                      : null,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 3,
                        child: Container(color: statusColor),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Compact Header: Status + Date + Open indicator
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: statusColor.withOpacity(0.28),
                                    ),
                                  ),
                                  child: Text(
                                    _statusLabel(status),
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: statusColor,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 12,
                                  color: _muted,
                                ),
                                const SizedBox(width: 4),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    formattedDate,
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      color: _muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (canOpenRequest) ...[
                                  const SizedBox(width: 6),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Icon(
                                      _isAr
                                          ? Icons.chevron_left_rounded
                                          : Icons.chevron_right_rounded,
                                      size: 16,
                                      color: _orange,
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            const SizedBox(height: 8),

                            // 2. Compact Party Container (single row when sender == receiver)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _bg,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: _line),
                              ),
                              child: Column(
                                children: [
                                  _buildCompactPartyRow(
                                    tag: sameParty
                                        ? (_isAr ? 'الطرف' : 'Party')
                                        : (_isAr ? 'المرسل' : 'From'),
                                    name: sender['fullName'] ?? 'Guest',
                                    role: sender['role'],
                                    phone: senderPhone,
                                    city: senderLoc,
                                    accent: _blue,
                                  ),
                                  if (!sameParty) ...[
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 6),
                                      child: Divider(height: 1, color: _line),
                                    ),
                                    _buildCompactPartyRow(
                                      tag: _isAr ? 'المستقبل' : 'To',
                                      name: receiver['fullName'] ?? 'Guest',
                                      role: receiver['role'],
                                      phone: receiverPhone,
                                      city: receiverLoc,
                                      accent: _green,
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // 3. Compact Message Strip
                            if (message.isNotEmpty) ...[
                              const SizedBox(height: 7),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: const Color(0xFFFDE68A),
                                  ),
                                ),
                                child: Text(
                                  message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.5,
                                    color: const Color(0xFF78350F),
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],

                            // 4. Compact Request & Offer Summary Chips
                            if (request != null || offer != null) ...[
                              const SizedBox(height: 7),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (request != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F3FF),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: const Color(0xFFDDD6FE),
                                        ),
                                      ),
                                      child: Text(
                                        '${request['vehicleBrand'] ?? ''} ${request['vehicleModel'] ?? ''} · ${(request['category']?.toString() ?? '').tr}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.cairo(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF5B21B6),
                                        ),
                                      ),
                                    ),
                                  if (offer != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _greenSoft,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: const Color(0xFFA7F3D0),
                                        ),
                                      ),
                                      child: Text(
                                        '${offer['price'] ?? 0} ${'lyd'.tr} · ${(offer['condition']?.toString() ?? 'new').tr}',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: _green,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }

  Widget _buildCompactPartyRow({
    required String tag,
    required String name,
    required dynamic role,
    required String phone,
    required String city,
    required Color accent,
  }) {
    final roleLabel = _roleLabel(role);
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: accent.withOpacity(0.24)),
          ),
          child: Icon(
            _roleIcon(role),
            color: accent,
            size: 15,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 0.5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      tag,
                      style: GoogleFonts.cairo(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: accent,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Row(
                children: [
                  Text(
                    roleLabel,
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: _muted,
                    ),
                  ),
                  if (phone.isNotEmpty) ...[
                    Text(
                      ' · ',
                      style: GoogleFonts.cairo(fontSize: 10.5, color: _muted),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        phone,
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    ),
                  ],
                  if (city.isNotEmpty) ...[
                    Flexible(
                      child: Text(
                        ' · $city',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(fontSize: 10, color: _muted),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (phone.isNotEmpty) ...[
          const SizedBox(width: 6),
          InkWell(
            onTap: () => launchUrl(Uri.parse('tel:${phone.trim()}')),
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: _greenSoft,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: const Icon(Icons.call_rounded, size: 14, color: _green),
            ),
          ),
          const SizedBox(width: 5),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: phone));
              Get.snackbar(
                'copied'.tr,
                phone,
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
                backgroundColor: _ink,
                colorText: Colors.white,
                margin: const EdgeInsets.all(12),
                borderRadius: 6,
              );
            },
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: _line),
              ),
              child: const Icon(Icons.copy_rounded, size: 13, color: _muted),
            ),
          ),
        ],
      ],
    );
  }
}
