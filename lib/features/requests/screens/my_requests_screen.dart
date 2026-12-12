import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/contact_unlock.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/promo_banner.dart';
import '../../../core/widgets/spurgo_top_bar.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../notifications/match_party.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../offers/models/offer_model.dart';
import '../controllers/create_request_controller.dart';
import '../controllers/requests_controller.dart';
import '../models/accessory_request_model.dart';

const _orange = Color(0xFFFF7A00);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _line = Color(0xFFE2E8F0);

bool get _isArabic => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

Widget _chevron({double size = 15, Color color = _muted}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(
          _isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          size: size,
          color: color),
    );

Widget _chevronCircle() => Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          shape: BoxShape.circle,
          border: Border.all(color: _line)),
      child: _chevron(),
    );

Color _tint(Color c) => HSLColor.fromColor(c).withLightness(0.94).toColor();


// "طلباتي": the customer's requests in three tabs (active / previous / drafts), each with its status
// and offer count. Opening a request with offers shows its offer cards (store hidden until paid).
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  int _tab = 0; // 0 active · 1 previous · 2 drafts

  static bool _isOpen(AccessoryRequest r) {
    final s = r.status.toLowerCase();
    return s != 'completed' && s != 'cancelled';
  }

  @override
  Widget build(BuildContext context) {
    final offersController = Get.isRegistered<OffersController>()
        ? Get.find<OffersController>()
        : Get.put(OffersController());
    final requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : Get.put(RequestsController());
    final draftController = Get.find<CreateRequestController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      bottomNavigationBar: _newRequestButton(),
      body: RefreshIndicator(
        color: _orange,
        onRefresh: () async {
          await offersController.fetchOffersForCustomerRequests();
          await draftController.loadDraft();
        },
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            child: Obx(() {
              final offers = offersController.offersOnMyRequests;
              final all = [...requestsController.myRequests]
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
              final active = all.where(_isOpen).toList();
              final previous = all.where((r) => !_isOpen(r)).toList();
              final draft = draftController.draft.value;
              final loading = offersController.isLoading.value ||
                  requestsController.isLoading.value;
              final list = _tab == 0 ? active : previous;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SpurgoTopBar(padding: EdgeInsets.zero),
                  const SizedBox(height: 14),
                  const PromoBanner(),
                  const SizedBox(height: 16),
                  _header(),
                  const SizedBox(height: 14),
                  _tabs(activeCount: active.length),
                  const SizedBox(height: 12),
                  if (_tab == 2) ...[
                    if (draft == null)
                      _empty('no_drafts_title'.tr, 'no_drafts_desc'.tr,
                          Icons.edit_note_rounded)
                    else
                      _DraftCard(draft: draft, controller: draftController),
                  ] else if (list.isEmpty && loading)
                    const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: LoadingWidget())
                  else if (list.isEmpty)
                    _tab == 0
                        ? _empty(
                            'no_active_requests_title'.tr,
                            'no_requests_yet_desc'.tr,
                            Icons.assignment_outlined)
                        : _empty('no_previous_requests_title'.tr, '',
                            Icons.history_rounded)
                  else
                    for (final r in list) ...[
                      _RequestCard(
                          request: r,
                          offers: offers
                              .where((o) => o.requestId == r.id)
                              .toList()),
                      const SizedBox(height: 10),
                    ],
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: _tint(_orange),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _orange.withOpacity(0.18))),
          child:
              const Icon(Icons.assignment_outlined, color: _orange, size: 24),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('bottom_my_requests'.tr,
                  style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: _ink,
                      height: 1.25)),
              Text('my_requests_subtitle'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                      fontSize: 11.5, color: _muted, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tabs({required int activeCount}) {
    Widget tab(int i, String label, IconData icon, {int badge = 0}) {
      final sel = _tab == i;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _tab = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 40,
            decoration: BoxDecoration(
              color: sel ? _tint(_orange) : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                  color: sel ? _orange.withOpacity(0.3) : Colors.transparent),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 17, color: sel ? _orange : _muted),
                    const SizedBox(width: 5),
                    Text(label,
                        style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                            color: sel ? _orange : _muted)),
                    if (badge > 0) ...[
                      const SizedBox(width: 5),
                      Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(9)),
                        child: Text(badge > 99 ? '99+' : '$badge',
                            style: GoogleFonts.cairo(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.1)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget divider() => Container(width: 1, height: 18, color: _line);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _line, width: 1.2)),
      child: Row(
        children: [
          tab(0, 'tab_active'.tr, Icons.layers_outlined, badge: activeCount),
          if (_tab == 2) divider(),
          tab(1, 'tab_previous'.tr, Icons.history_rounded),
          if (_tab == 0) divider(),
          tab(2, 'tab_drafts'.tr, Icons.edit_note_rounded),
        ],
      ),
    );
  }

  Widget _empty(String title, String desc, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
                color: _tint(_orange), borderRadius: BorderRadius.circular(6)),
            child: Icon(icon, color: _orange, size: 32),
          ),
          const SizedBox(height: 12),
          Text(title,
              style: GoogleFonts.cairo(
                  fontSize: 16, fontWeight: FontWeight.w800, color: _ink)),
          if (desc.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Text(desc,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                      fontSize: 12.5, color: _muted, height: 1.5)),
            ),
        ],
      ),
    );
  }

  Widget _newRequestButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          border: Border(top: BorderSide(color: _line))),
      child: Material(
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          height: 52,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFFFF8A1F), Color(0xFFF26B00)])),
          child: InkWell(
            onTap: () => Get.toNamed(AppRoutes.createRequestStep1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child:
                      const Icon(Icons.add_rounded, color: _orange, size: 20),
                ),
                const SizedBox(width: 10),
                Text('new_part_request_btn'.tr,
                    style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(width: 10),
                const Icon(Icons.car_repair_rounded,
                    color: Colors.white, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Request status as shown on the card (colour, icon, label).
class _Status {
  final Color color;
  final IconData icon;
  final String label;
  const _Status(this.color, this.icon, this.label);

  factory _Status.of(String raw) {
    switch (raw.toLowerCase()) {
      case 'matched':
        return _Status(const Color(0xFF16A34A),
            Icons.check_circle_outline_rounded, 'status_matched'.tr);
      case 'completed':
        return _Status(const Color(0xFF16A34A), Icons.verified_outlined,
            'request_completed_label'.tr);
      case 'cancelled':
        return _Status(const Color(0xFFDC2626), Icons.highlight_off_rounded,
            'status_cancelled'.tr);
      default:
        return _Status(const Color(0xFF2563EB), Icons.autorenew_rounded,
            'status_waiting_offers'.tr);
    }
  }
}

// Shared card frame: coloured start edge, tinted car tile, request info, trailing status, chevron.
Widget _requestFrame({
  required Color accent,
  required String refText,
  required String part,
  required String vehicle,
  required Widget trailing,
  required VoidCallback onTap,
}) {
  return Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(6),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _line, width: 1.2)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                            color: _tint(accent),
                            borderRadius: BorderRadius.circular(6)),
                        child: Icon(Icons.directions_car_filled_rounded,
                            color: _ink.withOpacity(0.85), size: 28),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(refText,
                                textDirection: TextDirection.ltr,
                                style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: _muted,
                                    height: 1.2)),
                            Text(part,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                    height: 1.35)),
                            if (vehicle.isNotEmpty)
                              Text(vehicle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      color: _muted,
                                      height: 1.3)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      trailing,
                      const SizedBox(width: 8),
                      _chevronCircle(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _statusPill(Color color, IconData icon, String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: _tint(color),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: color.withOpacity(0.18))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                  height: 1.5)),
        ],
      ),
    );

class _RequestCard extends StatelessWidget {
  final AccessoryRequest request;
  final List<Offer> offers;
  const _RequestCard({required this.request, required this.offers});

  @override
  Widget build(BuildContext context) {
    final st = _Status.of(request.status);
    final n = offers.length;
    final part = request.description.trim().isNotEmpty
        ? request.description.trim()
        : request.category;
    final vehicle = [
      '${request.vehicleBrand} ${request.vehicleModel}'.trim(),
      if (request.vehicleYear.trim().isNotEmpty) '(${request.vehicleYear})'
    ].join(' ');
    final offersText = n > 0
        ? (request.status.toLowerCase() == 'pending'
            ? 'offers_so_far'.trParams({'n': '$n'})
            : 'offers_count_n'.trParams({'n': '$n'}))
        : (request.status.toLowerCase() == 'cancelled'
            ? 'no_suitable_offers'.tr
            : 'offers_so_far'.trParams({'n': '0'}));

    return _requestFrame(
      accent: st.color,
      refText: '#${requestRef(request.id)}',
      part: part,
      vehicle: vehicle,
      onTap: () => n > 0
          ? Get.to(() => RequestOffersScreen(request: request))
          : Get.toNamed(AppRoutes.requestDetails, arguments: request),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _statusPill(st.color, st.icon, st.label),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.layers_outlined, size: 13, color: _muted),
              const SizedBox(width: 3),
              Text(offersText,
                  style: GoogleFonts.cairo(fontSize: 11, color: _muted)),
            ],
          ),
        ],
      ),
    );
  }
}

// The single autosaved draft: tap to continue it in the wizard, or delete it.
class _DraftCard extends StatelessWidget {
  final Map<String, dynamic> draft;
  final CreateRequestController controller;
  const _DraftCard({required this.draft, required this.controller});

  @override
  Widget build(BuildContext context) {
    String v(String k) => (draft[k] ?? '').toString().trim();
    const grey = Color(0xFF64748B);
    final saved = DateTime.tryParse(v('savedAt'));
    final part = v('description').isNotEmpty
        ? v('description')
        : '${v('brand')} ${v('model')}'.trim();
    final vehicle = [
      '${v('brand')} ${v('model')}'.trim(),
      if (v('year').isNotEmpty) '(${v('year')})'
    ].join(' ');
    return _requestFrame(
      accent: grey,
      refText: saved == null
          ? ''
          : 'draft_saved_at'.trParams(
              {'date': DateFormat('dd/MM/yyyy HH:mm').format(saved.toLocal())}),
      part: part.isEmpty ? 'draft_label'.tr : part,
      vehicle: vehicle,
      onTap: () {
        controller.applyDraft(draft);
        Get.toNamed(AppRoutes.createRequestStep1);
      },
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _statusPill(grey, Icons.edit_note_rounded, 'draft_label'.tr),
          const SizedBox(height: 2),
          IconButton(
            tooltip: 'delete_draft_tip'.tr,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: const Icon(Icons.delete_outline_rounded,
                size: 19, color: Color(0xFFDC2626)),
            onPressed: controller.clearDraft,
          ),
        ],
      ),
    );
  }
}

// Offers on one request (client doc screen 2 cards): store hidden until paid, then name, phone and map.
class RequestOffersScreen extends StatelessWidget {
  final AccessoryRequest request;
  const RequestOffersScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final offersController = Get.find<OffersController>();
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const SpurgoTopBar(
          showBackButton: true,
          backgroundColor: Colors.white,
          showBottomBorder: true),
      body: RefreshIndicator(
        color: _orange,
        onRefresh: () => offersController.fetchOffersForCustomerRequests(),
        child: Obx(() {
          final offers = offersController.offersOnMyRequests
              .where((o) => o.requestId == request.id)
              .toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            children: [
              Text('${'request_offers_title'.tr} · #${requestRef(request.id)}',
                  style: GoogleFonts.cairo(
                      fontSize: 16, fontWeight: FontWeight.w900, color: _ink)),
              const SizedBox(height: 12),
              for (final o in offers) ...[
                _OfferCard(offer: o, chevron: _chevron),
                const SizedBox(height: 10),
              ],
            ],
          );
        }),
      ),
    );
  }
}

// Offer type as the client names it: original / aftermarket ("صيني") / second grade.
class _Condition {
  final String label;
  final IconData icon;
  final Color pill;
  final Color accent;
  const _Condition(this.label, this.icon, this.pill, this.accent);

  factory _Condition.of(String raw) {
    switch (raw.toLowerCase()) {
      case 'used':
        return _Condition('cond_used_label'.tr, Icons.layers_outlined,
            const Color(0xFF64748B), const Color(0xFFFF7A00));
      case 'alternative':
        return _Condition(
            'cond_alternative_label'.tr,
            Icons.auto_awesome_rounded,
            const Color(0xFF16A34A),
            const Color(0xFF16A34A));
      default:
        return _Condition('cond_new_label'.tr, Icons.verified_outlined,
            const Color(0xFF2563EB), const Color(0xFF2563EB));
    }
  }
}

class _OfferCard extends StatelessWidget {
  final Offer offer;
  final Widget Function({double size, Color color}) chevron;
  const _OfferCard({required this.offer, required this.chevron});

  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final cond = _Condition.of(offer.condition);
    final hidden = offer.locked || offer.supplier == null;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.offerDetails, arguments: offer),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border:
                Border.all(color: cond.accent.withOpacity(0.35), width: 1.2),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 3, color: cond.accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
                    child: Row(
                      children: [
                        Expanded(flex: 6, child: _partSide(cond)),
                        Container(
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            color: const Color(0xFFE2E8F0)),
                        Expanded(
                            flex: 5,
                            child: hidden ? _hiddenStore() : _store(cond)),
                        const SizedBox(width: 6),
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: chevron(size: 15, color: _muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _partSide(_Condition cond) {
    final request = offer.request;
    final ref = (offer.requestId ?? '').length >= 5
        ? offer.requestId!.substring(0, 5).toUpperCase()
        : '';
    final part = (request?.description.isNotEmpty ?? false)
        ? request!.description
        : (request?.category ?? offer.description);
    final brand = request?.vehicleBrand ?? offer.vehicleBrand ?? '';
    final model = request?.vehicleModel ?? offer.vehicleModel ?? '';
    final year = request?.vehicleYear ?? offer.vehicleYear ?? '';
    final vehicle = [
      '$brand $model'.trim(),
      if (year.trim().isNotEmpty) '($year)'
    ].join(' ');
    final price = NumberFormat.decimalPattern('en').format(offer.price);

    return Row(
      children: [
        // The store's photo of the part when it sent one, otherwise the car tile.
        (offer.imageUrl ?? '').isNotEmpty
            ? SafeNetworkImage(
                url: offer.imageUrl,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(6),
                fallbackIcon: Icons.directions_car_filled_rounded,
              )
            : Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: cond.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6)),
                child: Icon(Icons.directions_car_filled_rounded,
                    color: _ink.withOpacity(0.85), size: 21),
              ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ref.isNotEmpty)
                Text('#SPG-$ref',
                    textDirection: TextDirection.ltr,
                    style: GoogleFonts.cairo(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: _muted,
                        height: 1.2)),
              Text(part,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      height: 1.3)),
              if (vehicle.isNotEmpty)
                Text(vehicle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                        fontSize: 10, color: _muted, height: 1.3)),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  _pill(
                    text: '$price ${'lyd_short'.tr}',
                    fg: const Color(0xFFEA580C),
                    bg: const Color(0xFFFFF7ED),
                  ),
                  _pill(
                      text: cond.label,
                      icon: cond.icon,
                      fg: Colors.white,
                      bg: cond.pill),
                  if (offer.deliveryAvailable)
                    _pill(
                        text: 'chip_delivery'.tr,
                        icon: Icons.local_shipping_outlined,
                        fg: const Color(0xFF0F766E),
                        bg: const Color(0xFFCCFBF1)),
                  if (offer.exchangeAvailable)
                    _pill(
                        text: 'chip_exchange'.tr,
                        icon: Icons.swap_horiz_rounded,
                        fg: const Color(0xFF6D28D9),
                        bg: const Color(0xFFEDE9FE)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pill(
      {required String text,
      IconData? icon,
      required Color fg,
      required Color bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 3)
          ],
          Text(text,
              style: GoogleFonts.cairo(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: fg,
                  height: 1.5)),
        ],
      ),
    );
  }

  // Before paying: no name, phone or location — only the way to unlock.
  Widget _hiddenStore() {
    final trialNow =
        Get.find<AuthController>().currentUser.value?.trialActiveNow ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(5)),
              child: const Icon(Icons.store_mall_directory_outlined,
                  size: 18, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('hidden_supplier'.tr,
                      style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                          height: 1.3)),
                  Text('supplier_for_subscribers'.tr,
                      maxLines: 2,
                      style: GoogleFonts.cairo(
                          fontSize: 8.5, color: _muted, height: 1.3)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: _unlock,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
                color: const Color(0xFFFF7A00),
                borderRadius: BorderRadius.circular(6)),
            child: Row(
              children: [
                const Icon(Icons.workspace_premium_rounded,
                    size: 13, color: Colors.white),
                const SizedBox(width: 3),
                Expanded(
                  // Full client wording, shrunk to fit rather than cut off.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      trialNow
                          ? 'show_supplier_free'.tr
                          : 'subscribe_to_see_supplier'.tr,
                      style: GoogleFonts.cairo(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.4),
                    ),
                  ),
                ),
                chevron(size: 12, color: Colors.white),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // One unlock opens every store on this request (server side), so reload the whole list.
  Future<void> _unlock() async {
    final unlocked = await ContactUnlock.unlock(offer.id);
    if (unlocked != null && Get.isRegistered<OffersController>()) {
      await Get.find<OffersController>().fetchOffersForCustomerRequests();
    }
  }

  // After paying: the store's own name, city, phone and map location.
  Widget _store(_Condition cond) {
    final party = MatchParty.of(offer.supplier!, offer: offer);
    final city = party.city.isNotEmpty ? party.city : party.location;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                  color: cond.accent, borderRadius: BorderRadius.circular(5)),
              child: const Icon(Icons.storefront_rounded,
                  size: 16, color: Colors.white),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(party.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                      fontSize: 12, fontWeight: FontWeight.w800, color: _ink)),
            ),
          ],
        ),
        if (city.isNotEmpty)
          Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 12, color: _muted),
              const SizedBox(width: 2),
              Expanded(
                child: Text(city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(fontSize: 10, color: _muted)),
              ),
            ],
          ),
        const SizedBox(height: 4),
        Row(
          children: [
            _action(
              icon: Icons.call_rounded,
              tip: 'call_store_tip'.tr,
              fg: const Color(0xFF16A34A),
              bg: const Color(0xFFF0FDF4),
              onTap: party.phone.isEmpty
                  ? null
                  : () => launchUrl(Uri(scheme: 'tel', path: party.phone)),
            ),
            const SizedBox(width: 6),
            _action(
              icon: Icons.location_on_rounded,
              tip: 'store_location_tip'.tr,
              fg: const Color(0xFF2563EB),
              bg: const Color(0xFFEFF6FF),
              onTap: party.location.isEmpty ? null : party.openMap,
            ),
          ],
        ),
      ],
    );
  }

  Widget _action(
      {required IconData icon,
      required String tip,
      required Color fg,
      required Color bg,
      VoidCallback? onTap}) {
    return Expanded(
      child: Tooltip(
        message: tip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(5),
          child: Container(
            height: 30,
            decoration: BoxDecoration(
              color: onTap == null ? const Color(0xFFF1F5F9) : bg,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                  color: (onTap == null ? _muted : fg).withOpacity(0.25)),
            ),
            child: Icon(icon,
                size: 17, color: onTap == null ? const Color(0xFFCBD5E1) : fg),
          ),
        ),
      ),
    );
  }
}
