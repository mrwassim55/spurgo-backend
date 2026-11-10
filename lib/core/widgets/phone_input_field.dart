import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/country_codes.dart';

class PhoneInputField extends StatelessWidget {
  final RxString rxPhoneCode;
  final TextEditingController controller;
  final String? hint;
  final String? label;
  final bool isRequired;
  final ValueChanged<String>? onChanged;

  const PhoneInputField({
    super.key,
    required this.rxPhoneCode,
    required this.controller,
    this.hint,
    this.label,
    this.isRequired = false,
    this.onChanged,
  });

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  Country _findSelectedCountry() {
    return countriesList.firstWhere(
      (c) => c.code == rxPhoneCode.value,
      orElse: () => const Country(name: 'Libya', code: '+218', flag: '🇱🇾'),
    );
  }

  void _showCountryPickerDialog(BuildContext context) {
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
        elevation: 2,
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
                // Top Brand Orange Gradient Strip
                Container(
                  height: 3.5,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18.0),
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
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 18),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: searchController,
                        autofocus: true,
                        style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontSize: 13),
                        decoration: InputDecoration(
                          hintText: _tr('search_country_hint', 'Search country or code (+218)...', 'البحث باسم الدولة أو الرمز (+218)...'),
                          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 19),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                    child: Obx(() {
                      if (filteredCountries.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off_rounded, size: 40, color: Colors.grey.shade300),
                                const SizedBox(height: 10),
                                Text(
                                  _tr('no_country_found', 'No matching country code found', 'لم يتم العثور على دولة مطابقة'),
                                  style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: filteredCountries.length,
                        itemBuilder: (context, index) {
                          final country = filteredCountries[index];
                          final isSelected = rxPhoneCode.value == country.code;

                          return Material(
                            color: isSelected ? const Color(0xFFFFF7ED) : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            child: InkWell(
                              onTap: () {
                                rxPhoneCode.value = country.code;
                                Get.back();
                              },
                              borderRadius: BorderRadius.circular(6),
                              splashColor: const Color(0xFFFF7A00).withOpacity(0.08),
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 3),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: isSelected
                                      ? Border.all(color: const Color(0xFFFFEDD5), width: 1.2)
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    Text(country.flag, style: const TextStyle(fontSize: 20)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        country.name,
                                        style: GoogleFonts.cairo(
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                          color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      country.code,
                                      style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                                        fontSize: 13,
                                      ),
                                      textDirection: TextDirection.ltr,
                                    ),
                                    const SizedBox(width: 8),
                                    if (isSelected)
                                      const Icon(Icons.check_circle_rounded, color: Color(0xFFFF7A00), size: 18),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCountrySelectorPill(BuildContext context) {
    return Obx(() {
      final selectedCountry = _findSelectedCountry();
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showCountryPickerDialog(context),
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(6),
            bottomRight: Radius.circular(6),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(selectedCountry.flag, style: const TextStyle(fontSize: 17)),
                const SizedBox(width: 6),
                Text(
                  selectedCountry.code,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFFFF7A00),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          RichText(
            text: TextSpan(
              text: label,
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF334155),
              ),
              children: [
                if (isRequired)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onChanged,
          style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint ?? _tr('phone_number_hint', 'Enter phone number...', 'أدخل رقم الهاتف...'),
            hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            prefixIcon: _buildCountrySelectorPill(context),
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
        ),
      ],
    );
  }
}
