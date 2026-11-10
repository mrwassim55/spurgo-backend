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

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  void _showCountryPickerDialog(BuildContext context, String currentCode, ValueChanged<String> onChanged) {
    final searchController = TextEditingController();
    final RxList<Country> filteredCountries = RxList<Country>(countriesList);

    searchController.addListener(() {
      final query = searchController.text.trim().toLowerCase();
      if (query.isEmpty) {
        filteredCountries.assignAll(countriesList);
      } else {
        filteredCountries.assignAll(countriesList.where((c) {
          return c.name.toLowerCase().contains(query) ||
              c.code.contains(query);
        }).toList());
      }
    });

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        backgroundColor: Colors.white,
        elevation: 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: Get.height * 0.72,
              maxWidth: 420,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Brand Strip
                Container(
                  height: 3.5,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _tr('select_country_code', 'Select Country Code', 'اختر رمز الدولة'),
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          InkWell(
                            onTap: () => Get.back(),
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Search Bar
                      TextField(
                        controller: searchController,
                        style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A)),
                        decoration: InputDecoration(
                          hintText: _tr('search_country', 'Search country name or code...', 'ابحث باسم الدولة أو كود الاتصال...'),
                          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 18),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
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
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                // Country List
                Flexible(
                  child: Obx(() {
                    if (filteredCountries.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          _tr('no_countries_found', 'No matching country code found', 'لم يتم العثور على رمز دولة مطابق'),
                          style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredCountries.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF8FAFC)),
                      itemBuilder: (context, index) {
                        final country = filteredCountries[index];
                        final isSelected = country.code == currentCode;
                        return InkWell(
                          onTap: () {
                            onChanged(country.code);
                            Get.back();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            color: isSelected ? const Color(0xFFFFF7ED) : Colors.transparent,
                            child: Row(
                              children: [
                                Text(country.flag, style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    country.name,
                                    style: GoogleFonts.cairo(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    country.code,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : const Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }

  Widget _buildCountryPickerButton(BuildContext context, String currentCode, ValueChanged<String> onChanged) {
    final selectedCountry = countriesList.firstWhere(
      (c) => c.code == currentCode,
      orElse: () => const Country(name: 'Libya', code: '+218', flag: '🇱🇾'),
    );
    return InkWell(
      onTap: () => _showCountryPickerDialog(context, currentCode, onChanged),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: const BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${selectedCountry.flag} ${selectedCountry.code}',
              style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B), size: 16),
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
    final isSupplier = user?.role == 'supplier';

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
    final isSupplier = user?.role == 'supplier';
    final isRtl = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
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
      body: Obx(() {
        final isLoading = profileController.isLoading.value;

        return Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar Section
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF7A00),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.2), width: 3),
                              ),
                              child: ClipOval(
                                child: SafeNetworkAvatar(
                                  url: _avatarUrl,
                                  radius: 45,
                                  fallbackIcon: Icons.person_rounded,
                                  iconColor: Colors.white, // WHITE user icon
                                  iconSize: 48,
                                ),
                              ),
                            ),
                            if (_isUploading)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.4),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                  ),
                                ),
                              ),
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: _isUploading ? null : _pickAndUploadImage,
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF16A34A), width: 1.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    color: Color(0xFF16A34A),
                                    size: 15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _isUploading ? null : _pickAndUploadImage,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFBBF7D0)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.photo_camera_outlined, size: 12, color: Color(0xFF16A34A)),
                                const SizedBox(width: 4),
                                Text(
                                  _tr('change_photo', 'Change Photo', 'تغيير الصورة الشخصية'),
                                  style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF15803D)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Form Container Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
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
                          Padding(
                            padding: const EdgeInsets.all(18.0),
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
                                      _tr('personal_info_section', 'Personal & Account Info', 'معلومات الحساب والشخصية'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                if (isSupplier) ...[
                                  _buildLabel(_tr('company_name_label', 'Company Name', 'اسم الشركة / المحل'), isRequired: true),
                                  _buildTextField(
                                    hint: _tr('company_name_hint', 'Enter company name', 'أدخل اسم المحل أو الشركة'),
                                    controller: _companyNameController,
                                    prefixIcon: const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12),
                                      child: Icon(Icons.store_rounded, color: Color(0xFFFF7A00), size: 18),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildLabel(_tr('specializations_label', 'Specializations', 'التخصصات'), isRequired: true),
                                  const SizedBox(height: 6),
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
                                      return FilterChip(
                                        label: Text(spec),
                                        selected: isSelected,
                                        onSelected: (val) {
                                          setState(() {
                                            if (val) {
                                              _selectedSpecializations.add(spec);
                                            } else {
                                              _selectedSpecializations.remove(spec);
                                            }
                                          });
                                        },
                                        selectedColor: const Color(0xFFFFF7ED),
                                        checkmarkColor: const Color(0xFFFF7A00),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          side: BorderSide(
                                            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                                          ),
                                        ),
                                        labelStyle: GoogleFonts.cairo(
                                          color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                          fontSize: 11.5,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                _buildLabel(_tr('full_name_label', 'Full Name', 'الاسم الكامل'), isRequired: true),
                                _buildTextField(
                                  hint: _tr('full_name_hint', 'Enter full name', 'أدخل اسمك بالكامل'),
                                  controller: _fullNameController,
                                  prefixIcon: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 12),
                                    child: Icon(Icons.person_outline_rounded, color: Color(0xFFFF7A00), size: 18),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                _buildLabel(_tr('phone_number_label', 'Phone Number', 'رقم الهاتف')),
                                _buildTextField(
                                  hint: _tr('phone_number_hint', 'Enter phone number', 'أدخل رقم الهاتف'),
                                  controller: _phoneController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  prefixIcon: _buildCountryPickerButton(context, _phoneCode, (val) {
                                    setState(() {
                                      _phoneCode = val;
                                    });
                                  }),
                                ),
                                const SizedBox(height: 16),

                                _buildLabel(_tr('whatsapp_label', 'WhatsApp (Optional)', 'واتساب (اختياري)')),
                                _buildTextField(
                                  hint: _tr('whatsapp_hint', 'Enter WhatsApp number', 'أدخل رقم الواتساب'),
                                  controller: _whatsappController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  prefixIcon: _buildCountryPickerButton(context, _whatsappCode, (val) {
                                    setState(() {
                                      _whatsappCode = val;
                                    });
                                  }),
                                ),
                                const SizedBox(height: 16),

                                _buildLabel(_tr('location_label', 'Location', 'الموقع'), isRequired: true),
                                const SizedBox(height: 6),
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
                                const SizedBox(height: 24),

                                // Save Profile Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: isLoading || _isUploading ? null : _saveProfile,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7A00),
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shadowColor: const Color(0xFFFF7A00).withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                    child: Text(
                                      _tr('save_changes', 'Save Changes', 'حفظ التغييرات'),
                                      style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            if (isLoading)
              Container(
                color: Colors.black.withOpacity(0.05),
                child: const LoadingWidget(),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: GoogleFonts.cairo(
            fontSize: 13,
            fontWeight: FontWeight.bold,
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
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      inputFormatters: inputFormatters,
      style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        prefixIcon: prefixIcon,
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
