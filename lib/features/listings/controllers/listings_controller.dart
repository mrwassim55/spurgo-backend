import 'package:get/get.dart';
import '../services/listings_api_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';

/// Manages listings state and orchestrates UI ↔ API flow.
class ListingsController extends GetxController {
  final ListingsApiService _listingsService = Get.find<ListingsApiService>();

  // ── Reactive state ─────────────────────────────────────────
  final isLoading = false.obs;
  final isCreating = false.obs;
  final isDeleting = false.obs;

  final listings = <dynamic>[].obs;
  final selectedListing = Rxn<Map<String, dynamic>>();

  // ── Pagination ─────────────────────────────────────────────
  final currentPage = 1.obs;
  static const int _pageLimit = 20;

  // ── Lifecycle ──────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    fetchListings();
  }

  // ── Actions ────────────────────────────────────────────────

  Future<void> fetchListings({bool refresh = false}) async {
    if (refresh) currentPage.value = 1;

    isLoading.value = true;
    final result = await _listingsService.getListings(
      page: currentPage.value,
      limit: _pageLimit,
    );
    isLoading.value = false;

    if (result.isSuccess) {
      refresh
          ? listings.assignAll(result.data!)
          : listings.addAll(result.data!);
    } else {
      AppSnackbar.error(result.error!);
    }
  }

  Future<void> loadMore() async {
    currentPage.value++;
    await fetchListings();
  }

  Future<void> fetchListingById(String id) async {
    isLoading.value = true;
    final result = await _listingsService.getListingById(id);
    isLoading.value = false;

    if (result.isSuccess) {
      selectedListing.value = result.data;
    } else {
      AppSnackbar.error(result.error!);
    }
  }

  Future<void> createListing(Map<String, dynamic> payload) async {
    isCreating.value = true;
    final result = await _listingsService.createListing(payload);
    isCreating.value = false;

    if (result.isSuccess) {
      AppSnackbar.success('Listing created successfully!');
      listings.insert(0, result.data);
      Get.back();
    } else {
      AppSnackbar.error(result.error!);
    }
  }

  Future<void> deleteListing(String id) async {
    isDeleting.value = true;
    final result = await _listingsService.deleteListing(id);
    isDeleting.value = false;

    if (result.isSuccess) {
      listings.removeWhere((l) => l['id'] == id);
      AppSnackbar.success('Listing deleted.');
    } else {
      AppSnackbar.error(result.error!);
    }
  }

  void goToDetail(String id) {
    Get.toNamed(AppRoutes.listingDetail, arguments: id);
  }

  void goToCreate() {
    Get.toNamed(AppRoutes.createListing);
  }
}
