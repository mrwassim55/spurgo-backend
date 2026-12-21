import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../notifications/models/notification_model.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../offers/models/offer_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class TrackingItem {
  final String orderId;
  final String title;
  final String vehicleInfo;
  final String carrier;
  final String trackingNumber;
  final String status;
  final String eta;
  final List<TrackingStep> steps;
  final NotificationModel? notification;
  final Offer? offer;
  final AccessoryRequest? request;
  final DateTime? createdAt;

  TrackingItem({
    required this.orderId,
    required this.title,
    required this.vehicleInfo,
    required this.carrier,
    required this.trackingNumber,
    required this.status,
    required this.eta,
    required this.steps,
    this.notification,
    this.offer,
    this.request,
    this.createdAt,
  });
}

class TrackingStep {
  final String title;
  final String time;
  final bool isCompleted;
  final bool isActive;

  TrackingStep({
    required this.title,
    required this.time,
    this.isCompleted = false,
    this.isActive = false,
  });
}

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);

  late final NotificationsController _notificationsController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'all'; // 'all', 'accepted', 'pending', 'declined'

  bool get _isArabic => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  Widget _chevron({double size = 15, Color color = _muted}) => Directionality(
        textDirection: TextDirection.ltr,
        child: Icon(
          _isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          size: size,
          color: color,
        ),
      );

  String _formatRelativeTime(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return _isArabic ? 'الآن' : 'Just now';
    if (diff.inMinutes < 60) {
      return _isArabic ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return _isArabic ? 'منذ ${diff.inHours} س' : '${diff.inHours}h ago';
    }
    return _isArabic ? 'منذ ${diff.inDays} ي' : '${diff.inDays}d ago';
  }

  @override
  void initState() {
    super.initState();
    _notificationsController = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notificationsController.fetchMyMatches();
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchMyOffers();
      } else {
        Get.put(OffersController()).fetchMyOffers();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RequestsController requestsController =
        Get.isRegistered<RequestsController>()
            ? Get.find<RequestsController>()
            : Get.put(RequestsController());
    final OffersController offersController =
        Get.isRegistered<OffersController>()
            ? Get.find<OffersController>()
            : Get.put(OffersController());
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: const SpurgoTopBar(
          backgroundColor: Colors.white,
          showBottomBorder: true,
        ),
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: Obx(() {
            final isLoading = _notificationsController.isMatchesLoading.value ||
                offersController.isLoading.value;
            final isSupplier =
                authController.currentUser.value?.role == 'supplier';
            final allItems = _buildTrackingItems(
              _notificationsController,
              requestsController,
              offersController,
              isSupplier: isSupplier,
            );

            final acceptedCount =
                allItems.where((i) => i.status == 'accepted').length;
            final pendingCount = allItems
                .where((i) => i.status != 'accepted' && i.status != 'declined')
                .length;
            final declinedCount =
                allItems.where((i) => i.status == 'declined').length;

            final q = _searchQuery.toLowerCase().trim();
            final visibleItems = allItems.where((item) {
              if (_selectedStatus == 'accepted' && item.status != 'accepted') {
                return false;
              }
              if (_selectedStatus == 'pending' &&
                  (item.status == 'accepted' || item.status == 'declined')) {
                return false;
              }
              if (_selectedStatus == 'declined' && item.status != 'declined') {
                return false;
              }
              if (q.isNotEmpty) {
                return item.orderId.toLowerCase().contains(q) ||
                    item.title.toLowerCase().contains(q) ||
                    item.vehicleInfo.toLowerCase().contains(q);
              }
              return true;
            }).toList();

            final hasFilter = _selectedStatus != 'all' || q.isNotEmpty;

            return Column(
              children: [
                // Header: Title + Count + Search + Status Filter Pills
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 3.5,
                            height: 18,
                            decoration: BoxDecoration(
                              color: _orange,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _tr('track_requests', 'Track Requests',
                                        'تتبع الطلبات الحالية'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      color: _ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16.5,
                                    ),
                                  ),
                                ),
                                if (allItems.isNotEmpty) ...[
                                  const SizedBox(width: 7),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7ED),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                          color: const Color(0xFFFED7AA)),
                                    ),
                                    child: Text(
                                      '${allItems.length}',
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: _orange,
                                        height: 1.25,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (hasFilter)
                            InkWell(
                              onTap: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedStatus = 'all';
                                });
                              },
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  _tr('filter_clear_all', 'Clear all', 'مسح الكل'),
                                  style: GoogleFonts.cairo(
                                    color: _orange,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (allItems.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        // Search Input
                        Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _line, width: 1.2),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            textAlignVertical: TextAlignVertical.center,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: _isArabic
                                  ? 'ابحث برقم الطلب أو المركبة...'
                                  : 'Search by order ID or vehicle...',
                              hintStyle: GoogleFonts.cairo(
                                color: const Color(0xFF94A3B8),
                                fontSize: 12.5,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 18,
                                color: Color(0xFF94A3B8),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 38,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 34,
                                        minHeight: 38,
                                      ),
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 17,
                                        color: _muted,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Balanced Full-Width Status Filter Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatusPill(
                                label: _isArabic ? 'الكل' : 'All',
                                count: allItems.length,
                                isSelected: _selectedStatus == 'all',
                                onTap: () =>
                                    setState(() => _selectedStatus = 'all'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatusPill(
                                label: _tr('connected', 'Connected', 'متصل'),
                                count: acceptedCount,
                                isSelected: _selectedStatus == 'accepted',
                                onTap: () => setState(
                                    () => _selectedStatus = 'accepted'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatusPill(
                                label: _tr('pending', 'Pending', 'قيد الانتظار'),
                                count: pendingCount,
                                isSelected: _selectedStatus == 'pending',
                                onTap: () =>
                                    setState(() => _selectedStatus = 'pending'),
                              ),
                            ),
                            if (declinedCount > 0) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildStatusPill(
                                  label: _tr('declined', 'Declined', 'مرفوض'),
                                  count: declinedCount,
                                  isSelected: _selectedStatus == 'declined',
                                  onTap: () => setState(
                                      () => _selectedStatus = 'declined'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1, color: _line),

                // Content List
                Expanded(
                  child: isLoading && allItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(_orange),
                                strokeWidth: 2.5,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _tr(
                                  'loading_shipments',
                                  'Loading tracked shipments...',
                                  'جاري تحميل الشحنات المتبعة...',
                                ),
                                style: GoogleFonts.cairo(
                                  color: _muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : allItems.isEmpty
                          ? _buildEmptyState(isSupplier: isSupplier)
                          : visibleItems.isEmpty
                              ? _buildNoFilterMatchState()
                              : RefreshIndicator(
                                  color: _orange,
                                  onRefresh: () async {
                                    await Future.wait([
                                      _notificationsController.fetchMyMatches(),
                                      offersController.fetchMyOffers(),
                                      requestsController.fetchAllRequests(),
                                    ]);
                                  },
                                  child: ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(
                                      parent: BouncingScrollPhysics(),
                                    ),
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 12, 16, 24),
                                    itemCount: CardRows(context, visibleItems.length).length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: CardRows(context, visibleItems.length).builder(
                                        (context, index) => _buildTrackingCard(visibleItems[index])),
                                  ),
                                ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildStatusPill({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 36,
      child: Material(
        color: isSelected ? _orange : const Color(0xFFF8FAFC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: isSelected ? _orange : _line,
            width: 1.2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.24)
                          : _line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '$count',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color:
                            isSelected ? Colors.white : const Color(0xFF475569),
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoFilterMatchState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _line, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(
                  Icons.filter_list_off_rounded,
                  color: _orange,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isArabic ? 'لا توجد نتائج مطابقة' : 'No matching orders',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isArabic
                    ? 'جرّب تعديل كلمة البحث أو اختيار حالة أخرى.'
                    : 'Try adjusting your search or filter status.',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 12, color: _muted),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 38,
                child: ElevatedButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _selectedStatus = 'all';
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    _tr('filter_clear_all', 'Clear all', 'مسح الفلاتر'),
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({required bool isSupplier}) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _line, width: 1.2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 3.5,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFFDBEAFE), width: 1.5),
                        ),
                        child: const Icon(
                          Icons.local_shipping_rounded,
                          color: Color(0xFF2563EB),
                          size: 38,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _tr('no_tracked_shipments', 'No Tracked Shipments Yet',
                            'لا توجد شحنات متبعة بعد'),
                        style: GoogleFonts.cairo(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _tr(
                          'tracked_shipments_empty_desc',
                          'Your matched requests and connections will show up here.',
                          'ستظهر طلباتك المطابقة واتصالاتك هنا.',
                        ),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          color: _muted,
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _notificationsController.fetchMyMatches(),
                              icon: const Icon(Icons.refresh_rounded,
                                  size: 16, color: Color(0xFF475569)),
                              label: Text(
                                _tr('refresh', 'Refresh', 'تحديث'),
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: Color(0xFFCBD5E1), width: 1.2),
                                backgroundColor: const Color(0xFFF8FAFC),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (isSupplier &&
                                    Get.isRegistered<DashboardController>()) {
                                  Get.find<DashboardController>()
                                      .changeIndex(1);
                                } else {
                                  Get.toNamed(AppRoutes.createRequestStep1);
                                }
                              },
                              icon: Icon(
                                isSupplier
                                    ? Icons.assignment_outlined
                                    : Icons.add_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: Text(
                                isSupplier
                                    ? (_isArabic
                                        ? 'تصفح الطلبات'
                                        : 'Browse Requests')
                                    : _tr('create_request', 'Create Request',
                                        'إنشاء طلب'),
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _orange,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6)),
                              ),
                            ),
                          ),
                        ],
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
  }

  List<TrackingItem> _buildTrackingItems(
    NotificationsController notificationsController,
    RequestsController requestsController,
    OffersController offersController, {
    required bool isSupplier,
  }) {
    final List<TrackingItem> list = [];
    final currentUserId = Get.find<AuthController>().currentUser.value?.id;
    final Set<String> matchedOfferIds = <String>{};

    // 1. Real two-party match notifications (exclude self-sent system alerts where sender == receiver!)
    for (final match in notificationsController.myMatches) {
      if (match.sender.id == match.receiver.id) {
        continue;
      }

      if (match.offerId != null && match.offerId!.isNotEmpty) {
        matchedOfferIds.add(match.offerId!);
      }

      final request = requestsController.myRequests
              .firstWhereOrNull((r) => r.id == match.requestId) ??
          requestsController.availableRequests
              .firstWhereOrNull((r) => r.id == match.requestId);

      final linkedOffer = match.offerId != null
          ? (offersController.allOffers
                  .firstWhereOrNull((o) => o.id == match.offerId) ??
              offersController.customerOffers
                  .firstWhereOrNull((o) => o.id == match.offerId))
          : null;

      final orderId =
          'SPG-${match.id.substring(0, match.id.length > 5 ? 5 : match.id.length).toUpperCase()}';
      final trackingNumber =
          'SL-${match.id.hashCode.abs().toString().padRight(8, '0').substring(0, 8)}';

      final isCurrentUserSender = match.sender.id == currentUserId;
      final partnerName = isCurrentUserSender
          ? match.receiver.fullName.trim()
          : match.sender.fullName.trim();

      String title = '';
      String vehicleInfo = '';
      if (request != null) {
        title = request.description.trim().isNotEmpty
            ? request.description.trim()
            : request.category.tr;
        vehicleInfo = [
          request.vehicleBrand.trim(),
          request.vehicleModel.trim(),
          if (request.vehicleYear.trim().isNotEmpty)
            '(${request.vehicleYear.trim()})',
        ].where((s) => s.isNotEmpty).join(' ');
      } else {
        title = (match.message ?? '').trim().isNotEmpty
            ? match.message!.trim()
            : _tr('accessory_parts', 'Accessory Parts', 'قطع غيار وإكسسوارات');
        vehicleInfo = partnerName;
      }

      final realDelivery = (linkedOffer?.deliveryTime ?? '').trim();
      String etaStr = _tr(
        'awaiting_acceptance',
        'Awaiting Acceptance',
        'في انتظار القبول',
      );
      if (match.status == 'accepted') {
        etaStr = realDelivery.isNotEmpty
            ? realDelivery.tr
            : (_isArabic ? 'حسب الاتفاق' : 'As agreed');
      } else if (match.status == 'declined') {
        etaStr = _tr('n_a', 'N/A', 'غير متوفر');
      }

      final isDealCompleted = linkedOffer?.completedAt != null;

      final steps = [
        TrackingStep(
          title: isCurrentUserSender
              ? _tr('match_request_sent', 'Match request sent',
                  'تم إرسال طلب التطابق')
              : _tr('match_request_received', 'Match request received',
                  'تم استلام طلب التطابق'),
          time: _tr('initiated', 'Initiated', 'تم البدء'),
          isCompleted: true,
        ),
        TrackingStep(
          title: match.status == 'accepted'
              ? (_isArabic
                  ? 'تم القبول بواسطة $partnerName'
                  : 'Accepted by $partnerName')
              : (match.status == 'declined'
                  ? _tr('match_declined', 'Declined', 'تم الرفض')
                  : _tr('awaiting_acceptance', 'Awaiting acceptance',
                      'في انتظار القبول')),
          time: match.status == 'accepted'
              ? _tr('completed', 'Completed', 'مكتمل')
              : (match.status == 'declined'
                  ? _tr('declined', 'Declined', 'مرفوض')
                  : _tr('pending_partner_response', 'Pending response',
                      'في انتظار الرد')),
          isCompleted: match.status == 'accepted',
          isActive: match.status == 'pending' || match.status == 'declined',
        ),
        TrackingStep(
          title: _tr('contact_details_unlocked', 'Contact details unlocked',
              'تم فتح معلومات الاتصال'),
          time: match.status == 'accepted'
              ? _tr('unlocked', 'Unlocked', 'مفتوح')
              : _tr('locked', 'Locked', 'مغلق'),
          isCompleted: match.status == 'accepted',
          isActive: match.status == 'accepted' && !isDealCompleted,
        ),
        TrackingStep(
          title: _tr('deal_completed_fulfilled', 'Deal completed & fulfilled',
              'إكمال وإنجاز الصفقة'),
          time: isDealCompleted
              ? _tr('completed', 'Completed', 'مكتمل')
              : _tr('awaiting_deal_completion', 'Awaiting completion',
                  'بانتظار الإكمال'),
          isCompleted: isDealCompleted,
          isActive: match.status == 'accepted' && !isDealCompleted,
        ),
      ];

      list.add(TrackingItem(
        orderId: orderId,
        title: title,
        vehicleInfo: vehicleInfo,
        carrier: _isArabic ? 'شحن سبورجو' : 'Spurgo Shipping',
        trackingNumber: trackingNumber,
        status: match.status,
        eta: etaStr,
        steps: steps,
        notification: match,
        offer: linkedOffer,
        request: request,
        createdAt: match.createdAt,
      ));
    }

    // 2. Supplier's own submitted propositions (Offers on customer requests not yet in a 2-party match)
    if (isSupplier) {
      for (final offer in offersController.allOffers) {
        if (offer.requestId == null || offer.requestId!.isEmpty) continue;
        if (matchedOfferIds.contains(offer.id)) continue;

        final req = offer.request ??
            requestsController.availableRequests
                .firstWhereOrNull((r) => r.id == offer.requestId) ??
            requestsController.myRequests
                .firstWhereOrNull((r) => r.id == offer.requestId);

        final rawStatus = offer.status.toLowerCase();
        final bool isCompleted = offer.completedAt != null || rawStatus == 'completed';
        final String normalizedStatus;
        if (rawStatus == 'accepted' || isCompleted) {
          normalizedStatus = 'accepted';
        } else if (rawStatus == 'rejected' ||
            rawStatus == 'declined' ||
            rawStatus == 'withdrawn') {
          normalizedStatus = 'declined';
        } else {
          normalizedStatus = 'pending';
        }

        final orderId =
            'OFR-${offer.id.substring(0, offer.id.length > 5 ? 5 : offer.id.length).toUpperCase()}';
        final trackingNumber =
            'OF-${offer.id.hashCode.abs().toString().padRight(8, '0').substring(0, 8)}';

        final brand = (req?.vehicleBrand ?? offer.vehicleBrand ?? '').trim();
        final model = (req?.vehicleModel ?? offer.vehicleModel ?? '').trim();
        final year = (req?.vehicleYear ?? offer.vehicleYear ?? '').trim();
        final vehicleInfo = [
          brand,
          model,
          if (year.isNotEmpty) '($year)',
        ].where((s) => s.isNotEmpty).join(' ');

        final desc = (req?.description ?? offer.description).trim();
        final cat = (req?.category ?? offer.category ?? '').trim();
        final title = desc.isNotEmpty
            ? desc
            : (cat.isNotEmpty
                ? cat.tr
                : (_isArabic ? 'عرض قطعة غيار' : 'Spare Part Offer'));

        final deliveryText = offer.deliveryTime.trim().isNotEmpty
            ? offer.deliveryTime.tr
            : (_isArabic ? 'الاستلام من المحل' : 'Pickup from store');

        final steps = [
          TrackingStep(
            title: _isArabic ? 'تم إرسال عرضك للعميل' : 'Offer sent to customer',
            time: _isArabic ? 'مكتمل' : 'Sent',
            isCompleted: true,
          ),
          TrackingStep(
            title: normalizedStatus == 'accepted'
                ? (_isArabic ? 'تم قبول عرضك من العميل' : 'Offer accepted by customer')
                : (normalizedStatus == 'declined'
                    ? (_isArabic ? 'لم يتم قبول العرض' : 'Offer not accepted')
                    : (_isArabic
                        ? 'بانتظار مراجعة وقبول العميل'
                        : 'Waiting for customer review')),
            time: normalizedStatus == 'accepted'
                ? (_isArabic ? 'تم القبول' : 'Accepted')
                : (normalizedStatus == 'declined'
                    ? (_isArabic ? 'مرفوض' : 'Declined')
                    : (_isArabic ? 'قيد الانتظار' : 'Pending')),
            isCompleted: normalizedStatus == 'accepted',
            isActive: normalizedStatus == 'pending' || normalizedStatus == 'declined',
          ),
          TrackingStep(
            title: _isArabic ? 'فتح بيانات التواصل' : 'Contact details unlocked',
            time: normalizedStatus == 'accepted'
                ? (_isArabic ? 'مفتوح' : 'Unlocked')
                : (_isArabic ? 'مغلق' : 'Locked'),
            isCompleted: normalizedStatus == 'accepted',
            isActive: normalizedStatus == 'accepted' && !isCompleted,
          ),
          TrackingStep(
            title: _isArabic ? 'إكمال الصفقة والتسليم' : 'Deal completed & fulfilled',
            time: isCompleted
                ? (_isArabic ? 'مكتمل' : 'Completed')
                : (_isArabic ? 'بانتظار الإكمال' : 'Pending'),
            isCompleted: isCompleted,
          ),
        ];

        list.add(TrackingItem(
          orderId: orderId,
          title: title,
          vehicleInfo: vehicleInfo,
          carrier: _isArabic ? 'عرضك المرسل' : 'Your Offer',
          trackingNumber: trackingNumber,
          status: normalizedStatus,
          eta: deliveryText,
          steps: steps,
          offer: offer,
          request: req,
          createdAt: offer.createdAt,
        ));
      }
    }

    list.sort((a, b) {
      final da = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final db = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return db.compareTo(da);
    });

    return list;
  }

  Widget _buildTrackingCard(TrackingItem item) {
    final Color accentColor;
    final Color badgeBgColor;
    final Color badgeBorderColor;
    final Color badgeTextColor;
    final IconData statusIcon;
    final String displayStatus;

    if (item.status == 'accepted') {
      accentColor = const Color(0xFF16A34A);
      badgeBgColor = const Color(0xFFDCFCE7);
      badgeBorderColor = const Color(0xFF86EFAC);
      badgeTextColor = const Color(0xFF15803D);
      statusIcon = Icons.local_shipping_rounded;
      displayStatus = _tr('connected', 'Connected', 'متصل');
    } else if (item.status == 'declined') {
      accentColor = const Color(0xFFDC2626);
      badgeBgColor = const Color(0xFFFEE2E2);
      badgeBorderColor = const Color(0xFFFCA5A5);
      badgeTextColor = const Color(0xFFB91C1C);
      statusIcon = Icons.cancel_outlined;
      displayStatus = _tr('declined', 'Declined', 'مرفوض');
    } else {
      accentColor = const Color(0xFF7C3AED);
      badgeBgColor = const Color(0xFFEDE9FE);
      badgeBorderColor = const Color(0xFFC4B5FD);
      badgeTextColor = const Color(0xFF6D28D9);
      statusIcon = Icons.schedule_rounded;
      displayStatus = _tr('pending', 'Pending', 'قيد الانتظار');
    }

    final completedSteps = item.steps.where((s) => s.isCompleted).length;
    final totalSteps = item.steps.isEmpty ? 4 : item.steps.length;
    final DateTime? itemDate = item.createdAt ?? item.notification?.createdAt;
    final timestamp = itemDate != null ? _formatRelativeTime(itemDate) : '';

    final bool looksLikeVehicle = RegExp(r'\(\d{4}\)').hasMatch(item.vehicleInfo);
    final IconData metaIcon = looksLikeVehicle
        ? Icons.directions_car_outlined
        : Icons.storefront_outlined;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.trackingDetail, arguments: item),
        splashColor: accentColor.withOpacity(0.06),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: Container(height: 3, color: accentColor),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 14, 13, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: Compact Icon + Order Ref + Time + Status Pill
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(statusIcon, color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _isArabic ? 'طلب' : 'Order',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: _muted,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '#${item.orderId}',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: _ink,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                                if (timestamp.isNotEmpty) ...[
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      '· $timestamp',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF94A3B8),
                                        height: 1.15,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (item.vehicleInfo.trim().isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    metaIcon,
                                    size: 12.5,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      item.vehicleInfo,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _muted,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeBgColor,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: badgeBorderColor),
                        ),
                        child: Text(
                          displayStatus,
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: badgeTextColor,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Row 2: Full-width Title (zero wasted side whitespace)
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      height: 1.35,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Row 3: Full-width 4-step progress strip
                  Row(
                    children: List.generate(totalSteps, (i) {
                      final done = i < completedSteps;
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsetsDirectional.only(
                            end: i == totalSteps - 1 ? 0 : 4,
                          ),
                          decoration: BoxDecoration(
                            color: done
                                ? accentColor
                                : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 9),

                  // Row 4: Clean Footer (ETA + Step Progress Pill + Forward Chevron)
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: accentColor,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          item.eta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF475569),
                            height: 1.2,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '$completedSteps/$totalSteps',
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _muted,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          shape: BoxShape.circle,
                          border: Border.all(color: _line),
                        ),
                        child: _chevron(size: 14),
                      ),
                    ],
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
