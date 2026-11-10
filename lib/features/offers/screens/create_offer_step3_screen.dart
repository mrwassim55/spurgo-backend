import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/create_offer_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../../core/models/libya_location_model.dart';
import '../../../../core/widgets/libya_location_picker.dart';

class CreateOfferStep3Screen extends GetView<CreateOfferController> {
  const CreateOfferStep3Screen({super.key});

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
              padding: const EdgeInsets.all(16),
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
                        const Icon(Icons.build_circle_outlined, color: Color(0xFF16A34A), size: 14),
                        const SizedBox(width: 6),
                        Text(
                          Get.locale?.languageCode == 'ar' ? 'تحديد متطلبات قطع الغيار' : 'Part & Location Specs',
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
                    'part_specs_location'.tr,
                    style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'part_specs_location_desc'.tr,
                    style: GoogleFonts.cairo(fontSize: 13.5, color: const Color(0xFF64748B), height: 1.5),
                  ),
                  
                  const SizedBox(height: 18),
                  _buildPartDetailsCard(),
                  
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
        'part_location_title'.tr,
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
                'step_3_of_4'.tr,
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

  Widget _buildProgressSection() {
    return Container(
      width: double.infinity,
      height: 4,
      color: const Color(0xFFF1F5F9),
      child: Stack(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: Get.width * 0.75,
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

  Widget _buildPartDetailsCard() {
    final user = Get.find<AuthController>().currentUser.value;
    final hasSavedAddress = user != null && 
        (user.city != null && user.city!.isNotEmpty) && 
        (user.region != null && user.region!.isNotEmpty);

    return Container(
      padding: const EdgeInsets.all(18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('part_category_label'.tr),
          const SizedBox(height: 10),
          _buildCategoryDropdown(),
          const SizedBox(height: 20),
          
          _buildSectionTitle('detailed_part_desc_no_star'.tr),
          const SizedBox(height: 10),
          _buildMultilineTextField(
            'part_desc_placeholder'.tr,
            textCtrl: controller.partDescriptionCtrl,
          ),
          const SizedBox(height: 20),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionTitle('fulfillment_region'.tr),
              if (hasSavedAddress)
                InkWell(
                  onTap: () {
                    if (user.region != null) {
                      controller.selectedRegion.value = user.region!;
                    }
                    if (user.city != null) {
                      controller.selectedCity.value = user.city!;
                    }
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.my_location_rounded, size: 13, color: Color(0xFFFF7A00)),
                        const SizedBox(width: 5),
                        Text(
                          'use_my_address'.tr,
                          style: GoogleFonts.cairo(
                            color: const Color(0xFFFF7A00),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Obx(() {
            final initialLoc = (controller.selectedRegion.value.isNotEmpty &&
                    controller.selectedCity.value.isNotEmpty)
                ? LibyaLocation(
                    regionId: controller.selectedRegion.value,
                    cityId: controller.selectedCity.value,
                  )
                : null;
            return LibyaLocationPicker(
              key: ValueKey('${controller.selectedRegion.value}_${controller.selectedCity.value}'),
              initialValue: initialLoc,
              isRequired: true,
              onChanged: (loc) {
                if (loc != null) {
                  controller.selectedRegion.value = loc.regionId;
                  controller.selectedCity.value = loc.cityId;
                } else {
                  controller.selectedRegion.value = '';
                  controller.selectedCity.value = '';
                }
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.cairo(fontSize: 13.5, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
    );
  }

  Widget _buildMultilineTextField(String hint, {TextEditingController? textCtrl}) {
    return TextFormField(
      controller: textCtrl,
      maxLines: 4,
      style: GoogleFonts.cairo(fontSize: 13.5, color: const Color(0xFF0F172A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13, height: 1.4),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    final categories = [
      'Engine Parts',
      'Body Parts',
      'Brake System',
      'Suspension',
      'Electrical',
      'Accessories'
    ];
    return Obx(() {
      final selected = controller.selectedCategory.value;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          color: Colors.white,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(6),
            elevation: 4,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
            onChanged: (String? newValue) {
              if (newValue != null) {
                controller.selectedCategory.value = newValue;
              }
            },
            items: categories.map<DropdownMenuItem<String>>((String value) {
              final isSel = value == selected;
              return DropdownMenuItem<String>(
                value: value,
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
                        value.tr,
                        style: GoogleFonts.cairo(
                          color: isSel ? const Color(0xFF0284C7) : const Color(0xFF0F172A),
                          fontWeight: isSel ? FontWeight.w900 : FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                      if (isSel)
                        const Icon(Icons.check_rounded, color: Color(0xFF0284C7), size: 16),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      );
    });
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
              onPressed: () => controller.previousStep(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                side: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('back'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Icon(
                    isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                    size: 16,
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: Obx(() {
              final isValid = controller.isStep3Valid;
              return ElevatedButton(
                onPressed: isValid ? () => controller.nextStep() : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isValid ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  elevation: isValid ? 2 : 0,
                  shadowColor: isValid ? const Color(0xFFFF7A00).withOpacity(0.3) : Colors.transparent,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'next_step'.tr,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: isValid ? Colors.white : const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                      size: 18,
                      color: isValid ? Colors.white : const Color(0xFF94A3B8),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
