import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/create_request_controller.dart';
import '../../../core/web/web_card.dart';
import '../../../core/web/web_shell.dart';
import 'create_request_web.dart';
import 'package:spurgo/core/utils/local_photo.dart';

class CreateRequestStep1Screen extends GetView<CreateRequestController> {
  const CreateRequestStep1Screen({super.key});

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
    if (isDesktopWeb(context)) return _web();
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildProgressBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Wizard Steps Progress Pills Header
                  _buildWizardStepsHeader(),
                  const SizedBox(height: 16),

                  Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          _tr('scan_upload_part', 'Upload Part Photo (Smart Search)', 'إرفاق صورة القطعة (البحث الذكي)'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _tr(
                            'scan_upload_desc',
                            'Attach a photo of the spare part so suppliers and Spurgo rep can match it accurately.',
                            'أرفق صورة لقطعة الغيار المطلوبة لتمكين الموردين ومندوب سبورجو من مطابقتها بدقة وسرعة.',
                          ),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF64748B), height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 2. Camera Upload Box / State
                  Obx(() {
                    if (controller.isScanning.value) {
                      return _buildScanningState();
                    } else if (controller.selectedImages.isNotEmpty) {
                      return _buildUploadedImageState();
                    } else {
                      return _buildEmptyUploadBox();
                    }
                  }),

                  const SizedBox(height: 16),

                  // 3. AI Verification Card or Manual Prompt
                  Obx(() {
                    if (controller.aiResults.isNotEmpty) {
                      return _buildAiVerificationCard();
                    } else if (controller.selectedImages.isNotEmpty && !controller.isScanning.value) {
                      return const SizedBox.shrink();
                    } else {
                      return _buildManualPromptBox();
                    }
                  }),

                  const SizedBox(height: 16),

                  // 4. Pro-Tip Banner Card
                  _buildProTipBannerCard(),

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

  Widget _web() => RequestStepWeb(
        step: 1,
        title: 'scan_upload_part'.tr,
        subtitle: 'scan_upload_desc'.tr,
        main: [
          // One height for the three states, so nothing below moves while the photo is checked.
          SizedBox(height: 360, child: Obx(_webPhoto)),
          Obx(() => controller.aiResults.isEmpty ? const SizedBox.shrink() : _buildAiVerificationCard()),
        ],
        side: [_buildProTipBannerCard(), _buildManualPromptBox()],
        backLabel: _tr('cancel', 'Cancel', 'إلغاء'),
        onBack: () => Get.back(),
        nextLabel: _tr('continue', 'Continue', 'متابعة'),
        onNext: controller.nextStep,
      );

  Widget _webPhoto() {
    if (controller.isScanning.value) return _buildScanningState();
    final photo = controller.selectedImages.firstOrNull;
    return WebCard(
      onTap: () => controller.pickImageAndScan(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (photo != null)
            Expanded(
              child: ColoredBox(
                color: webSoft,
                child: Image(image: localPhoto(photo), width: double.infinity, fit: BoxFit.contain),
              ),
            )
          else ...[
            const CircleAvatar(
              radius: 38,
              backgroundColor: Color(0xFFFFF7ED),
              child: Icon(Icons.add_a_photo_rounded, size: 34, color: Color(0xFFFF7A00)),
            ),
            const SizedBox(height: 16),
            Text(
              _tr('capture_upload_photo', 'Capture or Upload Photo', 'التقاط أو تحميل صورة القطعة'),
              style: webText(17, webInk, FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              _tr('smart_search_photo_hint', 'Attaching a photo enables fast visual matching by stores',
                  'إرفاق الصورة يتيح للمتاجر ومندوب السوق مطابقة القطعة بدقة'),
              textAlign: TextAlign.center,
              style: webText(13, webMuted),
            ),
          ],
          Container(
            margin: EdgeInsets.only(top: photo == null ? 20 : 12, bottom: photo == null ? 0 : 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFF7A00)),
            ),
            child: Text(
              photo == null
                  ? _tr('choose_photo', 'Choose a photo', 'اختر صورة')
                  : _tr('change_photo', 'Change Photo', 'تغيير الصورة'),
              style: webText(13, const Color(0xFFFF7A00), FontWeight.w700),
            ),
          ),
        ],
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
          _buildStepPill(1, _tr('step1_label', 'Photo & Smart Search', 'صورة القطعة'), isActive: true, isDone: false),
          Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
          _buildStepPill(2, _tr('step2_label', 'Part Specs', 'التفاصيل والسيارة'), isActive: false, isDone: false),
          Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
          _buildStepPill(3, _tr('step3_label', 'Review & Post', 'التأكيد والنشر'), isActive: false, isDone: false),
        ],
      ),
    );
  }

  Widget _buildStepPill(int stepNum, String label, {required bool isActive, required bool isDone}) {
    Color color = isActive ? const Color(0xFFFF7A00) : const Color(0xFF94A3B8);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$stepNum',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
            color: isActive ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
            height: 1.2,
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
              child: const Center(
                child: Icon(
                  Icons.close_rounded,
                  color: Color(0xFF0F172A),
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ),
      title: Text(
        _tr('new_request', 'New Request', 'طلب جديد'),
        style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
      ),
      centerTitle: true,
      actions: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _tr('step_1_of_3', 'Step 1 of 3', 'الخطوة 1 من 3'),
              style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Container(
      width: double.infinity,
      height: 3.5,
      color: const Color(0xFFE2E8F0),
      child: Stack(
        children: [
          FractionallySizedBox(
            widthFactor: 0.33,
            child: Container(
              height: 3.5,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyUploadBox() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: const Color(0xFFFF7A00).withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3.5,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                  ),
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => controller.pickImageAndScan(),
                borderRadius: BorderRadius.circular(6),
                splashColor: const Color(0xFFFF7A00).withOpacity(0.08),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF7ED),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_a_photo_rounded,
                          color: Color(0xFFFF7A00),
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _tr('capture_upload_photo', 'Capture or Upload Photo', 'التقاط أو تحميل صورة القطعة'),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 15, color: const Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tr('smart_search_photo_hint', 'Attaching a photo enables fast visual matching by stores', 'إرفاق الصورة يتيح للمتاجر ومندوب السوق مطابقة القطعة بدقة'),
                        style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF94A3B8)),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanningState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.3), width: 1.2),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: Color(0xFFFF7A00),
              strokeWidth: 3.5,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _tr('ai_analyzing', 'AI Analyzing Image...', 'جاري الفحص بالذكاء الاصطناعي...'),
            style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 15, color: const Color(0xFFFF7A00)),
          ),
          const SizedBox(height: 4),
          Text(
            _tr('ai_extracting', 'Extracting vehicle model & spare part specs automatically', 'جاري التعرف على نوع السيارة ومواصفات القطعة تلقائياً'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF64748B), height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadedImageState() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Image(
              image: localPhoto(controller.selectedImages.first),
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
            Positioned(
              bottom: 12,
              right: 12,
              child: ElevatedButton.icon(
                onPressed: () => controller.pickImageAndScan(),
                icon: const Icon(Icons.refresh_rounded, size: 15, color: Color(0xFFFF7A00)),
                label: Text(
                  _tr('change_photo', 'Change Photo', 'تغيير الصورة'),
                  style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFFFF7A00), fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: const BorderSide(color: Color(0xFFFF7A00), width: 1.2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualPromptBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.info_outline_rounded, color: Color(0xFF64748B), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _tr('skip_photo_upload', 'Skip Photo Upload?', 'تخطي تحميل الصورة؟'),
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 13.5, color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 2),
                Text(
                  _tr(
                    'skip_photo_desc',
                    'You don\'t need to upload a photo. You can click "Continue" below to enter vehicle & part details manually.',
                    'لا يتعين عليك تحميل صورة. يمكنك الضغط على "متابعة" أدناه لإدخال تفاصيل السيارة والقطعة يدويًا.',
                  ),
                  style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF64748B), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiVerificationCard() {
    final suggestions = controller.aiResults;
    final isAccepted = controller.hasAcceptedSuggestions.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isAccepted ? const Color(0xFFECFDF5) : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isAccepted ? const Color(0xFFA7F3D0) : const Color(0xFFFF7A00).withOpacity(0.3),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isAccepted ? const Color(0xFF059669).withOpacity(0.1) : const Color(0xFFFF7A00).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isAccepted ? Icons.check_circle_outline_rounded : Icons.psychology_rounded,
                  color: isAccepted ? const Color(0xFF059669) : const Color(0xFFFF7A00),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAccepted ? _tr('suggestions_applied', 'Suggestions Applied', 'تم تطبيق البيانات') : _tr('ai_scan_result', 'AI Scan Results', 'نتائج التحليل الآلي'),
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isAccepted ? const Color(0xFF059669) : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      isAccepted ? _tr('ready_to_proceed', 'Ready to proceed to next step', 'جاهز للانتقال للخطوة التالية') : _tr('verify_part_specs', 'Verify detected part specs below', 'تحقق من مواصفات القطعة أدناه'),
                      style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 12),
          _buildDetailRow(_tr('part_name_label', 'Part Name', 'اسم القطعة'), suggestions['partName'] ?? _tr('unknown', 'Unknown', 'غير معروف')),
          _buildDetailRow(_tr('brand_model_label', 'Car / Model', 'السيارة / الموديل'), '${suggestions['vehicleBrand'] ?? ''} ${suggestions['modelName'] ?? ''} (${suggestions['manufactureYear'] ?? ''})'),
          _buildDetailRow(_tr('category_label', 'Category', 'الفئة'), suggestions['category'] ?? _tr('accessories_label', 'Accessories', 'كماليات')),
          _buildDetailRow(_tr('engine_spec_label', 'Engine Spec', 'مواصفات المحرك'), '${suggestions['engineSize'] ?? ''} (${suggestions['fuelType'] ?? ''})'),
          _buildDetailRow(_tr('compatibility_desc_label', 'Notes', 'ملاحظات'), suggestions['description'] ?? ''),
          const SizedBox(height: 18),
          if (!isAccepted)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.discardAiSuggestions(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text(
                      _tr('discard', 'Discard', 'تجاهل'),
                      style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.applyAiSuggestions(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      elevation: 0,
                    ),
                    child: Text(
                      _tr('accept_autofill', 'Apply Data', 'تطبيق التعبئة'),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 18),
                  const SizedBox(width: 6),
                  Text(
                    _tr('autofill_active_desc', 'Autofill active for Step 2', 'التعبئة التلقائية مفعلة للخطوة 2'),
                    style: GoogleFonts.cairo(color: const Color(0xFF059669), fontWeight: FontWeight.bold, fontSize: 12.5),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProTipBannerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.2)),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFFF7A00),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _tr('pro_tip', 'Pro Tip', 'نصيحة محترفة'),
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFFF7A00),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _tr(
                    'pro_tip_step1_desc',
                    'A clear photo helps local suppliers verify exact part numbers and match compatibility by 100%!',
                    'الصورة الواضحة للقطعة تساعد الموردين على معرفة رقم القطعة ومطابقتها بسرعة 100%!',
                  ),
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: const Color(0xFF9A3412),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: const Color(0xFF64748B), fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontSize: 12.5, fontWeight: FontWeight.w600),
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
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: Text(
                    _tr('cancel', 'Cancel', 'إلغاء'),
                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () => controller.nextStep(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _tr('continue', 'Continue', 'متابعة'),
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      const Directionality(
                        textDirection: TextDirection.ltr,
                        child: Icon(Icons.arrow_back_rounded, size: 18, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
