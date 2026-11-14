import 'package:dio/dio.dart';
import '../services/offer_api_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/network/api_result.dart';
import '../../../core/utils/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/offers_controller.dart';
import '../widgets/offer_card.dart';
import '../models/offer_model.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';

import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class ManageOffersScreen extends StatefulWidget {
  const ManageOffersScreen({super.key});

  @override
  State<ManageOffersScreen> createState() => _ManageOffersScreenState();
}

class _ManageOffersScreenState extends State<ManageOffersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final controller = Get.put(OffersController());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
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
            'إدارة العروض',
            style: GoogleFonts.cairo(
              color: const Color(0xFFFF7A00),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          bottom: TabBar(
            controller: _tabController,
            labelColor: const Color(0xFFFF7A00),
            unselectedLabelColor: const Color(0xFF94A3B8),
            indicatorColor: const Color(0xFFFF7A00),
            indicatorWeight: 3,
            labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: const [
              Tab(text: 'التتبع النشط'),
              Tab(text: 'سجل العروض'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOfferList(isHistory: false),
            _buildOfferList(isHistory: true),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferList({required bool isHistory}) {
    return Obx(() {
      if (controller.isLoading.value && controller.allOffers.isEmpty) {
        return const LoadingWidget();
      }

      final offers = isHistory ? controller.historyOffers : controller.activeOffers;

      if (offers.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isHistory ? Icons.history_rounded : Icons.track_changes_rounded,
                size: 56,
                color: const Color(0xFFCBD5E1),
              ),
              const SizedBox(height: 12),
              Text(
                isHistory ? 'لا توجد عروض سابقة' : 'لا توجد عروض نشطة',
                style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.fetchMyOffers(),
        color: const Color(0xFFFF7A00),
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 24),
          itemCount: offers.length,
          itemBuilder: (context, index) {
            final offer = offers[index];
            return OfferCard(
              offer: offer,
              onTap: () => Get.toNamed(AppRoutes.offerDetails, arguments: offer),
              onDelete: () => _confirmDelete(offer),
              footer: _ratingFooter(offer),
            );
          },
        ),
      );
    });
  }

  // Sale confirmed → the store can ask the customer for a rating (+points, client doc §8.1).
  Widget? _ratingFooter(Offer offer) {
    if (offer.requestId == null || offer.completedAt == null) return null;
    if (offer.rating != null) {
      return Text('${'customer_rating'.tr}: ${'★' * offer.rating!}',
          style: GoogleFonts.cairo(color: const Color(0xFFF59E0B), fontWeight: FontWeight.bold));
    }
    if (offer.ratingRequestedAt != null) {
      return Text('rating_requested'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12));
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.star_outline_rounded, color: Color(0xFFF59E0B), size: 18),
        label: Text('request_rating'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        onPressed: () async {
          try {
            await Get.find<OfferApiService>().requestRating(offer.id);
            AppSnackbar.success('rating_request_sent'.tr);
            await controller.fetchMyOffers();
            await Get.find<AuthController>().refreshProfile();
          } on DioException catch (e) {
            AppSnackbar.error(dioErrorMessage(e));
          }
        },
      ),
    );
  }

  void _confirmDelete(Offer offer) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red.shade600, size: 22),
            const SizedBox(width: 8),
            Text('delete_offer_dialog_title'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Text(
          'delete_offer_dialog_desc'.tr,
          style: GoogleFonts.cairo(fontSize: 13, height: 1.5, color: const Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              elevation: 0,
            ),
            onPressed: () async {
              Get.back();
              await controller.deleteOffer(offer.id);
            },
            child: Text('delete'.tr, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
