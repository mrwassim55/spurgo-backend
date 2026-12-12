import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/create_request_controller.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../../core/widgets/common_widgets.dart';

class CreateRequestStep3Screen extends GetView<CreateRequestController> {
  const CreateRequestStep3Screen({super.key});

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildProgressSection(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Wizard Steps Header Pills
                  _buildWizardStepsHeader(),
                  const SizedBox(height: 16),

                  Text(
                    _tr('review_request', 'Review Request Summary',
                        'مراجعة ملخص الطلب'),
                    style: GoogleFonts.cairo(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _tr(
                        'review_request_desc',
                        'Check your vehicle details and part request before posting.',
                        'تأكد من تفاصيل السيارة والطلب قبل النشر المباشر.'),
                    style: GoogleFonts.cairo(
                        fontSize: 12.5, color: const Color(0xFF64748B)),
                  ),

                  const SizedBox(height: 16),

                  // 2. Readiness Banner Card
                  _buildReadinessBannerCard(),

                  const SizedBox(height: 16),

                  // 3. Feature Micro Badges Row
                  _buildFeatureMicroBadges(),

                  const SizedBox(height: 18),

                  // Summary Cards
                  Obx(() => _buildSummaryCard(
                        icon: Icons.directions_car_filled_rounded,
                        title: _tr('vehicle_details', 'Vehicle Details',
                            'تفاصيل السيارة'),
                        onEdit: () => controller.previousStep(),
                        content: Column(
                          children: [
                            IntrinsicHeight(
                                child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _buildInfoColumn(
                                    _tr('brand_model_label', 'Car / Model',
                                        'السيارة والموديل'),
                                    '${controller.vehicleBrand.value} ${controller.modelName.value}',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildInfoColumn(
                                    _tr('year_no_star', 'Year', 'سنة الصنع'),
                                    controller.manufactureYear.value,
                                  ),
                                ),
                              ],
                            )),
                            const SizedBox(height: 10),
                            IntrinsicHeight(
                                child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _buildInfoColumn(
                                    _tr('engine_size_no_star', 'Engine Size',
                                        'حجم المحرك'),
                                    controller.engineSize.value,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildInfoColumn(
                                    _tr('fuel_type_label', 'Fuel Type',
                                        'نوع الوقود'),
                                    controller.selectedFuelType.value ==
                                            'Petrol'
                                        ? _tr('petrol', 'Petrol', 'بنزين')
                                        : (controller.selectedFuelType.value ==
                                                'Diesel'
                                            ? _tr('diesel', 'Diesel', 'ديزل')
                                            : _tr('hybrid_ev', 'Hybrid/EV',
                                                'هجين/كهربائي')),
                                  ),
                                ),
                              ],
                            )),
                          ],
                        ),
                      )),

                  const SizedBox(height: 12),
                  // Part Photo Summary
                  Obx(() {
                    final hasPartPhoto = controller.selectedImages.isNotEmpty;
                    return _buildSummaryCard(
                      icon: Icons.image_rounded,
                      title: _tr(
                          'part_photos', 'Part Photo', 'صورة القطعة المطلوبة'),
                      onEdit: () => Get.back(),
                      content: hasPartPhoto
                          ? _photoPreview(
                              controller.selectedImages.first,
                              _tr(
                                  'photo_uploaded_success',
                                  'Part photo attached successfully',
                                  'تم إرفاق صورة القطعة بنجاح'),
                              Icons.build_circle_rounded,
                            )
                          : Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: const Color(0xFFF1F5F9),
                                  ),
                                  child: const Icon(Icons.image_outlined,
                                      color: Color(0xFF94A3B8), size: 22),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _tr(
                                      'no_photos_uploaded',
                                      'No part photo attached',
                                      'لم يتم إرفاق صورة للقطعة'),
                                  style: GoogleFonts.cairo(
                                      color: const Color(0xFF64748B),
                                      fontSize: 12),
                                ),
                              ],
                            ),
                    );
                  }),

                  // Car Photo Summary
                  Obx(() {
                    final hasCarPhoto = controller.selectedCarImages.isNotEmpty;
                    if (!hasCarPhoto) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _buildSummaryCard(
                        icon: Icons.directions_car_rounded,
                        title: _tr('car_photo', 'Car Photo', 'صورة السيارة'),
                        onEdit: () => controller.previousStep(),
                        content: _photoPreview(
                          controller.selectedCarImages.first,
                          _tr(
                              'car_photo_uploaded_success',
                              'Car photo attached successfully',
                              'تم إرفاق صورة السيارة بنجاح'),
                          Icons.directions_car_rounded,
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 12),
                  Obx(() => _buildSummaryCard(
                        icon: Icons.description_rounded,
                        title: _tr('service_memo', 'Part Description',
                            'وصف وطلب القطعة'),
                        onEdit: () => controller.previousStep(),
                        content: Text(
                          controller.partDescription.value.isNotEmpty
                              ? '"${controller.partDescription.value}"'
                              : _tr(
                                  'no_description_provided',
                                  'No additional description provided',
                                  'لا يوجد وصف إضافي'),
                          style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              color: const Color(0xFF334155),
                              height: 1.4),
                        ),
                      )),

                  const SizedBox(height: 12),
                  Obx(() => _buildSummaryCard(
                        icon: Icons.location_on_rounded,
                        title: _tr('delivery_location', 'Delivery & Contact',
                            'التسليم والتواصل'),
                        onEdit: () => controller.previousStep(),
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // City and region by name («بئر الشعيب، الزاوية»), never the raw id.
                              _placeName(controller.selectedRegion.value, controller.selectedCity.value),
                              style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                  color: const Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.phoneNumber.value.isNotEmpty
                                  ? '${controller.rxPhoneCode.value} ${controller.phoneNumber.value}'
                                  : '',
                              textDirection: TextDirection.ltr, // +218 912345678, not reversed in RTL
                              style: GoogleFonts.cairo(
                                  fontSize: 12, color: const Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      )),

                  const SizedBox(height: 16),
                  _buildMatchingInfoBox(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildReadinessBannerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFA7F3D0), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: const BoxDecoration(
              color: Color(0xFF059669),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(Icons.check_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('request_ready_title', 'Request 100% Ready for Broadcast',
                      'الطلب جاهز للإرسال 100%'),
                  style: GoogleFonts.cairo(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF047857),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _tr(
                      'request_ready_desc',
                      'All vehicle & part specs verified. Click submit below to start receiving offers.',
                      'تم التحقق من كافة البيانات، اضغط على زر الإرسال أدناه لبدء استقبال العروض.'),
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: const Color(0xFF065F46),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureMicroBadges() {
    return Row(
      children: [
        _buildBadgeItem(Icons.bolt_rounded,
            _tr('live_broadcast', 'Live Broadcast', 'بث مباشر للموردين')),
        const SizedBox(width: 8),
        _buildBadgeItem(Icons.verified_user_rounded,
            _tr('verified_request', 'Protected', 'طلب آمن ومعتمد')),
        const SizedBox(width: 8),
        _buildBadgeItem(Icons.timer_rounded,
            _tr('fast_response', 'Fast Offers', 'عروض خلال دقائق')),
      ],
    );
  }

  Widget _buildBadgeItem(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFFF7A00), size: 16),
            const SizedBox(height: 3),
            Text(
              text,
              style: GoogleFonts.cairo(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF475569),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWizardStepsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStepPill(
              1, _tr('step1_label', 'Photo Upload', 'الصورة والذكاء'),
              isActive: false, isDone: true),
          Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
          _buildStepPill(
              2, _tr('step2_label', 'Part Specs', 'التفاصيل والسيارة'),
              isActive: false, isDone: true),
          Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
          _buildStepPill(
              3, _tr('step3_label', 'Review & Post', 'التأكيد والنشر'),
              isActive: true, isDone: false),
        ],
      ),
    );
  }

  Widget _buildStepPill(int stepNum, String label,
      {required bool isActive, required bool isDone}) {
    Color color = isDone
        ? const Color(0xFF059669)
        : (isActive ? const Color(0xFFFF7A00) : const Color(0xFF94A3B8));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                : Text(
                    '$stepNum',
                    style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: isActive || isDone ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12),
          child: InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              ),
              child: Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    ((Get.locale?.languageCode ?? 'ar').startsWith('ar'))
                        ? Icons.chevron_right_rounded
                        : Icons.chevron_left_rounded,
                    color: const Color(0xFF0F172A),
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      title: Text(
        _tr('review_request_title', 'Review Request', 'مراجعة الطلب'),
        style: GoogleFonts.cairo(
            color: const Color(0xFFFF7A00),
            fontWeight: FontWeight.w900,
            fontSize: 18),
      ),
      centerTitle: true,
      actions: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _tr('step_3_of_3', 'Step 3 of 3', 'الخطوة 3 من 3'),
              style: GoogleFonts.cairo(
                  color: const Color(0xFF94A3B8),
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    return Container(
      width: double.infinity,
      height: 3.5,
      color: const Color(0xFFE2E8F0),
      child: Container(
        width: double.infinity,
        height: 3.5,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required Widget content,
    VoidCallback? onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: const Color(0xFFFF7A00), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: const Color(0xFF0F172A)),
                  ),
                ],
              ),
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: Text(
                    _tr('edit', 'Edit', 'تعديل'),
                    style: GoogleFonts.cairo(
                        color: const Color(0xFFFF7A00),
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          content,
        ],
      ),
    );
  }

  // Fixed tile per value: equal columns, equal heights, long values wrap to 2 lines instead of
  // colliding with the next column, and an empty value shows "—" so the grid never collapses.
  // Picked photos are local files until the request is sent, so load them from disk;
  // anything else (an existing request being re-sent) still goes through the network loader.
  Widget _photoPreview(String path, String caption, IconData fallback) {
    final isLocal = !path.startsWith('http') &&
        !path.startsWith('/uploads/') &&
        File(path).existsSync();
    final radius = BorderRadius.circular(6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: radius,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: isLocal
                ? Image.file(File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Icon(fallback, color: const Color(0xFF94A3B8)))
                : SafeNetworkImage(
                    url: path,
                    fit: BoxFit.cover,
                    borderRadius: radius,
                    fallbackIcon: fallback),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                size: 15, color: Color(0xFF059669)),
            const SizedBox(width: 5),
            Expanded(
              child: Text(caption,
                  style: GoogleFonts.cairo(
                      color: const Color(0xFF059669),
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }

  String _placeName(String region, String city) {
    final repo = Get.isRegistered<LibyaLocationRepository>() ? Get.find<LibyaLocationRepository>() : Get.put(LibyaLocationRepository());
    final parts = <String>{
      if (city.trim().isNotEmpty) repo.getCityName(region, city),
      if (region.trim().isNotEmpty) repo.getRegionName(region),
    }.where((p) => p.trim().isNotEmpty);
    return parts.isEmpty ? '—' : parts.join('، ');
  }

  Widget _buildInfoColumn(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFEEF2F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF94A3B8),
                height: 1.3),
          ),
          const SizedBox(height: 2),
          Text(
            value.trim().isEmpty ? '—' : value.trim(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: const Color(0xFF0F172A),
                height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchingInfoBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.bolt_rounded,
                color: Color(0xFFFF7A00), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('instant_supplier_matching', 'Instant Supplier Matching',
                      'مطابقة فورية مع الموردين'),
                  style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: const Color(0xFFFF7A00)),
                ),
                const SizedBox(height: 2),
                Text(
                  _tr(
                      'supplier_match_desc',
                      'Once submitted, your request will be broadcast to verified local suppliers immediately.',
                      'بمجرد إرسال الطلب، سيتم بثه فورياً للموردين المعتمدين لتلقي العروض المناسبة.'),
                  style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: const Color(0xFF9A3412),
                      height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => controller.previousStep(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                        side: const BorderSide(
                            color: Color(0xFFE2E8F0), width: 1.2),
                      ),
                      child: Text(
                        _tr('back', 'Back', 'رجوع'),
                        style: GoogleFonts.cairo(
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Obx(() {
                    final isSubmitting = controller.isSubmitting.value;
                    return SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () => controller.submitRequest(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSubmitting
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFFFF7A00),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isSubmitting
                                  ? _tr('sending', 'Posting Request...',
                                      'جاري إرسال الطلب...')
                                  : _tr('send_request', 'Submit Request',
                                      'إرسال الطلب الآن'),
                              style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2),
                                  )
                                : const Icon(Icons.send_rounded,
                                    size: 18, color: Colors.white),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _tr(
                  'agreement_footer',
                  'By clicking submit, you agree to Spurgo Terms of Service & Privacy Policy.',
                  'بالضغط على إرسال، فإنك توافق على شروط خدمة وسياست الخصوصية في Spurgo.'),
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                  fontSize: 10.5, color: const Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }
}
