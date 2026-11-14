import 'package:get/get.dart';
import 'package:spurgo/features/auth/controllers/auth_controller.dart';
import 'package:spurgo/features/auth/services/auth_api_service.dart';
import 'package:spurgo/core/network/dio_client.dart';
import 'package:spurgo/features/requests/services/request_api_service.dart';
import 'package:spurgo/features/requests/controllers/requests_controller.dart';
import 'package:spurgo/features/requests/controllers/create_request_controller.dart';
import 'package:spurgo/features/offers/services/offer_api_service.dart';
import 'package:spurgo/features/offers/controllers/offers_controller.dart';
import 'package:spurgo/features/offers/controllers/create_offer_controller.dart';
import 'package:spurgo/core/services/gemini_api_service.dart';
import 'package:spurgo/core/services/libya_location_repository.dart';

import 'package:spurgo/core/services/fcm_service.dart';
import 'package:spurgo/core/services/in_app_popup_service.dart';
import 'package:spurgo/features/marketplace/services/marketplace_api_service.dart';
import 'package:spurgo/features/marketplace/controllers/marketplace_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Core
    final dioClient = Get.put(DioClient(), permanent: true);
    Get.put(InAppPopupService(), permanent: true);
    Get.put(GeminiApiService(), permanent: true);
    Get.putAsync<LibyaLocationRepository>(() => LibyaLocationRepository().init(), permanent: true);
    Get.putAsync<FcmService>(() => FcmService().init(), permanent: true);

    // 2. Auth Dependencies
    Get.put(AuthApiService(), permanent: true);
    Get.put(AuthController(), permanent: true);

    // 3. Requests & Offers
    Get.put(RequestApiService(dioClient), permanent: true);
    Get.put(RequestsController(), permanent: true);
    Get.put(OfferApiService(), permanent: true);
    Get.put(OffersController(), permanent: true);

    // 4. Lazy Step Controllers (fenix: true allows recreation on-demand across route changes)
    Get.lazyPut<CreateRequestController>(() => CreateRequestController(), fenix: true);
    Get.lazyPut<CreateOfferController>(() => CreateOfferController(), fenix: true);

    // 5. Marketplace
    Get.put(MarketplaceApiService(dioClient), permanent: true);
    Get.lazyPut<MarketplaceController>(() => MarketplaceController(), fenix: true);
  }
}
