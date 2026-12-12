import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/country_codes.dart';

/// Opens a searchable country dial-code picker dialog with safe controller lifecycle.
/// Returns the selected country code (e.g. '+218') or null if dismissed.
Future<String?> showCountryCodePickerDialog(
  BuildContext context, {
  required String currentCode,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CountryCodePickerDialog(currentCode: currentCode),
  );
}

class _CountryCodePickerDialog extends StatefulWidget {
  final String currentCode;

  const _CountryCodePickerDialog({required this.currentCode});

  @override
  State<_CountryCodePickerDialog> createState() => _CountryCodePickerDialogState();
}

class _CountryCodePickerDialogState extends State<_CountryCodePickerDialog> {
  final _searchController = TextEditingController();
  late List<Country> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = List<Country>.from(countriesList);
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filtered = List<Country>.from(countriesList);
      } else {
        _filtered = countriesList
            .where((c) =>
                c.name.toLowerCase().contains(query) ||
                c.code.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.65;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      backgroundColor: Colors.white,
      elevation: 8,
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(
          maxHeight: maxHeight,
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
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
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
              child: _filtered.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد نتائج',
                        style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: _filtered.length,
                      itemBuilder: (context, index) {
                        final country = _filtered[index];
                        final isSelected = widget.currentCode == country.code;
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
                            onTap: () => Navigator.of(context).pop(country.code),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
