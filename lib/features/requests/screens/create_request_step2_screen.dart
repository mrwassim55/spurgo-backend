import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/create_request_controller.dart';
import '../../../core/web/web_shell.dart';
import 'create_request_web.dart';
import '../../../../core/models/libya_location_model.dart';
import '../../../../core/widgets/libya_location_picker.dart';
import '../../../../core/widgets/searchable_dropdown_field.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/utils/car_data.dart';
import '../../../../core/widgets/phone_input_field.dart';

class CreateRequestStep2Screen extends GetView<CreateRequestController> {
  const CreateRequestStep2Screen({super.key});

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
                    _tr('review_edit_details', 'Review & Edit Details', 'تعديل وتفاصيل الطلب'),
                    style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  Obx(() => Text(
                    controller.hasAcceptedSuggestions.value
                        ? _tr('suggestions_verify_desc', 'Verify AI suggestions below before continuing.', 'تحقق من بيانات الذكاء الاصطناعي أدناه قبل المتابعة.')
                        : _tr('fill_form_manually_desc', 'Fill vehicle and part details manually below.', 'قم بتعبئة تفاصيل السيارة والقطعة أدناه.'),
                    style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF64748B)),
                  )),

                  const SizedBox(height: 20),
                  _buildFormHeader('1. ${_tr('vehicle_specs', 'Vehicle Specifications', 'مواصفات السيارة')}'),
                  const SizedBox(height: 10),
                  _buildVehicleSpecsCard(),

                  const SizedBox(height: 20),
                  _buildFormHeader('2. ${_tr('spare_part_req', 'Part Details', 'تفاصيل قطعة الغيار')}'),
                  const SizedBox(height: 10),
                  _buildPartSpecsCard(),

                  const SizedBox(height: 20),
                  _buildFormHeader('3. ${_tr('delivery_location', 'Delivery Location & Phone', 'موقع التوصيل ورقم الهاتف')}'),
                  const SizedBox(height: 10),
                  _buildDeliveryCard(),

                  const SizedBox(height: 20),
                  _buildFormHeader('4. ${_tr('car_photo', 'Car Photo', 'صورة السيارة')} (${_tr('optional', 'Optional', 'اختياري')})'),
                  const SizedBox(height: 10),
                  _buildPhotoUploadCard(),

                  const SizedBox(height: 16),

                  // Pro Tip Card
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

  Widget _web() {
    Widget part(String title, Widget card) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [_buildFormHeader(title), card],
        );
    final main = [
      RequestColumns(
        first: [part('1. ${_tr('vehicle_specs', 'Vehicle Specifications', 'مواصفات السيارة')}', _buildVehicleSpecsCard())],
        second: [
          part('2. ${_tr('spare_part_req', 'Part Details', 'تفاصيل قطعة الغيار')}', _buildPartSpecsCard()),
          part('3. ${_tr('delivery_location', 'Delivery Location & Phone', 'موقع التوصيل ورقم الهاتف')}', _buildDeliveryCard()),
        ],
      ),
    ];
    final side = [
      part('4. ${_tr('car_photo', 'Car Photo', 'صورة السيارة')} (${_tr('optional', 'Optional', 'اختياري')})',
          _buildPhotoUploadCard()),
      _buildProTipBannerCard(),
    ];
    return Obx(() => RequestStepWeb(
          step: 2,
          title: _tr('review_edit_details', 'Review & Edit Details', 'تعديل وتفاصيل الطلب'),
          subtitle: controller.hasAcceptedSuggestions.value
              ? _tr('suggestions_verify_desc', 'Verify AI suggestions below before continuing.', 'تحقق من بيانات الذكاء الاصطناعي أدناه قبل المتابعة.')
              : _tr('fill_form_manually_desc', 'Fill vehicle and part details manually below.', 'قم بتعبئة تفاصيل السيارة والقطعة أدناه.'),
          main: main,
          side: side,
          backLabel: _tr('back', 'Back', 'رجوع'),
          onBack: controller.previousStep,
          nextLabel: _tr('next_step', 'Next Step', 'الخطوة التالية'),
          onNext: _next,
          ready: controller.isStep2Valid,
        ));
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
          _buildStepPill(1, _tr('step1_label', 'Photo Upload', 'الصورة والذكاء'), isActive: false, isDone: true),
          Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
          _buildStepPill(2, _tr('step2_label', 'Part Specs', 'التفاصيل والسيارة'), isActive: true, isDone: false),
          Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
          _buildStepPill(3, _tr('step3_label', 'Review & Post', 'التأكيد والنشر'), isActive: false, isDone: false),
        ],
      ),
    );
  }

  Widget _buildStepPill(int stepNum, String label, {required bool isActive, required bool isDone}) {
    Color color = isDone ? const Color(0xFF059669) : (isActive ? const Color(0xFFFF7A00) : const Color(0xFF94A3B8));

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
                    style: GoogleFonts.cairo(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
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
        _tr('edit_details', 'Edit Details', 'تعديل التفاصيل'),
        style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
      ),
      centerTitle: true,
      actions: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _tr('step_2_of_3', 'Step 2 of 3', 'الخطوة 2 من 3'),
              style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600),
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
      child: Stack(
        children: [
          FractionallySizedBox(
            widthFactor: 0.66,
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

  Widget _buildFormHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3.5,
          height: 14,
          decoration: BoxDecoration(
            color: const Color(0xFFFF7A00),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
        ),
      ],
    );
  }

  Widget _buildVehicleSpecsCard() {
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
          _buildSectionTitle(_tr('vehicle_type', 'Vehicle Type', 'نوع المركبة')),
          const SizedBox(height: 10),
          _buildVehicleTypeSelector(),
          const SizedBox(height: 18),

          _buildSectionTitle(_tr('country_of_manufacture', 'Country of Manufacture', 'بلد التصنيع')),
          const SizedBox(height: 10),
          _buildDropdownField(),

          Obx(() => controller.selectedCountry.value == 'Other'
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  _buildSectionTitle(_tr('specify_country', 'Specify Country', 'حدد البلد')),
                  const SizedBox(height: 8),
                  _buildTextField(
                    _tr('specify_country_hint', 'Enter country name...', 'أدخل اسم البلد...'),
                    textCtrl: controller.manufactureCountryOtherCtrl,
                  ),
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
                        _tr(
                          'different_brand_origin',
                          'Brand headquarters is in a different country',
                          'بلد منشأ العلامة التجارية مختلف عن بلد الصنع',
                        ),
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
                    _buildSectionTitle(_tr('brand_origin_headquarters', 'Brand Origin Headquarters', 'بلد منشأ الماركة')),
                    const SizedBox(height: 10),
                    _buildOriginDropdownField(),
                  ],
                )
              : const SizedBox.shrink()),

          const SizedBox(height: 18),
          _buildSectionTitle(_tr('vehicle_brand_label', 'Vehicle Brand', 'ماركة السيارة')),
          const SizedBox(height: 10),
          Obx(() {
            final selectedCountry = controller.brandOriginCountry.value;
            return SearchableDropdownField(
              controller: controller.vehicleBrandCtrl,
              hint: _tr('toyota_bmw_hint', 'Toyota, BMW, Mercedes...', 'تويوتا، بي إم دبليو، مرسيدس...'),
              title: _tr('vehicle_brand_label', 'Vehicle Brand', 'ماركة السيارة'),
              optionsBuilder: () => getBrandsForCountry(selectedCountry, controller.selectedVehicleType.value),
              onSelected: (brand) {
                controller.modelNameCtrl.clear();
                controller.manufactureYearCtrl.clear();
                controller.engineSizeCtrl.clear();
              },
              decoration: InputDecoration(
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                ),
              ),
            );
          }),

          const SizedBox(height: 18),
          _buildSectionTitle(_tr('model_name_label', 'Model Name', 'اسم الموديل')),
          const SizedBox(height: 10),
          Obx(() {
            final selectedBrand = controller.vehicleBrand.value;
            return SearchableDropdownField(
              controller: controller.modelNameCtrl,
              hint: _tr('corolla_m3_hint', 'Corolla, Camry, X5...', 'كورولا، كامري، X5...'),
              title: _tr('model_name_label', 'Model Name', 'اسم الموديل'),
              optionsBuilder: () => getModelsForBrand(selectedBrand, controller.selectedVehicleType.value),
              onSelected: (model) {
                controller.manufactureYearCtrl.clear();
                controller.engineSizeCtrl.clear();
              },
              decoration: InputDecoration(
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                ),
              ),
            );
          }),

          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(_tr('year_label', 'Year', 'سنة الصنع')),
                    const SizedBox(height: 10),
                    Obx(() {
                      final selectedBrand = controller.vehicleBrand.value;
                      final selectedModel = controller.modelName.value;
                      return SearchableDropdownField(
                        controller: controller.manufactureYearCtrl,
                        hint: _tr('year_hint', 'Select Year', 'اختر السنة'),
                        title: _tr('year_label', 'Year', 'سنة الصنع'),
                        optionsBuilder: () => getYearsForModel(selectedBrand, selectedModel),
                        onSelected: (year) {
                          controller.engineSizeCtrl.clear();
                        },
                        decoration: InputDecoration(
                          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(_tr('engine_size_label', 'Engine Size', 'حجم المحرك')),
                    const SizedBox(height: 10),
                    Obx(() {
                      final selectedBrand = controller.vehicleBrand.value;
                      final selectedModel = controller.modelName.value;
                      final selectedYear = controller.manufactureYear.value;
                      return SearchableDropdownField(
                        controller: controller.engineSizeCtrl,
                        hint: _tr('engine_size_hint', 'e.g. 2.0L', 'مثال 2.0L'),
                        title: _tr('engine_size_label', 'Engine Size', 'حجم المحرك'),
                        optionsBuilder: () => getEnginesForModelAndYear(selectedBrand, selectedModel, selectedYear),
                        decoration: InputDecoration(
                          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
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

          const SizedBox(height: 18),
          _buildSectionTitle(_tr('fuel_type_label', 'Fuel Type', 'نوع الوقود')),
          const SizedBox(height: 10),
          _buildFuelTypeSelector(),
        ],
      ),
    );
  }

  Widget _buildPartSpecsCard() {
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
          _buildSectionTitle(_tr('part_category_label', 'Part Category', 'فئة القطعة')),
          const SizedBox(height: 10),
          _buildCategoryDropdown(),

          const SizedBox(height: 18),
          _buildSectionTitle(_tr('detailed_part_desc', 'Detailed Description', 'وصف القطعة بالتفصيل')),
          const SizedBox(height: 10),
          _buildMultilineTextField(
            _tr('part_desc_hint', 'Specify part name, side (left/right), part number or condition details...', 'اكتب اسم القطعة، الجهة (يمين/يسار)، الرقم التسلسلي إن وجد...'),
            textCtrl: controller.partDescriptionCtrl,
          ),

          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('quantity'.tr),
                    const SizedBox(height: 10),
                    _buildTextField('1', keyboardType: TextInputType.number, textCtrl: controller.quantityCtrl),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('part_number_optional'.tr),
                    const SizedBox(height: 10),
                    _buildTextField('04465-02220', textCtrl: controller.partNumberCtrl),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard() {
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
          _buildSectionTitle(_tr('location_details', 'Location Details', 'تفاصيل الموقع')),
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
          const SizedBox(height: 18),
          PhoneInputField(
            rxPhoneCode: controller.rxPhoneCode,
            controller: controller.phoneCtrl,
            label: _tr('phone_number_label', 'Phone Number', 'رقم الهاتف'),
            isRequired: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoUploadCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Obx(() {
        final hasImage = controller.selectedCarImages.isNotEmpty;
        if (hasImage) {
          final path = controller.selectedCarImages.first;
          return Column(
            children: [
              Stack(
                children: [
                  SafeNetworkImage(
                    url: path,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(6),
                    fallbackIcon: Icons.directions_car_rounded,
                    iconColor: const Color(0xFF2563EB),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: GestureDetector(
                        onTap: () => controller.removeCarPhoto(),
                        child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => controller.pickCarPhoto(),
                icon: const Icon(Icons.directions_car_rounded, size: 16, color: Color(0xFF2563EB)),
                label: Text(
                  _tr('change_car_photo', 'Change Car Photo', 'تغيير صورة السيارة'),
                  style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF2563EB), fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF93C5FD), width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
            ],
          );
        }

        return InkWell(
          onTap: () => controller.pickCarPhoto(),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF93C5FD).withOpacity(0.5), width: 1.2),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 10),
                Text(
                  _tr('add_car_photo', 'Add Car Photo', 'إضافة صورة للسيارة'),
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13.5, color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 3),
                Text(
                  _tr('car_photo_hint', 'A photo of your car helps suppliers confirm the exact model and compatibility', 'تساعد صورة السيارة الموردين في التأكد من الموديل والهيكل والتوافق بدقة'),
                  style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF64748B)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.2)),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFFF7A00),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                    'pro_tip_step2_desc',
                    'Specifying accurate vehicle year and engine specs guarantees 100% compatible offers from suppliers!',
                    'تحديد سنة الصنع وحجم المحرك بدقة يضمن وصول العروض المتوافقة 100% مع سيارتك!',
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
    );
  }

  Widget _buildTextField(String hint, {TextInputType? keyboardType, TextEditingController? textCtrl}) {
    return TextFormField(
      controller: textCtrl,
      keyboardType: keyboardType,
      style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildMultilineTextField(String hint, {required TextEditingController textCtrl}) {
    return TextFormField(
      controller: textCtrl,
      maxLines: 4,
      style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5, height: 1.4),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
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
            _buildTypeCard(Icons.directions_car_filled, 'Car', _tr('car_type', 'Car', 'سيارة'), controller.selectedVehicleType.value == 'Car'),
            const SizedBox(width: 10),
            _buildTypeCard(Icons.local_shipping_rounded, 'Truck', _tr('truck_type', 'Truck', 'شاحنة'), controller.selectedVehicleType.value == 'Truck'),
            const SizedBox(width: 10),
            _buildTypeCard(Icons.pedal_bike_rounded, 'Bike', _tr('bike_type', 'Motorcycle', 'دراجة'), controller.selectedVehicleType.value == 'Bike'),
          ],
        ));
  }

  Widget _buildTypeCard(IconData icon, String typeKey, String label, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedVehicleType.value = typeKey,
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
              Icon(icon, color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B), size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.cairo(
                  color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCountryLabel(String country) {
    switch (country) {
      case 'Germany':
      case 'ألمانيا (أوروبي)':
      case 'Germany (European)':
        return '🇩🇪  ${_tr('Germany', 'Germany (European)', 'ألمانيا (أوروبي)')}';
      case 'Japan':
      case 'اليابان (آسيوي)':
      case 'Japan (Asian)':
        return '🇯🇵  ${_tr('Japan', 'Japan (Asian)', 'اليابان (آسيوي)')}';
      case 'USA':
      case 'أمريكا (أمريكي)':
      case 'USA (American)':
        return '🇺🇸  ${_tr('USA', 'USA (American)', 'أمريكا (أمريكي)')}';
      case 'South Korea':
      case 'كوريا الجنوبية (آسيوي)':
      case 'South Korea (Asian)':
        return '🇰🇷  ${_tr('South Korea', 'South Korea (Asian)', 'كوريا الجنوبية (آسيوي)')}';
      case 'Italy':
      case 'إيطاليا (أوروبي)':
      case 'Italy (European)':
        return '🇮🇹  ${_tr('Italy', 'Italy (European)', 'إيطاليا (أوروبي)')}';
      case 'France':
      case 'فرنسا (أوروبي)':
      case 'France (European)':
        return '🇫🇷  ${_tr('France', 'France (European)', 'فرنسا (أوروبي)')}';
      case 'UK':
      case 'بريطانيا (بريطاني)':
      case 'UK (British)':
        return '🇬🇧  ${_tr('UK', 'UK (British)', 'بريطانيا (بريطاني)')}';
      case 'China':
      case 'الصين (صيني)':
      case 'China (Chinese)':
        return '🇨🇳  ${_tr('China', 'China (Chinese)', 'الصين (صيني)')}';
      case 'Sweden':
      case 'Sweden (European)':
        return '🇸🇪  ${_tr('Sweden', 'Sweden (European)', 'السويد (أوروبي)')}';
      case 'Spain':
      case 'Spain (European)':
        return '🇪🇸  ${_tr('Spain', 'Spain (European)', 'إسبانيا (أوروبي)')}';
      case 'Czech Republic':
      case 'Czech Republic (European)':
        return '🇨🇿  ${_tr('Czech Republic', 'Czech Republic (European)', 'التشيك (أوروبي)')}';
      case 'India':
      case 'India (Asian)':
        return '🇮🇳  ${_tr('India', 'India (Asian)', 'الهند (آسيوي)')}';
      case 'Malaysia':
      case 'Malaysia (Asian)':
        return '🇲🇾  ${_tr('Malaysia', 'Malaysia (Asian)', 'ماليزيا (آسيوي)')}';
      case 'Russia':
      case 'Russia (European)':
        return '🇷🇺  ${_tr('Russia', 'Russia (European)', 'روسيا (أوروبي)')}';
      case 'Other':
      case 'آخر':
        return '🌐  ${_tr('Other', 'Other', 'آخر')}';
      default:
        return _tr(country, country, country);
    }
  }

  String _formatCategoryLabel(String category) {
    switch (category) {
      case 'Accessories':
        return '⚙️  ${_tr('Accessories', 'Accessories', 'كماليات وإكسسوارات')}';
      case 'Engine Parts':
        return '🔧  ${_tr('Engine Parts', 'Engine Parts', 'قطع المحرك')}';
      case 'Body Parts':
        return '🚗  ${_tr('Body Parts', 'Body Parts', 'الهيكل الخارجي والإنارة')}';
      case 'Brake System':
        return '🛞  ${_tr('Brake System', 'Brake System', 'نظام المكابح (فرامل)')}';
      case 'Suspension':
        return '↕️  ${_tr('Suspension', 'Suspension', 'نظام التعليق والمساعدات')}';
      case 'Electrical':
        return '⚡  ${_tr('Electrical', 'Electrical Parts', 'الكهرباء والإلكترونيات')}';
      case 'Transmission':
        return '⚙️  ${_tr('Transmission', 'Transmission', 'ناقل الحركة والدوران')}';
      case 'Cooling & AC':
        return '❄️  ${_tr('Cooling & AC', 'Cooling & AC', 'نظام التبريد والتكييف')}';
      case 'Filters & Fluids':
        return '🛢️  ${_tr('Filters & Fluids', 'Filters & Fluids', 'فلاتر وزيوت وسوائل')}';
      case 'Oils & Lubricants':
        return '🛢️  ${_tr('Oils & Lubricants', 'Oils & Lubricants', 'الزيوت ومواد التشحيم')}';
      case 'Wheels & Tires':
        return '🔘  ${_tr('Wheels & Tires', 'Wheels & Tires', 'إطارات وجنوط')}';
      default:
        return _tr(category, category, category);
    }
  }

  Widget _buildStyledDropdown<T>({
    required T value,
    required List<T> items,
    required String Function(T) labelFormatter,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(6),
          elevation: 4,
          menuMaxHeight: 340,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFFF7A00), size: 20),
          onChanged: onChanged,
          items: items.map<DropdownMenuItem<T>>((T item) {
            final isSelected = item == value;
            return DropdownMenuItem<T>(
              value: item,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFFF7ED) : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        labelFormatter(item),
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_rounded, size: 16, color: Color(0xFFFF7A00)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    return Obx(() => _buildStyledDropdown<String>(
      value: controller.selectedCountry.value,
      items: controller.manufactureCountries,
      labelFormatter: _formatCountryLabel,
      onChanged: (String? newValue) {
        if (newValue != null) {
          controller.selectedCountry.value = newValue;
          if (!controller.showSeparateBrandOrigin.value) {
            controller.brandOriginCountry.value = newValue;
          }
        }
      },
    ));
  }

  Widget _buildOriginDropdownField() {
    return Obx(() => _buildStyledDropdown<String>(
      value: controller.brandOriginCountry.value,
      items: controller.manufactureCountries,
      labelFormatter: _formatCountryLabel,
      onChanged: (String? newValue) {
        if (newValue != null) {
          controller.brandOriginCountry.value = newValue;
        }
      },
    ));
  }

  Widget _buildCategoryDropdown() {
    return Obx(() {
      final categories = controller.availableCategories.toList();
      final currentValue = categories.contains(controller.selectedCategory.value)
          ? controller.selectedCategory.value
          : (categories.isNotEmpty ? categories.first : controller.selectedCategory.value);
      return _buildStyledDropdown<String>(
        value: currentValue,
        items: categories,
        labelFormatter: _formatCategoryLabel,
        onChanged: (String? newValue) {
          if (newValue != null) {
            controller.selectedCategory.value = newValue;
          }
        },
      );
    });
  }

  Widget _buildFuelTypeSelector() {
    final types = ['Petrol', 'Diesel', 'Hybrid/EV'];
    return Obx(() => Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: types.map((type) {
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
                    child: Center(
                      child: Text(
                        type == 'Petrol' ? _tr('petrol', 'Petrol', 'بنزين') : (type == 'Diesel' ? _tr('diesel', 'Diesel', 'ديزل') : _tr('hybrid_ev', 'Hybrid/EV', 'هجين/كهربائي')),
                        style: GoogleFonts.cairo(
                          color: isSelected ? Colors.white : const Color(0xFF64748B),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          fontSize: 11.5,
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

  /// Says what is missing instead of a silent grey button.
  void _next() {
    final missing = controller.step2Missing;
    if (missing == null) {
      controller.nextStep();
    } else {
      Get.snackbar(
        _tr('incomplete_form', 'Incomplete form', 'بيانات ناقصة'),
        missing,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF0F172A),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
    }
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
                  onPressed: () => controller.previousStep(),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: Text(
                    _tr('back', 'Back', 'رجوع'),
                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Obx(() {
                final isValid = controller.isStep2Valid;
                return SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    // Always tappable: when something is missing, say what instead of a silent grey button.
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isValid ? const Color(0xFFFF7A00) : const Color(0xFFCBD5E1),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _tr('next_step', 'Next Step', 'الخطوة التالية'),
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
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
