/// Single source of truth for all named routes.
/// No string literals should appear in Get.toNamed() calls outside this file.
abstract class AppRoutes {
  // ── Auth ─────────────────────────────────────────────────
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const registerCustomer = '/register/customer';
  static const registerSupplier = '/register/supplier';
  static const forgotPassword = '/forgot-password';
  static const forgotPasswordOtp = '/forgot-password-otp';
  static const resetPassword = '/reset-password';
  static const otpVerification = '/otp-verification';
  static const dashboard = '/dashboard';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const createRequestStep1 = '/requests/create/step1';
  static const createRequestStep2 = '/requests/create/step2';
  static const createRequestStep3 = '/requests/create/step3';
  static const createRequestSuccess = '/requests/create/success';
  static const createOfferStep1 = '/offers/create/step1';
  static const createOfferStep2 = '/offers/create/step2';
  static const createOfferStep3 = '/offers/create/step3';
  static const createOfferStep4 = '/offers/create/step4';
  static const createOfferSuccess = '/offers/create/success';
  static const menu = '/menu';
  static const offersHub = '/offers-hub';
  static const requestDetails = '/requests/details';
  static const requestHistory = '/requests/history';
  static const myStore = '/offers/my-store';
  static const manageOffers = '/offers/manage';
  static const offerDetails = '/offers/details';

  // ── Main shell ────────────────────────────────────────────
  static const home = '/home';

  // ── Listings ─────────────────────────────────────────────
  static const listings = '/listings';
  static const listingDetail = '/listings/detail';
  static const createListing = '/listings/create';
  static const notifications = '/notifications';
  static const trackingDetail = '/tracking/detail';
  // ── Marketplace ──────────────────────────────────────────
  static const marketplace = '/marketplace';
  static const marketplaceDetails = '/marketplace/details';

  // ── Points and Subscriptions ──────────────────────────────
  static const choosePlan = '/choose-plan';
  static const terms = '/terms';
  static const privacy = '/privacy';
  static const support = '/support';

  // ── Workshops and scrapyards ──────────────────────────────
  static const workshops = '/workshops';
  static const workshopDetails = '/workshops/details';
  static const scrapyards = '/scrapyards';
  static const scrapyardDetails = '/scrapyards/details';
  static const scrapyardCar = '/scrapyards/details/car';
  static const workspaceSetup = '/workspace';
  static const workshopShare = '/workspace/share';
  static const workshopMessages = '/workspace/messages';
}
