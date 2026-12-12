/// Central registry of every API endpoint path.
/// No endpoint string should ever appear outside this file.
///
/// Usage:
///   ApiEndpoints.authLogin          → '/auth/login'
///   ApiEndpoints.listing(id)        → '/listings/123'
abstract class ApiEndpoints {
  // ── Auth ─────────────────────────────────────────────────
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authRefresh = '/auth/refresh';
  static const String authLogout = '/auth/logout';
  static const String authVerifyOtp = '/auth/verify-otp';
  static const String authResendOtp = '/auth/resend-otp';
  static const String authMe = '/users/profile';
  static const String myProfile = '/users/profile';
  static const String upload = '/upload';

  // ── Listings ─────────────────────────────────────────────
  static const String listings = '/listings';
  static String listing(String id) => '/listings/$id';
  static const String myListings = '/listings/me';


  // ── Categories ────────────────────────────────────────────
  static const String categories = '/categories';

  // ── Users ─────────────────────────────────────────────────
  static const String users = '/users';
  static String user(String id) => '/users/$id';
  static const String pointsHistory = '/users/points/history';
  static const String supplierDocuments = '/users/supplier-documents';
  static const String adminPendingSuppliers = '/users/admin/pending-suppliers';
  static String adminApproveSupplier(String id) => '/users/admin/approve-supplier/$id';
  static String adminRejectSupplier(String id) => '/users/admin/reject-supplier/$id';
  static const String workshops = '/users/workshops';
  static const String scrapyards = '/users/scrapyards';
  static String workshopSendMessage(String id) => '/users/workshop/$id/messages';
  static const String workshopMessages = '/users/workshop/messages';
  static String workshopMessageRead(String id) => '/users/workshop/messages/$id/read';
  static String workshopMessageReply(String id) => '/users/workshop/messages/$id/reply';
  static String workshopMessageDelete(String id) => '/users/workshop/messages/$id';

  // ── Requests ──────────────────────────────────────────────
  static const String requests = '/requests';
  static const String myRequests = '/requests/my';
  static const String targetedRequests = '/requests/targeted'; // store: requests sent to me
  static const String agentRequests = '/requests/agent'; // agent (staff) / admin
  static String requestRespond(String id) => '/requests/$id/respond';
  static String requestTargets(String id) => '/requests/$id/targets';
  static String requestLogs(String id) => '/requests/$id/logs';

  // ── Offers ────────────────────────────────────────────────
  static const String offers = '/offers';
  static const String myOffers = '/offers/my-offers';
  static const String offersByRequest = '/offers/request';
  static String offerUnlock(String id) => '/offers/$id/unlock';
  static String offerComplete(String id) => '/offers/$id/complete';
  static String offerRatingRequest(String id) => '/offers/$id/rating-request';
  static String offerRate(String id) => '/offers/$id/rate';

  // ── AI (server-side Gemini proxy) ─────────────────────────
  static const String aiAnalyzePart = '/ai/analyze-part';

  // ── Notifications ─────────────────────────────────────────
  static const String notifications = '/notifications';
  static String acceptNotification(String id) => '/notifications/$id/accept';
  static String declineNotification(String id) => '/notifications/$id/decline';

  // ── Popups ────────────────────────────────────────────────
  static const String activePopup = '/popups/active';
  static String popupClick(String id) => '/popups/$id/click';


  // ── Marketplace ───────────────────────────────────────────
  static const String marketplaceItems = '/marketplace/items';
  static const String marketplaceFeatured = '/marketplace/featured';
  static const String marketplaceCategories = '/marketplace/categories';
  static const String marketplaceMakes = '/marketplace/makes';
  static String marketplaceItem(String id) => '/marketplace/items/$id';
  static const String marketplaceInquire = '/marketplace/inquire';

  // ── Admin ─────────────────────────────────────────────────
  static const String adminUsers = '/users/admin/users';
  static const String adminStats = '/users/admin/stats';
  static String adminUpdatePoints(String id) => '/users/admin/users/$id/points';
  static const String adminPointsConfig = '/users/admin/points-config';
  static String adminToggleActive(String id) => '/users/admin/users/$id/active';
  static const String adminNotifications = '/users/admin/notifications';
  static const String adminNotificationsReadAll = '/users/admin/notifications/read-all';

  // ── Legal & Policies ───────────────────────────────────────
  static const String legalPrivacyPolicy = '/legal/privacy-policy';
  static const String legalTermsOfService = '/legal/terms-of-service';
}
