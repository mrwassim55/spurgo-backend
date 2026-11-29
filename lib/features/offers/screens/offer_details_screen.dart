import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../models/offer_model.dart';
import '../controllers/offers_controller.dart';
import '../services/offer_api_service.dart';
import '../../../routes/app_routes.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/network/api_result.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/contact_unlock.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/auth_api_service.dart';
import '../../notifications/widgets/match_contact_dialog.dart';

class OfferDetailsScreen extends StatefulWidget {
  const OfferDetailsScreen({super.key});

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> {
  Offer? _offer;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    final dynamic rawArg = Get.arguments;
    if (rawArg is Offer) {
      _offer = rawArg;
    } else if (rawArg is Map) {
      if (rawArg['offer'] is Offer) {
        _offer = rawArg['offer'] as Offer;
      } else {
        try {
          _offer = Offer.fromJson(Map<String, dynamic>.from(rawArg));
        } catch (_) {}
      }
    }
  }

  Future<void> _handleContactOrUnlock() async {
    if (_offer == null) return;
    if (_offer!.locked || _offer!.supplier == null) {
      setState(() => _isProcessing = true);
      try {
        final unlocked = await ContactUnlock.unlock(_offer!.id);
        if (unlocked != null) {
          setState(() => _offer = unlocked);
          if (Get.isRegistered<OffersController>()) {
            Get.find<OffersController>().fetchOffersForCustomerRequests();
          }
          if (mounted && unlocked.supplier != null) {
            MatchContactDialog.show(
              context: context,
              targetUser: unlocked.supplier!,
              requestId: unlocked.requestId,
              offerId: unlocked.id,
            );
          }
        }
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
    } else {
      MatchContactDialog.show(
        context: context,
        targetUser: _offer!.supplier!,
        requestId: _offer!.requestId,
        offerId: _offer!.id,
      );
    }
  }

  Future<void> _confirmPurchase() async {
    if (_offer == null) return;
    final confirmed = await Get.dialog<bool>(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text('confirm_purchase'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      content: Text('confirm_purchase_desc'.tr, style: GoogleFonts.cairo(fontSize: 13, height: 1.5)),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr)),
        ElevatedButton(
          onPressed: () => Get.back(result: true),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
          child: Text('confirm'.tr, style: const TextStyle(color: Colors.white)),
        ),
      ],
    ));
    if (confirmed != true) return;

    setState(() => _isProcessing = true);
    try {
      final res = await Get.find<OfferApiService>().completeOffer(_offer!.id);
      AppSnackbar.success('purchase_confirmed'.tr);
      if (res.data != null) {
        setState(() => _offer = Offer.fromJson(res.data));
      }
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchOffersForCustomerRequests();
      }
      await Get.find<AuthController>().refreshProfile();
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _rateExperience() async {
    if (_offer == null) return;
    var stars = 5;
    final commentCtrl = TextEditingController();
    final result = await Get.dialog<(int, String)>(StatefulBuilder(
      builder: (context, setDlgState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text('rate_experience'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    onPressed: () => setDlgState(() => stars = i),
                    icon: Icon(
                      i <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                      color: const Color(0xFFF59E0B),
                      size: 32,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: commentCtrl,
              maxLines: 2,
              style: GoogleFonts.cairo(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'rating_comment_hint'.tr,
                hintStyle: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF94A3B8)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () => Get.back(result: (stars, commentCtrl.text.trim())),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF7A00)),
            child: Text('send'.tr, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ));

    if (result == null) return;
    setState(() => _isProcessing = true);
    try {
      final res = await Get.find<OfferApiService>().rateOffer(_offer!.id, result.$1, comment: result.$2);
      AppSnackbar.success('rating_thanks'.tr);
      if (res.data != null) {
        setState(() => _offer = Offer.fromJson(res.data));
      }
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchOffersForCustomerRequests();
      }
      await Get.find<AuthController>().refreshProfile();
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _storeRequestRating() async {
    if (_offer == null) return;
    setState(() => _isProcessing = true);
    try {
      final res = await Get.find<OfferApiService>().requestRating(_offer!.id);
      AppSnackbar.success('rating_request_sent'.tr);
      if (res.data != null) {
        setState(() => _offer = Offer.fromJson(res.data));
      }
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchMyOffers();
      }
      await Get.find<AuthController>().refreshProfile();
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_offer == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: InkWell(
                onTap: () => Get.back(),
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFFFEDD5), width: 1),
                  ),
                  child: const Center(
                    child: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFFF7A00), size: 14),
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            'offer_details'.tr,
            style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Text(
            'Offer details not found',
            style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF64748B)),
          ),
        ),
      );
    }

    final Offer offer = _offer!;
    List<Map<String, String>> mismatches = [];
    if (offer.request != null) {
      try {
        final offersCtrl = Get.find<OffersController>();
        mismatches = offersCtrl.getMismatchedDetails(offer.request!, offer);
      } catch (_) {}
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1),
                ),
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(
                      (Get.locale?.languageCode == 'en')
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: const Color(0xFFFF7A00),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            'offer_details'.tr,
            style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () => _showFlagDialog(context, 'offer', offer.id),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Icon(Icons.flag_outlined, color: Color(0xFF64748B), size: 16),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mismatches.isNotEmpty) ...[
                _buildMismatchWarningCard(context, mismatches),
                const SizedBox(height: 14),
              ],
              // Status Header Card
              _buildStatusHeader(offer),
              const SizedBox(height: 20),

              // Pricing & Description Section
              Text(
                'offer_proposal'.tr,
                style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2),
                  child: Column(
                    children: [
                      Container(
                        height: 3,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF7A00),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'offering_price'.tr,
                                      style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${offer.price.toInt() == offer.price ? offer.price.toInt() : offer.price.toStringAsFixed(2)} د.ل',
                                      style: GoogleFonts.cairo(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFFFF7A00),
                                      ),
                                    ),
                                  ],
                                ),
                                if (offer.requestId != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF7A00),
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFFF7A00).withOpacity(0.2),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'request_response'.tr,
                                          style: GoogleFonts.cairo(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(Icons.send_rounded, color: Colors.white, size: 12),
                                      ],
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'stock_item'.tr,
                                      style: GoogleFonts.cairo(
                                        color: const Color(0xFF64748B),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            const SizedBox(height: 14),
                            Text(
                              'item_description'.tr,
                              style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              offer.description,
                              style: GoogleFonts.cairo(fontSize: 14, color: const Color(0xFF0F172A), fontWeight: FontWeight.bold, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Vehicle & Part Details Section
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2),
                  child: Column(
                    children: [
                      Container(
                        height: 3,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF7A00),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFFFEDD5)),
                                  ),
                                  child: const Icon(Icons.directions_car_rounded, color: Color(0xFFFF7A00), size: 18),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'vehicle_part_details'.tr,
                                  style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            const SizedBox(height: 12),
                            _buildDetailRow(_translateLabel('brand'), _translateValue(offer.vehicleBrand)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('model'), _translateValue(offer.vehicleModel)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('year'), _translateValue(offer.vehicleYear)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('engine'), _translateValue(offer.vehicleEngine)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('fuel_type'), _translateValue(offer.fuelType)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('category'), _translateValue(offer.category)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('quantity'), offer.quantity.toString()),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('vehicle_type'), _translateValue(offer.vehicleType)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('country_manufacture'), _translateValue(offer.manufactureCountry)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('brand_origin_headquarters'), _translateValue(offer.brandOriginCountry)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('fulfillment_region'), _translateValue(offer.region)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Logistics Section
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2),
                  child: Column(
                    children: [
                      Container(
                        height: 3,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF7A00),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFFFEDD5)),
                                  ),
                                  child: const Icon(Icons.local_shipping_rounded, color: Color(0xFFFF7A00), size: 18),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'logistics_condition'.tr,
                                  style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            const SizedBox(height: 12),
                            _buildDetailRow(_translateLabel('item_condition'), _translateValue(offer.condition)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(_translateLabel('estimated_delivery'), _translateValue(offer.deliveryTime)),
                            const Divider(height: 16, color: Color(0xFFF1F5F9)),
                            (() {
                              final locRepo = Get.find<LibyaLocationRepository>();
                              final cityName = locRepo.getCityName(offer.region, offer.city);
                              final regionName = locRepo.getRegionName(offer.region);
                              final locString = [
                                cityName.isNotEmpty ? cityName : offer.city,
                                regionName.isNotEmpty ? regionName : offer.region,
                              ].where((s) => s.trim().isNotEmpty && s.trim().toUpperCase() != 'N/A').join('، ');
                              return _buildDetailRow(_translateLabel('shipment_origin'), locString.isNotEmpty ? locString : 'طرابلس');
                            })(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Notes Section
              if (offer.notes != null && offer.notes!.isNotEmpty) ...[
                Text(
                  'supplier_notes'.tr,
                  style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text(
                    offer.notes!,
                    style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF1E40AF), height: 1.5, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Associated Request Section (If present)
              if (offer.request != null) ...[
                Text(
                  'responding_to_request'.tr,
                  style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF7A00).withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: const Icon(Icons.settings_input_component_rounded, color: Color(0xFFFF7A00), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.request!.category.tr,
                              style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15, color: const Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${offer.request!.vehicleBrand} ${offer.request!.vehicleModel} (${offer.request!.vehicleYear})',
                              style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => Get.toNamed(AppRoutes.requestDetails, arguments: offer.request),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    elevation: 0,
                  ),
                  child: Text(
                    'view_associated_request'.tr,
                    style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Store Protection & Contact Section (client doc §3 & §7)
              _buildStoreAndContactSection(offer),

              // Deal Actions: Confirm Purchase & Rating (client doc §8 & §8.1)
              _buildDealActionsSection(offer),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomActionBar(offer),
      ),
    );
  }

  Widget _buildStoreAndContactSection(Offer offer) {
    final auth = Get.find<AuthController>();
    final isSupplier = auth.currentUser.value?.role == 'supplier';
    final isMyOffer = isSupplier && offer.supplier?.id == auth.currentUser.value?.id;

    if (offer.locked) {
      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF7A00).withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3.2),
          child: Column(
            children: [
              Container(
                height: 3,
                width: double.infinity,
                decoration: const BoxDecoration(color: Color(0xFFFF7A00)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFFFEDD5)),
                          ),
                          child: const Icon(Icons.lock_outline_rounded, color: Color(0xFFFF7A00), size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'بيانات المتجر محمية',
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'store_hidden'.tr,
                                style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'unlock_store_desc'.tr,
                      style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF475569), height: 1.5),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: _isProcessing ? null : _handleContactOrUnlock,
                        icon: const Icon(Icons.lock_open_rounded, size: 18, color: Colors.white),
                        label: Text(
                          'unlock_store_title'.tr,
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A00),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Offer is UNLOCKED
    final supplier = offer.supplier;
    final storeName = supplier?.companyName?.isNotEmpty == true
        ? supplier!.companyName!
        : (supplier?.fullName ?? (isMyOffer ? 'متجري' : 'مورد معتمد'));
    final phone = supplier?.phoneNumber ?? offer.phoneNumber ?? '';
    final whatsapp = supplier?.whatsapp?.isNotEmpty == true ? supplier!.whatsapp! : phone;
    final city = supplier?.city ?? offer.city;
    final region = supplier?.region ?? offer.region;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFA7F3D0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF059669).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          children: [
            Container(
              height: 3,
              width: double.infinity,
              decoration: const BoxDecoration(color: Color(0xFF059669)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: const Icon(Icons.storefront_rounded, color: Color(0xFF059669), size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    storeName,
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                      color: const Color(0xFF0F172A),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFA7F3D0)),
                                  ),
                                  child: Text(
                                    'بيانات معتمدة',
                                    style: GoogleFonts.cairo(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF059669),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (city.isNotEmpty || region.isNotEmpty)
                              Text(
                                [city, region].where((s) => s.isNotEmpty).join('، '),
                                style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF64748B)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('phone_number'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12)),
                        Text(phone, style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: const Color(0xFF0F172A), fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => launchUrl(Uri.parse('tel:$phone')),
                            icon: const Icon(Icons.call_rounded, size: 16, color: Colors.white),
                            label: Text('اتصال مباشر', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                        ),
                        if (whatsapp.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => launchUrl(Uri.parse('https://wa.me/${whatsapp.replaceAll(RegExp(r'[^0-9]'), '')}')),
                              icon: const Icon(Icons.chat_bubble_rounded, size: 16, color: Color(0xFF16A34A)),
                              label: Text('واتساب', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF16A34A))),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFA7F3D0)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDealActionsSection(Offer offer) {
    if (offer.requestId == null) return const SizedBox.shrink();

    final auth = Get.find<AuthController>();
    final isSupplier = auth.currentUser.value?.role == 'supplier';
    final isCustomer = !isSupplier;

    // For Customer
    if (isCustomer) {
      if (offer.rating != null) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'your_rating'.tr}: ${'★' * offer.rating!}',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: const Color(0xFFB45309), fontSize: 13),
                    ),
                    Text('تم تسجيل تقييمك للمتجر بنجاح', style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF78350F))),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      if (offer.completedAt != null) {
        // Completed but not yet rated
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.rate_review_rounded, color: Color(0xFFF59E0B), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'rate_experience'.tr,
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF92400E)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _rateExperience,
                  icon: const Icon(Icons.star_rate_rounded, size: 16, color: Colors.white),
                  label: Text(
                    'قيّم تجربتك مع هذا المتجر (+5 نقاط)',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Unlocked, not yet completed sale
      if (!offer.locked) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_rounded, color: Color(0xFF059669), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'تأكيد إتمام المعاملة',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13, color: const Color(0xFF065F46)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'confirm_purchase_desc'.tr,
                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF047857), height: 1.4),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : _confirmPurchase,
                  icon: const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF059669)),
                  label: Text('confirm_purchase'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF059669))),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF059669)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }

    // For Store (Supplier viewing their own offer)
    if (isSupplier && offer.supplier?.id == auth.currentUser.value?.id) {
      if (offer.rating != null) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFF059669), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${'customer_rating'.tr}: ${'★' * offer.rating!}',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: const Color(0xFF065F46), fontSize: 13),
                ),
              ),
            ],
          ),
        );
      }

      if (offer.completedAt != null) {
        if (offer.ratingRequestedAt != null) {
          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.mark_email_read_rounded, color: Color(0xFF64748B), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'rating_requested'.tr,
                    style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF475569), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Column(
            children: [
              Text(
                'تم تأكيد إتمام البيع! يمكنك الآن طلب تقييم رضا العميل لكسب نقاط إضافية.',
                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF1E40AF), height: 1.4),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _storeRequestRating,
                  icon: const Icon(Icons.star_outline_rounded, size: 16, color: Colors.white),
                  label: Text('request_rating'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }

    return const SizedBox.shrink();
  }

  Widget? _buildBottomActionBar(Offer offer) {
    final auth = Get.find<AuthController>();
    final isCustomer = auth.currentUser.value?.role != 'supplier';

    if (isCustomer) {
      if (offer.locked) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _handleContactOrUnlock,
                icon: const Icon(Icons.lock_open_rounded, size: 18, color: Colors.white),
                label: Text(
                  'unlock_store_title'.tr,
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7A00),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
          ),
        );
      } else if (offer.supplier != null && !ContactUnlock.isMatched(offer)) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _handleContactOrUnlock,
                icon: const Icon(Icons.handshake_rounded, size: 18, color: Colors.white),
                label: Text(
                  'تواصل مع المتجر',
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
          ),
        );
      }
    }
    return null;
  }

  Widget _buildStatusHeader(Offer offer) {
    Color color;
    Color bg;
    switch (offer.status.toLowerCase()) {
      case 'accepted':
        color = const Color(0xFF16A34A);
        bg = const Color(0xFFF0FDF4);
        break;
      case 'rejected':
      case 'declined':
        color = const Color(0xFFDC2626);
        bg = const Color(0xFFFEF2F2);
        break;
      default:
        color = const Color(0xFFFF7A00);
        bg = const Color(0xFFFFF7ED);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          children: [
            Container(
              height: 3,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3.2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${'offer_id_prefix'.tr} ${offer.id.length > 8 ? offer.id.substring(0, 8).toUpperCase() : offer.id.toUpperCase()}',
                          style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'submitted_on'.trParams({'date': DateFormat('MMM dd, yyyy • hh:mm a').format(offer.createdAt)}),
                          style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          offer.status.tr.toUpperCase(),
                          style: GoogleFonts.cairo(color: color, fontSize: 10.5, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _translateLabel(String rawKey) {
    if (rawKey.isEmpty) return rawKey;
    final trStr = rawKey.tr;
    if (trStr.isNotEmpty && trStr != rawKey) return trStr;
    switch (rawKey.toLowerCase()) {
      case 'brand': return 'العلامة التجارية';
      case 'model': return 'الطراز';
      case 'year': return 'سنة الصنع';
      case 'engine': return 'المحرك';
      case 'fuel_type': return 'نوع الوقود';
      case 'category': return 'فئة القطعة';
      case 'quantity': return 'الكمية';
      case 'vehicle_type': return 'نوع المركبة';
      case 'country_manufacture': return 'بلد التصنيع';
      case 'brand_origin_headquarters': return 'بلد منشأ العلامة التجارية (المقر الرئيسي)';
      case 'fulfillment_region': return 'منطقة تلبية الطلب';
      case 'item_condition': return 'حالة القطعة';
      case 'estimated_delivery': return 'التوصيل المتوقع';
      case 'shipment_origin': return 'منشأ الشحنة';
      default: return rawKey.replaceAll('_', ' ');
    }
  }

  String _translateValue(String? rawVal) {
    if (rawVal == null || rawVal.trim().isEmpty || rawVal.trim().toUpperCase() == 'N/A') {
      return 'غير محدد';
    }
    final trStr = rawVal.tr;
    if (trStr.isNotEmpty && trStr != rawVal) return trStr;
    switch (rawVal.toLowerCase()) {
      case 'petrol': case 'gasoline': return 'بنزين';
      case 'diesel': return 'ديزل';
      case 'hybrid': return 'هايبرد';
      case 'electric': return 'كهربائي';
      case 'car': return 'سيارة';
      case 'truck': return 'شاحنة';
      case 'suv': return 'دفع رباعي';
      case 'new': return 'جديد';
      case 'used': return 'مستعمل';
      default: return rawVal;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 12.5),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: const Color(0xFF0F172A), fontSize: 12.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFlagDialog(BuildContext context, String type, String id) {
    final descriptionController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          clipBehavior: Clip.antiAlias,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          backgroundColor: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Red Accent Line
              Container(
                height: 3,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFFEE2E2)),
                          ),
                          child: const Icon(Icons.outlined_flag_rounded, color: Color(0xFFEF4444), size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'report_submission'.tr.isNotEmpty && 'report_submission'.tr != 'report_submission'
                                ? 'report_submission'.tr
                                : 'الإبلاغ عن الطلب',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'report_desc'.tr.isNotEmpty && 'report_desc'.tr != 'report_desc'
                          ? 'report_desc'.tr
                          : 'ساعدنا في الحفاظ على أمان سبورجو. يرجى إخبارنا بلماذا تجد هذا الطلب مشبوهاً (اختياري):',
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        height: 1.5,
                        color: const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // TextField Input
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A)),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        hintText: 'report_hint'.tr.isNotEmpty && 'report_hint'.tr != 'report_hint'
                            ? 'report_hint'.tr
                            : 'مثال: سعر غير صالح، سبام، معلومات مزيفة...',
                        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                        contentPadding: const EdgeInsets.all(12),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Actions Row
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Center(
                                child: Text(
                                  'cancel'.tr,
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFF64748B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final desc = descriptionController.text.trim();
                              Navigator.pop(context);

                              final apiService = Get.find<AuthApiService>();
                              final result = await apiService.submitReport(
                                targetType: type,
                                targetId: id,
                                description: desc.isNotEmpty ? desc : null,
                              );

                              if (result.isSuccess) {
                                Get.snackbar(
                                  'report_submitted_title'.tr,
                                  'report_submitted_desc'.tr,
                                  backgroundColor: const Color(0xFFFF7A00),
                                  colorText: Colors.white,
                                );
                              } else {
                                Get.snackbar(
                                  'error'.tr,
                                  result.error ?? 'failed_submit_report'.tr,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              }
                            },
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFEF4444).withOpacity(0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'submit'.tr,
                                    style: GoogleFonts.cairo(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.send_rounded, color: Colors.white, size: 13),
                                ],
                              ),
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
        );
      },
    );
  }

  Widget _buildMismatchWarningCard(BuildContext context, List<Map<String, String>> mismatches) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF7A00).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          children: [
            Container(
              height: 3,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFFF7A00),
                borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF7A00), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'unmatching_details_title'.tr,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: const Color(0xFFFF7A00),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'unmatching_details_desc'.tr,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      color: const Color(0xFFC2410C),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...mismatches.map((m) {
                    final fieldLabel = 'mismatch_field_${m['field']}'.tr;
                    final offerVal = m['offerValue'] ?? '';
                    final reqVal = m['requestValue'] ?? '';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF7A00),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '$fieldLabel: ',
                                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF0F172A)),
                                  ),
                                  TextSpan(
                                    text: offerVal,
                                    style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 12, color: const Color(0xFFFF7A00)),
                                  ),
                                  if (reqVal.isNotEmpty)
                                    TextSpan(
                                      text: ' (${'requested'.tr}: $reqVal)',
                                      style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B), fontStyle: FontStyle.italic),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
