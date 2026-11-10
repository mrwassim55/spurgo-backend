import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/create_offer_controller.dart';

class CreateOfferStep1Screen extends GetView<CreateOfferController> {
  const CreateOfferStep1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildProgressBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AI Tech Scanner Badge (Emerald Green Theme)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: Color(0xFF16A34A), size: 14),
                        const SizedBox(width: 6),
                        Text(
                          Get.locale?.languageCode == 'ar' ? 'فحص تلقائي بالذكاء الاصطناعي' : 'Instant AI Scanner',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF15803D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    'scan_upload_part'.tr,
                    style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'scan_upload_desc'.tr,
                    style: GoogleFonts.cairo(fontSize: 13.5, color: const Color(0xFF64748B), height: 1.5),
                  ),
                  
                  const SizedBox(height: 18),
                  Obx(() {
                    if (controller.isScanning.value) {
                      return _buildScanningState();
                    } else if (controller.selectedImages.isNotEmpty) {
                      return _buildUploadedImageState();
                    } else {
                      return _buildEmptyUploadBox();
                    }
                  }),
                  
                  const SizedBox(height: 14),
                  Obx(() {
                    if (controller.aiResults.isNotEmpty) {
                      return _buildAiVerificationCard();
                    } else if (controller.selectedImages.isNotEmpty && !controller.isScanning.value) {
                      return const SizedBox.shrink();
                    } else {
                      return _buildManualPromptBox();
                    }
                  }),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 58,
      leading: Padding(
        padding: const EdgeInsets.only(right: 12, left: 12, top: 8, bottom: 8),
        child: InkWell(
          onTap: () => Get.back(),
          borderRadius: BorderRadius.circular(4),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFFFEDD5)),
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Color(0xFFFF7A00),
              size: 18,
            ),
          ),
        ),
      ),
      title: Text(
        'new_offer'.tr,
        style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
      ),
      centerTitle: true,
      actions: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Text(
                'step_1_of_4'.tr,
                style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontSize: 11, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: const Color(0xFFF1F5F9), height: 1.0),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      width: double.infinity,
      height: 4,
      color: const Color(0xFFF1F5F9),
      child: Stack(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: Get.width * 0.25,
              height: 4,
              decoration: const BoxDecoration(
                color: Color(0xFFFF7A00),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(2),
                  bottomRight: Radius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyUploadBox() {
    return GestureDetector(
      onTap: () => controller.pickImageAndScan(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: const Color(0xFFFF7A00).withOpacity(0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF7A00).withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // Orange Ambient Camera Ring
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFEDD5), width: 1.5),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF7A00),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'capture_upload_photo'.tr,
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 16, color: const Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            Text(
              'ai_scanning_hint'.tr,
              style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            // Quick Action Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFFFEDD5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.photo_camera_outlined, size: 14, color: Color(0xFFFF7A00)),
                      const SizedBox(width: 6),
                      Text(
                        Get.locale?.languageCode == 'ar' ? 'كاميرا' : 'Camera',
                        style: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.bold, color: const Color(0xFFFF7A00)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F9FF),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFBAE6FD)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.photo_library_outlined, size: 14, color: Color(0xFF0284C7)),
                      const SizedBox(width: 6),
                      Text(
                        Get.locale?.languageCode == 'ar' ? 'المعرض' : 'Gallery',
                        style: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.bold, color: const Color(0xFF0284C7)),
                      ),
                    ],
                  ),
                ),
              ],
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
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFC7D2FE)),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 42,
            height: 42,
            child: CircularProgressIndicator(
              color: Color(0xFF4F46E5),
              strokeWidth: 3.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'ai_analyzing'.tr,
            style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15.5, color: const Color(0xFF4F46E5)),
          ),
          const SizedBox(height: 6),
          Text(
            'ai_extracting'.tr,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF64748B), height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadedImageState() {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 210,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
            image: DecorationImage(
              image: FileImage(File(controller.selectedImages.first)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          bottom: 14,
          right: 14,
          child: ElevatedButton.icon(
            onPressed: () => controller.pickImageAndScan(),
            icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF4F46E5)),
            label: Text('change_photo'.tr, style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF4F46E5), fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              elevation: 4,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualPromptBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFBAE6FD)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFBAE6FD)),
            ),
            child: const Icon(Icons.info_outline_rounded, color: Color(0xFF0284C7), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'skip_photo_upload'.tr,
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13.5, color: const Color(0xFF0369A1)),
                ),
                const SizedBox(height: 4),
                Text(
                  'skip_photo_desc'.tr,
                  style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF0C4A6E), height: 1.5),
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
        color: isAccepted ? const Color(0xFFF0FDF4) : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isAccepted ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isAccepted 
                      ? const Color(0xFF16A34A).withOpacity(0.12) 
                      : const Color(0xFFFF7A00).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isAccepted ? Icons.check_circle_outline_rounded : Icons.psychology_rounded,
                  color: isAccepted ? const Color(0xFF16A34A) : const Color(0xFFFF7A00),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAccepted ? 'suggestions_applied'.tr : 'ai_scan_result'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: isAccepted ? const Color(0xFF15803D) : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      isAccepted ? 'ready_to_proceed'.tr : 'verify_part_specs'.tr,
                      style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: Color(0xFFE2E8F0)),
          _buildDetailRow('part_name_label'.tr, suggestions['partName'] ?? 'unknown'.tr),
          _buildDetailRow('brand_model_label'.tr, '${suggestions['vehicleBrand'] ?? ''} ${suggestions['modelName'] ?? ''} (${suggestions['manufactureYear'] ?? ''})'),
          _buildDetailRow('category_label'.tr, suggestions['category'] ?? 'accessories_label'.tr),
          _buildDetailRow('engine_spec_label'.tr, '${suggestions['engineSize'] ?? 'unknown'.tr} (${suggestions['fuelType'] ?? ''})'),
          _buildDetailRow('compatibility_desc_label'.tr, suggestions['description'] ?? ''),
          const SizedBox(height: 20),
          if (!isAccepted)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.discardAiSuggestions(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text('discard'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.applyAiSuggestions(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      elevation: 0,
                    ),
                    child: Text('accept_autofill'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_rounded, color: Color(0xFF15803D), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'autofill_active_desc'.tr,
                    style: GoogleFonts.cairo(color: const Color(0xFF15803D), fontWeight: FontWeight.bold, fontSize: 12.5),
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
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: const Color(0xFF64748B), fontSize: 12.5),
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
    final isRtl = Get.locale?.languageCode == 'ar';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: OutlinedButton(
              onPressed: () => Get.back(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                side: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              child: Text('cancel'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () => controller.nextStep(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 2,
                shadowColor: const Color(0xFFFF7A00).withOpacity(0.3),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'continue'.tr,
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
