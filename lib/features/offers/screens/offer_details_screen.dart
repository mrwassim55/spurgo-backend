import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/api_result.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/contact_unlock.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/auth_api_service.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../notifications/widgets/match_contact_dialog.dart';
import '../../requests/controllers/requests_controller.dart';
import '../controllers/offers_controller.dart';
import '../models/offer_model.dart';
import '../services/offer_api_service.dart';

class OfferDetailsScreen extends StatefulWidget {
  const OfferDetailsScreen({super.key});

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> {
  // Design tokens cohesive with Spurgo brand
  static const Color _brandOrange = Color(0xFFFF7A00);
  static const Color _brandOrangeDark = Color(0xFFEA580C);
  static const Color _brandOrangeSoft = Color(0xFFFFF7ED);
  static const Color _brandOrangeBorder = Color(0xFFFFEDD5);
  static const Color _canvasBg = Color(0xFFF8FAFC);
  static const Color _surfaceBorder = Color(0xFFE2E8F0);
  static const Color _inkPrimary = Color(0xFF0F172A);
  static const Color _inkSecondary = Color(0xFF475569);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _inkLight = Color(0xFF94A3B8);
  static const Color _emerald = Color(0xFF059669);
  static const Color _emeraldDark = Color(0xFF065F46);
  static const Color _emeraldSoft = Color(0xFFECFDF5);
  static const Color _emeraldBorder = Color(0xFFA7F3D0);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _amberDark = Color(0xFF92400E);
  static const Color _amberSoft = Color(0xFFFFFBEB);
  static const Color _amberBorder = Color(0xFFFDE68A);
  static const Color _danger = Color(0xFFDC2626);
  static const Color _dangerSoft = Color(0xFFFEF2F2);
  static const Color _dangerBorder = Color(0xFFFECACA);

  // Spurgo crisp border radius tokens (matching Home & app-wide design system)
  static const double _radiusCard = 6;
  static const double _radiusInner = 5;
  static const double _radiusBadge = 3;
  static const double _radiusDialog = 8;

  Offer? _offer;
  bool _isProcessing = false;

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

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

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val.isNotEmpty && val != key) return val;
    } catch (_) {}
    return _isAr ? fallbackAr : fallbackEn;
  }

  bool _isMostlyLtr(String text) {
    final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final hasLatinOrDigits = RegExp(r'[A-Za-z0-9]').hasMatch(text);
    return !hasArabic && hasLatinOrDigits;
  }

  String _formatPrice(double price) {
    final formatted = price.toInt() == price
        ? NumberFormat('#,##0').format(price.toInt())
        : NumberFormat('#,##0.00').format(price);
    return formatted;
  }

  String _formatLocation(String? regionRaw, String? cityRaw) {
    String cityName = (cityRaw ?? '').trim();
    String regionName = (regionRaw ?? '').trim();

    if (Get.isRegistered<LibyaLocationRepository>()) {
      final locRepo = Get.find<LibyaLocationRepository>();
      if (regionName.isNotEmpty) {
        final resolvedRegion = locRepo.getRegionName(regionName);
        if (resolvedRegion.isNotEmpty) regionName = resolvedRegion;
      }
      if (cityName.isNotEmpty) {
        final resolvedCity = locRepo.getCityName(regionRaw, cityName);
        if (resolvedCity.isNotEmpty) cityName = resolvedCity;
      }
    }

    bool isValid(String s) => s.isNotEmpty && s.toUpperCase() != 'N/A';
    final parts = <String>[];
    if (isValid(cityName)) parts.add(cityName);
    if (isValid(regionName) &&
        regionName.toLowerCase() != cityName.toLowerCase()) {
      parts.add(regionName);
    }
    return parts.join(_isAr ? '، ' : ', ');
  }

  String _shortOfferId(String id) {
    final clean = id.trim();
    if (clean.isEmpty) return '';
    return clean.length > 8
        ? clean.substring(0, 8).toUpperCase()
        : clean.toUpperCase();
  }

  Future<void> _copyToClipboard(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    AppSnackbar.success(
      _isAr ? 'تم نسخ $label بنجاح' : '$label copied to clipboard',
    );
  }

  Future<void> _launchExternalUri(Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        AppSnackbar.error(
          _isAr ? 'تعذر فتح التطبيق المطلوب' : 'Unable to open the requested app',
        );
      }
    } catch (_) {
      AppSnackbar.error(
        _isAr ? 'تعذر فتح التطبيق المطلوب' : 'Unable to open the requested app',
      );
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
    final confirmed = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radiusDialog)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _emeraldSoft,
                  borderRadius: BorderRadius.circular(_radiusCard),
                  border: Border.all(color: _emeraldBorder, width: 1.2),
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: _emerald,
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _tr('confirm_purchase', 'I bought from this store', 'اشتريت من هذا المتجر'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: _inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _tr(
                  'confirm_purchase_desc',
                  'Confirm that you completed the purchase with this store through Spurgo.',
                  'أكد أنك أتممت الشراء من هذا المتجر عبر سبورجو.',
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: _inkSecondary,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        side: const BorderSide(color: _surfaceBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(_radiusCard),
                        ),
                      ),
                      child: Text(
                        _tr('cancel', 'Cancel', 'إلغاء'),
                        style: GoogleFonts.cairo(
                          color: _inkMuted,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        backgroundColor: _emerald,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(_radiusCard),
                        ),
                      ),
                      child: Text(
                        _tr('confirm', 'Confirm', 'تأكيد'),
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true) return;

    setState(() => _isProcessing = true);
    try {
      final res = await Get.find<OfferApiService>().completeOffer(_offer!.id);
      AppSnackbar.success(_tr('purchase_confirmed', 'Purchase confirmed', 'تم تأكيد الشراء بنجاح'));
      if (res.data != null) {
        setState(() => _offer = Offer.fromJson(res.data));
      }
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchOffersForCustomerRequests();
      }
      if (Get.isRegistered<RequestsController>()) {
        Get.find<RequestsController>().fetchMyRequests();
      }
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().fetchMyMatches();
      }
      if (Get.isRegistered<AuthController>()) {
        await Get.find<AuthController>().refreshProfile();
      }
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  String _ratingLabel(int stars) {
    if (_isAr) {
      switch (stars) {
        case 1:
          return 'سيئة جداً';
        case 2:
          return 'تحتاج تحسين';
        case 3:
          return 'جيدة';
        case 4:
          return 'جيدة جداً';
        default:
          return 'ممتازة!';
      }
    } else {
      switch (stars) {
        case 1:
          return 'Very poor';
        case 2:
          return 'Needs improvement';
        case 3:
          return 'Good';
        case 4:
          return 'Very good';
        default:
          return 'Excellent!';
      }
    }
  }

  Future<void> _rateExperience({int initialStars = 5}) async {
    if (_offer == null) return;
    final result = await showDialog<(int, String)>(
      context: context,
      builder: (dlgCtx) => _RatingDialog(
        initialStars: initialStars.clamp(1, 5),
        isAr: _isAr,
        title: _tr('rate_experience', 'Rate your experience', 'قيّم تجربتك'),
        hint: _tr(
          'rating_comment_hint',
          'Share a short note about your experience (optional)...',
          'شاركنا رأيك في التعامل مع المتجر (اختياري)...',
        ),
        cancelText: _tr('cancel', 'Cancel', 'إلغاء'),
        sendText: _tr('send', 'Send', 'إرسال'),
        ratingLabelBuilder: _ratingLabel,
      ),
    );

    if (result == null || !mounted) return;
    setState(() => _isProcessing = true);
    try {
      final res = await Get.find<OfferApiService>().rateOffer(
        _offer!.id,
        result.$1,
        comment: result.$2,
      );
      if (mounted && res.data is Map) {
        try {
          setState(() {
            _offer = Offer.fromJson(Map<String, dynamic>.from(res.data as Map));
          });
        } catch (_) {}
      }
      AppSnackbar.success(
        _tr('rating_thanks', 'Thank you for rating!', 'شكراً لتقييمك!'),
      );
      try {
        if (Get.isRegistered<OffersController>()) {
          Get.find<OffersController>().fetchOffersForCustomerRequests();
        }
        if (Get.isRegistered<AuthController>()) {
          await Get.find<AuthController>().refreshProfile();
        }
      } catch (_) {}
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    } catch (_) {
      AppSnackbar.error(
        _isAr ? 'تعذر إرسال التقييم، يرجى المحاولة مرة أخرى' : 'Failed to submit rating, please try again',
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _storeRequestRating() async {
    if (_offer == null) return;
    setState(() => _isProcessing = true);
    try {
      final res = await Get.find<OfferApiService>().requestRating(_offer!.id);
      AppSnackbar.success(_tr('rating_request_sent', 'Rating request sent', 'تم إرسال طلب التقييم'));
      if (res.data != null) {
        setState(() => _offer = Offer.fromJson(res.data));
      }
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchMyOffers();
      }
      if (Get.isRegistered<AuthController>()) {
        await Get.find<AuthController>().refreshProfile();
      }
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _openImageViewer(String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.92),
      builder: (ctx) => Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: SafeNetworkImage(
                url: imageUrl,
                fit: BoxFit.contain,
                backgroundColor: Colors.transparent,
                fallbackIcon: Icons.image_outlined,
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(ctx).padding.top + 12,
            right: 16,
            child: Material(
              color: Colors.white.withOpacity(0.16),
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_offer == null) {
      return Scaffold(
        backgroundColor: _canvasBg,
        appBar: _buildAppBar(context, null),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _brandOrangeSoft,
                    borderRadius: BorderRadius.circular(_radiusCard),
                    border: Border.all(color: _brandOrangeBorder, width: 1.2),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: _brandOrange,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _isAr ? 'تعذر العثور على تفاصيل العرض' : 'Offer details not found',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _inkPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _surfaceBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radiusCard),
                    ),
                  ),
                  child: Text(
                    _tr('back', 'Go Back', 'العودة'),
                    style: GoogleFonts.cairo(
                      color: _inkPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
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

    final bottomBar = _buildBottomActionBar(offer);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _canvasBg,
        appBar: _buildAppBar(context, offer),
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              bottomBar != null
                  ? 20
                  : MediaQuery.of(context).padding.bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Mismatch Alert (top priority if present)
                if (mismatches.isNotEmpty) ...[
                  _buildMismatchWarningCard(mismatches),
                  const SizedBox(height: 12),
                ],

                // 2. Hero Offer Summary (Status, Price, Photo, Highlights, Description)
                _buildOfferHeroCard(offer),
                const SizedBox(height: 12),

                // 3. Store & Direct Contact (High-value action card)
                _buildStoreAndContactSection(offer),

                // 4. Deal Actions: Confirm Purchase / Rate Experience
                _buildDealActionsSection(offer),

                // 5. Supplier Notes (if present)
                if (offer.notes != null && offer.notes!.trim().isNotEmpty) ...[
                  _buildNotesCard(offer.notes!.trim()),
                  const SizedBox(height: 12),
                ],

                // 6. Linked Request (Unified interactive card)
                if (offer.request != null) ...[
                  _buildAssociatedRequestCard(offer),
                  const SizedBox(height: 12),
                ],

                // 7. Specifications & Logistics Grid
                _buildSpecificationsCard(offer),
              ],
            ),
          ),
        ),
        bottomNavigationBar: bottomBar,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, Offer? offer) {
    final shortId = offer != null ? _shortOfferId(offer.id) : '';
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: true,
      toolbarHeight: 54,
      leadingWidth: 64,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1.2),
        child: Divider(height: 1.2, thickness: 1.2, color: _surfaceBorder),
      ),
      leading: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_radiusCard),
              side: const BorderSide(color: _surfaceBorder, width: 1.2),
            ),
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(_radiusCard),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    _isAr
                        ? Icons.chevron_right_rounded
                        : Icons.chevron_left_rounded,
                    color: _inkPrimary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _tr('offer_details', 'Offer Details', 'تفاصيل العرض'),
            style: GoogleFonts.cairo(
              color: _inkPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 16.5,
              height: 1.2,
            ),
          ),
          if (shortId.isNotEmpty)
            Text(
              '#$shortId',
              textDirection: TextDirection.ltr,
              style: GoogleFonts.cairo(
                color: _inkLight,
                fontWeight: FontWeight.w700,
                fontSize: 10.5,
                height: 1.15,
              ),
            ),
        ],
      ),
      actions: [
        if (offer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_radiusCard),
                  side: const BorderSide(color: _surfaceBorder, width: 1.2),
                ),
                child: InkWell(
                  onTap: () => _showFlagDialog(context, 'offer', offer.id),
                  borderRadius: BorderRadius.circular(_radiusCard),
                  child: Tooltip(
                    message: _tr('report_submission', 'Report offer', 'الإبلاغ عن العرض'),
                    child: const SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.flag_outlined,
                        color: _inkMuted,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOfferHeroCard(Offer offer) {
    Color statusColor;
    Color statusBg;
    Color statusBorder;
    IconData statusIcon;
    switch (offer.status.toLowerCase()) {
      case 'accepted':
        statusColor = _emerald;
        statusBg = _emeraldSoft;
        statusBorder = _emeraldBorder;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'rejected':
      case 'declined':
        statusColor = _danger;
        statusBg = _dangerSoft;
        statusBorder = _dangerBorder;
        statusIcon = Icons.cancel_rounded;
        break;
      default:
        statusColor = _brandOrange;
        statusBg = _brandOrangeSoft;
        statusBorder = _brandOrangeBorder;
        statusIcon = Icons.schedule_rounded;
    }

    final dateStr = DateFormat('MMM dd, yyyy • hh:mm a').format(offer.createdAt);
    final hasImage = (offer.imageUrl ?? '').trim().isNotEmpty;
    final hasDeliveryTime = offer.deliveryTime.trim().isNotEmpty &&
        offer.deliveryTime.trim().toUpperCase() != 'N/A';

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusCard),
        side: const BorderSide(color: _surfaceBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: statusColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // Status + Type Row
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(_radiusBadge),
                    border: Border.all(color: statusBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 5),
                      Text(
                        offer.status.tr,
                        style: GoogleFonts.cairo(
                          color: statusColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: offer.requestId != null
                        ? _brandOrangeSoft
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(_radiusBadge),
                    border: Border.all(
                      color: offer.requestId != null
                          ? _brandOrangeBorder
                          : _surfaceBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        offer.requestId != null
                            ? Icons.reply_rounded
                            : Icons.inventory_2_outlined,
                        size: 13,
                        color: offer.requestId != null
                            ? _brandOrangeDark
                            : _inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        offer.requestId != null
                            ? _tr('request_response', 'Request Response', 'استجابة للطلب')
                            : _tr('stock_item', 'Stock Item', 'عنصر بالمخزن'),
                        style: GoogleFonts.cairo(
                          color: offer.requestId != null
                              ? _brandOrangeDark
                              : _inkSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 13, color: _inkLight),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'submitted_on'.trParams({'date': dateStr}),
                    style: GoogleFonts.cairo(
                      fontSize: 11.5,
                      color: _inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Highlighted Price Band
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [Color(0xFFFFFBF7), Color(0xFFFFF3E6)],
                ),
                borderRadius: BorderRadius.circular(_radiusCard),
                border: Border.all(color: _brandOrangeBorder, width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _tr('offering_price', 'Offering Price', 'السعر المعروض'),
                          style: GoogleFonts.cairo(
                            color: _inkMuted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              _formatPrice(offer.price),
                              style: GoogleFonts.cairo(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: _brandOrange,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _isAr ? 'د.ل' : 'LYD',
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _brandOrangeDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildMiniPill(
                        label: _translateValue(offer.condition),
                        icon: Icons.auto_awesome_rounded,
                        bg: Colors.white,
                        border: _brandOrangeBorder,
                        fg: _inkPrimary,
                      ),
                      const SizedBox(height: 6),
                      _buildMiniPill(
                        label: '${_translateLabel('quantity')}: ${offer.quantity}',
                        icon: Icons.layers_outlined,
                        bg: Colors.white,
                        border: _brandOrangeBorder,
                        fg: _inkSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Part Photo (with tap-to-zoom)
            if (hasImage) ...[
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => _openImageViewer(offer.imageUrl!),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(_radiusCard),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: SafeNetworkImage(
                          url: offer.imageUrl,
                          fit: BoxFit.cover,
                          fallbackIcon: Icons.image_outlined,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 10,
                      end: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.62),
                          borderRadius: BorderRadius.circular(_radiusBadge),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.zoom_in_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isAr ? 'تكبير' : 'Zoom',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Quick Logistics Pills
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildCapabilityChip(
                  icon: Icons.local_shipping_outlined,
                  label: _tr('delivery_available', 'Delivery', 'التوصيل'),
                  available: offer.deliveryAvailable,
                ),
                _buildCapabilityChip(
                  icon: Icons.swap_horiz_rounded,
                  label: _tr('exchange_available', 'Exchange', 'الاستبدال'),
                  available: offer.exchangeAvailable,
                ),
                if (hasDeliveryTime)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _canvasBg,
                      borderRadius: BorderRadius.circular(_radiusBadge),
                      border: Border.all(color: _surfaceBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: _inkMuted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _translateValue(offer.deliveryTime),
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _inkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // Item Description
            if (offer.description.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 12),
              Text(
                _tr('item_description', 'Item Description', 'وصف العنصر'),
                style: GoogleFonts.cairo(
                  color: _inkLight,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                offer.description.trim(),
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  color: _inkPrimary,
                  fontWeight: FontWeight.w700,
                  height: 1.55,
                ),
              ),
            ],
          ],
        ),
      ),
        ],
      ),
    );
  }

  Widget _buildMiniPill({
    required String label,
    required IconData icon,
    required Color bg,
    required Color border,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(_radiusBadge),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: _brandOrange),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapabilityChip({
    required IconData icon,
    required String label,
    required bool available,
  }) {
    final fg = available ? _emeraldDark : _inkMuted;
    final iconColor = available ? _emerald : _inkLight;
    final bg = available ? _emeraldSoft : _canvasBg;
    final border = available ? _emeraldBorder : _surfaceBorder;
    final stateText = available
        ? _tr('option_available', 'Available', 'متاح')
        : _tr('option_unavailable', 'Unavailable', 'غير متاح');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(_radiusBadge),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            '$label: $stateText',
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreAndContactSection(Offer offer) {
    final auth = Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null;
    final isSupplier = auth?.currentUser.value?.role == 'supplier';
    final isMyOffer = isSupplier && offer.supplier?.id == auth?.currentUser.value?.id;

    if (offer.locked) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radiusCard),
            side: const BorderSide(color: _surfaceBorder, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 3, color: _brandOrange),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Unified Card Header: 26x26 solid icon + title + compact status pill
                    Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: _brandOrange,
                            borderRadius: BorderRadius.circular(_radiusInner),
                          ),
                          child: const Icon(
                            Icons.lock_outline_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _isAr ? 'بيانات المتجر محمية' : 'Store details protected',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                              color: _inkPrimary,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: _brandOrangeSoft,
                            borderRadius: BorderRadius.circular(_radiusBadge),
                            border: Border.all(color: _brandOrangeBorder),
                          ),
                          child: Text(
                            _tr('store_hidden', 'Store hidden', 'متجر مخفي'),
                            style: GoogleFonts.cairo(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: _brandOrangeDark,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    // Subtle masked placeholder preview showing what unlocks
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _canvasBg,
                        borderRadius: BorderRadius.circular(_radiusInner),
                        border: Border.all(color: _surfaceBorder),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.storefront_rounded,
                                size: 15,
                                color: _inkLight,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 130,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: _surfaceBorder,
                                  borderRadius:
                                      BorderRadius.circular(_radiusBadge),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone_outlined,
                                size: 15,
                                color: _inkLight,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 96,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: _surfaceBorder,
                                  borderRadius:
                                      BorderRadius.circular(_radiusBadge),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: _inkMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _isAr
                                ? 'يتم كشف اسم المتجر ورقم هاتفه مباشرة عند قبول العرض.'
                                : 'Store name and phone number are revealed immediately when you accept the offer.',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              color: _inkSecondary,
                              fontWeight: FontWeight.w600,
                              height: 1.45,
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
      );
    }

    // Offer is UNLOCKED
    final supplier = offer.supplier;
    final storeName = supplier?.companyName?.trim().isNotEmpty == true
        ? supplier!.companyName!.trim()
        : (supplier?.fullName.trim().isNotEmpty == true
            ? supplier!.fullName.trim()
            : (isMyOffer
                ? (_isAr ? 'متجري' : 'My Store')
                : (_isAr ? 'مورد معتمد' : 'Verified Supplier')));
    final logoUrl = (supplier?.companyLogo?.trim().isNotEmpty == true)
        ? supplier!.companyLogo
        : supplier?.avatar;
    final phone = (supplier?.phoneNumber ?? offer.phoneNumber ?? '').trim();
    final whatsapp = (supplier?.whatsapp?.trim().isNotEmpty == true)
        ? supplier!.whatsapp!.trim()
        : phone;
    final locationLabel = _formatLocation(
      supplier?.region ?? offer.region,
      supplier?.city ?? offer.city,
    );
    final storeNameIsLtr = _isMostlyLtr(storeName);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusCard),
          side: const BorderSide(color: _surfaceBorder, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: _emerald),
            // Soft emerald top header strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: _emeraldSoft,
                border: Border(
                  bottom: BorderSide(color: _emeraldBorder, width: 0.8),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _emerald,
                      borderRadius: BorderRadius.circular(_radiusInner),
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isAr ? 'بيانات المتجر المعتمدة' : 'Verified Store Details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: _emeraldDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(_radiusBadge),
                      border: Border.all(color: _emeraldBorder),
                    ),
                    child: Text(
                      _isAr ? 'بيانات معتمدة' : 'Verified',
                      style: GoogleFonts.cairo(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: _emerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Store identity row
                  Row(
                    children: [
                      if (logoUrl != null && logoUrl.trim().isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _emeraldBorder, width: 1.5),
                          ),
                          child: SafeNetworkAvatar(
                            url: logoUrl,
                            radius: 24,
                            fallbackIcon: Icons.storefront_rounded,
                            iconColor: _emerald,
                            iconSize: 22,
                          ),
                        )
                      else
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _emeraldSoft,
                            borderRadius: BorderRadius.circular(_radiusCard),
                            border: Border.all(color: _emeraldBorder),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: _emerald,
                            size: 24,
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                storeName,
                                textDirection:
                                    storeNameIsLtr ? TextDirection.ltr : null,
                                textAlign: storeNameIsLtr
                                    ? (_isAr ? TextAlign.right : TextAlign.left)
                                    : TextAlign.start,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  color: _inkPrimary,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (locationLabel.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: _inkMuted,
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      locationLabel,
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        color: _inkMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    // Phone surface with proper LTR formatting & one-tap copy
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _canvasBg,
                        borderRadius: BorderRadius.circular(_radiusCard),
                        border: Border.all(color: _surfaceBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(_radiusBadge),
                              border: Border.all(color: _surfaceBorder),
                            ),
                            child: const Icon(
                              Icons.phone_in_talk_rounded,
                              size: 16,
                              color: _emerald,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _tr('phone_number_label', 'Phone number', 'رقم الهاتف'),
                                  style: GoogleFonts.cairo(
                                    color: _inkMuted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    phone,
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w800,
                                      color: _inkPrimary,
                                      fontSize: 14.5,
                                      letterSpacing: 0.3,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(_radiusBadge),
                            child: InkWell(
                              onTap: () => _copyToClipboard(
                                phone,
                                _tr('phone_number_label', 'Phone number', 'رقم الهاتف'),
                              ),
                              borderRadius: BorderRadius.circular(_radiusBadge),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(_radiusBadge),
                                  border: Border.all(color: _surfaceBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.copy_rounded,
                                      size: 14,
                                      color: _inkSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _isAr ? 'نسخ' : 'Copy',
                                      style: GoogleFonts.cairo(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: _inkSecondary,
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
                    const SizedBox(height: 12),

                    // Direct Call + WhatsApp Action Row
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _launchExternalUri(Uri.parse('tel:$phone')),
                              icon: const Icon(
                                Icons.call_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: Text(
                                _tr('direct_call', 'Direct Call', 'اتصال مباشر'),
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _emerald,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(_radiusCard),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (whatsapp.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                onPressed: () => _launchExternalUri(
                                  Uri.parse(
                                    'https://wa.me/${whatsapp.replaceAll(RegExp(r'[^0-9]'), '')}',
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.chat_rounded,
                                  size: 18,
                                  color: Color(0xFF15803D),
                                ),
                                label: Text(
                                  _tr('whatsapp_label_short', 'WhatsApp', 'واتساب'),
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: const Color(0xFF15803D),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _emeraldSoft,
                                  foregroundColor: const Color(0xFF15803D),
                                  elevation: 0,
                                  side: const BorderSide(
                                    color: Color(0xFF86EFAC),
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(_radiusCard),
                                  ),
                                ),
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

    final auth = Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null;
    final isSupplier = auth?.currentUser.value?.role == 'supplier';
    final isCustomer = !isSupplier;

    // Customer States
    if (isCustomer) {
      if (offer.rating != null) {
        final ratingVal = offer.rating!.clamp(0, 5);
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _amberSoft,
            borderRadius: BorderRadius.circular(_radiusCard),
            border: Border.all(color: _amberBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(_radiusCard),
                  border: Border.all(color: _amberBorder),
                ),
                child: const Icon(Icons.star_rounded, color: _amber, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _tr('your_rating', 'Your rating', 'تقييمك'),
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w800,
                            color: _amberDark,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            5,
                            (idx) => Icon(
                              idx < ratingVal
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 16,
                              color: idx < ratingVal
                                  ? _amber
                                  : const Color(0xFFD97706).withOpacity(0.35),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _isAr
                          ? 'تم تسجيل تقييمك للمتجر بنجاح'
                          : 'Your rating has been recorded',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: const Color(0xFF78350F),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      if (offer.completedAt != null) {
        // Completed, not yet rated — interactive quick-tap star card!
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
            ),
            borderRadius: BorderRadius.circular(_radiusCard),
            border: Border.all(color: _amberBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: _amber.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(_radiusCard),
                      border: Border.all(color: _amberBorder),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: _amber,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _tr('rate_experience', 'Rate your experience', 'قيّم تجربتك'),
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: _amberDark,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          _isAr
                              ? 'كيف كانت تجربتك مع هذا المتجر؟'
                              : 'How was your experience with this store?',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: const Color(0xFF78350F),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(_radiusBadge),
                      border: Border.all(color: _amberBorder),
                    ),
                    child: Text(
                      _isAr ? '+5 نقاط' : '+5 pts',
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFD97706),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Quick-tap 5-star row
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(_radiusCard),
                  border: Border.all(color: _amberBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (idx) {
                    final star = idx + 1;
                    return InkWell(
                      onTap: _isProcessing
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              _rateExperience(initialStars: star);
                            },
                      borderRadius: BorderRadius.circular(_radiusBadge),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        child: Icon(
                          Icons.star_outline_rounded,
                          size: 30,
                          color: _amber,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : () => _rateExperience(),
                  icon: _isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                  label: Text(
                    _isAr ? 'تقييم المتجر الآن' : 'Rate this store now',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radiusCard),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Unlocked, not yet completed purchase
      if (!offer.locked) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _emeraldSoft,
            borderRadius: BorderRadius.circular(_radiusCard),
            border: Border.all(color: _emeraldBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(_radiusCard),
                      border: Border.all(color: _emeraldBorder),
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      color: _emerald,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _isAr ? 'تأكيد إتمام المعاملة' : 'Confirm deal completion',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: _emeraldDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _tr(
                  'confirm_purchase_desc',
                  'Confirm that you completed the purchase with this store through Spurgo.',
                  'أكد أنك أتممت الشراء من هذا المتجر عبر سبورجو.',
                ),
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  color: const Color(0xFF047857),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _confirmPurchase,
                  icon: _isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _emerald,
                          ),
                        )
                      : const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: _emerald,
                        ),
                  label: Text(
                    _tr('confirm_purchase', 'I bought from this store', 'اشتريت من هذا المتجر'),
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: _emeraldDark,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    side: const BorderSide(color: _emerald, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radiusCard),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }

    // Supplier States
    if (isSupplier && offer.supplier?.id == auth?.currentUser.value?.id) {
      if (offer.rating != null) {
        final ratingVal = offer.rating!.clamp(0, 5);
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _emeraldSoft,
            borderRadius: BorderRadius.circular(_radiusCard),
            border: Border.all(color: _emeraldBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(_radiusCard),
                  border: Border.all(color: _emeraldBorder),
                ),
                child: const Icon(Icons.star_rounded, color: _emerald, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    Text(
                      _tr('customer_rating', 'Customer rating', 'تقييم العميل'),
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        color: _emeraldDark,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        5,
                        (idx) => Icon(
                          idx < ratingVal
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 16,
                          color: idx < ratingVal
                              ? _amber
                              : _emerald.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      if (offer.completedAt != null) {
        if (offer.ratingRequestedAt != null) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_radiusCard),
              border: Border.all(color: _surfaceBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.mark_email_read_rounded,
                  color: _inkMuted,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _tr('rating_requested', 'Rating request sent', 'تم طلب تقييم العميل'),
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      color: _inkSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(_radiusCard),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isAr
                    ? 'تم تأكيد إتمام البيع! يمكنك الآن طلب تقييم رضا العميل لكسب نقاط إضافية.'
                    : 'Sale confirmed! You can now invite the customer to rate your store and earn bonus points.',
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  color: const Color(0xFF1E40AF),
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _storeRequestRating,
                  icon: const Icon(
                    Icons.star_outline_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: Text(
                    _tr('request_rating', 'Request Rating', 'طلب التقييم'),
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_radiusCard),
                    ),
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

  Widget _buildNotesCard(String notes) {
    final notesIsLtr = _isMostlyLtr(notes);
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusCard),
        side: const BorderSide(color: _surfaceBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: const Color(0xFF2563EB)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(_radiusInner),
                      ),
                      child: const Icon(
                        Icons.sticky_note_2_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _tr('supplier_notes', 'Supplier Notes', 'ملاحظات المورد'),
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: _inkPrimary,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _canvasBg,
                    borderRadius: BorderRadius.circular(_radiusInner),
                    border: Border.all(color: _surfaceBorder),
                  ),
                  child: Text(
                    notes,
                    textDirection: notesIsLtr ? TextDirection.ltr : null,
                    textAlign: notesIsLtr
                        ? (_isAr ? TextAlign.right : TextAlign.left)
                        : TextAlign.start,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: _inkSecondary,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssociatedRequestCard(Offer offer) {
    final req = offer.request!;
    final vehicleSummary = [
      '${req.vehicleBrand} ${req.vehicleModel}'.trim(),
      if (req.vehicleYear.trim().isNotEmpty) '(${req.vehicleYear.trim()})',
    ].where((s) => s.isNotEmpty).join(' ');
    final summaryIsLtr = _isMostlyLtr(vehicleSummary);
    final reqShortId = _shortOfferId(req.id);
    final reqRef = reqShortId.length > 5 ? reqShortId.substring(0, 5) : reqShortId;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusCard),
        side: const BorderSide(color: _surfaceBorder, width: 1.2),
      ),
      child: InkWell(
        onTap: () =>
            Get.toNamed(AppRoutes.requestDetails, arguments: offer.request),
        splashColor: _brandOrange.withOpacity(0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: _brandOrange),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Unified Card Header
                  Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: _brandOrange,
                          borderRadius: BorderRadius.circular(_radiusInner),
                        ),
                        child: const Icon(
                          Icons.settings_input_component_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _tr('responding_to_request', 'Responding To Request',
                              'الاستجابة للطلب'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: _inkPrimary,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (reqRef.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(_radiusBadge),
                            border: Border.all(color: _surfaceBorder),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '#SPG-$reqRef',
                              style: GoogleFonts.cairo(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: _inkMuted,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Compact request summary row
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _canvasBg,
                      borderRadius: BorderRadius.circular(_radiusInner),
                      border: Border.all(color: _surfaceBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req.description.trim().isNotEmpty
                              ? '${req.category.tr} · ${req.description.trim()}'
                              : req.category.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: _inkPrimary,
                            height: 1.25,
                          ),
                        ),
                        if (vehicleSummary.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.directions_car_outlined,
                                size: 13,
                                color: _inkMuted,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  vehicleSummary,
                                  textDirection:
                                      summaryIsLtr ? TextDirection.ltr : null,
                                  textAlign: summaryIsLtr
                                      ? (_isAr ? TextAlign.right : TextAlign.left)
                                      : TextAlign.start,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    color: _inkMuted,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Integrated interactive action footer matching Home Screen chevrons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: const BoxDecoration(
                color: _brandOrangeSoft,
                border: Border(
                  top: BorderSide(color: _brandOrangeBorder),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _tr(
                        'view_associated_request',
                        'View Associated Request Specs',
                        'عرض مواصفات الطلب المرتبط',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _brandOrangeDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: _brandOrangeBorder),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        _isAr
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        color: _brandOrangeDark,
                        size: 15,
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

  Widget _buildSpecificationsCard(Offer offer) {
    final shipmentOrigin = _formatLocation(offer.region, offer.city);
    final fulfillmentRegion = _formatLocation(offer.region, null);

    bool hasVal(String? raw) =>
        raw != null && raw.trim().isNotEmpty && raw.trim().toUpperCase() != 'N/A';

    final specs = <_SpecItem>[
      if (hasVal(offer.vehicleBrand))
        _SpecItem(
          Icons.directions_car_outlined,
          _translateLabel('brand'),
          _translateValue(offer.vehicleBrand),
        ),
      if (hasVal(offer.vehicleModel))
        _SpecItem(
          Icons.time_to_leave_outlined,
          _translateLabel('model'),
          _translateValue(offer.vehicleModel),
        ),
      if (hasVal(offer.vehicleYear))
        _SpecItem(
          Icons.calendar_today_outlined,
          _translateLabel('year'),
          _translateValue(offer.vehicleYear),
        ),
      if (hasVal(offer.category))
        _SpecItem(
          Icons.category_outlined,
          _translateLabel('category'),
          _translateValue(offer.category),
        ),
      if (hasVal(offer.vehicleEngine))
        _SpecItem(
          Icons.settings_outlined,
          _translateLabel('engine'),
          _translateValue(offer.vehicleEngine),
        ),
      if (hasVal(offer.fuelType))
        _SpecItem(
          Icons.local_gas_station_outlined,
          _translateLabel('fuel_type'),
          _translateValue(offer.fuelType),
        ),
      if (hasVal(offer.vehicleType))
        _SpecItem(
          Icons.commute_outlined,
          _translateLabel('vehicle_type'),
          _translateValue(offer.vehicleType),
        ),
      if (hasVal(offer.manufactureCountry))
        _SpecItem(
          Icons.precision_manufacturing_outlined,
          _translateLabel('country_manufacture'),
          _translateValue(offer.manufactureCountry),
        ),
      if (hasVal(offer.brandOriginCountry))
        _SpecItem(
          Icons.public_rounded,
          _translateLabel('brand_origin_headquarters'),
          _translateValue(offer.brandOriginCountry),
        ),
      if (shipmentOrigin.isNotEmpty)
        _SpecItem(
          Icons.location_on_outlined,
          _translateLabel('shipment_origin'),
          shipmentOrigin,
        ),
      if (fulfillmentRegion.isNotEmpty &&
          fulfillmentRegion.toLowerCase() != shipmentOrigin.toLowerCase())
        _SpecItem(
          Icons.map_outlined,
          _translateLabel('fulfillment_region'),
          fulfillmentRegion,
        ),
    ];

    if (specs.isEmpty) return const SizedBox.shrink();

    // Pair items into clean 2-column rows
    final rows = <Widget>[];
    for (var i = 0; i < specs.length; i += 2) {
      final first = specs[i];
      final second = (i + 1 < specs.length) ? specs[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildSpecTile(first)),
              const SizedBox(width: 10),
              Expanded(
                child: second != null
                    ? _buildSpecTile(second)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < specs.length) {
        rows.add(const SizedBox(height: 10));
      }
    }

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusCard),
        side: const BorderSide(color: _surfaceBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: const Color(0xFF2563EB)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(_radiusInner),
                      ),
                      child: const Icon(
                        Icons.directions_car_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _tr(
                          'vehicle_part_details',
                          'Vehicle & Part Details',
                          'تفاصيل المركبة والقطعة',
                        ),
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: _inkPrimary,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...rows,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecTile(_SpecItem item) {
    final valIsLtr = _isMostlyLtr(item.value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: _canvasBg,
        borderRadius: BorderRadius.circular(_radiusInner),
        border: Border.all(color: _surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(item.icon, size: 13.5, color: _inkLight),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    color: _inkMuted,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: Text(
              item.value,
              textDirection: valIsLtr ? TextDirection.ltr : null,
              textAlign: valIsLtr
                  ? (_isAr ? TextAlign.right : TextAlign.left)
                  : TextAlign.start,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.w800,
                color: _inkPrimary,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildBottomActionBar(Offer offer) {
    final auth = Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null;
    if (auth == null) return null;

    return Obx(() {
      final isCustomer = auth.currentUser.value?.role != 'supplier';
      if (!isCustomer) return const SizedBox.shrink();

      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().myMatches.length;
      }
      if (Get.isRegistered<RequestsController>()) {
        Get.find<RequestsController>().myRequests.length;
      }

      final bool showUnlock = offer.locked;
      final bool isMatched = ContactUnlock.isMatched(offer);
      final bool isPendingMatch = ContactUnlock.hasPendingMatch(offer);
      final bool showContact =
          !offer.locked && offer.supplier != null && !isMatched;
      if (!showUnlock && !showContact) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 13),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: _surfaceBorder, width: 1.2)),
          boxShadow: [
            BoxShadow(
              color: _inkPrimary.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tr('offering_price', 'Offering Price', 'السعر'),
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: _inkMuted,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    '${_formatPrice(offer.price)} ${_isAr ? 'د.ل' : 'LYD'}',
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: _brandOrange,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: isPendingMatch
                    ? SizedBox(
                        height: 46,
                        child: ContactUnlock.pendingMatchBadge(),
                      )
                    : SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed:
                              _isProcessing ? null : _handleContactOrUnlock,
                          icon: _isProcessing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.handshake_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                          label: Text(
                            showUnlock
                                ? _tr('match', 'Accept Offer', 'قبول العرض')
                                : (_isAr ? 'تواصل مع المتجر' : 'Contact Store'),
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                showUnlock ? _brandOrange : _emerald,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_radiusCard),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    });
  }

  String _formatMismatchValue(String field, String raw, {String region = ''}) {
    final val = raw.trim();
    if (val.isEmpty) return '';

    if (field == 'location') {
      if (Get.isRegistered<LibyaLocationRepository>()) {
        final repo = Get.find<LibyaLocationRepository>();
        final direct = repo.getCityName(region, val).trim();
        if (direct.isNotEmpty && direct.toLowerCase() != val.toLowerCase()) {
          return direct;
        }
        // Fallback: search across all regions in case regionId wasn't provided
        final lower = val.toLowerCase();
        for (final reg in repo.getRegions()) {
          for (final city in reg.cities) {
            if (city.id.toLowerCase() == lower ||
                city.nameEn.toLowerCase() == lower ||
                city.nameAr == val) {
              return _isAr ? city.nameAr : city.nameEn;
            }
          }
        }
      }
      return val;
    }

    if (field == 'manufacture_country') {
      final trDirect = val.tr;
      if (trDirect != val && trDirect.isNotEmpty) return trDirect;
      if (!_isAr) return val;
      final lower = val.toLowerCase();
      if (lower.contains('german')) return 'ألمانيا';
      if (lower.contains('japan')) return 'اليابان';
      if (lower.contains('korea')) return 'كوريا الجنوبية';
      if (lower.contains('usa') || lower.contains('american')) return 'الولايات المتحدة';
      if (lower.contains('italy') || lower.contains('italian')) return 'إيطاليا';
      if (lower.contains('france') || lower.contains('french')) return 'فرنسا';
      if (lower.contains('uk') || lower.contains('british')) return 'بريطانيا';
      if (lower.contains('china') || lower.contains('chinese')) return 'الصين';
      return val;
    }

    if (field == 'fuel_type') {
      final trDirect = val.tr;
      if (trDirect != val && trDirect.isNotEmpty) return trDirect;
      if (!_isAr) return val;
      switch (val.toLowerCase()) {
        case 'petrol':
        case 'gasoline':
          return 'بنزين';
        case 'diesel':
          return 'ديزل';
        case 'hybrid':
        case 'hybrid/ev':
          return 'هجين';
        case 'electric':
        case 'ev':
          return 'كهربائي';
        default:
          return val;
      }
    }

    final trStr = val.tr;
    return (trStr != val && trStr.isNotEmpty) ? trStr : val;
  }

  Widget _buildMismatchWarningCard(List<Map<String, String>> mismatches) {
    return Material(
      color: _brandOrangeSoft,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusCard),
        side: const BorderSide(color: Color(0xFFFDBA74), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: _brandOrange),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _brandOrange,
                        borderRadius: BorderRadius.circular(_radiusInner),
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _tr(
                              'unmatching_details_title',
                              'Specification differences',
                              'تفاصيل غير متطابقة',
                            ),
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                              color: _brandOrangeDark,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            _isAr
                                ? 'يرجى مراجعة الفروقات التالية مع المورد'
                                : 'Please confirm these differences with the store',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF9A3412),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                  ...mismatches.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final m = entry.value;
                    final field = m['field'] ?? '';
                    final fieldLabel = 'mismatch_field_$field'.tr;
                    final offerVal = _formatMismatchValue(
                      field,
                      m['offerValue'] ?? '',
                      region: m['offerRegion'] ?? '',
                    );
                    final reqVal = _formatMismatchValue(
                      field,
                      m['requestValue'] ?? '',
                      region: m['requestRegion'] ?? '',
                    );

                    return Container(
                      margin: EdgeInsets.only(
                        bottom: idx == mismatches.length - 1 ? 0 : 8,
                      ),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _brandOrangeBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: _brandOrange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                fieldLabel,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  color: _inkPrimary,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEDD5),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: const Color(0xFFFDBA74),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _isAr ? 'في العرض' : 'Offered',
                                        style: GoogleFonts.cairo(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF9A3412),
                                          height: 1.15,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        offerVal,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.cairo(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                          color: _brandOrangeDark,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (reqVal.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _isAr ? 'في طلبك' : 'Requested',
                                          style: GoogleFonts.cairo(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: _inkMuted,
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          reqVal,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.cairo(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: _inkPrimary,
                                            height: 1.25,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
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
    );
  }

  String _translateLabel(String rawKey) {
    if (rawKey.isEmpty) return rawKey;
    final trStr = rawKey.tr;
    if (trStr.isNotEmpty && trStr != rawKey) return trStr;
    switch (rawKey.toLowerCase()) {
      case 'brand':
        return _isAr ? 'العلامة التجارية' : 'Brand';
      case 'model':
        return _isAr ? 'الطراز' : 'Model';
      case 'year':
        return _isAr ? 'سنة الصنع' : 'Year';
      case 'engine':
        return _isAr ? 'المحرك' : 'Engine';
      case 'fuel_type':
        return _isAr ? 'نوع الوقود' : 'Fuel Type';
      case 'category':
        return _isAr ? 'فئة القطعة' : 'Category';
      case 'quantity':
        return _isAr ? 'الكمية' : 'Quantity';
      case 'vehicle_type':
        return _isAr ? 'نوع المركبة' : 'Vehicle Type';
      case 'country_manufacture':
        return _isAr ? 'بلد التصنيع' : 'Manufacture Country';
      case 'brand_origin_headquarters':
        return _isAr ? 'بلد المنشأ' : 'Brand Origin';
      case 'fulfillment_region':
        return _isAr ? 'منطقة التلبية' : 'Fulfillment Region';
      case 'item_condition':
        return _isAr ? 'حالة القطعة' : 'Condition';
      case 'estimated_delivery':
        return _isAr ? 'التوصيل المتوقع' : 'Est. Delivery';
      case 'shipment_origin':
        return _isAr ? 'منشأ الشحنة' : 'Shipment Origin';
      default:
        return rawKey.replaceAll('_', ' ');
    }
  }

  String _translateValue(String? rawVal) {
    if (rawVal == null ||
        rawVal.trim().isEmpty ||
        rawVal.trim().toUpperCase() == 'N/A') {
      return _isAr ? 'غير محدد' : 'Not specified';
    }
    final trStr = rawVal.tr;
    if (trStr.isNotEmpty && trStr != rawVal) return trStr;
    switch (rawVal.toLowerCase()) {
      case 'petrol':
      case 'gasoline':
        return _isAr ? 'بنزين' : 'Petrol';
      case 'diesel':
        return _isAr ? 'ديزل' : 'Diesel';
      case 'hybrid':
        return _isAr ? 'هايبرد' : 'Hybrid';
      case 'electric':
        return _isAr ? 'كهربائي' : 'Electric';
      case 'car':
        return _isAr ? 'سيارة' : 'Car';
      case 'truck':
        return _isAr ? 'شاحنة' : 'Truck';
      case 'suv':
        return _isAr ? 'دفع رباعي' : 'SUV';
      case 'new':
        return _isAr ? 'جديد' : 'New';
      case 'used':
        return _isAr ? 'مستعمل' : 'Used';
      default:
        return rawVal;
    }
  }

  Future<void> _showFlagDialog(
    BuildContext context,
    String type,
    String id,
  ) async {
    final desc = await showDialog<String>(
      context: context,
      builder: (dlgCtx) => _ReportOfferDialog(
        title: _tr('report_submission', 'Report Offer', 'الإبلاغ عن العرض'),
        description: _tr(
          'report_desc',
          'Help us keep Spurgo safe. Tell us why you find this offer suspicious (optional):',
          'ساعدنا في الحفاظ على أمان سبورجو. يرجى إخبارنا بسبب الإبلاغ عن هذا العرض (اختياري):',
        ),
        hint: _tr(
          'report_hint',
          'E.g. invalid price, spam, fake information...',
          'مثال: سعر غير صالح، سبام، معلومات مزيفة...',
        ),
        cancelText: _tr('cancel', 'Cancel', 'إلغاء'),
        submitText: _tr('submit', 'Submit', 'إرسال'),
      ),
    );

    if (desc == null) return;

    final apiService = Get.find<AuthApiService>();
    final result = await apiService.submitReport(
      targetType: type,
      targetId: id,
      description: desc.isNotEmpty ? desc : null,
    );

    if (result.isSuccess) {
      AppSnackbar.success(
        _tr('report_submitted_desc', 'Your report has been submitted', 'تم إرسال البلاغ بنجاح'),
      );
    } else {
      AppSnackbar.error(
        result.error ?? _tr('failed_submit_report', 'Failed to submit report', 'تعذر إرسال البلاغ'),
      );
    }
  }
}

class _RatingDialog extends StatefulWidget {
  final int initialStars;
  final bool isAr;
  final String title;
  final String hint;
  final String cancelText;
  final String sendText;
  final String Function(int stars) ratingLabelBuilder;

  const _RatingDialog({
    required this.initialStars,
    required this.isAr,
    required this.title,
    required this.hint,
    required this.cancelText,
    required this.sendText,
    required this.ratingLabelBuilder,
  });

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  late int _stars;
  late final TextEditingController _commentCtrl;

  @override
  void initState() {
    super.initState();
    _stars = widget.initialStars;
    _commentCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
              ),
              child: const Icon(
                Icons.star_rounded,
                color: Color(0xFFF59E0B),
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.title,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Text(
                widget.isAr ? '+5 نقاط مكافأة' : '+5 bonus points',
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF92400E),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _stars = i);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AnimatedScale(
                        scale: i <= _stars ? 1.08 : 0.96,
                        duration: const Duration(milliseconds: 140),
                        child: Icon(
                          i <= _stars
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: i <= _stars
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFFCBD5E1),
                          size: 38,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              widget.ratingLabelBuilder(_stars),
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF92400E),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              style: GoogleFonts.cairo(
                fontSize: 13,
                color: const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                hintText: widget.hint,
                hintStyle: GoogleFonts.cairo(
                  fontSize: 12,
                  color: const Color(0xFF94A3B8),
                ),
                contentPadding: const EdgeInsets.all(12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(
                    color: Color(0xFFFF7A00),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      widget.cancelText,
                      style: GoogleFonts.cairo(
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context)
                        .pop((_stars, _commentCtrl.text.trim())),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      widget.sendText,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportOfferDialog extends StatefulWidget {
  final String title;
  final String description;
  final String hint;
  final String cancelText;
  final String submitText;

  const _ReportOfferDialog({
    required this.title,
    required this.description,
    required this.hint,
    required this.cancelText,
    required this.submitText,
  });

  @override
  State<_ReportOfferDialog> createState() => _ReportOfferDialogState();
}

class _ReportOfferDialogState extends State<_ReportOfferDialog> {
  late final TextEditingController _descriptionCtrl;

  @override
  void initState() {
    super.initState();
    _descriptionCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: const Icon(
                    Icons.outlined_flag_rounded,
                    color: Color(0xFFDC2626),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.title,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w800,
                      fontSize: 16.5,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.description,
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                height: 1.55,
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descriptionCtrl,
              maxLines: 3,
              style: GoogleFonts.cairo(
                fontSize: 13,
                color: const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                hintText: widget.hint,
                hintStyle: GoogleFonts.cairo(
                  color: const Color(0xFF94A3B8),
                  fontSize: 12,
                ),
                contentPadding: const EdgeInsets.all(12),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFDC2626),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E8F0),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      widget.cancelText,
                      style: GoogleFonts.cairo(
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context)
                        .pop(_descriptionCtrl.text.trim()),
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    label: Text(
                      widget.submitText,
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      backgroundColor: const Color(0xFFDC2626),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecItem {
  final IconData icon;
  final String label;
  final String value;

  const _SpecItem(this.icon, this.label, this.value);
}
