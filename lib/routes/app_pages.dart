import 'package:get/get.dart';
import '../features/home/screens/menu_screen.dart';
import '../features/home/screens/tracking_detail_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_customer_screen.dart';
import '../features/auth/screens/register_supplier_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/forgot_password_otp_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/auth/screens/otp_verification_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/bindings/auth_binding.dart';
import '../features/listings/screens/listings_screen.dart';
import '../features/listings/screens/listing_detail_screen.dart';
import '../features/listings/screens/create_listing_screen.dart';
import '../features/listings/bindings/listings_binding.dart';
import '../features/onboarding/bindings/onboarding_binding.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/onboarding/screens/choose_plan_screen.dart';
import '../features/onboarding/controllers/choose_plan_controller.dart';
import '../features/home/screens/dashboard_screen.dart';
import '../features/home/bindings/dashboard_binding.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/bindings/profile_binding.dart';
import '../features/requests/screens/create_request_step1_screen.dart';
import '../features/requests/screens/create_request_step2_screen.dart';
import '../features/requests/screens/create_request_step3_screen.dart';
import '../features/requests/screens/create_request_success_screen.dart';
import '../features/offers/screens/create_offer_step1_screen.dart';
import '../features/offers/screens/create_offer_step2_screen.dart';
import '../features/offers/screens/create_offer_step3_screen.dart';
import '../features/offers/screens/create_offer_step4_screen.dart';
import '../features/offers/screens/create_offer_success_screen.dart';
import '../features/offers/screens/offers_hub_screen.dart';
import '../features/offers/screens/my_store_screen.dart';
import '../features/offers/screens/manage_offers_screen.dart';
import '../features/offers/screens/offer_details_screen.dart';
import '../features/offers/controllers/create_offer_controller.dart';
import '../features/requests/controllers/create_request_controller.dart';
import '../features/requests/screens/request_details_screen.dart';
import '../features/requests/screens/request_history_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/profile/screens/terms_conditions_screen.dart';
import '../features/profile/screens/privacy_policy_screen.dart';
import '../features/profile/screens/support_screen.dart';
import '../features/marketplace/screens/marketplace_screen.dart';
import '../features/marketplace/screens/marketplace_item_details_screen.dart';
import '../features/home/screens/workshops_directory_screen.dart';
import '../features/home/screens/scrapyards_directory_screen.dart';
import '../features/home/screens/supplier_workspace_setup_screen.dart';
import '../features/home/screens/workshop_share_screen.dart';
import '../features/home/screens/workshop_messages_screen.dart';
import 'app_routes.dart';

/// Maps every route name to its screen + binding.
/// Bindings handle GetX DI — controllers and services are injected here.
class AppPages {
  AppPages._();

  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.registerCustomer,
      page: () => RegisterCustomerScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.registerSupplier,
      page: () => RegisterSupplierScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.otpVerification,
      page: () => const OtpVerificationScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardScreen(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfileScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.createRequestStep1,
      page: () => const CreateRequestStep1Screen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CreateRequestController>(() => CreateRequestController());
      }),
    ),
    GetPage(
      name: AppRoutes.createRequestStep2,
      page: () => const CreateRequestStep2Screen(),
    ),
    GetPage(
      name: AppRoutes.createRequestStep3,
      page: () => const CreateRequestStep3Screen(),
    ),
    GetPage(
      name: AppRoutes.createRequestSuccess,
      page: () => const CreateRequestSuccessScreen(),
    ),
    GetPage(
      name: AppRoutes.createOfferStep1,
      page: () => const CreateOfferStep1Screen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CreateOfferController>(() => CreateOfferController());
      }),
    ),
    GetPage(
      name: AppRoutes.createOfferStep2,
      page: () => const CreateOfferStep2Screen(),
    ),
    GetPage(
      name: AppRoutes.createOfferStep3,
      page: () => const CreateOfferStep3Screen(),
    ),
    GetPage(
      name: AppRoutes.createOfferStep4,
      page: () => const CreateOfferStep4Screen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CreateOfferController>(() => CreateOfferController());
      }),
    ),
    GetPage(
      name: AppRoutes.createOfferSuccess,
      page: () => const CreateOfferSuccessScreen(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.forgotPasswordOtp,
      page: () => const ForgotPasswordOtpScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => const ResetPasswordScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.listings,
      page: () => const ListingsScreen(),
      binding: ListingsBinding(),
    ),
    GetPage(
      name: AppRoutes.listingDetail,
      page: () => const ListingDetailScreen(),
      binding: ListingsBinding(),
    ),
    GetPage(
      name: AppRoutes.createListing,
      page: () => const CreateListingScreen(),
      binding: ListingsBinding(),
    ),
    GetPage(
      name: AppRoutes.offersHub,
      page: () => const OffersHubScreen(),
    ),
    GetPage(
      name: AppRoutes.menu,
      page: () => const MenuScreen(),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: AppRoutes.requestDetails,
      page: () => const RequestDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.requestHistory,
      page: () => const RequestHistoryScreen(),
    ),
    GetPage(
      name: AppRoutes.myStore,
      page: () => const MyStoreScreen(),
    ),
    GetPage(
      name: AppRoutes.manageOffers,
      page: () => const ManageOffersScreen(),
    ),
    GetPage(
      name: AppRoutes.offerDetails,
      page: () => const OfferDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
    ),
    GetPage(
      name: AppRoutes.trackingDetail,
      page: () => const TrackingDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.choosePlan,
      page: () => const ChoosePlanScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ChoosePlanController>(() => ChoosePlanController());
      }),
    ),
    GetPage(
      name: AppRoutes.terms,
      page: () => const TermsConditionsScreen(),
    ),
    GetPage(
      name: AppRoutes.privacy,
      page: () => const PrivacyPolicyScreen(),
    ),
    GetPage(
      name: AppRoutes.support,
      page: () => const SupportScreen(),
    ),
    GetPage(
      name: AppRoutes.marketplace,
      page: () => const MarketplaceScreen(),
    ),
    GetPage(
      name: AppRoutes.marketplaceDetails,
      page: () => const MarketplaceItemDetailsScreen(),
    ),
    GetPage(name: AppRoutes.workshops, page: () => const WorkshopsDirectoryScreen()),
    GetPage(
      name: AppRoutes.workshopDetails,
      page: () => WorkshopDetailsScreen(workshop: Get.arguments as Map<String, dynamic>),
    ),
    GetPage(name: AppRoutes.scrapyards, page: () => const ScrapyardsDirectoryScreen()),
    GetPage(
      name: AppRoutes.scrapyardDetails,
      page: () => ScrapyardDetailsScreen(yard: Get.arguments as ScrapyardListing),
    ),
    GetPage(
      name: AppRoutes.scrapyardCar,
      page: () => ScrapyardCarDetailsScreen(yard: Get.arguments['yard'], car: Get.arguments['car']),
    ),
    GetPage(name: AppRoutes.workspaceSetup, page: () => const SupplierWorkspaceSetupScreen()),
    GetPage(name: AppRoutes.workshopShare, page: () => const WorkshopShareScreen()),
    GetPage(name: AppRoutes.workshopMessages, page: () => const WorkshopMessagesScreen()),
  ];
}
