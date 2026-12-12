import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../auth/controllers/auth_controller.dart';
import '../home/controllers/dashboard_controller.dart';
import '../points/screens/points_history_screen.dart';

/// How a notice looks in the list.
class NotificationStyle {
  final IconData icon;
  final Color color;
  final String badge;
  final String? cta; // button label; null = no button
  const NotificationStyle(this.icon, this.color, this.badge, [this.cta]);
}

/// One table for every notice type the server sends (see NotificationType in the backend):
/// what it looks like, and which screen a tap opens — the same from a push or from the list.
class NotificationRouter {
  NotificationRouter._();

  /// Notices that are a customer ↔ store match (they get the match card with contact details).
  static const matchTypes = {'match_request', 'match_accepted', 'match_declined'};

  static bool get _ar => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  static String _t(String ar, String en) => _ar ? ar : en;

  static String? get _role =>
      Get.isRegistered<AuthController>() ? Get.find<AuthController>().currentUser.value?.role : null;

  static NotificationStyle style(String type) {
    const orange = Color(0xFFFF7A00), blue = Color(0xFF2563EB), green = Color(0xFF16A34A);
    const amber = Color(0xFFD97706), purple = Color(0xFF7C3AED), slate = Color(0xFF64748B);
    const red = Color(0xFFDC2626), teal = Color(0xFF0D9488);
    final store = _role == 'supplier';
    switch (type) {
      case 'new_offer':
        return NotificationStyle(Icons.local_offer_rounded, orange, _t('عرض جديد', 'New offer'), _t('مقارنة العروض', 'Compare offers'));
      case 'request_sent':
        return NotificationStyle(Icons.send_rounded, blue, _t('تم إرسال الطلب', 'Request sent'), _t('طلباتي', 'My requests'));
      case 'new_request':
      case 'agent_new_request':
        return NotificationStyle(Icons.inventory_2_rounded, blue, _t('طلب جديد', 'New request'), _t('عرض الطلبات', 'View requests'));
      case 'request_nudge':
        return NotificationStyle(Icons.alarm_rounded, amber, _t('تذكير', 'Reminder'), _t('الرد على الطلب', 'Answer the request'));
      case 'request_update':
        return NotificationStyle(Icons.info_rounded, teal, _t('تحديث على طلبك', 'Request update'), _t('طلباتي', 'My requests'));
      case 'request_cancelled':
      case 'request_closed':
        return NotificationStyle(Icons.cancel_rounded, slate, _t('طلب مغلق', 'Request closed'));
      case 'all_stores_declined':
        return NotificationStyle(Icons.warning_amber_rounded, red, _t('يحتاج متاجر', 'Needs stores'), _t('متابعة الطلب', 'Follow up'));
      case 'offer_unlocked':
        return NotificationStyle(Icons.visibility_rounded, purple, _t('عميل مهتم', 'Interested customer'), _t('عروضي', 'My offers'));
      case 'sale_confirmed':
        return NotificationStyle(Icons.check_circle_rounded, green, _t('تم البيع', 'Sale confirmed'),
            store ? _t('طلب تقييم', 'Ask for a rating') : _t('طلباتي', 'My requests'));
      case 'rate_request':
        return NotificationStyle(Icons.star_rounded, amber, _t('قيّم تجربتك', 'Rate your experience'), _t('التقييم', 'Rate'));
      case 'new_rating':
        return NotificationStyle(Icons.star_rounded, amber, _t('تقييم جديد', 'New rating'), _t('عروضي', 'My offers'));
      case 'payment_success':
        return NotificationStyle(Icons.payments_rounded, green, _t('دفع ناجح', 'Payment received'), _t('المحفظة', 'Wallet'));
      case 'store_verified':
        return NotificationStyle(Icons.verified_rounded, green, _t('متجر موثّق', 'Store verified'));
      case 'store_not_verified':
        return NotificationStyle(Icons.gpp_maybe_rounded, slate, _t('التوثيق', 'Verification'), _t('ملفي', 'My profile'));
      case 'marketplace_product':
        return NotificationStyle(Icons.storefront_rounded, purple, _t('سوق سبورجو', 'Marketplace'), _t('تصفح السوق', 'Browse'));
      case 'broadcast':
        return NotificationStyle(Icons.campaign_rounded, orange, _t('إعلان', 'Announcement'));
      default:
        return NotificationStyle(Icons.notifications_active_rounded, orange, _t('إشعار', 'Notice'));
    }
  }

  /// Older notices were all saved as "match_request"; guess their real type from the words.
  static String legacyType(String text) {
    final lower = text.toLowerCase();
    if (text.contains('عرض جديد') || lower.contains('new offer')) return 'new_offer';
    if (text.contains('طلب قطعة جديد') || lower.contains('new request')) return 'new_request';
    if (text.contains('تذكير')) return 'request_nudge';
    if (text.contains('تم الدفع')) return 'payment_success';
    if (text.contains('قيّم') || text.contains('تقييم')) return 'rate_request';
    if (text.contains('سوق سبورجو') || text.contains('بالسوق') || lower.contains('marketplace')) return 'marketplace_product';
    return 'system';
  }

  /// A tap on a push (data map from FCM).
  static void openFromData(Map<String, dynamic> data) => open(
        data['type']?.toString(),
        requestId: _nonEmpty(data['requestId']),
        offerId: _nonEmpty(data['offerId']),
        itemId: _nonEmpty(data['itemId']),
      );

  static String? _nonEmpty(dynamic v) {
    final s = v?.toString().trim() ?? '';
    return s.isEmpty ? null : s;
  }

  /// Opens the screen the notice is about, for the signed-in role.
  static void open(String? type, {String? requestId, String? offerId, String? itemId}) {
    final role = _role;
    if (role == null) return; // signed out: the login screen stays

    switch (type) {
      case 'marketplace_product':
        itemId != null ? Get.toNamed(AppRoutes.marketplaceDetails, arguments: itemId) : Get.toNamed(AppRoutes.marketplace);
        return;
      case 'payment_success':
        Get.to(() => const PointsHistoryScreen());
        return;
      case 'match_request':
      case 'match_accepted':
      case 'match_declined':
      case 'broadcast':
      case 'system':
      case null:
        if (Get.currentRoute != AppRoutes.notifications) Get.toNamed(AppRoutes.notifications);
        return;
      case 'store_not_verified':
        Get.toNamed(AppRoutes.profile);
        return;
      case 'offer_unlocked':
      case 'new_rating':
        role == 'supplier' ? Get.toNamed(AppRoutes.manageOffers) : _tab(3);
        return;
      case 'sale_confirmed':
        role == 'supplier' ? Get.toNamed(AppRoutes.manageOffers) : _tab(3);
        return;
      case 'agent_new_request':
      case 'all_stores_declined':
      case 'store_verified':
        _tab(0);
        return;
      default:
        // Request events: stores → their requests tab, customers → «طلباتي», others → their dashboard.
        _tab(role == 'supplier' ? 1 : (role == 'customer' ? 3 : 0));
    }
  }

  static void _tab(int index) {
    if (Get.isRegistered<DashboardController>() && Get.currentRoute != AppRoutes.login) {
      Get.until((route) => route.settings.name == AppRoutes.dashboard || route.isFirst);
      Get.find<DashboardController>().changeIndex(index);
    } else {
      Get.offAllNamed(AppRoutes.dashboard, arguments: {'initialIndex': index});
    }
  }
}
