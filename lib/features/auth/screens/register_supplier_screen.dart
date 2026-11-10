import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/country_codes.dart';
import '../../../core/utils/phone_validator.dart';
import '../../../core/models/libya_location_model.dart';
import '../../../core/widgets/libya_location_picker.dart';

class RegisterSupplierScreen extends GetView<AuthController> {
  RegisterSupplierScreen({super.key});

  final _companyNameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final rxRegion = ''.obs;
  final rxCity = ''.obs;
  final rxLocationError = RxnString();

  final RxList<String> selectedSpecializations = <String>[].obs;

  final rxPhoneCode = '+218'.obs;
  final rxWhatsappCode = '+218'.obs;
  final rxObscurePassword = true.obs;
  final rxObscureConfirmPassword = true.obs;

  void _showCountryPicker(BuildContext context, RxString rxSelectedCode) {
    final searchController = TextEditingController();
    final RxList<Country> filteredCountries = RxList<Country>(countriesList);

    searchController.addListener(() {
      final query = searchController.text.trim().toLowerCase();
      if (query.isEmpty) {
        filteredCountries.assignAll(countriesList);
      } else {
        filteredCountries.assignAll(countriesList.where((country) {
          return country.name.toLowerCase().contains(query) ||
              country.code.toLowerCase().contains(query);
        }).toList());
      }
    });

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white,
        elevation: 8,
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxHeight: Get.height * 0.65,
            maxWidth: 400,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'رمز الدولة (Country Code)',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF64748B)),
                    ),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: searchController,
                autofocus: true,
                style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A)),
                decoration: InputDecoration(
                  hintText: 'ابحث عن الدولة أو الرمز...',
                  hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 18),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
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
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Obx(() {
                  if (filteredCountries.isEmpty) {
                    return Center(
                      child: Text(
                        'لا توجد نتائج',
                        style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filteredCountries.length,
                    itemBuilder: (context, index) {
                      final country = filteredCountries[index];
                      final isSelected = rxSelectedCode.value == country.code;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                          leading: Text(country.flag, style: const TextStyle(fontSize: 20)),
                          title: Text(
                            '${country.name} (${country.code})',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFFFF7A00))
                              : null,
                          onTap: () {
                            rxSelectedCode.value = country.code;
                            Get.back();
                          },
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountryDropdown(RxString rxSelectedCode, BuildContext context) {
    return Obx(() {
      final selectedCountry = countriesList.firstWhere(
        (c) => c.code == rxSelectedCode.value,
        orElse: () => const Country(name: 'Libya', code: '+218', flag: '🇱🇾'),
      );

      return GestureDetector(
        onTap: () => _showCountryPicker(context, rxSelectedCode),
        child: Container(
          margin: const EdgeInsetsDirectional.only(start: 4, end: 8, top: 4, bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${selectedCountry.flag} ${selectedCountry.code}',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B), size: 16),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFF0F172A),
                size: 18,
              ),
            ),
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Spurgo',
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: const Color(0xFFFF7A00),
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFE2E8F0),
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step Progress Badge Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storefront_rounded, size: 14, color: Color(0xFFFF7A00)),
                  const SizedBox(width: 6),
                  Text(
                    'حساب مورد (تاجر / موزع)',
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFC2410C),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Headline Section
            Text(
              'join_as_supplier'.tr,
              style: GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'supplier_onboarding_desc'.tr,
              style: GoogleFonts.cairo(
                fontSize: 13,
                color: const Color(0xFF64748B),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 20),

            // Section 1: Company Details Container
            _buildSection(
              title: 'company_details'.tr,
              icon: Icons.storefront_rounded,
              children: [
                _buildLabel('company_name_label'.tr, isRequired: true),
                _buildTextField(
                  hint: 'company_name_hint'.tr,
                  controller: _companyNameController,
                  leadingIcon: Icons.business_rounded,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Section 2: Specializations Container
            _buildSection(
              title: 'specializations_label'.tr,
              icon: Icons.tune_rounded,
              isRequired: true,
              children: [
                Text(
                  'specializations_desc'.tr,
                  style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                Obx(() => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'specialization_german'.tr,
                        'specialization_japanese'.tr,
                        'specialization_korean'.tr,
                        'specialization_american'.tr,
                        'specialization_european'.tr,
                        'specialization_luxury'.tr,
                        'specialization_heavy'.tr,
                      ].map((spec) {
                        final isSelected = selectedSpecializations.contains(spec);
                        return FilterChip(
                          label: Text(spec),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) {
                              selectedSpecializations.add(spec);
                            } else {
                              selectedSpecializations.remove(spec);
                            }
                          },
                          backgroundColor: const Color(0xFFF1F5F9),
                          selectedColor: const Color(0xFFFFF7ED),
                          checkmarkColor: const Color(0xFFFF7A00),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFCBD5E1),
                            ),
                          ),
                          labelStyle: GoogleFonts.cairo(
                            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF334155),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            fontSize: 11,
                          ),
                        );
                      }).toList(),
                    )),
              ],
            ),

            const SizedBox(height: 16),

            // Section 3: Contact & Auth Info Container
            _buildSection(
              title: 'basic_contact_info'.tr,
              icon: Icons.contact_page_rounded,
              children: [
                _buildLabel('full_name_label'.tr, isRequired: true),
                _buildTextField(
                  hint: 'full_name_hint'.tr,
                  controller: _fullNameController,
                  leadingIcon: Icons.person_outline_rounded,
                ),

                const SizedBox(height: 16),
                _buildLabel('business_email_label'.tr, isRequired: true),
                _buildTextField(
                  hint: 'business_email_hint'.tr,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  leadingIcon: Icons.mail_outline_rounded,
                ),

                const SizedBox(height: 16),
                _buildLabel('phone_number_label'.tr, isRequired: true),
                _buildTextField(
                  hint: 'phone_number_hint'.tr,
                  controller: _phoneController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  prefixIcon: _buildCountryDropdown(rxPhoneCode, context),
                ),

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLabel('whatsapp_label'.tr),
                    GestureDetector(
                      onTap: () {
                        _whatsappController.text = _phoneController.text;
                        rxWhatsappCode.value = rxPhoneCode.value;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.copy_rounded, size: 11, color: Color(0xFFFF7A00)),
                            const SizedBox(width: 4),
                            Text(
                              'same_as_phone'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 10,
                                color: const Color(0xFFFF7A00),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _buildTextField(
                  hint: 'phone_number_hint'.tr,
                  controller: _whatsappController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  prefixIcon: _buildCountryDropdown(rxWhatsappCode, context),
                ),

                const SizedBox(height: 16),
                _buildLabel('password_label'.tr, isRequired: true),
                _buildTextField(
                  hint: 'password_hint'.tr,
                  isPassword: true,
                  rxObscure: rxObscurePassword,
                  controller: _passwordController,
                  leadingIcon: Icons.lock_outline_rounded,
                ),

                const SizedBox(height: 16),
                _buildLabel('confirm_password_label'.tr, isRequired: true),
                _buildTextField(
                  hint: 'confirm_password_hint'.tr,
                  isPassword: true,
                  rxObscure: rxObscureConfirmPassword,
                  controller: _confirmPasswordController,
                  leadingIcon: Icons.lock_reset_rounded,
                ),

                const SizedBox(height: 16),
                _buildLabel('location_label'.tr, isRequired: true),
                const SizedBox(height: 6),
                Obx(() {
                  final initialLoc = (rxRegion.value.isNotEmpty && rxCity.value.isNotEmpty)
                      ? LibyaLocation(regionId: rxRegion.value, cityId: rxCity.value)
                      : null;
                  return LibyaLocationPicker(
                    initialValue: initialLoc,
                    isRequired: true,
                    errorText: rxLocationError.value,
                    onChanged: (loc) {
                      if (loc != null) {
                        rxRegion.value = loc.regionId;
                        rxCity.value = loc.cityId;
                        rxLocationError.value = null;
                      } else {
                        rxRegion.value = '';
                        rxCity.value = '';
                      }
                    },
                  );
                }),
              ],
            ),

            const SizedBox(height: 24),

            // Submit Supplier Account Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Obx(() => ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            final emailVal = _emailController.text.trim();
                            final phoneVal = _phoneController.text.trim();
                            final passwordVal = _passwordController.text;
                            final confirmPasswordVal = _confirmPasswordController.text;

                            if (_companyNameController.text.trim().isEmpty ||
                                _fullNameController.text.trim().isEmpty ||
                                emailVal.isEmpty ||
                                phoneVal.isEmpty ||
                                passwordVal.isEmpty ||
                                confirmPasswordVal.isEmpty) {
                              Get.snackbar(
                                'required_fields'.tr,
                                'required_fields_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }

                            if (passwordVal != confirmPasswordVal) {
                              Get.snackbar(
                                'passwords_do_not_match'.tr,
                                'passwords_do_not_match_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }

                            if (rxRegion.value.isEmpty || rxCity.value.isEmpty) {
                              rxLocationError.value = 'required_fields_desc'.tr;
                              Get.snackbar(
                                'required_fields'.tr,
                                'required_fields_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }

                            if (!GetUtils.isEmail(emailVal)) {
                              Get.snackbar(
                                'invalid_email'.tr,
                                'invalid_email_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }

                            if (passwordVal.length < 6) {
                              Get.snackbar(
                                'invalid_password'.tr,
                                'invalid_password_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }

                            final phoneError = PhoneValidator.validate(rxPhoneCode.value, phoneVal);
                            if (phoneError != null) {
                              Get.snackbar(
                                'invalid_phone'.tr,
                                phoneError,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }

                            final whatsappVal = _whatsappController.text.trim();
                            if (whatsappVal.isNotEmpty) {
                              final whatsappError = PhoneValidator.validate(rxWhatsappCode.value, whatsappVal);
                              if (whatsappError != null) {
                                Get.snackbar(
                                  'invalid_phone'.tr,
                                  'WhatsApp: $whatsappError',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: const Color(0xFFEF4444),
                                  colorText: Colors.white,
                                );
                                return;
                              }
                            }

                            if (selectedSpecializations.isEmpty) {
                              Get.snackbar(
                                'select_specialization_title'.tr,
                                'select_specialization_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }

                            final fullPhone = rxPhoneCode.value + _phoneController.text.trim();
                            final fullWhatsapp = _whatsappController.text.trim().isEmpty
                                ? ''
                                : (rxWhatsappCode.value + _whatsappController.text.trim());

                            controller.register({
                              'fullName': _fullNameController.text.trim(),
                              'email': _emailController.text.trim(),
                              'password': _passwordController.text,
                              'phoneNumber': fullPhone,
                              'whatsapp': fullWhatsapp,
                              'companyName': _companyNameController.text.trim(),
                              'taxId': '',
                              'region': rxRegion.value,
                              'city': rxCity.value,
                              'address': '',
                              'specializations': selectedSpecializations.join(','),
                              'role': 'supplier',
                            });
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'create_account'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ],
                          ),
                  )),
            ),

            const SizedBox(height: 18),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'already_have_account'.tr,
                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.login),
                    child: Text(
                      'sign_in'.tr,
                      style: GoogleFonts.cairo(
                        color: const Color(0xFFFF7A00),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Secure Registration Guarantee Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_rounded, color: Color(0xFFFF7A00), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'secure_registration'.tr,
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF9A3412),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'secure_registration_desc'.tr,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: const Color(0xFF9A3412).withOpacity(0.85),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Terms and Privacy Footer
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text.rich(
                  TextSpan(
                    style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B), height: 1.5),
                    children: [
                      TextSpan(text: '${'by_signing_up_agree'.tr} '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.terms),
                          child: Text(
                            'terms_of_service'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: const Color(0xFF0F172A),
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                      TextSpan(text: ' ${'and_conjunction'.tr} '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.privacy),
                          child: Text(
                            'privacy_policy'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: const Color(0xFF0F172A),
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    bool isRequired = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(icon, color: const Color(0xFFFF7A00), size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              if (isRequired)
                Text(
                  ' *',
                  style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontWeight: FontWeight.bold),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {double fontSize = 12, bool isRequired = false}) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: RichText(
          text: TextSpan(
            text: text,
            style: GoogleFonts.cairo(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    TextEditingController? controller,
    bool isPassword = false,
    RxBool? rxObscure,
    IconData? leadingIcon,
    Widget? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool isFilled = false,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final effectivePrefix = prefixIcon ??
        (leadingIcon != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(leadingIcon, color: const Color(0xFF94A3B8), size: 18),
              )
            : null);

    if (isPassword) {
      final obscureObs = rxObscure ?? rxObscurePassword;
      return Obx(() => TextField(
            controller: controller,
            obscureText: obscureObs.value,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
              filled: true,
              fillColor: isFilled ? const Color(0xFFF8FAFC) : Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              prefixIcon: effectivePrefix,
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureObs.value ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: const Color(0xFF94A3B8),
                  size: 18,
                ),
                onPressed: () {
                  obscureObs.value = !obscureObs.value;
                },
              ),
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
          ));
    }

    return TextField(
      controller: controller,
      obscureText: false,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
        filled: true,
        fillColor: isFilled ? const Color(0xFFF8FAFC) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        prefixIcon: effectivePrefix,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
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
}
