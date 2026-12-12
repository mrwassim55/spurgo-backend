import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/country_codes.dart';
import '../../../core/utils/phone_validator.dart';
import '../../../core/models/libya_location_model.dart';
import '../../../core/widgets/libya_location_picker.dart';
import '../../../core/widgets/country_code_picker_dialog.dart';

Map<String, String> parsePhoneNumber(String? fullNumber) {
  if (fullNumber == null || fullNumber.isEmpty) {
    return {'code': '+218', 'number': ''};
  }
  final sortedCountries = List<Country>.from(countriesList);
  sortedCountries.sort((a, b) => b.code.length.compareTo(a.code.length));
  
  for (var country in sortedCountries) {
    final code = country.code;
    if (fullNumber.startsWith(code)) {
      return {
        'code': code,
        'number': fullNumber.substring(code.length),
      };
    }
  }
  
  if (fullNumber.startsWith('00218')) {
    return {
      'code': '+218',
      'number': fullNumber.substring(5),
    };
  }
  
  return {
    'code': '+218',
    'number': fullNumber,
  };
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthController authController = Get.find<AuthController>();
  final ProfileController profileController = Get.find<ProfileController>();

  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _companyNameController;

  String? _selectedRegionId;
  String? _selectedCityId;
  String? _locationError;

  String? _avatarUrl;
  bool _isUploading = false;

  String _phoneCode = '+218';
  String _whatsappCode = '+218';
  final List<String> _selectedSpecializations = <String>[];
  FocusNode? _phoneFocusNode;
  FocusNode? _whatsappFocusNode;

  FocusNode get _phoneFocus =>
      _phoneFocusNode ??= FocusNode()..addListener(_onPhoneFocusChanged);

  FocusNode get _whatsappFocus =>
      _whatsappFocusNode ??= FocusNode()..addListener(_onPhoneFocusChanged);

  void _onPhoneFocusChanged() {
    if (mounted) setState(() {});
  }

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  Future<void> _showCountryPicker(
    BuildContext context,
    String currentCode,
    ValueChanged<String> onChanged,
  ) async {
    FocusScope.of(context).unfocus();
    final picked = await showCountryCodePickerDialog(
      context,
      currentCode: currentCode,
    );
    if (picked != null && mounted) {
      onChanged(picked);
    }
  }

  Widget _buildLtrPhoneField({
    required BuildContext context,
    required TextEditingController controller,
    required FocusNode focusNode,
    required String code,
    required String hint,
    required ValueChanged<String> onCodeChanged,
  }) {
    final isFocused = focusNode.hasFocus;
    final selectedCountry = countriesList.firstWhere(
      (c) => c.code == code,
      orElse: () => const Country(name: 'Libya', code: '+218', flag: '🇱🇾'),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isFocused ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
            width: isFocused ? 1.5 : 1.2,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _showCountryPicker(context, code, onCodeChanged),
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(5)),
                child: Container(
                  height: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(5)),
                  ),
                  child: Row(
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
                  ),
                ),
              ),
            ),
            Container(width: 1, height: 24, color: const Color(0xFFE2E8F0)),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                keyboardType: TextInputType.phone,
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final user = authController.currentUser.value;

    _fullNameController = TextEditingController(text: user?.fullName ?? '');
    
    final parsedPhone = parsePhoneNumber(user?.phoneNumber);
    _phoneCode = parsedPhone['code']!;
    _phoneController = TextEditingController(text: parsedPhone['number'] ?? '');

    final parsedWhatsapp = parsePhoneNumber(user?.whatsapp);
    _whatsappCode = parsedWhatsapp['code']!;
    _whatsappController = TextEditingController(text: parsedWhatsapp['number'] ?? '');

    _companyNameController = TextEditingController(text: user?.companyName ?? '');

    _selectedRegionId = user?.region;
    _selectedCityId = user?.city;

    _avatarUrl = user?.avatar;

    final specsRaw = user?.specializations ?? '';
    if (specsRaw.isNotEmpty) {
      final specsList = specsRaw.split(',').map((s) => s.trim().toLowerCase()).toList();
      for (final spec in specsList) {
        if (spec.isEmpty) continue;
        if (spec == 'german' || spec == 'ألماني' || spec == 'specialization_german') {
          _selectedSpecializations.add(_tr('specialization_german', 'German', 'ألماني'));
        } else if (spec == 'japanese' || spec == 'ياباني' || spec == 'specialization_japanese') {
          _selectedSpecializations.add(_tr('specialization_japanese', 'Japanese', 'ياباني'));
        } else if (spec == 'korean' || spec == 'كوري' || spec == 'specialization_korean') {
          _selectedSpecializations.add(_tr('specialization_korean', 'Korean', 'كوري'));
        } else if (spec == 'american' || spec == 'أمريكي' || spec == 'specialization_american') {
          _selectedSpecializations.add(_tr('specialization_american', 'American', 'أمريكي'));
        } else if (spec == 'european (other)' || spec == 'أوروبي (آخر)' || spec == 'european' || spec == 'specialization_european') {
          _selectedSpecializations.add(_tr('specialization_european', 'European', 'أوروبي'));
        } else if (spec == 'luxury / exotic' || spec == 'فاخر / فريد' || spec == 'luxury' || spec == 'specialization_luxury') {
          _selectedSpecializations.add(_tr('specialization_luxury', 'Luxury', 'فاخر'));
        } else if (spec == 'heavy duty' || spec == 'شاحنات / معدات ثقيلة' || spec == 'heavy' || spec == 'specialization_heavy') {
          _selectedSpecializations.add(_tr('specialization_heavy', 'Heavy Duty', 'شاحنات ومعدات'));
        }
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _companyNameController.dispose();
    _phoneFocusNode?.removeListener(_onPhoneFocusChanged);
    _phoneFocusNode?.dispose();
    _whatsappFocusNode?.removeListener(_onPhoneFocusChanged);
    _whatsappFocusNode?.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (file == null) return;

      setState(() {
        _isUploading = true;
        _avatarUrl = file.path;
      });

      final String? uploadedUrl = await profileController.uploadAvatar(file.path);

      setState(() {
        _isUploading = false;
        if (uploadedUrl != null) {
          _avatarUrl = uploadedUrl;
        }
      });
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      AppSnackbar.error(_tr('image_picking_failed', 'Failed to pick image', 'تعذر اختيار الصورة'));
    }
  }

  Future<void> _saveProfile() async {
    if (_fullNameController.text.trim().isEmpty) {
      AppSnackbar.error(_tr('full_name_required', 'Full name is required', 'الاسم الكامل مطلوب'));
      return;
    }

    final user = authController.currentUser.value;
    final isSupplier = user?.role == 'supplier' || user?.role == 'store';

    if (isSupplier) {
      if (_selectedSpecializations.isEmpty) {
        AppSnackbar.error(_tr('select_specialization_desc', 'Select at least one specialization', 'يرجى اختيار تخصص واحد على الأقل'));
        return;
      }
    }

    if (_selectedRegionId == null || _selectedRegionId!.isEmpty ||
        _selectedCityId == null || _selectedCityId!.isEmpty) {
      AppSnackbar.error(_tr('required_fields_desc', 'Please complete all required fields', 'يرجى تعبئة الحقول المطلوبة'));
      return;
    }

    final phoneVal = _phoneController.text.trim();
    if (phoneVal.isNotEmpty) {
      final phoneError = PhoneValidator.validate(_phoneCode, phoneVal);
      if (phoneError != null) {
        AppSnackbar.error(phoneError);
        return;
      }
    }

    final whatsappVal = _whatsappController.text.trim();
    if (whatsappVal.isNotEmpty) {
      final whatsappError = PhoneValidator.validate(_whatsappCode, whatsappVal);
      if (whatsappError != null) {
        AppSnackbar.error('WhatsApp: $whatsappError');
        return;
      }
    }

    final updatePayload = <String, dynamic>{};

    void addIfChanged(String key, String? currentValue, String newValue) {
      final normalizedCurrent = currentValue ?? '';
      if (normalizedCurrent != newValue) {
        updatePayload[key] = newValue;
      }
    }

    addIfChanged('fullName', user?.fullName, _fullNameController.text.trim());
    final fullPhone = _phoneController.text.trim().isEmpty ? '' : (_phoneCode + _phoneController.text.trim());
    final fullWhatsapp = _whatsappController.text.trim().isEmpty ? '' : (_whatsappCode + _whatsappController.text.trim());

    addIfChanged('phoneNumber', user?.phoneNumber, fullPhone);
    addIfChanged('whatsapp', user?.whatsapp, fullWhatsapp);
    addIfChanged('region', user?.region, _selectedRegionId ?? '');
    addIfChanged('city', user?.city, _selectedCityId ?? '');

    if (_avatarUrl != null &&
        _avatarUrl != user?.avatar &&
        !_avatarUrl!.startsWith('http') &&
        !_avatarUrl!.startsWith('/uploads/')) {
      final uploadedUrl = await profileController.uploadAvatar(_avatarUrl!);
      if (uploadedUrl != null) {
        _avatarUrl = uploadedUrl;
        updatePayload['avatar'] = uploadedUrl;
      }
    } else if (user?.avatar != _avatarUrl) {
      updatePayload['avatar'] = _avatarUrl;
    }

    if (isSupplier) {
      addIfChanged('companyName', user?.companyName, _companyNameController.text.trim());
      
      final dbSpecs = _selectedSpecializations.map((spec) {
        if (spec == _tr('specialization_german', 'German', 'ألماني')) return 'German';
        if (spec == _tr('specialization_japanese', 'Japanese', 'ياباني')) return 'Japanese';
        if (spec == _tr('specialization_korean', 'Korean', 'كوري')) return 'Korean';
        if (spec == _tr('specialization_american', 'American', 'أمريكي')) return 'American';
        if (spec == _tr('specialization_european', 'European', 'أوروبي')) return 'European';
        if (spec == _tr('specialization_luxury', 'Luxury', 'فاخر')) return 'Luxury';
        if (spec == _tr('specialization_heavy', 'Heavy Duty', 'شاحنات ومعدات')) return 'Heavy';
        return spec;
      }).join(',');
      
      final currentSpecs = user?.specializations ?? '';
      if (currentSpecs != dbSpecs) {
        updatePayload['specializations'] = dbSpecs;
      }
    }

    if (updatePayload.isEmpty) {
      AppSnackbar.info(_tr('no_changes_detected', 'No changes detected', 'لم يتم إجراء أي تغييرات'));
      Get.back();
      return;
    }

    final success = await profileController.updateProfile(updatePayload);
    if (success) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = authController.currentUser.value;
    final isSupplier = user?.role == 'supplier' || user?.role == 'store';
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 56,
          leading: Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
                child: InkWell(
                  onTap: () => Get.back(),
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Icon(
                          isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                          color: const Color(0xFF0F172A),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            _tr('edit_profile', 'Edit Profile', 'تعديل الملف الشخصي'),
            style: GoogleFonts.cairo(
              color: const Color(0xFFFF7A00),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: const Color(0xFFE2E8F0), height: 1),
          ),
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Compact Profile Photo Card
                _buildAvatarCard(user),
                const SizedBox(height: 14),

                // 2. Store Info Card (Suppliers only)
                if (isSupplier) ...[
                  _buildFormCard(
                    title: _tr('store_info_section', 'Store & Specializations', 'بيانات المتجر والتخصصات'),
                    showTopAccent: true,
                    children: [
                      _buildLabel(_tr('company_name_label', 'Company Name', 'اسم المتجر / الشركة'), isRequired: true),
                      _buildTextField(
                        hint: _tr('company_name_hint', 'Enter company name', 'أدخل اسم المحل أو الشركة'),
                        controller: _companyNameController,
                        prefixIcon: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.store_rounded, color: Color(0xFFFF7A00), size: 18),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildLabel(_tr('specializations_label', 'Specializations', 'التخصصات'), isRequired: true, bottomPadding: 0),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFFFEDD5)),
                            ),
                            child: Text(
                              isRtl
                                  ? '${_selectedSpecializations.length} محدد'
                                  : '${_selectedSpecializations.length} selected',
                              style: GoogleFonts.cairo(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFFF7A00),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _tr('specialization_german', 'German', 'ألماني'),
                          _tr('specialization_japanese', 'Japanese', 'ياباني'),
                          _tr('specialization_korean', 'Korean', 'كوري'),
                          _tr('specialization_american', 'American', 'أمريكي'),
                          _tr('specialization_european', 'European', 'أوروبي'),
                          _tr('specialization_luxury', 'Luxury', 'فاخر'),
                          _tr('specialization_heavy', 'Heavy Duty', 'شاحنات ومعدات'),
                        ].map((spec) {
                          final isSelected = _selectedSpecializations.contains(spec);
                          return Material(
                            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFF8FAFC),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                              side: BorderSide(
                                color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                                width: 1.2,
                              ),
                            ),
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  if (isSelected) {
                                    _selectedSpecializations.remove(spec);
                                  } else {
                                    _selectedSpecializations.add(spec);
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isSelected) ...[
                                      const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                                      const SizedBox(width: 5),
                                    ],
                                    Text(
                                      spec,
                                      style: GoogleFonts.cairo(
                                        color: isSelected ? Colors.white : const Color(0xFF334155),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],

                // 3. Personal & Contact Info Card
                _buildFormCard(
                  title: _tr('personal_info_section', 'Personal & Contact Info', 'المعلومات الشخصية والتواصل'),
                  showTopAccent: !isSupplier,
                  children: [
                    _buildLabel(_tr('full_name_label', 'Full Name', 'الاسم الكامل'), isRequired: true),
                    _buildTextField(
                      hint: _tr('full_name_hint', 'Enter full name', 'أدخل اسمك بالكامل'),
                      controller: _fullNameController,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(Icons.person_outline_rounded, color: Color(0xFFFF7A00), size: 18),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _buildLabel(_tr('phone_number_label', 'Phone Number', 'رقم الهاتف')),
                    _buildLtrPhoneField(
                      context: context,
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      code: _phoneCode,
                      hint: '91 234 5678',
                      onCodeChanged: (val) => setState(() => _phoneCode = val),
                    ),
                    const SizedBox(height: 14),

                    _buildLabel(_tr('whatsapp_label', 'WhatsApp (Optional)', 'واتساب (اختياري)')),
                    _buildLtrPhoneField(
                      context: context,
                      controller: _whatsappController,
                      focusNode: _whatsappFocus,
                      code: _whatsappCode,
                      hint: '91 234 5678',
                      onCodeChanged: (val) => setState(() => _whatsappCode = val),
                    ),
                    const SizedBox(height: 14),

                    _buildLabel(_tr('location_label', 'Location', 'الموقع'), isRequired: true),
                    LibyaLocationPicker(
                      initialValue: (_selectedRegionId != null && _selectedCityId != null)
                          ? LibyaLocation(regionId: _selectedRegionId!, cityId: _selectedCityId!)
                          : null,
                      isRequired: true,
                      errorText: _locationError,
                      onChanged: (loc) {
                        setState(() {
                          if (loc != null) {
                            _selectedRegionId = loc.regionId;
                            _selectedCityId = loc.cityId;
                            _locationError = null;
                          } else {
                            _selectedRegionId = null;
                            _selectedCityId = null;
                          }
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Obx(() {
                final isLoading = profileController.isLoading.value;
                return SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isLoading || _isUploading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      disabledBackgroundColor: const Color(0xFFFF7A00).withOpacity(0.55),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle_outline_rounded, size: 18, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                _tr('save_changes', 'Save Changes', 'حفظ التغييرات'),
                                style: GoogleFonts.cairo(fontSize: 14.5, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarCard(dynamic user) {
    final displayName = (user?.fullName ?? '').toString().trim();
    final email = (user?.email ?? '').toString().trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF7A00),
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: SafeNetworkAvatar(
                    url: _avatarUrl,
                    radius: 28,
                    fallbackIcon: Icons.person_rounded,
                    iconColor: Colors.white,
                    iconSize: 30,
                  ),
                ),
              ),
              if (_isUploading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName.isNotEmpty ? displayName : _tr('profile_photo', 'Profile Photo', 'الصورة الشخصية'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    height: 1.25,
                  ),
                ),
                if (email.isNotEmpty)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: const Color(0xFF16A34A),
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              onTap: _isUploading ? null : _pickAndUploadImage,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.photo_camera_outlined, size: 14, color: Colors.white),
                    const SizedBox(width: 5),
                    Text(
                      _tr('change_photo', 'Change', 'تغيير الصورة'),
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard({
    required String title,
    required List<Widget> children,
    bool showTopAccent = false,
  }) {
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
            if (showTopAccent)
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
            Padding(
              padding: EdgeInsets.fromLTRB(16, showTopAccent ? 18 : 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false, double bottomPadding = 6}) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: RichText(
        text: TextSpan(
          text: text,
          style: GoogleFonts.cairo(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    TextEditingController? controller,
    Widget? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool isLtrInput = false,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textDirection: isLtrInput ? TextDirection.ltr : null,
      textAlign: isLtrInput ? (isRtl ? TextAlign.right : TextAlign.left) : TextAlign.start,
      inputFormatters: inputFormatters,
      style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        prefixIcon: prefixIcon,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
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
}
