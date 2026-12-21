import 'package:flutter/gestures.dart';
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
import '../../../core/widgets/country_code_picker_dialog.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/web/web_shell.dart';
import '../../../core/widgets/spurgo_back_button.dart';

class RegisterSupplierScreen extends StatefulWidget {
  const RegisterSupplierScreen({super.key});

  @override
  State<RegisterSupplierScreen> createState() => _RegisterSupplierScreenState();
}

class _RegisterSupplierScreenState extends State<RegisterSupplierScreen> {
  final controller = Get.find<AuthController>();

  final _companyNameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Supplier account sub-type: 'shop' (محل) | 'workshop' (ورشة) | 'scrapyard' (رابش)
  final rxSupplierType = 'shop'.obs;

  final rxRegion = ''.obs;
  final rxCity = ''.obs;
  final rxLocationError = RxnString();
  final RxList<String> selectedSpecializations = <String>[].obs;
  final RxList<String> selectedWorkshopSpecialities = <String>[].obs;

  final rxPhoneCode = '+218'.obs;
  final rxWhatsappCode = '+218'.obs;
  final rxObscurePassword = true.obs;
  final rxObscureConfirmPassword = true.obs;

  final _phoneFocusNode = FocusNode();
  final _whatsappFocusNode = FocusNode();
  final _rxPhoneFocused = false.obs;
  final _rxWhatsappFocused = false.obs;
  TapGestureRecognizer? _termsRecognizer;
  TapGestureRecognizer? _privacyRecognizer;

  TapGestureRecognizer get _termsTap =>
      _termsRecognizer ??= TapGestureRecognizer()..onTap = () => Get.toNamed(AppRoutes.terms);

  TapGestureRecognizer get _privacyTap =>
      _privacyRecognizer ??= TapGestureRecognizer()..onTap = () => Get.toNamed(AppRoutes.privacy);

  @override
  void initState() {
    super.initState();
    _phoneFocusNode.addListener(() => _rxPhoneFocused.value = _phoneFocusNode.hasFocus);
    _whatsappFocusNode.addListener(() => _rxWhatsappFocused.value = _whatsappFocusNode.hasFocus);
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneFocusNode.dispose();
    _whatsappFocusNode.dispose();
    _termsRecognizer?.dispose();
    _privacyRecognizer?.dispose();
    super.dispose();
  }

  Future<void> _showCountryPicker(BuildContext context, RxString rxSelectedCode) async {
    FocusScope.of(context).unfocus();
    final picked = await showCountryCodePickerDialog(
      context,
      currentCode: rxSelectedCode.value,
    );
    if (picked != null && mounted) {
      rxSelectedCode.value = picked;
    }
  }

  Widget _buildLtrPhoneField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required RxBool rxFocused,
    required RxString rxCode,
    required String hint,
    required BuildContext context,
  }) {
    final textField = TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      textAlign: TextAlign.left,
      textAlignVertical: TextAlignVertical.center,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: GoogleFonts.cairo(
        fontSize: 13.5,
        color: const Color(0xFF0F172A),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.1,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(
          color: const Color(0xFF94A3B8),
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.1,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Obx(() {
        final isFocused = rxFocused.value;
        final look = AuthLook.of(context);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 48,
          decoration: BoxDecoration(
            color: look.fill,
            borderRadius: BorderRadius.circular(look.radius),
            border: Border.all(
              color: isFocused ? look.accent : look.line,
              width: isFocused ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Fixed-height Country Code Picker (left side in LTR)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showCountryPicker(context, rxCode),
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(5)),
                  child: Container(
                    height: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: look.minimal ? const Color(0xFFF6F2EB) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.horizontal(left: Radius.circular(look.radius - 1)),
                    ),
                    child: Obx(() {
                      final selectedCountry = countriesList.firstWhere(
                        (c) => c.code == rxCode.value,
                        orElse: () => const Country(name: 'Libya', code: '+218', flag: '🇱🇾'),
                      );
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            selectedCountry.flag,
                            style: const TextStyle(fontSize: 16, height: 1.0),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            selectedCountry.code,
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF64748B),
                            size: 16,
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
              Container(width: 1, height: 24, color: const Color(0xFFE2E8F0)),
              Expanded(child: textField),
            ],
          ),
        );
      }),
    );
  }

  void _showError(String title, String message) {
    AppSnackbar.error(message, title: title);
  }

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  String _t(String ar, String en) => _isAr ? ar : en;

  void _handleSubmit() {
    FocusScope.of(context).unfocus();

    final type = rxSupplierType.value;
    final emailVal = _emailController.text.trim();
    final phoneVal = _phoneController.text.trim();
    final passwordVal = _passwordController.text;
    final confirmPasswordVal = _confirmPasswordController.text;

    if (_companyNameController.text.trim().isEmpty ||
        _fullNameController.text.trim().isEmpty ||
        phoneVal.isEmpty ||
        passwordVal.isEmpty ||
        confirmPasswordVal.isEmpty) {
      _showError('required_fields'.tr, 'required_fields_desc'.tr);
      return;
    }

    if (passwordVal != confirmPasswordVal) {
      _showError('passwords_do_not_match'.tr, 'passwords_do_not_match_desc'.tr);
      return;
    }

    if (rxRegion.value.isEmpty || rxCity.value.isEmpty) {
      rxLocationError.value = 'required_fields_desc'.tr;
      _showError('required_fields'.tr, 'required_fields_desc'.tr);
      return;
    }

    if (emailVal.isNotEmpty && !GetUtils.isEmail(emailVal)) {
      _showError('invalid_email'.tr, 'invalid_email_desc'.tr);
      return;
    }

    if (passwordVal.length < 6) {
      _showError('invalid_password'.tr, 'invalid_password_desc'.tr);
      return;
    }

    final phoneError = PhoneValidator.validate(rxPhoneCode.value, phoneVal);
    if (phoneError != null) {
      _showError('invalid_phone'.tr, phoneError);
      return;
    }

    final whatsappVal = _whatsappController.text.trim();
    if (whatsappVal.isNotEmpty) {
      final whatsappError =
          PhoneValidator.validate(rxWhatsappCode.value, whatsappVal);
      if (whatsappError != null) {
        _showError('invalid_phone'.tr, 'WhatsApp: $whatsappError');
        return;
      }
    }

    if (type == 'workshop' && selectedWorkshopSpecialities.isEmpty) {
      _showError(
        _t('تخصص الورشة مطلوب', 'Workshop speciality required'),
        _t('يرجى اختيار تخصص واحد على الأقل للورشة.',
            'Please select at least one workshop speciality.'),
      );
      return;
    }

    if (type != 'workshop' && selectedSpecializations.isEmpty) {
      _showError(
        'select_specialization_title'.tr,
        'select_specialization_desc'.tr,
      );
      return;
    }

    final fullPhone = rxPhoneCode.value + phoneVal;
    final fullWhatsapp =
        whatsappVal.isEmpty ? '' : (rxWhatsappCode.value + whatsappVal);

    final specsList = type == 'workshop'
        ? selectedWorkshopSpecialities
        : selectedSpecializations;

    controller.register({
      'fullName': _fullNameController.text.trim(),
      if (emailVal.isNotEmpty) 'email': emailVal,
      'password': passwordVal,
      'phoneNumber': fullPhone,
      'whatsapp': fullWhatsapp,
      'supplierType': type,
      'companyName': _companyNameController.text.trim(),
      'taxId': '',
      'region': rxRegion.value,
      'city': rxCity.value,
      'address': '',
      'specializations': specsList.join(','),
      'role': 'supplier',
    });
  }

  @override
  Widget build(BuildContext context) {
    final look = AuthLook.of(context);
    final isRtl = Get.locale?.languageCode == 'ar';

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: look.page,
        appBar: look.minimal ? null : AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 56,
          leading: const SpurgoBackButton(),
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
        body: SafeArea(
          child: look.withPhoto('signup_supplier.jpg', SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(),
            padding: look.formPadding(const EdgeInsets.fromLTRB(16, 18, 16, 28)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Summary Card
                Container(
                  width: double.infinity,
                  padding: look.minimal ? const EdgeInsets.only(bottom: 10) : const EdgeInsets.all(16),
                  decoration: look.minimal ? null : BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!look.minimal) Container(
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(Icons.storefront_rounded, size: 14, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              'حساب مورد (تاجر / موزع)',
                              strutStyle: const StrutStyle(fontSize: 11, height: 1.0, forceStrutHeight: true),
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!look.minimal) const SizedBox(height: 10),
                      Text(
                        'join_as_supplier'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: look.minimal ? 32 : 21,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF0F172A),
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'supplier_onboarding_desc'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: look.minimal ? 15 : 12.5,
                          color: const Color(0xFF64748B),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Section 0: Supplier Account Type Selector (محل / ورشة / رابش)
                _buildSection(
                  title: _t('نوع الحساب التجاري', 'Supplier Account Type'),
                  icon: Icons.category_rounded,
                  isRequired: true,
                  children: [
                    Obx(() {
                      final active = rxSupplierType.value;
                      return Row(
                        children: [
                          Expanded(
                            child: _buildTypeCard(
                              id: 'shop',
                              title: _t('محل', 'Shop'),
                              subtitle: _t('قطع غيار', 'Auto parts'),
                              icon: Icons.storefront_rounded,
                              selected: active == 'shop',
                              onTap: () => rxSupplierType.value = 'shop',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTypeCard(
                              id: 'workshop',
                              title: _t('ورشة', 'Workshop'),
                              subtitle: _t('صيانة وتصليح', 'Repair'),
                              icon: Icons.build_rounded,
                              selected: active == 'workshop',
                              onTap: () => rxSupplierType.value = 'workshop',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTypeCard(
                              id: 'scrapyard',
                              title: _t('رابش', 'Scrapyard'),
                              subtitle: _t('تشليح سيارات', 'Salvage'),
                              icon: Icons.directions_car_filled_rounded,
                              selected: active == 'scrapyard',
                              onTap: () => rxSupplierType.value = 'scrapyard',
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),

                const SizedBox(height: 14),

                // Section 1: Business Details (dynamic title per type)
                Obx(() {
                  final type = rxSupplierType.value;
                  final nameLabel = switch (type) {
                    'workshop' => _t('اسم الورشة', 'Workshop Name'),
                    'scrapyard' => _t('اسم الرابش', 'Scrapyard Name'),
                    _ => 'company_name_label'.tr,
                  };
                  final nameHint = switch (type) {
                    'workshop' => _t('مثال: ورشة الأمانة لصيانة السيارات', 'e.g. Al-Amana Auto Workshop'),
                    'scrapyard' => _t('مثال: رابش النجمة للتشليح', 'e.g. Al-Najma Car Salvage'),
                    _ => 'company_name_hint'.tr,
                  };
                  return _buildSection(
                    title: switch (type) {
                      'workshop' => _t('بيانات الورشة', 'Workshop Details'),
                      'scrapyard' => _t('بيانات الرابش', 'Scrapyard Details'),
                      _ => 'company_details'.tr,
                    },
                    icon: switch (type) {
                      'workshop' => Icons.build_rounded,
                      'scrapyard' => Icons.directions_car_filled_rounded,
                      _ => Icons.storefront_rounded,
                    },
                    children: [
                      _buildLabel(nameLabel, isRequired: true),
                      _buildTextField(
                        hint: nameHint,
                        controller: _companyNameController,
                        leadingIcon: Icons.business_rounded,
                      ),
                    ],
                  );
                }),

                const SizedBox(height: 14),

                // Section 2: Specializations (Workshop specialities or Shop/Scrapyard vehicle types)
                Obx(() {
                  if (rxSupplierType.value == 'workshop') {
                    return _buildWorkshopSpecialitySection();
                  }
                  return _buildShopSpecializationsSection(isRequired: true);
                }),

                const SizedBox(height: 14),

                // Section 3: Contact & Auth Info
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

                    const SizedBox(height: 14),
                    _buildLabel('${'business_email_label'.tr} (${'optional'.tr})', isRequired: false),
                    _buildTextField(
                      hint: 'business_email_hint'.tr,
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailController,
                      leadingIcon: Icons.mail_outline_rounded,
                    ),

                    const SizedBox(height: 14),
                    _buildLabel('phone_number_label'.tr, isRequired: true),
                    _buildLtrPhoneField(
                      controller: _phoneController,
                      focusNode: _phoneFocusNode,
                      rxFocused: _rxPhoneFocused,
                      rxCode: rxPhoneCode,
                      hint: '91 234 5678',
                      context: context,
                    ),

                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildLabel('whatsapp_label'.tr, bottomPadding: 0),
                          InkWell(
                            onTap: () {
                              _whatsappController.text = _phoneController.text;
                              rxWhatsappCode.value = rxPhoneCode.value;
                            },
                            borderRadius: BorderRadius.circular(3),
                            child: Container(
                              height: 26,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: look.minimal ? Colors.white : const Color(0xFFFF7A00),
                                border: look.minimal ? Border.all(color: look.line) : null,
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.copy_rounded, size: 11, color: look.minimal ? look.accent : Colors.white),
                                  const SizedBox(width: 4),
                                  Text(
                                    'same_as_phone'.tr,
                                    strutStyle: const StrutStyle(fontSize: 10.5, height: 1.0, forceStrutHeight: true),
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      color: look.minimal ? look.accent : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildLtrPhoneField(
                      controller: _whatsappController,
                      focusNode: _whatsappFocusNode,
                      rxFocused: _rxWhatsappFocused,
                      rxCode: rxWhatsappCode,
                      hint: '91 234 5678',
                      context: context,
                    ),

                    const SizedBox(height: 14),
                    _buildLabel('password_label'.tr, isRequired: true),
                    _buildTextField(
                      hint: 'password_hint'.tr,
                      isPassword: true,
                      rxObscure: rxObscurePassword,
                      controller: _passwordController,
                      leadingIcon: Icons.lock_outline_rounded,
                    ),

                    const SizedBox(height: 14),
                    _buildLabel('confirm_password_label'.tr, isRequired: true),
                    _buildTextField(
                      hint: 'confirm_password_hint'.tr,
                      isPassword: true,
                      rxObscure: rxObscureConfirmPassword,
                      controller: _confirmPasswordController,
                      leadingIcon: Icons.lock_reset_rounded,
                      textInputAction: TextInputAction.done,
                    ),

                    const SizedBox(height: 14),
                    _buildLabel('location_label'.tr, isRequired: true),
                    const SizedBox(height: 2),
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

                const SizedBox(height: 20),

                // Submit Supplier Account Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: Obx(() {
                    final busy = controller.isLoading.value;
                    return ElevatedButton(
                      onPressed: busy ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        disabledBackgroundColor: const Color(0xFFFF7A00).withOpacity(0.6),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(look.minimal ? 28 : 8),
                        ),
                      ),
                      child: busy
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
                                    height: 1.1,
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
                    );
                  }),
                ),

                const SizedBox(height: 16),

                // Sign In Row
                SizedBox(
                  height: 28,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'already_have_account'.tr,
                        style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 13),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Get.toNamed(AppRoutes.login),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Text(
                            'sign_in'.tr,
                            style: GoogleFonts.cairo(
                              color: look.accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Secure Registration Guarantee Card
                if (!look.minimal) Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: const Color(0xFFFED7AA)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(Icons.shield_rounded, color: Colors.white, size: 19),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'secure_registration'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF9A3412),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'secure_registration_desc'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF9A3412).withOpacity(0.85),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Terms and Privacy Footer (pure TextSpans for exact baseline alignment)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text.rich(
                      TextSpan(
                        style: GoogleFonts.cairo(
                          fontSize: look.minimal ? 12 : 10.5,
                          color: const Color(0xFF64748B),
                          height: 1.5,
                        ),
                        children: [
                          TextSpan(text: '${'by_signing_up_agree'.tr} '),
                          TextSpan(
                            text: 'terms_of_service'.tr,
                            recognizer: _termsTap,
                            style: GoogleFonts.cairo(
                              fontSize: look.minimal ? 12 : 10.5,
                              color: const Color(0xFF0F172A),
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: const Color(0xFF94A3B8),
                            ),
                          ),
                          TextSpan(text: ' ${'and_conjunction'.tr} '),
                          TextSpan(
                            text: 'privacy_policy'.tr,
                            recognizer: _privacyTap,
                            style: GoogleFonts.cairo(
                              fontSize: look.minimal ? 12 : 10.5,
                              color: const Color(0xFF0F172A),
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ),
      ),
    );
  }

  Widget _buildTypeCard({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final look = AuthLook.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? look.tint : look.fill,
          borderRadius: BorderRadius.circular(look.radius),
          border: Border.all(
            color: selected ? look.picked : look.line,
            width: selected || look.minimal ? 1.5 : 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFFF7A00)
                    : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(look.minimal ? 10 : 5),
              ),
              child: Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected
                    ? look.accent
                    : const Color(0xFF0F172A),
                height: 1.15,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopSpecializationsSection({required bool isRequired}) {
    final specs = [
      'specialization_german'.tr,
      'specialization_japanese'.tr,
      'specialization_korean'.tr,
      'specialization_american'.tr,
      'specialization_european'.tr,
      'specialization_luxury'.tr,
      'specialization_heavy'.tr,
    ];
    return _buildMultiSelectSection(
      title: 'specializations_label'.tr,
      subtitle: 'specializations_desc'.tr,
      icon: Icons.tune_rounded,
      isRequired: isRequired,
      options: specs,
      selectedList: selectedSpecializations,
    );
  }

  Widget _buildWorkshopSpecialitySection() {
    final workshopSpecs = _isAr
        ? const [
            'ميكانيك عام',
            'كهرباء سيارات',
            'سمكرة ودهان',
            'تكييف سيارات',
            'فحص كمبيوتر',
            'عفشة وميزان',
            'ناقل حركة (جير)',
            'إطارات وزيوت',
          ]
        : const [
            'General Mechanics',
            'Auto Electrical',
            'Body & Paint',
            'Car A/C',
            'Computer Diagnostics',
            'Suspension & Alignment',
            'Transmission',
            'Tires & Oil',
          ];
    return _buildMultiSelectSection(
      title: _t('تخصص الورشة', 'Workshop Speciality'),
      subtitle: _t(
        'اختر خدمات الصيانة والتصليح التي تقدمها ورشتك.',
        'Select the repair and maintenance services your workshop provides.',
      ),
      icon: Icons.handyman_rounded,
      isRequired: true,
      options: workshopSpecs,
      selectedList: selectedWorkshopSpecialities,
    );
  }

  Widget _buildMultiSelectSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isRequired,
    required List<String> options,
    required RxList<String> selectedList,
  }) {
    final look = AuthLook.of(context);
    return _buildSection(
      title: title,
      icon: icon,
      isRequired: isRequired,
      trailing: Obx(() => selectedList.isEmpty
          ? const SizedBox.shrink()
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: look.tint,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: look.minimal ? look.line : const Color(0xFFFFEDD5)),
              ),
              child: Text(
                '${selectedList.length} ${_t('محدد', 'selected')}',
                style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: look.accent,
                ),
              ),
            )),
      children: [
        Text(
          subtitle,
          style: GoogleFonts.cairo(
            fontSize: 11.5,
            color: const Color(0xFF64748B),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          Widget buildTile(String item) {
            final isSelected = selectedList.contains(item);
            return InkWell(
              onTap: () {
                if (isSelected) {
                  selectedList.remove(item);
                } else {
                  selectedList.add(item);
                }
              },
              borderRadius: BorderRadius.circular(6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? look.tint
                      : look.fill,
                  borderRadius: BorderRadius.circular(look.radius),
                  border: Border.all(
                    color: isSelected
                        ? look.picked
                        : look.line,
                    width: isSelected || look.minimal ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 16,
                      color: isSelected
                          ? const Color(0xFFFF7A00)
                          : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        item,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: isSelected
                              ? look.minimal ? look.accent : const Color(0xFFC2410C)
                              : const Color(0xFF334155),
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 11.5,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final rows = <Widget>[];
          for (int i = 0; i < options.length; i += 2) {
            if (i > 0) rows.add(const SizedBox(height: 8));
            if (i + 1 < options.length) {
              rows.add(Row(
                children: [
                  Expanded(child: buildTile(options[i])),
                  const SizedBox(width: 8),
                  Expanded(child: buildTile(options[i + 1])),
                ],
              ));
            } else {
              rows.add(buildTile(options[i]));
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );
        }),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    bool isRequired = false,
    Widget? trailing,
  }) {
    final look = AuthLook.of(context);
    return Container(
      width: double.infinity,
      padding: look.minimal ? const EdgeInsets.all(28) : const EdgeInsets.all(16),
      decoration: look.minimal ? AuthLook.webCard : BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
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
              if (!look.minimal) ...[Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10)],
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: GoogleFonts.cairo(
                          fontSize: look.minimal ? 17 : 14,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          height: 1.2,
                        ),
                      ),
                    ),
                    if (isRequired)
                      Text(
                        ' *',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFFEF4444),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          SizedBox(height: look.minimal ? 18 : 12),
          if (!look.minimal) ...const [Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)), SizedBox(height: 14)],
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(
    String text, {
    double fontSize = 12,
    bool isRequired = false,
    double bottomPadding = 6,
  }) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: RichText(
          text: TextSpan(
            text: text,
            style: GoogleFonts.cairo(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
              height: 1.2,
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

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    final look = AuthLook.of(context);
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
      filled: true,
      fillColor: look.fill,
      hoverColor: look.minimal ? Colors.transparent : null,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: look.minimal ? 17 : 13),
      prefixIcon: prefixIcon,
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(look.radius),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(look.radius),
        borderSide: BorderSide(color: look.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(look.radius),
        borderSide: BorderSide(color: look.accent, width: 1.5),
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
    TextInputAction textInputAction = TextInputAction.next,
    List<TextInputFormatter>? inputFormatters,
    bool forceLtr = false,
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
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.w600,
            ),
            decoration: _inputDecoration(
              hint: hint,
              prefixIcon: effectivePrefix,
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
            ),
          ));
    }

    return TextField(
      controller: controller,
      obscureText: false,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textDirection: forceLtr ? TextDirection.ltr : null,
      textAlign: forceLtr ? TextAlign.end : TextAlign.start,
      inputFormatters: inputFormatters,
      style: GoogleFonts.cairo(
        fontSize: 13,
        color: const Color(0xFF0F172A),
        fontWeight: FontWeight.w600,
      ),
      decoration: _inputDecoration(
        hint: hint,
        prefixIcon: effectivePrefix,
      ),
    );
  }
}
