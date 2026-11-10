import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../notifications/models/notification_model.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../auth/controllers/auth_controller.dart';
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
  late final NotificationsController _notificationsController;

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  @override
  void initState() {
    super.initState();
    _notificationsController = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notificationsController.fetchMyMatches();
    });
  }

  @override
  Widget build(BuildContext context) {
    final RequestsController requestsController = Get.isRegistered<RequestsController>()
        ? Get.find<RequestsController>()
        : Get.put(RequestsController());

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
        body: Column(
          children: [
            // Track Header Title Bar
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _tr('track_requests', 'Track Requests', 'تتبع الطلبات الحالية'),
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            Expanded(
              child: Obx(() {
        final isLoading = _notificationsController.isMatchesLoading.value;
        final myMatches = _notificationsController.myMatches;

        if (isLoading && myMatches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                  strokeWidth: 2.5,
                ),
                const SizedBox(height: 16),
                Text(
                  _tr('loading_shipments', 'Loading tracked shipments...', 'جاري تحميل الشحنات المتبعة...'),
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        final List<TrackingItem> items = _buildTrackingItems(_notificationsController, requestsController);

        if (items.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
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
                                border: Border.all(color: const Color(0xFFDBEAFE), width: 1.5),
                              ),
                              child: const Icon(
                                Icons.local_shipping_rounded,
                                color: Color(0xFF2563EB),
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              _tr('no_tracked_shipments', 'No Tracked Shipments Yet', 'لا توجد شحنات متبعة بعد'),
                              style: GoogleFonts.cairo(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _tr(
                                'tracked_shipments_empty_desc',
                                'Your matched requests and connections will show up here.',
                                'ستظهر طلباتك المطابقة واتصالاتك هنا.',
                              ),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF64748B),
                                fontSize: 12.5,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _notificationsController.fetchMyMatches(),
                                    icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF475569)),
                                    label: Text(
                                      _tr('refresh', 'Refresh', 'تحديث القائمة'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                                      backgroundColor: const Color(0xFFF8FAFC),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
                                    icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                                    label: Text(
                                      _tr('create_request', 'Create Request', 'إنشاء طلب'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7A00),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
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

        return RefreshIndicator(
          color: const Color(0xFFFF7A00),
          onRefresh: () => _notificationsController.fetchMyMatches(),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTrackingCard(item),
              );
            },
          ),
        );
      }),
    ),
  ],
),
),
);
}

  List<TrackingItem> _buildTrackingItems(
    NotificationsController notificationsController,
    RequestsController requestsController,
  ) {
    final List<TrackingItem> list = [];
    final currentUserId = Get.find<AuthController>().currentUser.value?.id;

    for (final match in notificationsController.myMatches) {
      final request = requestsController.myRequests.firstWhereOrNull((r) => r.id == match.requestId) ??
          requestsController.availableRequests.firstWhereOrNull((r) => r.id == match.requestId);

      final orderId = 'SPG-${match.id.substring(0, match.id.length > 5 ? 5 : match.id.length).toUpperCase()}';
      final trackingNumber = 'SL-${match.id.hashCode.abs().toString().padRight(8, '0').substring(0, 8)}';

      String title = '';
      String vehicleInfo = '';
      if (request != null) {
        title = request.description.isNotEmpty ? request.description : '${_tr(request.category, request.category, request.category)} Parts';
        vehicleInfo = '${request.vehicleBrand} ${request.vehicleModel} (${request.vehicleYear})';
      } else {
        title = match.message ?? _tr('accessory_parts', 'Accessory Parts', 'قطع غيار وإكسسوارات');
        vehicleInfo = _tr('vehicle_details', 'Vehicle Details', 'تفاصيل السيارة');
      }

      String etaStr = _tr('awaiting_acceptance', 'Awaiting Acceptance', 'في انتظار القبول');
      if (match.status == 'accepted') {
        etaStr = _tr('eta_2_3_days', '2-3 Days Delivery', 'التسليم في 2-3 أيام');
      } else if (match.status == 'declined') {
        etaStr = _tr('n_a', 'N/A', 'غير متوفر');
      }

      final isCurrentUserSender = match.sender.id == currentUserId;
      final partnerName = isCurrentUserSender ? match.receiver.fullName : match.sender.fullName;

      final steps = [
        TrackingStep(
          title: isCurrentUserSender ? _tr('match_request_sent', 'Match request sent', 'تم إرسال طلب التطابق') : _tr('match_request_received', 'Match request received', 'تم استلام طلب التطابق'),
          time: _tr('initiated', 'Initiated', 'بدأ'),
          isCompleted: true,
        ),
        TrackingStep(
          title: match.status == 'accepted'
              ? _tr('match_accepted', 'Accepted by $partnerName', 'تم القبول بواسطة $partnerName')
              : (match.status == 'declined' ? _tr('match_declined', 'Declined', 'تم الرفض') : _tr('awaiting_acceptance', 'Awaiting acceptance', 'في انتظار القبول')),
          time: match.status == 'accepted'
              ? _tr('completed', 'Completed', 'مكتمل')
              : (match.status == 'declined' ? _tr('declined', 'Declined', 'مرفوض') : _tr('pending_partner_response', 'Pending response', 'في انتظار الرد')),
          isCompleted: match.status == 'accepted',
          isActive: match.status == 'pending' || match.status == 'declined',
        ),
        TrackingStep(
          title: _tr('contact_details_unlocked', 'Contact details unlocked', 'تم فتح معلومات الاتصال'),
          time: match.status == 'accepted' ? _tr('unlocked', 'Unlocked', 'مفتوح') : _tr('locked', 'Locked', 'مغلق'),
          isCompleted: match.status == 'accepted',
          isActive: match.status == 'accepted',
        ),
        TrackingStep(
          title: _tr('deal_completed_fulfilled', 'Deal completed & fulfilled', 'إكمال وإنجاز الصفقة'),
          time: _tr('awaiting_deal_completion', 'Awaiting completion', 'في انتظار الإكمال'),
          isCompleted: false,
        ),
      ];

      list.add(TrackingItem(
        orderId: orderId,
        title: title,
        vehicleInfo: vehicleInfo,
        carrier: 'Spurgo Shipping',
        trackingNumber: trackingNumber,
        status: match.status,
        eta: etaStr,
        steps: steps,
        notification: match,
      ));
    }

    return list;
  }

  Widget _buildTrackingCard(TrackingItem item) {
    Color badgeBgColor;
    Color badgeBorderColor;
    Color badgeTextColor;
    String displayStatus = '';

    if (item.status == 'accepted') {
      badgeBgColor = const Color(0xFFF0FDF4);
      badgeBorderColor = const Color(0xFFBBF7D0);
      badgeTextColor = const Color(0xFF16A34A);
      displayStatus = _tr('connected', 'CONNECTED', 'متصل');
    } else if (item.status == 'declined') {
      badgeBgColor = const Color(0xFFFEF2F2);
      badgeBorderColor = const Color(0xFFFEE2E2);
      badgeTextColor = const Color(0xFFEF4444);
      displayStatus = _tr('declined', 'DECLINED', 'مرفوض');
    } else {
      badgeBgColor = const Color(0xFFF5F3FF);
      badgeBorderColor = const Color(0xFFDDD6FE);
      badgeTextColor = const Color(0xFF7C3AED);
      displayStatus = _tr('pending', 'PENDING', 'قيد الانتظار');
    }

    final accentColor = item.status == 'accepted'
        ? const Color(0xFF16A34A)
        : (item.status == 'declined' ? const Color(0xFFEF4444) : const Color(0xFF3B82F6));
    final isRtl = Get.locale?.languageCode == 'ar';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Column(
          children: [
            // Top Accent Bar
            Container(
              height: 3,
              width: double.infinity,
              color: accentColor,
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Get.toNamed(AppRoutes.trackingDetail, arguments: item),
                splashColor: accentColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      // Truck Icon Box
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFDBEAFE)),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.local_shipping_rounded,
                            color: Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Details Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ORDER #${item.orderId}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF94A3B8),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: badgeBgColor,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: badgeBorderColor),
                                  ),
                                  child: Text(
                                    displayStatus,
                                    style: GoogleFonts.cairo(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: badgeTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.vehicleInfo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Action Arrow Button
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Center(
                          child: Icon(
                            isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                            size: 14,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
