import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/country_codes.dart';
import 'country_code_picker_dialog.dart';

class PhoneInputField extends StatefulWidget {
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

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  FocusNode? _focusNode;

  FocusNode get _focus =>
      _focusNode ??= FocusNode()..addListener(_onFocusChanged);

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode?.removeListener(_onFocusChanged);
    _focusNode?.dispose();
    super.dispose();
  }

  Country _findSelectedCountry() {
    return countriesList.firstWhere(
      (c) => c.code == widget.rxPhoneCode.value,
      orElse: () => const Country(name: 'Libya', code: '+218', flag: '🇱🇾'),
    );
  }

  Future<void> _pickCountry(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showCountryCodePickerDialog(
      context,
      currentCode: widget.rxPhoneCode.value,
    );
    if (picked != null && mounted) {
      widget.rxPhoneCode.value = picked;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focus.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          RichText(
            text: TextSpan(
              text: widget.label,
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF334155),
              ),
              children: [
                if (widget.isRequired)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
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
                    onTap: () => _pickCountry(context),
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(5)),
                    child: Container(
                      height: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.horizontal(left: Radius.circular(5)),
                      ),
                      child: Obx(() {
                        final selectedCountry = _findSelectedCountry();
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
                              color: Color(0xFFFF7A00),
                              size: 16,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                Container(width: 1, height: 24, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: TextFormField(
                    controller: widget.controller,
                    focusNode: _focus,
                    keyboardType: TextInputType.phone,
                    textAlign: TextAlign.left,
                    textAlignVertical: TextAlignVertical.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: widget.onChanged,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF0F172A),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      height: 1.1,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.hint ?? '91 234 5678',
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
        ),
      ],
    );
  }
}
