import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/common_widgets.dart';
import 'package:intl/intl.dart';
import '../controllers/admin_controller.dart';
import '../../../core/services/libya_location_repository.dart';

class AdminMatchesTab extends StatelessWidget {
  final AdminController controller;

  const AdminMatchesTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => controller.loadMatches(),
      color: const Color(0xFFFF7A00),
      child: Obx(() {
        if (controller.isMatchesLoading.value && controller.matches.isEmpty) {
          return const LoadingWidget();
        }

        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: CardRows(context, controller.matches.isEmpty ? 2 : controller.matches.length + 1, header: 1, max: controller.matches.isEmpty ? 1 : 3).length,
          itemBuilder: CardRows(context, controller.matches.isEmpty ? 2 : controller.matches.length + 1, header: 1, max: controller.matches.isEmpty ? 1 : 3).builder((context, index) {
            if (index == 0) {
              // Top Header Card
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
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
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFFEDD5)),
                      ),
                      child: const Icon(Icons.track_changes_rounded, color: Color(0xFFFF7A00), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تتبع المطابقات والعمليات',
                            style: GoogleFonts.cairo(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'متابعة الربط المباشر، العروض، وتعيين المشرفين لمتابعة الطلبات',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: const Color(0xFF64748B),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            if (controller.matches.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.search_off_rounded, color: Color(0xFFCBD5E1), size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'لا يوجد مطابقات حتى الآن',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ستظهر هنا جميع المطابقات والعروض المقبولة بين العملاء والموردين.',
                      style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12),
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
            final locRepo = Get.find<LibyaLocationRepository>();

            final isSenderSupplier = sender['role'] == 'supplier';
            final String rawSenderPhone = isSenderSupplier
                ? (offer?['phoneNumber']?.toString() ?? sender['phoneNumber']?.toString() ?? '')
                : (request?['phoneNumber']?.toString() ?? sender['phoneNumber']?.toString() ?? '');
            final String senderPhone = _formatPhone(rawSenderPhone);

            final String senderLoc = isSenderSupplier
                ? [
                    locRepo.getCityName(offer?['region']?.toString(), offer?['city']?.toString()),
                    locRepo.getRegionName(offer?['region']?.toString()),
                  ].where((s) => s.isNotEmpty).join(', ')
                : [
                    locRepo.getCityName(request?['region']?.toString(), request?['city']?.toString()),
                    locRepo.getRegionName(request?['region']?.toString()),
                  ].where((s) => s.isNotEmpty).join(', ');

            final isReceiverSupplier = receiver['role'] == 'supplier';
            final String rawReceiverPhone = isReceiverSupplier
                ? (offer?['phoneNumber']?.toString() ?? receiver['phoneNumber']?.toString() ?? '')
                : (request?['phoneNumber']?.toString() ?? receiver['phoneNumber']?.toString() ?? '');
            final String receiverPhone = _formatPhone(rawReceiverPhone);

            final String receiverLoc = isReceiverSupplier
                ? [
                    locRepo.getCityName(offer?['region']?.toString(), offer?['city']?.toString()),
                    locRepo.getRegionName(offer?['region']?.toString()),
                  ].where((s) => s.isNotEmpty).join(', ')
                : [
                    locRepo.getCityName(request?['region']?.toString(), request?['city']?.toString()),
                    locRepo.getRegionName(request?['region']?.toString()),
                  ].where((s) => s.isNotEmpty).join(', ');

            final String message = match['message'] ?? '';
            final String status = (match['status'] ?? 'pending').toString().toLowerCase();
            final String rawDate = match['createdAt'] ?? '';
            String formattedDate = '';
            try {
              if (rawDate.isNotEmpty) {
                final date = DateTime.parse(rawDate);
                formattedDate = DateFormat('yyyy-MM-dd • h:mm a').format(date.toLocal());
              }
            } catch (_) {}

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Date and Status Badge Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _getStatusBgColor(status),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: _getStatusBorderColor(status)),
                        ),
                        child: Text(
                          _getStatusArabicLabel(status),
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _getStatusTextColor(status),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 4),
                          Text(
                            formattedDate,
                            style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 12),

                  // Connect Flow Box (Sender to Receiver Flow)
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        // Sender Row
                        _buildUserRow(
                          title: 'المرسل',
                          name: sender['fullName'] ?? 'زائر',
                          role: sender['role'],
                          email: sender['email'],
                          phone: senderPhone,
                          location: senderLoc,
                          accentColor: const Color(0xFFFF7A00),
                        ),

                        // Transfer Indicator Divider
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF7A00).withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_downward_rounded, color: Color(0xFFFF7A00), size: 14),
                              ),
                              const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
                            ],
                          ),
                        ),

                        // Receiver Row
                        _buildUserRow(
                          title: 'المستقبل',
                          name: receiver['fullName'] ?? 'زائر',
                          role: receiver['role'],
                          email: receiver['email'],
                          phone: receiverPhone,
                          location: receiverLoc,
                          accentColor: const Color(0xFF2563EB),
                        ),
                      ],
                    ),
                  ),

                  // Message Quote Box
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFFEDD5)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.format_quote_rounded, color: Color(0xFFFF7A00), size: 16),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _cleanMessageText(message),
                              style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (request != null || offer != null) ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 12),

                    // Request Details Block
                    if (request != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (request['imageUrl'] != null || request['image'] != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: SafeNetworkImage(
                                  url: request['imageUrl'] ?? request['image'],
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                  fallbackIcon: Icons.directions_car_rounded,
                                  iconSize: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2563EB).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Icon(Icons.directions_car_rounded, size: 20, color: Color(0xFF2563EB)),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'الطلب: ${_cleanVehicleTitle(request)}',
                                    style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'المطلوب: ${_cleanCategoryText(request['category'])} - ${request['description'] ?? ''}',
                                    style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B), height: 1.3),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Offer Details Block
                    if (offer != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFDCFCE7)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16A34A).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.local_offer_rounded, size: 20, color: Color(0xFF16A34A)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'العرض المقدم: ${_formatPrice(offer['price'])} (${_getOfferConditionArabic(offer['condition'])})',
                                    style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF16A34A)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'مدة التوصيل: ${_getDeliveryTimeArabic(offer['deliveryTime'])}',
                                    style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF15803D)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],

                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 12),

                  // Moderator Assignment Dropdown & Actions Row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: const Icon(Icons.shield_outlined, size: 14, color: Color(0xFFFF7A00)),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'تعيين مشرف:',
                        style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Obx(() {
                          final currentAssignedMod = match['assignedMod'];
                          final currentAssignedId = currentAssignedMod != null ? currentAssignedMod['id'] : null;
                          final hasValueInList = currentAssignedId == null || controller.moderators.any((mod) => mod['id'] == currentAssignedId);
                          final dropdownValue = hasValueInList ? currentAssignedId : null;

                          return Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String?>(
                                value: dropdownValue,
                                isExpanded: true,
                                isDense: true,
                                dropdownColor: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                elevation: 3,
                                alignment: AlignmentDirectional.centerStart,
                                hint: Text(
                                  'غير معين (بدون مشرف)',
                                  style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF94A3B8)),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B), size: 18),
                                selectedItemBuilder: (context) {
                                  return [
                                    Align(
                                      alignment: AlignmentDirectional.centerStart,
                                      child: Text(
                                        'غير معين (بدون مشرف)',
                                        style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    ...controller.moderators.map((mod) {
                                      return Align(
                                        alignment: AlignmentDirectional.centerStart,
                                        child: Text(
                                          mod['fullName'] ?? 'مشرف',
                                          style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.bold, fontSize: 11),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }),
                                  ];
                                },
                                items: [
                                  DropdownMenuItem<String?>(
                                    value: null,
                                    child: Row(
                                      children: [
                                        const Icon(Icons.person_off_outlined, size: 14, color: Color(0xFF94A3B8)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'غير معين (بدون مشرف)',
                                            style: GoogleFonts.cairo(
                                              color: dropdownValue == null ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                                              fontWeight: dropdownValue == null ? FontWeight.bold : FontWeight.normal,
                                              fontSize: 11,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...controller.moderators.map((mod) {
                                    final isSelected = dropdownValue == mod['id'];
                                    return DropdownMenuItem<String?>(
                                      value: mod['id'],
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.shield_outlined,
                                            size: 14,
                                            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              mod['fullName'] ?? 'مشرف',
                                              style: GoogleFonts.cairo(
                                                fontSize: 11,
                                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                                color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (selectedId) {
                                  controller.assignMatch(match['id'], selectedId);
                                },
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(width: 8),
                      // Delete Action Button
                      InkWell(
                        onTap: () => _confirmDeleteMatch(context, match['id']),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFEE2E2)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'حذف',
                                style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        );
      }),
    );
  }

  Widget _buildUserRow({
    required String title,
    required String name,
    required dynamic role,
    required dynamic email,
    required String phone,
    required String location,
    required Color accentColor,
  }) {
    final cleanEmail = (email ?? '').toString().trim();
    final cleanLoc = _cleanLocationText(location);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _getRoleColor(role).withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _getRoleColor(role).withOpacity(0.3)),
          ),
          child: Text(
            '$title (${_getRoleArabicLabel(role)})',
            style: GoogleFonts.cairo(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: _getRoleColor(role),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF0F172A)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (cleanEmail.isNotEmpty)
                Text(
                  cleanEmail,
                  style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (phone.isNotEmpty || cleanLoc.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      if (phone.isNotEmpty) ...[
                        const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 3),
                        Text(
                          phone,
                          style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF475569), fontWeight: FontWeight.w500),
                        ),
                      ],
                      if (phone.isNotEmpty && cleanLoc.isNotEmpty)
                        Text(
                          '  •  ',
                          style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFFCBD5E1)),
                        ),
                      if (cleanLoc.isNotEmpty) ...[
                        const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            cleanLoc,
                            style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF475569), fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatPhone(String raw) {
    if (raw.isEmpty) return '';
    final cleaned = raw.replaceAll('+', '').trim();
    if (cleaned.startsWith('218')) {
      return '0${cleaned.substring(3)}';
    }
    return cleaned;
  }

  String _cleanLocationText(String loc) {
    if (loc.isEmpty) return '';
    final parts = loc.split(RegExp(r'[,/-]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final cleanParts = <String>[];
    for (var p in parts) {
      if (p.contains('+')) continue; // skip raw plus code like V5PM+85X
      String translated = p;
      final lower = p.toLowerCase();
      if (lower == 'tripoli') translated = 'طرابلس';
      if (lower == 'benghazi') translated = 'بنغازي';
      if (lower == 'misrata') translated = 'مصراتة';
      if (lower == 'zawiya') translated = 'الزاوية';
      if (!cleanParts.contains(translated)) {
        cleanParts.add(translated);
      }
    }
    return cleanParts.isEmpty ? loc : cleanParts.join(' - ');
  }

  String _cleanVehicleTitle(dynamic request) {
    if (request == null) return '';
    final brand = request['vehicleBrand'] ?? '';
    final model = request['vehicleModel'] ?? '';
    final type = (request['vehicleType'] ?? '').toString();
    final typeArabic = type == 'Car' || type == 'car' ? 'سيارة' : (type.isNotEmpty ? type : 'سيارة');
    return '$brand $model ($typeArabic)';
  }

  String _cleanCategoryText(dynamic category) {
    final cat = (category ?? '').toString();
    if (cat.contains('Body Parts') || cat.contains('أجزاء الهيكل')) return 'قطع وإكسسوارات الهيكل';
    if (cat.contains('Engine') || cat.contains('المحرك')) return 'قطع المحرك';
    return cat.isEmpty ? 'قطع غيار' : cat;
  }

  String _formatPrice(dynamic priceVal) {
    if (priceVal == null) return '0 د.ل';
    final numVal = double.tryParse(priceVal.toString()) ?? 0;
    if (numVal == 0) return '0 د.ل';
    // If integer, strip trailing decimals
    if (numVal == numVal.toInt()) {
      return '${numVal.toInt()} د.ل';
    }
    return '${numVal.toStringAsFixed(2)} د.ل';
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'accepted':
        return const Color(0xFFF0FDF4);
      case 'declined':
        return const Color(0xFFFEF2F2);
      default:
        return const Color(0xFFFFF7ED);
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status) {
      case 'accepted':
        return const Color(0xFFBBF7D0);
      case 'declined':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFFFEDD5);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'accepted':
        return const Color(0xFF16A34A);
      case 'declined':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFFF7A00);
    }
  }

  String _getStatusArabicLabel(String status) {
    switch (status) {
      case 'accepted':
        return 'مقبول';
      case 'declined':
        return 'مرفوض';
      default:
        return 'قيد الانتظار';
    }
  }

  Color _getRoleColor(dynamic role) {
    switch (role?.toString()) {
      case 'supplier':
        return const Color(0xFF16A34A);
      case 'moderator':
        return const Color(0xFFFF7A00);
      case 'staff':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFF2563EB);
    }
  }

  String _getRoleArabicLabel(dynamic role) {
    switch (role?.toString()) {
      case 'supplier':
        return 'مورد';
      case 'moderator':
        return 'مشرف';
      case 'staff':
        return 'موظف';
      default:
        return 'عميل';
    }
  }

  String _getOfferConditionArabic(dynamic condition) {
    switch (condition?.toString().toLowerCase()) {
      case 'new':
        return 'جديد';
      case 'used':
        return 'مستعمل';
      default:
        return condition?.toString() ?? 'جديد';
    }
  }

  String _getDeliveryTimeArabic(dynamic deliveryTime) {
    final str = deliveryTime?.toString() ?? '';
    if (str.contains('1-2')) return 'خلال 1-2 يوم';
    if (str.contains('3-5')) return 'خلال 3-5 أيام';
    if (str.contains('same_day') || str.contains('نفس')) return 'في نفس اليوم';
    return str.isEmpty ? 'خلال 1-2 يوم' : str;
  }

  String _cleanMessageText(String message) {
    if (message.contains('wants to match and connect with you') || message.contains('wants to match')) {
      final name = message.split('wants')[0].replaceAll('Hey!', '').replaceAll('"', '').trim();
      return name.isNotEmpty ? 'يرغب $name في التواصل والمطابقة معك.' : 'طلب تواصل ومطابقة جديد بين الطرفين.';
    }
    if (message.contains('accepted your match request') || message.contains('accepted your match')) {
      return 'تم قبول طلب المطابقة والتواصل المباشر بنجاح!';
    }
    if (message.contains('received a new offer')) {
      return 'تم استلام عرض سعر جديد على الطلب.';
    }
    return message.replaceAll('"', '').trim();
  }

  void _confirmDeleteMatch(BuildContext context, String matchId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 22),
              ),
              const SizedBox(width: 10),
              Text(
                'حذف المطابقة',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          content: Text(
            'هل أنت تأكد من حذف سجل هذه المطابقة؟ لا يمكن التراجع عن هذا الإجراء.',
            style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF475569), height: 1.4),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      backgroundColor: const Color(0xFFF8FAFC),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'إلغاء',
                      style: GoogleFonts.cairo(color: const Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      controller.deleteMatch(matchId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text(
                      'تأكيد الحذف',
                      style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
