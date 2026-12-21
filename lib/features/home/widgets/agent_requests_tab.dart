import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/api_result.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../../routes/app_routes.dart';
import '../../offers/services/offer_api_service.dart';
import '../../requests/models/accessory_request_model.dart';
import '../controllers/staff_controller.dart';

const _orange = Color(0xFFFF7A00);
const _orangeSoft = Color(0xFFFFF7ED);
const _orangeBorder = Color(0xFFFFEDD5);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _line = Color(0xFFE2E8F0);
const _bg = Color(0xFFF8FAFC);
const _blue = Color(0xFF2563EB);
const _green = Color(0xFF16A34A);
const _greenSoft = Color(0xFFECFDF5);
const _amber = Color(0xFFD97706);

bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

String _date(dynamic v) {
  final d = DateTime.tryParse('${v ?? ''}')?.toLocal();
  return d == null ? '' : DateFormat('dd/MM • hh:mm a').format(d);
}

Future<void> _call(String? phone) async {
  if (phone == null || phone.trim().isEmpty) return;
  await launchUrl(Uri.parse('tel:${phone.trim()}'));
}

Future<void> _openWhatsApp(String? phone, {String? message}) async {
  if (phone == null || phone.trim().isEmpty) return;
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return;
  final uri = Uri.parse(
    'https://wa.me/$digits${message != null && message.isNotEmpty ? '?text=${Uri.encodeComponent(message)}' : ''}',
  );
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Color _statusColor(String s) => switch (s.toLowerCase()) {
      'offered' || 'completed' || 'matched' => _green,
      'declined' || 'cancelled' => const Color(0xFFDC2626),
      'unavailable' => _muted,
      _ => _amber,
    };

Widget _forwardChevron({double size = 15, Color color = _muted}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(
        _isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        size: size,
        color: color,
      ),
    );

Widget _statusBadge(String status, {bool forTarget = false}) {
  final color = _statusColor(status);
  final label = (forTarget && status.toLowerCase() == 'offered')
      ? (_isAr ? 'قدّم عرضاً' : 'Offered')
      : 'target_status_$status'.tr;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Text(
      label,
      style: GoogleFonts.cairo(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.25,
      ),
    ),
  );
}

/// Agent (مندوب) inbox styled with Spurgo's exact 6px flat-border card system (matching HomeScreen & SupplierHomeScreen).
class AgentRequestsTab extends StatefulWidget {
  final StaffController controller;
  const AgentRequestsTab({super.key, required this.controller});

  @override
  State<AgentRequestsTab> createState() => _AgentRequestsTabState();
}

class _AgentRequestsTabState extends State<AgentRequestsTab> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.controller.searchQuery.value;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: Obx(() {
        final list = c.filteredRequests;
        final total = c.requests.length;
        final withOffers = c.withOffersCount;
        final noOffers = c.noOffersCount;
        final activeFilter = c.statusFilter.value;
        final showClosed = c.showClosed.value;

        return RefreshIndicator(
          color: _orange,
          onRefresh: c.loadRequests,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // 1. Primary Overview KPI Card (matches SupplierHomeScreen _buildTodayRequestsCard)
              _OverviewKpiCard(
                count: total,
                selected: activeFilter == 'all',
                onTap: () => c.statusFilter.value = 'all',
              ),
              const SizedBox(height: 10),

              // 2. Symmetrical 2-Column KPI Row (matches SupplierHomeScreen _buildKpiTile)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _SubKpiTile(
                        title: _isAr ? 'بها عروض' : 'With offers',
                        value: '$withOffers',
                        caption: _isAr ? 'جاهزة للمتابعة' : 'Ready to review',
                        icon: Icons.local_offer_outlined,
                        color: _green,
                        selected: activeFilter == 'with_offers',
                        onTap: () => c.statusFilter.value =
                            activeFilter == 'with_offers'
                                ? 'all'
                                : 'with_offers',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SubKpiTile(
                        title: _isAr ? 'بانتظار عرض' : 'No offers yet',
                        value: '$noOffers',
                        caption: _isAr ? 'تحتاج متابعة' : 'Needs follow-up',
                        icon: Icons.schedule_rounded,
                        color: _orange,
                        selected: activeFilter == 'no_offers',
                        onTap: () => c.statusFilter.value =
                            activeFilter == 'no_offers' ? 'all' : 'no_offers',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 3. Search Bar + Closed Filter Toggle (6px sharp Spurgo inputs)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _line, width: 1.2),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => c.searchQuery.value = v,
                        textAlignVertical: TextAlignVertical.center,
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _ink,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: _isAr
                              ? 'ابحث برقم الطلب، السيارة أو القطعة...'
                              : 'Search #ref, vehicle, or part...',
                          hintStyle: GoogleFonts.cairo(
                            fontSize: 12,
                            color: _muted,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 19,
                            color: _muted,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 38,
                            minHeight: 38,
                          ),
                          suffixIcon: c.searchQuery.value.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded,
                                      size: 17, color: _muted),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    c.searchQuery.value = '';
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 8,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: showClosed ? _ink : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: BorderSide(
                        color: showClosed ? _ink : _line,
                        width: 1.2,
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        c.showClosed.value = !showClosed;
                        c.loadRequests();
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 42,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                showClosed
                                    ? Icons.inventory_2_rounded
                                    : Icons.inventory_2_outlined,
                                size: 15,
                                color: showClosed ? Colors.white : _muted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'show_closed'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: showClosed ? Colors.white : _ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 4. Section Header (matches HomeScreen & SupplierHomeScreen)
              Row(
                children: [
                  Text(
                    'agent_requests'.tr,
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      color: _orangeSoft,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: _orangeBorder),
                    ),
                    child: Text(
                      '${list.length}',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _orange,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (activeFilter != 'all' ||
                      c.searchQuery.value.isNotEmpty)
                    InkWell(
                      onTap: () {
                        _searchCtrl.clear();
                        c.searchQuery.value = '';
                        c.statusFilter.value = 'all';
                      },
                      child: Text(
                        _isAr ? 'عرض الكل' : 'Show all',
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _orange,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 10),

              // 5. Loading / Empty / Request List
              if (c.isRequestsLoading.value && c.requests.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 56),
                  child: Center(
                    child: CircularProgressIndicator(color: _orange),
                  ),
                )
              else if (list.isEmpty)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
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
                          Icons.inbox_outlined,
                          color: _orange,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'no_requests_now'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'agent_requests_hint'.tr,
                        style: GoogleFonts.cairo(fontSize: 12, color: _muted),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                for (var row = 0; row < CardRows(context, list.length).length; row++)
                  CardRows(context, list.length).builder((context, i) => _RequestCard(
                    r: list[i],
                    onTap: () => Get.to(
                      () =>
                          AgentRequestDetail(requestId: list[i]['id'], controller: c),
                    ),
                  ))(context, row),
            ],
          ),
        );
      }),
    );
  }
}

class _OverviewKpiCard extends StatelessWidget {
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _OverviewKpiCard({
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: selected ? _blue : _line,
          width: selected ? 1.4 : 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        splashColor: _blue.withOpacity(0.08),
        highlightColor: _blue.withOpacity(0.04),
        child: Stack(
          children: [
            const PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: SizedBox(height: 3, child: ColoredBox(color: _blue)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 13, 13, 11),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _blue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.assignment_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAr ? 'الطلبات الواردة' : 'Incoming Requests',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: _ink,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isAr
                              ? 'تصل فورياً بالتوازي مع المتاجر'
                              : 'Delivered live alongside stores',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: _muted,
                            fontSize: 11,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$count',
                    style: GoogleFonts.cairo(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1E3A8A),
                      height: 1.1,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: _blue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubKpiTile extends StatelessWidget {
  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _SubKpiTile({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: selected ? color : _line,
          width: selected ? 1.4 : 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        splashColor: color.withOpacity(0.08),
        highlightColor: color.withOpacity(0.04),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: Container(height: 3, color: color),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 11, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(icon, size: 15, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        value,
                        style: GoogleFonts.cairo(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: color,
                          height: 1.05,
                        ),
                      ),
                      const Spacer(),
                      if (selected)
                        Container(
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      color: _muted,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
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
}

class _RequestCard extends StatelessWidget {
  final Map<String, dynamic> r;
  final VoidCallback onTap;
  const _RequestCard({required this.r, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final targets = (r['targets'] as List? ?? []);
    final answered = targets.where((t) => t['status'] != 'pending').length;
    final offers = (r['offers'] as List? ?? []).length;
    final status = '${r['status'] ?? 'pending'}';
    final vehicle =
        '${r['vehicleBrand'] ?? ''} ${r['vehicleModel'] ?? ''} ${r['vehicleYear'] ?? ''}'
            .trim();
    final user = r['user'] as Map?;
    final customerName = (user?['fullName'] ?? '').toString();
    final customerPhone =
        (user?['phoneNumber'] ?? r['phoneNumber'] ?? '').toString();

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
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: #REF + LTR Date + Status Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: _orangeSoft,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: _orangeBorder),
                      ),
                      child: Text(
                        '#${r['ref']}',
                        textDirection: TextDirection.ltr,
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: _orange,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          _date(r['createdAt']),
                          textAlign: _isAr ? TextAlign.right : TextAlign.left,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _muted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _statusBadge(status),
                  ],
                ),

                const SizedBox(height: 10),

                // Row 2: Vehicle Title
                Text(
                  vehicle,
                  style: GoogleFonts.cairo(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                    height: 1.25,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 5),

                // Row 3: Category Tag + Description
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: _line),
                      ),
                      child: Text(
                        '${r['category']}'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${r['description'] ?? ''}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _muted,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 9),

                // Row 4: Metrics + Customer + Quick Call
                Row(
                  children: [
                    _MetricChip(
                      icon: Icons.storefront_outlined,
                      text: 'stores_answered'.trParams({
                        'n': '$answered',
                        'total': '${targets.length}',
                      }),
                      color: _muted,
                      bg: _bg,
                      borderColor: _line,
                    ),
                    const SizedBox(width: 6),
                    _MetricChip(
                      icon: Icons.local_offer_outlined,
                      text: 'offers_count'.trParams({'n': '$offers'}),
                      color: offers > 0 ? _green : _muted,
                      bg: offers > 0 ? _greenSoft : _bg,
                      borderColor:
                          offers > 0 ? const Color(0xFFA7F3D0) : _line,
                    ),
                    const Spacer(),
                    if (customerName.isNotEmpty) ...[
                      Flexible(
                        child: Text(
                          customerName,
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (customerPhone.isNotEmpty)
                      InkWell(
                        onTap: () => _call(customerPhone),
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: _greenSoft,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: const Icon(
                            Icons.call_rounded,
                            size: 14,
                            color: _green,
                          ),
                        ),
                      )
                    else
                      _forwardChevron(size: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color bg;
  final Color borderColor;

  const _MetricChip({
    required this.icon,
    required this.text,
    required this.color,
    required this.bg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.cairo(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class AgentRequestDetail extends StatelessWidget {
  final String requestId;
  final StaffController controller;
  const AgentRequestDetail({
    super.key,
    required this.requestId,
    required this.controller,
  });

  Future<void> _guard(Future<void> Function() action, String okKey) async {
    try {
      await action();
      AppSnackbar.success(okKey.tr);
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    }
  }

  Future<void> _addLog(BuildContext context, String presetType) async {
    var type = presetType;
    final note = TextEditingController();
    final quickNotes = presetType == 'update'
        ? (_isAr
            ? [
                'جاري متابعة المتاجر لتأمين أفضل سعر',
                'وصل عرض جديد لطلبك، يمكنك مراجعته الآن',
                'تم تأكيد توفر القطعة مع المورد',
              ]
            : [
                'Following up with stores for the best price',
                'A new offer arrived for your request',
                'Part availability confirmed with supplier',
              ])
        : (_isAr
            ? [
                'تم الاتصال بالمتجر — جاري التحقق من التوفر',
                'المتجر لم يرد — سيتم إعادة المحاولة',
                'العميل يفضّل انتظار عروض إضافية',
              ]
            : [
                'Called store — checking stock availability',
                'No answer from store — will retry',
                'Customer wants to wait for more offers',
              ]);

    final ok = await Get.bottomSheet<bool>(
      StatefulBuilder(
        builder: (context, setState) => _SheetFrame(
          title: presetType == 'update'
              ? 'send_customer_update'.tr
              : 'add_follow_up'.tr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (presetType != 'update') ...[
                Row(
                  children: [
                    for (final t in ['store_contact', 'customer_contact']) ...[
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => type = t),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: type == t ? _orangeSoft : _bg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: type == t ? _orange : _line,
                                width: type == t ? 1.4 : 1.2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'log_type_$t'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: type == t ? _orange : _muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (t == 'store_contact') const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
              ],
              // 1-Tap Quick Note Templates
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in quickNotes)
                    InkWell(
                      onTap: () => setState(() {
                        note.text = preset;
                        note.selection = TextSelection.fromPosition(
                          TextPosition(offset: note.text.length),
                        );
                      }),
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _bg,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: _line),
                        ),
                        child: Text(
                          preset,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: note,
                maxLines: 3,
                autofocus: true,
                style: GoogleFonts.cairo(fontSize: 13.5, color: _ink),
                decoration: InputDecoration(
                  hintText: 'what_happened'.tr,
                  hintStyle: GoogleFonts.cairo(fontSize: 13, color: _muted),
                  filled: true,
                  fillColor: _bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: _line, width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: _line, width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: _orange, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: _line, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        'cancel'.tr,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          color: _muted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        'send'.tr,
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
    if (ok == true && note.text.trim().isNotEmpty) {
      await _guard(
        () => controller.addLog(requestId, type, note.text.trim()),
        'saved_successfully',
      );
    }
  }

  Future<void> _addStore() async {
    final query = TextEditingController();
    final results = <Map<String, dynamic>>[].obs;
    final searching = false.obs;
    final picked = await Get.bottomSheet<String>(
      _SheetFrame(
        title: 'send_to_store'.tr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: query,
              autofocus: true,
              style: GoogleFonts.cairo(fontSize: 13.5, color: _ink),
              decoration: InputDecoration(
                hintText: 'search_store_hint'.tr,
                hintStyle: GoogleFonts.cairo(fontSize: 13, color: _muted),
                prefixIcon: const Icon(Icons.search_rounded, color: _muted),
                filled: true,
                fillColor: _bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: _line, width: 1.2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: _line, width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: _orange, width: 1.5),
                ),
              ),
              onChanged: (q) async {
                if (q.trim().length < 2) {
                  results.clear();
                  return;
                }
                searching.value = true;
                try {
                  results.assignAll(await controller.searchStores(q.trim()));
                } catch (_) {
                } finally {
                  searching.value = false;
                }
              },
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: Obx(() {
                if (searching.value) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(color: _orange),
                    ),
                  );
                }
                if (results.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      _isAr
                          ? 'اكتب اسم المتجر للبحث...'
                          : 'Type a store name to search...',
                      style: GoogleFonts.cairo(fontSize: 12.5, color: _muted),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (_, i) {
                    final s = results[i];
                    return InkWell(
                      onTap: () => Get.back(result: s['id'].toString()),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _line, width: 1.2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: _orange,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.storefront_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${s['companyName'] ?? s['fullName'] ?? ''}',
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                      color: _ink,
                                    ),
                                  ),
                                  Text(
                                    '${s['phoneNumber'] ?? ''} · ${s['city'] ?? ''}',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11.5,
                                      color: _muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.add_circle_outline_rounded,
                              color: _orange,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
    if (picked != null) {
      await _guard(
        () => controller.addTarget(requestId, picked),
        'store_added',
      );
    }
  }

  Future<String?> _pickTargetStore(List targets) => Get.bottomSheet<String>(
        _SheetFrame(
          title: 'choose_store'.tr,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: targets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (_, i) {
                final t = targets[i];
                final name =
                    '${t['supplier']?['companyName'] ?? t['supplier']?['fullName'] ?? ''}';
                return InkWell(
                  onTap: () =>
                      Get.back(result: t['supplier']?['id']?.toString()),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _line, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_rounded,
                          size: 18,
                          color: _orange,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name,
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: _ink,
                            ),
                          ),
                        ),
                        _forwardChevron(size: 16),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

  Future<void> _confirmSale(Map<dynamic, dynamic> offer) async {
    final supplier =
        '${offer['supplier']?['companyName'] ?? offer['supplier']?['fullName'] ?? ''}';
    final ok = await Get.bottomSheet<bool>(
      _SheetFrame(
        title: 'confirm_sale'.tr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          supplier,
                          style: GoogleFonts.cairo(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isAr
                              ? 'سيتم تأكيد بيع هذه القطعة وإغلاق الطلب.'
                              : 'This will confirm the sale and close the request.',
                          style: GoogleFonts.cairo(fontSize: 11.5, color: _muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${offer['price']} ${'lyd'.tr}',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: _green,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(result: false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      side: const BorderSide(color: _line, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'cancel'.tr,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w700,
                        color: _muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => Get.back(result: true),
                    icon: const Icon(Icons.check_circle_outline, size: 17),
                    label: Text(
                      'confirm_sale'.tr,
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await _guard(() async {
        await Get.find<OfferApiService>().completeOffer('${offer['id']}');
        await controller.loadRequests();
      }, 'purchase_confirmed');
    }
  }

  void _copyPhone(String phone) {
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
  }

  @override
  Widget build(BuildContext context) {
    final locRepo = Get.find<LibyaLocationRepository>();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 56,
        leading: const SpurgoBackButton(),
        iconTheme: const IconThemeData(color: _ink),
        shape: const Border(bottom: BorderSide(color: _line, width: 1.2)),
        titleSpacing: 4,
        title: Obx(() {
          final r = controller.requestById(requestId);
          final ref = '${r?['ref'] ?? ''}';
          return Row(
            children: [
              InkWell(
                onTap: ref.isEmpty ? null : () => _copyPhone('#$ref'),
                borderRadius: BorderRadius.circular(5),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '#$ref',
                        textDirection: TextDirection.ltr,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w900,
                          fontSize: 15.5,
                          color: _orange,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.copy_rounded, size: 13, color: _muted),
                    ],
                  ),
                ),
              ),
              if (r != null) ...[
                const SizedBox(width: 6),
                _statusBadge('${r['status'] ?? 'pending'}'),
              ],
            ],
          );
        }),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: _line, width: 1.2),
                ),
                child: InkWell(
                  onTap: controller.loadRequests,
                  borderRadius: BorderRadius.circular(6),
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(Icons.refresh_rounded, size: 19, color: _ink),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final r = controller.requestById(requestId);
        if (r == null) {
          return Center(
            child: Text(
              'no_requests_now'.tr,
              style: GoogleFonts.cairo(color: _muted),
            ),
          );
        }
        final user = r['user'] as Map?;
        final customerPhone =
            (user?['phoneNumber'] ?? r['phoneNumber'] ?? '').toString().trim();
        final customerName = (user?['fullName'] ?? '').toString().trim();
        final targets = (r['targets'] as List? ?? []);
        final offers = (r['offers'] as List? ?? []);
        final logs = (r['logs'] as List? ?? []);
        final answeredCount =
            targets.where((t) => t['status'] != 'pending').length;
        final isCompleted = r['status'] == 'completed' ||
            offers.any((o) => o['completedAt'] != null);
        final vehicleTitle =
            '${r['vehicleBrand'] ?? ''} ${r['vehicleModel'] ?? ''} ${r['vehicleYear'] ?? ''}'
                .trim();
        final waGreeting = _isAr
            ? 'مرحباً، معك مندوب سبورجو بخصوص طلبك #${r['ref']} ($vehicleTitle - ${r['description'] ?? ''}).'
            : 'Hello, Spurgo agent here regarding your request #${r['ref']} ($vehicleTitle).';
        final deadlineDt =
            DateTime.tryParse('${r['offersDeadline'] ?? ''}')?.toLocal();
        final isExpired =
            deadlineDt != null && deadlineDt.isBefore(DateTime.now());

        return RefreshIndicator(
          color: _orange,
          onRefresh: controller.loadRequests,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              // 1. Vehicle & Part Specification Hero Card + 3-Step Workflow Progress
              _SectionCard(
                icon: Icons.directions_car_filled_rounded,
                iconColor: _orange,
                topAccent: true,
                title: vehicleTitle,
                children: [
                  _RequestStepper(
                    hasStores: targets.isNotEmpty,
                    hasOffers: offers.isNotEmpty,
                    isCompleted: isCompleted,
                    offersCount: offers.length,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: _orangeSoft,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: _orangeBorder),
                          ),
                          child: Text(
                            '${r['category']}'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: _orange,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${r['description'] ?? ''}',
                          style: GoogleFonts.cairo(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if ((r['partNumber'] ?? '').toString().isNotEmpty ||
                      (r['quantity'] ?? 1) != 1 ||
                      deadlineDt != null) ...[
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if ((r['partNumber'] ?? '').toString().isNotEmpty)
                          _InfoTag(
                            icon: Icons.tag_rounded,
                            label: '${'part_number'.tr}: ${r['partNumber']}',
                          ),
                        if ((r['quantity'] ?? 1) != 1)
                          _InfoTag(
                            icon: Icons.confirmation_number_outlined,
                            label: '${'quantity'.tr}: ${r['quantity']}',
                          ),
                        if (deadlineDt != null)
                          _DeadlineTag(
                            formatted: _date(r['offersDeadline']),
                            isExpired: isExpired,
                          ),
                      ],
                    ),
                  ],
                ],
              ),

              // 2. Compact Customer Contact Card (Call + WhatsApp + Copy)
              _SectionCard(
                icon: Icons.person_rounded,
                iconColor: _green,
                title: _isAr ? 'العميل' : 'Customer',
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _greenSoft,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Text(
                          customerName.isNotEmpty
                              ? customerName[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w900,
                            color: _green,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              customerName.isNotEmpty ? customerName : '—',
                              style: GoogleFonts.cairo(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                                height: 1.2,
                              ),
                            ),
                            if (customerPhone.isNotEmpty)
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  customerPhone,
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: _muted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (customerPhone.isNotEmpty) ...[
                        InkWell(
                          onTap: () => _copyPhone(customerPhone),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: _bg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _line),
                            ),
                            child: const Icon(
                              Icons.copy_rounded,
                              size: 15,
                              color: _muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => _openWhatsApp(
                            customerPhone,
                            message: waGreeting,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: _greenSoft,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFA7F3D0),
                              ),
                            ),
                            child: const Icon(
                              Icons.chat_rounded,
                              size: 16,
                              color: _green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Material(
                          color: _green,
                          borderRadius: BorderRadius.circular(6),
                          child: InkWell(
                            onTap: () => _call(customerPhone),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.call_rounded,
                                      size: 14, color: Colors.white),
                                  const SizedBox(width: 5),
                                  Text(
                                    _isAr ? 'اتصال' : 'Call',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              // 3. Target Stores Card (with localized city & LTR phone)
              _SectionCard(
                icon: Icons.storefront_rounded,
                iconColor: _blue,
                title: 'target_stores'.tr,
                badge: '$answeredCount/${targets.length}',
                children: [
                  if (targets.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        _isAr ? 'لا توجد متاجر مستهدفة بعد.' : 'No stores yet.',
                        style: GoogleFonts.cairo(fontSize: 12.5, color: _muted),
                      ),
                    ),
                  for (final t in targets) ...[
                    Builder(builder: (_) {
                      final sup = t['supplier'] as Map? ?? {};
                      final phone = (sup['phoneNumber'] ?? '').toString().trim();
                      final city = locRepo.getCityName(
                        sup['region']?.toString(),
                        sup['city']?.toString(),
                      );
                      final nudges = (t['nudges'] ?? 0) as int;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: _bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _line),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${sup['companyName'] ?? sup['fullName'] ?? ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: _ink,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Wrap(
                                    spacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (phone.isNotEmpty)
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            phone,
                                            style: GoogleFonts.cairo(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: _muted,
                                            ),
                                          ),
                                        ),
                                      if (city.isNotEmpty)
                                        Text(
                                          '· $city',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11,
                                            color: _muted,
                                          ),
                                        ),
                                      if (nudges > 0)
                                        Text(
                                          '· 🔔 $nudges',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11,
                                            color: _amber,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            _statusBadge(
                              '${t['status'] ?? 'pending'}',
                              forTarget: true,
                            ),
                            if (phone.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => _call(phone),
                                borderRadius: BorderRadius.circular(5),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: _greenSoft,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: const Color(0xFFA7F3D0),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.call_rounded,
                                    size: 15,
                                    color: _green,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _addStore,
                          icon: const Icon(Icons.add_business_outlined,
                              size: 16, color: _ink),
                          label: Text(
                            'send_to_store'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _line, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _addLog(context, 'store_contact'),
                          icon: const Icon(Icons.edit_note_rounded,
                              size: 17, color: _ink),
                          label: Text(
                            'add_follow_up'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _line, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // 4. Offers Card (compact price + inline Confirm Sale button)
              _SectionCard(
                icon: Icons.local_offer_rounded,
                iconColor: _green,
                title: 'offers'.tr,
                badge: '${offers.length}',
                children: [
                  if (offers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'no_offers_yet'.tr,
                        style: GoogleFonts.cairo(fontSize: 12.5, color: _muted),
                      ),
                    ),
                  for (final o in offers) ...[
                    Builder(builder: (_) {
                      final deliveryRaw =
                          (o['deliveryTime'] ?? '').toString().trim();
                      final deliveryLabel =
                          deliveryRaw.isNotEmpty ? deliveryRaw.tr : '';
                      final isCompleted = o['completedAt'] != null;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: isCompleted ? _greenSoft : _bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isCompleted
                                ? const Color(0xFFA7F3D0)
                                : _line,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${o['price']} ${'lyd'.tr}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w900,
                                    color: _green,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: _line),
                                  ),
                                  child: Text(
                                    '${o['condition']}'.tr,
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (isCompleted)
                                  _statusBadge('completed')
                                else if (r['status'] == 'pending')
                                  Material(
                                    color: _green,
                                    borderRadius: BorderRadius.circular(5),
                                    child: InkWell(
                                      onTap: () => _confirmSale(o),
                                      borderRadius: BorderRadius.circular(5),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.check_circle_outline,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'confirm_sale'.tr,
                                              style: GoogleFonts.cairo(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              [
                                '${o['supplier']?['companyName'] ?? o['supplier']?['fullName'] ?? ''}',
                                if (deliveryLabel.isNotEmpty) deliveryLabel,
                              ].join(' · '),
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            if ((o['notes'] ?? '')
                                .toString()
                                .trim()
                                .isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                '${o['notes']}',
                                style: GoogleFonts.cairo(
                                  fontSize: 11.5,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),

              // 5. Follow-up Timeline Card
              _SectionCard(
                icon: Icons.history_rounded,
                iconColor: const Color(0xFF7C3AED),
                title: 'follow_up_log'.tr,
                badge: '${logs.length}',
                children: [
                  if (logs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        _isAr
                            ? 'لا توجد ملاحظات متابعة مسجلة بعد.'
                            : 'No follow-up notes recorded yet.',
                        style: GoogleFonts.cairo(fontSize: 12.5, color: _muted),
                      ),
                    ),
                  for (var i = 0; i < logs.length; i++)
                    _LogTimelineItem(
                      log: logs[i],
                      isLast: i == logs.length - 1,
                    ),
                ],
              ),
            ],
          ),
        );
      }),
      // Sticky Bottom Action Bar: Always-reachable Customer Update & Add Offer
      bottomNavigationBar: Obx(() {
        final r = controller.requestById(requestId);
        if (r == null) return const SizedBox.shrink();
        final targets = (r['targets'] as List? ?? []);
        final isPending = r['status'] == 'pending';
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(top: BorderSide(color: _line, width: 1.2)),
            boxShadow: [
              BoxShadow(
                color: _ink.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _addLog(context, 'update'),
                      icon: const Icon(
                        Icons.campaign_outlined,
                        size: 17,
                        color: _ink,
                      ),
                      label: Text(
                        'send_customer_update'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: _line, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  if (isPending) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final storeId = targets.isEmpty
                              ? null
                              : await _pickTargetStore(targets);
                          if (storeId == null) return;
                          Get.toNamed(
                            AppRoutes.createOfferStep4,
                            arguments: {
                              'requestId': requestId,
                              'request': AccessoryRequest.fromJson(r),
                              'supplierId': storeId,
                            },
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(
                          'add_offer_for_store'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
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
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? badge;
  final bool topAccent;
  final List<Widget> children;

  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.children,
    this.badge,
    this.topAccent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _line, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Stack(
          children: [
            if (topAccent)
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: Container(height: 3, color: iconColor),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(13, topAccent ? 14 : 12, 13, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(icon, size: 15, color: iconColor),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: _bg,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: _line),
                          ),
                          child: Text(
                            badge!,
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: _muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _muted),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeadlineTag extends StatelessWidget {
  final String formatted;
  final bool isExpired;

  const _DeadlineTag({required this.formatted, required this.isExpired});

  @override
  Widget build(BuildContext context) {
    final color = isExpired ? const Color(0xFFDC2626) : _muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isExpired ? const Color(0xFFFEF2F2) : _bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isExpired ? const Color(0xFFFECACA) : _line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            '${'offers_until'.tr}: ',
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              formatted,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isExpired ? const Color(0xFFDC2626) : _ink,
              ),
            ),
          ),
          if (isExpired) ...[
            const SizedBox(width: 5),
            Text(
              _isAr ? '(منتهي)' : '(Expired)',
              style: GoogleFonts.cairo(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFDC2626),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RequestStepper extends StatelessWidget {
  final bool hasStores;
  final bool hasOffers;
  final bool isCompleted;
  final int offersCount;

  const _RequestStepper({
    required this.hasStores,
    required this.hasOffers,
    required this.isCompleted,
    required this.offersCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          _step(
            done: hasStores,
            active: !hasStores,
            label: _isAr ? 'أُرسل للمتاجر' : 'Sent',
          ),
          _connector(done: hasOffers),
          _step(
            done: hasOffers,
            active: hasStores && !hasOffers,
            label: _isAr
                ? (offersCount > 0 ? 'عروض ($offersCount)' : 'بانتظار عرض')
                : (offersCount > 0 ? 'Offers ($offersCount)' : 'Offers'),
          ),
          _connector(done: isCompleted),
          _step(
            done: isCompleted,
            active: hasOffers && !isCompleted,
            label: _isAr ? 'تأكيد البيع' : 'Confirmed',
          ),
        ],
      ),
    );
  }

  Widget _step({
    required bool done,
    required bool active,
    required String label,
  }) {
    final color = done ? _green : (active ? _orange : _muted);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? _green : (active ? _orangeSoft : Colors.white),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.4),
          ),
          child: done
              ? const Icon(Icons.check_rounded, size: 11, color: Colors.white)
              : Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? _orange : _line,
                    shape: BoxShape.circle,
                  ),
                ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 10.5,
            fontWeight: done || active ? FontWeight.w800 : FontWeight.w600,
            color: done || active ? _ink : _muted,
          ),
        ),
      ],
    );
  }

  Widget _connector({required bool done}) => Expanded(
        child: Container(
          height: 1.5,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          color: done ? _green : _line,
        ),
      );
}

class _LogTimelineItem extends StatelessWidget {
  final Map<dynamic, dynamic> log;
  final bool isLast;

  const _LogTimelineItem({required this.log, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final type = '${log['type'] ?? ''}';
    final color = switch (type) {
      'update' => _orange,
      'customer_contact' => _green,
      _ => _blue,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 5),
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: _line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'log_type_$type'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _date(log['createdAt']),
                        style: GoogleFonts.cairo(fontSize: 10.5, color: _muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${log['note'] ?? ''}',
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                      height: 1.4,
                    ),
                  ),
                  if ((log['author']?['fullName'] ?? '')
                      .toString()
                      .isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      '${log['author']?['fullName']}',
                      style: GoogleFonts.cairo(fontSize: 10.5, color: _muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  final String title;
  final Widget child;
  const _SheetFrame({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottomInset + bottomPad),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
