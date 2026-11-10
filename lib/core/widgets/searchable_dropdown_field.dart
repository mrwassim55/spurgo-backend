import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/utils/car_data.dart';

class SearchableDropdownField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final List<String> Function() optionsBuilder;
  final ValueChanged<String>? onSelected;
  final InputDecoration? decoration;
  final String title;

  const SearchableDropdownField({
    super.key,
    required this.controller,
    required this.hint,
    required this.optionsBuilder,
    required this.title,
    this.onSelected,
    this.decoration,
  });

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  void _showSelectionDialog(BuildContext context) {
    final searchController = TextEditingController();
    final items = optionsBuilder();
    final RxList<String> filteredItems = RxList<String>(items);
    final RxString rxTypedText = ''.obs;

    searchController.addListener(() {
      rxTypedText.value = searchController.text;
      final query = searchController.text.trim().toLowerCase();
      if (query.isEmpty) {
        filteredItems.assignAll(items);
      } else {
        filteredItems.assignAll(items.where((item) {
          if (item.toLowerCase().contains(query)) return true;
          final aliases = brandArabicAliases[item] ?? [];
          return aliases.any((alias) => alias.toLowerCase().contains(query));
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
                          Expanded(
                            child: Text(
                              title,
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                              ),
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
                          hintText: _tr('search_placeholder', 'Search brand or model...', 'البحث عن خيار...'),
                          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12.5),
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
                      final typedText = rxTypedText.value.trim();

                      if (filteredItems.isEmpty && typedText.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off_rounded, size: 40, color: Colors.grey.shade300),
                                const SizedBox(height: 10),
                                Text(
                                  _tr('no_results', 'No results found', 'لم يتم العثور على نتائج'),
                                  style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (typedText.isNotEmpty) ...[
                            Material(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(6),
                              child: InkWell(
                                onTap: () {
                                  controller.text = typedText;
                                  Get.back();
                                  if (onSelected != null) {
                                    onSelected!(typedText);
                                  }
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFFFEDD5)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFFF7A00), size: 18),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _tr('use_custom', 'Use "$typedText"', 'استخدام "$typedText"'),
                                          style: GoogleFonts.cairo(
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFFFF7A00),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Divider(height: 1, color: Color(0xFFE2E8F0)),
                            const SizedBox(height: 8),
                          ],
                          if (filteredItems.isNotEmpty)
                            Flexible(
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const BouncingScrollPhysics(),
                                itemCount: filteredItems.length,
                                itemBuilder: (context, index) {
                                  final item = filteredItems[index];
                                  final isSelected = controller.text == item;

                                  return Material(
                                    color: isSelected ? const Color(0xFFFFF7ED) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                    child: InkWell(
                                      onTap: () {
                                        controller.text = item;
                                        Get.back();
                                        if (onSelected != null) {
                                          onSelected!(item);
                                        }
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
                                            Icon(
                                              Icons.directions_car_filled_rounded,
                                              size: 16,
                                              color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF94A3B8),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                item,
                                                style: GoogleFonts.cairo(
                                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                                  color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                            if (isSelected)
                                              const Icon(Icons.check_circle_rounded, color: Color(0xFFFF7A00), size: 18),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showSelectionDialog(context),
      child: AbsorbPointer(
        child: TextFormField(
          controller: controller,
          style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.w600),
          decoration: (decoration ?? const InputDecoration()).copyWith(
            hintText: hint,
            suffixIcon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFFFF7A00),
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
