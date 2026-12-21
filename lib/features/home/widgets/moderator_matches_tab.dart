import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/common_widgets.dart';
import '../controllers/moderator_controller.dart';
import '../../../core/services/libya_location_repository.dart';

class ModeratorMatchesTab extends StatelessWidget {
  final ModeratorController controller;

  const ModeratorMatchesTab({super.key, required this.controller});

  String _cleanMessageText(String message) {
    var cleaned = message.trim();
    if (cleaned.startsWith('"') && cleaned.endsWith('"') && cleaned.length > 2) {
      cleaned = cleaned.substring(1, cleaned.length - 1).trim();
    }
    return cleaned;
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return const Color(0xFF059669);
      case 'declined':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF7C3AED);
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return const Color(0xFFECFDF5);
      case 'declined':
        return const Color(0xFFFEF2F2);
      default:
        return const Color(0xFFF5F3FF);
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return const Color(0xFFA7F3D0);
      case 'declined':
        return const Color(0xFFFECACA);
      default:
        return const Color(0xFFDDD6FE);
    }
  }

  String _getStatusArabicLabel(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return 'مقبول';
      case 'declined':
        return 'مرفوض';
      default:
        return 'قيد المراجعة';
    }
  }

  Color _getStatusAccentColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return const Color(0xFF10B981);
      case 'declined':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF8B5CF6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locRepo = Get.find<LibyaLocationRepository>();

    return RefreshIndicator(
      onRefresh: () => controller.loadMatches(),
      color: const Color(0xFF2563EB),
      child: Obx(() {
        if (controller.isMatchesLoading.value && controller.matches.isEmpty) {
          return const LoadingWidget();
        }

        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.all(16),
          itemCount: CardRows(context, controller.matches.isEmpty ? 2 : controller.matches.length + 1, header: 1, max: controller.matches.isEmpty ? 1 : 3).length,
          itemBuilder: CardRows(context, controller.matches.isEmpty ? 2 : controller.matches.length + 1, header: 1, max: controller.matches.isEmpty ? 1 : 3).builder((context, index) {
            if (index == 0) {
              // Top Highlights Header Card
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFDBEAFE)),
                      ),
                      child: const Icon(Icons.sync_alt_rounded, color: Color(0xFF2563EB), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مطابقات النظام المباشرة',
                            style: GoogleFonts.cairo(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'متابعة الربط بين طلبات العملاء وعروض الموردين المعتمدة',
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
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
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF6FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.search_off_rounded, color: Color(0xFF2563EB), size: 36),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'no_matches_available_system'.tr,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: const Color(0xFF0F172A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ستظهر هنا جميع المطابقات المنفذة والعروض المقبولة في المنصة.',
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

            final isSenderSupplier = sender['role'] == 'supplier';
            final String senderPhone = isSenderSupplier
                ? (offer?['phoneNumber']?.toString() ?? sender['phoneNumber']?.toString() ?? '')
                : (request?['phoneNumber']?.toString() ?? sender['phoneNumber']?.toString() ?? '');

            final String senderLoc = isSenderSupplier
                ? [
                    locRepo.getCityName(offer?['region']?.toString(), offer?['city']?.toString()),
                    locRepo.getRegionName(offer?['region']?.toString()),
                  ].where((s) => s.isNotEmpty).join(', ')
                : [
                    locRepo.getCityName(request?['region']?.toString(), request?['city']?.toString()),
                    locRepo.getRegionName(request?['region']?.toString()),
                    if (request?['address'] != null && request['address'].toString().trim().isNotEmpty) request['address'].toString().trim(),
                  ].where((s) => s.isNotEmpty).join(', ');

            final isReceiverSupplier = receiver['role'] == 'supplier';
            final String receiverPhone = isReceiverSupplier
                ? (offer?['phoneNumber']?.toString() ?? receiver['phoneNumber']?.toString() ?? '')
                : (request?['phoneNumber']?.toString() ?? receiver['phoneNumber']?.toString() ?? '');

            final String receiverLoc = isReceiverSupplier
                ? [
                    locRepo.getCityName(offer?['region']?.toString(), offer?['city']?.toString()),
                    locRepo.getRegionName(offer?['region']?.toString()),
                  ].where((s) => s.isNotEmpty).join(', ')
                : [
                    locRepo.getCityName(request?['region']?.toString(), request?['city']?.toString()),
                    locRepo.getRegionName(request?['region']?.toString()),
                    if (request?['address'] != null && request['address'].toString().trim().isNotEmpty) request['address'].toString().trim(),
                  ].where((s) => s.isNotEmpty).join(', ');

            final String message = match['message'] ?? '';
            final String status = (match['status'] ?? 'pending').toString().toLowerCase();
            final String rawDate = match['createdAt'] ?? '';
            String formattedDate = '';
            try {
              if (rawDate.isNotEmpty) {
                final date = DateTime.parse(rawDate);
                formattedDate = DateFormat('MMM d, yyyy • h:mm a').format(date.toLocal());
              }
            } catch (_) {}

            final accentColor = _getStatusAccentColor(status);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 3.5,
                      child: Container(color: accentColor),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Header: Status Badge & Date
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _getStatusBgColor(status),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: _getStatusBorderColor(status)),
                                ),
                                child: Text(
                                  _getStatusArabicLabel(status),
                                  style: GoogleFonts.cairo(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusTextColor(status),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF94A3B8)),
                                  const SizedBox(width: 5),
                                  Text(
                                    formattedDate,
                                    style: GoogleFonts.cairo(
                                      fontSize: 11.5,
                                      color: const Color(0xFF64748B),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 12),

                          // 2. Connect Box (Sender -> Receiver)
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                // Sender Card Row
                                _buildPartyRow(
                                  title: 'المرسل',
                                  name: sender['fullName'] ?? 'Guest',
                                  role: sender['role'],
                                  email: sender['email'],
                                  phone: senderPhone,
                                  location: senderLoc,
                                  accentColor: const Color(0xFF2563EB),
                                ),

                                // Transition Bridge Divider
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    children: [
                                      const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
                                      Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 8),
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          shape: BoxShape.circle,
                                          border: Border.all(color: const Color(0xFFDBEAFE)),
                                        ),
                                        child: const Icon(
                                          Icons.arrow_downward_rounded,
                                          color: Color(0xFF2563EB),
                                          size: 13,
                                        ),
                                      ),
                                      const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
                                    ],
                                  ),
                                ),

                                // Receiver Card Row
                                _buildPartyRow(
                                  title: 'المستقبل',
                                  name: receiver['fullName'] ?? 'Guest',
                                  role: receiver['role'],
                                  email: receiver['email'],
                                  phone: receiverPhone,
                                  location: receiverLoc,
                                  accentColor: const Color(0xFF059669),
                                ),
                              ],
                            ),
                          ),

                          // 3. Message Callout
                          if (message.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFFDE68A)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(Icons.format_quote_rounded, color: Color(0xFFD97706), size: 16),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _cleanMessageText(message),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        color: const Color(0xFF78350F),
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // 4. Request & Offer Details
                          if (request != null || offer != null) ...[
                            const SizedBox(height: 12),
                            const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            const SizedBox(height: 10),

                            if (request != null) ...[
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F3FF),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFFDDD6FE)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: const Color(0xFFDDD6FE)),
                                      ),
                                      child: const Icon(Icons.build_circle_outlined, size: 16, color: Color(0xFF7C3AED)),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'الطلب: ${request['vehicleBrand'] ?? ''} ${request['vehicleModel'] ?? ''} (${(request['vehicleType']?.toString() ?? 'Car').tr})',
                                            style: GoogleFonts.cairo(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          Text(
                                            'المطلوب: ${(request['category']?.toString() ?? '').tr} - ${request['description'] ?? ''}',
                                            style: GoogleFonts.cairo(
                                              fontSize: 11,
                                              color: const Color(0xFF64748B),
                                            ),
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

                            if (offer != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFFA7F3D0)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: const Color(0xFFA7F3D0)),
                                      ),
                                      child: const Icon(Icons.local_offer_outlined, size: 16, color: Color(0xFF059669)),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'العرض: \$${offer['price'] ?? 0} (${(offer['condition']?.toString() ?? 'new').tr})',
                                            style: GoogleFonts.cairo(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF059669),
                                            ),
                                          ),
                                          Text(
                                            'التوصيل: ${(offer['deliveryTime']?.toString() ?? '').tr}',
                                            style: GoogleFonts.cairo(
                                              fontSize: 11,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      }),
    );
  }

  Widget _buildPartyRow({
    required String title,
    required String name,
    required dynamic role,
    required dynamic email,
    required String phone,
    required String location,
    required Color accentColor,
  }) {
    final isSupplier = role == 'supplier';
    final roleLabel = isSupplier ? 'role_supplier_title'.tr : 'role_customer_title'.tr;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Role & Avatar initial icon
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: accentColor.withOpacity(0.25)),
          ),
          child: Center(
            child: Icon(
              isSupplier ? Icons.storefront_rounded : Icons.person_rounded,
              color: accentColor,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    roleLabel,
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                name,
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (email != null && email.toString().trim().isNotEmpty) ...[
                Text(
                  email.toString().trim(),
                  style: GoogleFonts.cairo(fontSize: 10.5, color: const Color(0xFF64748B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (phone.isNotEmpty)
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: phone));
                        Get.snackbar(
                          'copied'.tr,
                          phone,
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 2),
                          backgroundColor: const Color(0xFF0F172A),
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(12),
                          borderRadius: 6,
                        );
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.phone_rounded, size: 10, color: Color(0xFF2563EB)),
                            const SizedBox(width: 4),
                            Text(
                              phone,
                              style: GoogleFonts.cairo(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (location.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_rounded, size: 10, color: Color(0xFF64748B)),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 140),
                            child: Text(
                              location,
                              style: GoogleFonts.cairo(fontSize: 10, color: const Color(0xFF64748B)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
