import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/create_offer_controller.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../../../core/widgets/searchable_dropdown_field.dart';
import '../../../../core/utils/car_data.dart';

class CreateOfferStep2Screen extends GetView<CreateOfferController> {
  const CreateOfferStep2Screen({super.key});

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
                        const Icon(Icons.directions_car_filled_rounded, color: Color(0xFF16A34A), size: 14),
                        const SizedBox(width: 6),
                        Text(
                          Get.locale?.languageCode == 'ar' ? 'تحديد بيانات تفصيلية' : 'Detailed Specifications',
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
                    'vehicle_specs'.tr,
                    style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  Obx(() => Text(
                        controller.hasAcceptedSuggestions.value
                            ? 'suggestions_verify_desc'.tr
                            : 'fill_form_manually_desc'.tr,
                        style: GoogleFonts.cairo(fontSize: 13.5, color: const Color(0xFF64748B), height: 1.5),
                      )),
                  
                  const SizedBox(height: 18),
                  _buildVehicleSpecsCard(),
                  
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
      leadingWidth: 56,
      leading: const SpurgoBackButton(),
      title: Text(
        'vehicle_specs'.tr,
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
                'step_2_of_4'.tr,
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
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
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
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSpecsCard() {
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
          _buildSectionTitle('vehicle_type'.tr),
          const SizedBox(height: 10),
          _buildVehicleTypeSelector(),
          const SizedBox(height: 20),
          
          _buildSectionTitle('country_manufacture'.tr),
          const SizedBox(height: 10),
          _buildDropdownField(),
          
          Obx(() => controller.selectedCountry.value == 'Other' 
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildSectionTitle('specify_country'.tr),
                  const SizedBox(height: 10),
                  _buildTextField('specify_country_hint'.tr, textCtrl: controller.manufactureCountryOtherCtrl),
                ],
              )
            : const SizedBox.shrink()),
          const SizedBox(height: 12),
          Obx(() => InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () {
                  final next = !controller.showSeparateBrandOrigin.value;
                  controller.showSeparateBrandOrigin.value = next;
                  if (!next) {
                    controller.brandOriginCountry.value = controller.selectedCountry.value;
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        controller.showSeparateBrandOrigin.value
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 18,
                        color: controller.showSeparateBrandOrigin.value
                            ? const Color(0xFFFF7A00)
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'different_brand_origin'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          Obx(() => controller.showSeparateBrandOrigin.value
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildSectionTitle('brand_origin_headquarters'.tr),
                    const SizedBox(height: 10),
                    _buildOriginDropdownField(),
                  ],
                )
              : const SizedBox.shrink()),
          
          const SizedBox(height: 20),
          _buildSectionTitle('vehicle_brand_label'.tr),
          const SizedBox(height: 10),
          Obx(() {
            final selectedCountry = controller.brandOriginCountry.value;
            return SearchableDropdownField(
              controller: controller.vehicleBrandCtrl,
              hint: 'toyota_bmw_hint'.tr,
              title: 'vehicle_brand_label'.tr,
              optionsBuilder: () => getBrandsForCountry(selectedCountry, controller.selectedVehicleType.value),
              onSelected: (brand) {
                controller.modelNameCtrl.clear();
                controller.manufactureYearCtrl.clear();
                controller.engineSizeCtrl.clear();
              },
              decoration: InputDecoration(
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          }),
          
          const SizedBox(height: 20),
          _buildSectionTitle('model_name_label'.tr),
          const SizedBox(height: 10),
          Obx(() {
            final selectedBrand = controller.vehicleBrand.value;
            return SearchableDropdownField(
              controller: controller.modelNameCtrl,
              hint: 'corolla_m3_hint'.tr,
              title: 'model_name_label'.tr,
              optionsBuilder: () => getModelsForBrand(selectedBrand, controller.selectedVehicleType.value),
              onSelected: (model) {
                controller.manufactureYearCtrl.clear();
                controller.engineSizeCtrl.clear();
              },
              decoration: InputDecoration(
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          }),
          
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('year_label'.tr),
                    const SizedBox(height: 10),
                    Obx(() {
                      final selectedBrand = controller.vehicleBrand.value;
                      final selectedModel = controller.modelName.value;
                      return SearchableDropdownField(
                        controller: controller.manufactureYearCtrl,
                        hint: 'year_hint'.tr,
                        title: 'year_label'.tr,
                        optionsBuilder: () => getYearsForModel(selectedBrand, selectedModel),
                        onSelected: (year) {
                          controller.engineSizeCtrl.clear();
                        },
                        decoration: InputDecoration(
                          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    }),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('engine_size_label'.tr),
                    const SizedBox(height: 10),
                    Obx(() {
                      final selectedBrand = controller.vehicleBrand.value;
                      final selectedModel = controller.modelName.value;
                      final selectedYear = controller.manufactureYear.value;
                      return SearchableDropdownField(
                        controller: controller.engineSizeCtrl,
                        hint: 'engine_size_hint'.tr,
                        title: 'engine_size_label'.tr,
                        optionsBuilder: () => getEnginesForModelAndYear(selectedBrand, selectedModel, selectedYear),
                        decoration: InputDecoration(
                          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    }),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          _buildSectionTitle('fuel_type_label'.tr),
          const SizedBox(height: 10),
          _buildFuelTypeSelector(),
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

  Widget _buildTextField(String hint, {TextInputType? keyboardType, TextEditingController? textCtrl}) {
    return TextFormField(
      controller: textCtrl,
      keyboardType: keyboardType,
      style: GoogleFonts.cairo(fontSize: 13.5, color: const Color(0xFF0F172A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

  Widget _buildVehicleTypeSelector() {
    return Obx(() => Row(
          children: [
            _buildTypeCard(Icons.directions_car_filled_rounded, 'Car', controller.selectedVehicleType.value == 'Car'),
            const SizedBox(width: 10),
            _buildTypeCard(Icons.local_shipping_rounded, 'Truck', controller.selectedVehicleType.value == 'Truck'),
            const SizedBox(width: 10),
            _buildTypeCard(Icons.pedal_bike_rounded, 'Bike', controller.selectedVehicleType.value == 'Bike'),
          ],
        ));
  }

  Widget _buildTypeCard(IconData icon, String label, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedVehicleType.value = label,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B), size: 24),
              const SizedBox(height: 4),
              Text(
                label.toLowerCase().tr,
                style: GoogleFonts.cairo(
                  color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    return Obx(() {
      final selected = controller.selectedCountry.value;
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
                controller.selectedCountry.value = newValue;
                if (!controller.showSeparateBrandOrigin.value) {
                  controller.brandOriginCountry.value = newValue;
                }
              }
            },
            items: controller.manufactureCountries
                .map<DropdownMenuItem<String>>((String value) {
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

  Widget _buildOriginDropdownField() {
    return Obx(() {
      final selected = controller.brandOriginCountry.value;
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
                controller.brandOriginCountry.value = newValue;
              }
            },
            items: controller.manufactureCountries
                .map<DropdownMenuItem<String>>((String value) {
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

  Widget _buildFuelTypeSelector() {
    final types = [
      {'name': 'Petrol', 'icon': Icons.local_gas_station_rounded},
      {'name': 'Diesel', 'icon': Icons.opacity_rounded},
      {'name': 'Hybrid/EV', 'icon': Icons.bolt_rounded},
    ];
    return Obx(() => Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: types.map((item) {
              final type = item['name'] as String;
              final icon = item['icon'] as IconData;
              final isSelected = controller.selectedFuelType.value == type;
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectedFuelType.value = type,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFFF7A00) : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 14,
                          color: isSelected ? Colors.white : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          type == 'Hybrid/EV' ? 'hybrid_ev'.tr : type.toLowerCase().tr,
                          style: GoogleFonts.cairo(
                            color: isSelected ? Colors.white : const Color(0xFF64748B),
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ));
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
              final isValid = controller.isStep2Valid;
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
