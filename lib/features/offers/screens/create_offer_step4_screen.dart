import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../controllers/create_offer_controller.dart';

import '../../../core/widgets/phone_input_field.dart';
import '../../../core/widgets/libya_location_picker.dart';
import '../../../core/models/libya_location_model.dart';

class CreateOfferStep4Screen extends GetView<CreateOfferController> {
  const CreateOfferStep4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    controller.initFromArguments(Get.arguments);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step Title Pill (Emerald Green Accent)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_outlined, color: Color(0xFF16A34A), size: 14),
                    const SizedBox(width: 6),
                    Text(
                      Get.locale?.languageCode == 'ar' ? 'تقديم العرض والتسعير' : 'Offer Pricing & Review',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Upgraded Header Card (Live Details Summary)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5.5),
                  child: Column(
                    children: [
                      Container(
                        height: 3,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF7A00),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Obx(() => Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFFFEDD5)),
                                image: controller.selectedImages.isNotEmpty
                                    ? DecorationImage(
                                        image: FileImage(File(controller.selectedImages.first)),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: controller.selectedImages.isEmpty
                                  ? const Center(child: Icon(Icons.hardware_rounded, color: Color(0xFFFF7A00), size: 28))
                                  : null,
                            )),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7ED),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: const Color(0xFFFFEDD5)),
                                    ),
                                    child: Obx(() {
                                      final idValue = controller.requestId.value;
                                      final isAr = Get.locale?.languageCode == 'ar';
                                      final label = (idValue != null && idValue.isNotEmpty && idValue != 'N/A')
                                          ? (isAr ? 'الطلب #${idValue.length > 8 ? idValue.substring(0, 8).toUpperCase() : idValue.toUpperCase()}' : 'Req #${idValue.length > 8 ? idValue.substring(0, 8).toUpperCase() : idValue.toUpperCase()}')
                                          : (isAr ? 'عرض مخصص' : 'Custom Offer');
                                      return Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFF7A00), size: 12),
                                          const SizedBox(width: 4),
                                          Text(
                                            label,
                                            style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      );
                                    }),
                                  ),
                                  const SizedBox(height: 4),
                                  Obx(() => Text(
                                    controller.vehicleBrand.value.isNotEmpty
                                        ? '${controller.vehicleBrand.value} ${controller.modelName.value}'
                                        : 'custom_part_listing'.tr,
                                    style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                                  )),
                                  const SizedBox(height: 2),
                                  Obx(() => Text(
                                    controller.partDescription.value.isNotEmpty
                                        ? (controller.partDescription.value.length > 50 
                                            ? '${controller.partDescription.value.substring(0, 47)}...' 
                                            : controller.partDescription.value)
                                        : 'specify_part_compatibility'.tr,
                                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12),
                                  )),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              _buildSectionHeader('item_condition'.tr, Icons.verified_outlined),
              const SizedBox(height: 10),
              _buildConditionSelector(),
              
              const SizedBox(height: 20),
              _buildSectionHeader('offer_price'.tr, Icons.payments_outlined),
              const SizedBox(height: 10),
              _buildPriceInput(),
              const SizedBox(height: 6),
              Text('excluding_taxes'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11.5)),
              
              Obx(() {
                if (controller.requestId.value == null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildSectionHeader('available_quantity'.tr, Icons.inventory_2_outlined),
                      const SizedBox(height: 10),
                      _buildQuantitySelector(),
                    ],
                  );
                }
                return const SizedBox.shrink();
              }),

              const SizedBox(height: 20),
              _buildSectionHeader('estimated_delivery'.tr, Icons.local_shipping_outlined),
              const SizedBox(height: 10),
              _buildDropdownField('select_timeframe'.tr),

              const SizedBox(height: 20),
              PhoneInputField(
                rxPhoneCode: controller.rxPhoneCode,
                controller: controller.phoneCtrl,
                label: 'phone_number_label'.tr,
                isRequired: true,
              ),
              
              const SizedBox(height: 20),
              Obx(() => LibyaLocationPicker(
                initialValue: controller.selectedRegion.value.isNotEmpty && controller.selectedCity.value.isNotEmpty
                    ? LibyaLocation(
                        regionId: controller.selectedRegion.value,
                        cityId: controller.selectedCity.value,
                      )
                    : null,
                onChanged: (loc) {
                  if (loc != null) {
                    controller.selectedRegion.value = loc.regionId;
                    controller.selectedCity.value = loc.cityId;
                    controller.regionCtrl.text = loc.regionId;
                    controller.cityCtrl.text = loc.cityId;
                  }
                },
                isRequired: true,
              )),

              const SizedBox(height: 20),
              _buildSectionHeader('additional_notes'.tr, Icons.note_alt_outlined),
              const SizedBox(height: 10),
              _buildMultilineTextField('notes_placeholder'.tr),
              
              const SizedBox(height: 16),
              _buildPrivacyNote(),
              
              const SizedBox(height: 24),
              _buildBottomActions(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFFF7A00)),
        const SizedBox(width: 6),
        Text(
          title,
          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('quantity_in_stock'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13)),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  if (controller.selectedQuantity.value > 1) {
                    controller.selectedQuantity.value--;
                  }
                },
                icon: const Icon(Icons.remove_circle_outline_rounded, color: Color(0xFF94A3B8), size: 20),
              ),
              const SizedBox(width: 4),
              Obx(() => Text(
                '${controller.selectedQuantity.value}',
                style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15, color: const Color(0xFF0F172A)),
              )),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () => controller.selectedQuantity.value++,
                icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFFF7A00), size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final isRtl = Get.locale?.languageCode == 'ar';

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
            child: Icon(
              isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
              color: const Color(0xFFFF7A00),
              size: 18,
            ),
          ),
        ),
      ),
      title: Text(
        'send_offer'.tr,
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
                'step_4_of_4'.tr,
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

  Widget _buildConditionSelector() {
    final conditions = ['New', 'Used', 'Alternative']; // client doc §7: new / used / alternative
    return Obx(() => Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: conditions.map((cond) {
          final isSelected = controller.selectedCondition.value == cond;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.selectedCondition.value = cond,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFF7A00) : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    cond.tr,
                    style: GoogleFonts.cairo(
                      color: isSelected ? Colors.white : const Color(0xFF64748B),
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ));
  }

  Widget _buildPriceInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.priceController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8)),
                border: InputBorder.none,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFFFEDD5)),
            ),
            child: Text(
              'د.ل',
              style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w900, color: const Color(0xFFFF7A00)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String value) {
    return Obx(() {
      final selected = controller.estimatedDelivery.value;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(6),
            elevation: 4,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
            style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 13),
            onChanged: (val) => controller.estimatedDelivery.value = val!,
            items: ['1-2 days', '3-5 days', '1 week', '2+ weeks']
                .map((e) {
                  final isSel = selected == e;
                  return DropdownMenuItem<String>(
                    value: e,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      decoration: BoxDecoration(
                        color: isSel ? const Color(0xFFF0F9FF) : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            e.tr,
                            style: GoogleFonts.cairo(
                              fontWeight: isSel ? FontWeight.w900 : FontWeight.w600,
                              color: isSel ? const Color(0xFF0284C7) : const Color(0xFF0F172A),
                              fontSize: 13,
                            ),
                          ),
                          if (isSel)
                            const Icon(Icons.check_rounded, color: Color(0xFF0284C7), size: 16),
                        ],
                      ),
                    ),
                  );
                })
                .toList(),
          ),
        ),
      );
    });
  }

  Widget _buildMultilineTextField(String hint) {
    return Container(
      padding: const EdgeInsets.all(12),
      height: 100,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: TextField(
        controller: controller.notesController,
        maxLines: 4,
        style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildPrivacyNote() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, color: Color(0xFF2563EB), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'offer_private_note'.tr,
              style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF1E40AF), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      return ElevatedButton(
        onPressed: isSubmitting ? null : () => controller.submitOffer(),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSubmitting ? const Color(0xFFCBD5E1) : const Color(0xFFFF7A00),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: isSubmitting ? 0 : 2,
          shadowColor: isSubmitting ? Colors.transparent : const Color(0xFFFF7A00).withOpacity(0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'send_offer'.tr,
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.send_rounded, size: 16),
          ],
        ),
      );
    });
  }
}
