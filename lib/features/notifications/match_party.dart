import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/libya_location_repository.dart';
import '../auth/controllers/auth_controller.dart';
import '../auth/models/user_model.dart';
import '../offers/models/offer_model.dart';
import '../requests/models/accessory_request_model.dart';
import 'models/notification_model.dart';

/// The other side of a match and how to reach them.
/// A store is always shown with its own name, phone, WhatsApp and location, never the customer's request data.
class MatchParty {
  final UserModel user;
  final bool isStore;
  final String phone;
  final String whatsapp;
  final String location;
  final String city; // city name only, for compact cards

  const MatchParty._(this.user, this.isStore, this.phone, this.whatsapp, this.location, this.city);

  factory MatchParty.of(UserModel other, {AccessoryRequest? request, Offer? offer, String? contactPhone}) {
    String pick(List<String?> values) =>
        values.map((v) => v?.trim() ?? '').firstWhere((v) => v.isNotEmpty, orElse: () => '');

    final isStore = other.role == 'supplier';
    final phone = pick([contactPhone, isStore ? offer?.phoneNumber : request?.phoneNumber, other.phoneNumber]);
    // Store: its profile location, else where its offer was posted from. Customer: the request's delivery place.
    final region = isStore ? pick([other.region, offer?.region]) : pick([request?.region, other.region]);
    final city = isStore ? pick([other.city, offer?.city]) : pick([request?.city, other.city]);
    final address = isStore ? pick([other.address]) : pick([request?.address, other.address]);

    final repo = Get.isRegistered<LibyaLocationRepository>() ? Get.find<LibyaLocationRepository>() : null;
    final cityName = repo?.getCityName(region, city) ?? city;
    final location = <String>{
      address,
      cityName,
      repo?.getRegionName(region) ?? region,
    }.where((s) => s.isNotEmpty).join('، ');

    return MatchParty._(other, isStore, phone, pick([other.whatsapp, phone]), location, cityName);
  }

  /// Whoever is not the signed-in user: match lists contain requests the user sent as well as received.
  factory MatchParty.ofNotification(NotificationModel n, {AccessoryRequest? request, Offer? offer}) {
    final me = Get.isRegistered<AuthController>() ? Get.find<AuthController>().currentUser.value?.id : null;
    return MatchParty.of(n.sender.id == me ? n.receiver : n.sender, request: request, offer: offer);
  }

  String get title {
    final company = user.companyName?.trim() ?? '';
    if (isStore && company.isNotEmpty) return company;
    return user.fullName.trim().isNotEmpty ? user.fullName : 'مستخدم سبورجو';
  }

  String get subtitle {
    final company = user.companyName?.trim() ?? '';
    if (!isStore) return 'customer_role'.tr;
    return company.isNotEmpty && user.fullName.trim().isNotEmpty ? user.fullName : 'certified_supplier'.tr;
  }

  String get header => isStore ? 'match_store_header'.tr : 'match_customer_header'.tr;
  String get locationLabel => isStore ? 'store_location_label'.tr : 'delivery_address_label'.tr;

  Future<void> openMap() => launchUrl(
        Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': '$location، ليبيا'}),
        mode: LaunchMode.externalApplication,
      );
}
