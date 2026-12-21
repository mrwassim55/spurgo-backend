import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/libya_location_model.dart';
import '../services/libya_location_repository.dart';

class LibyaLocationPicker extends StatefulWidget {
  final LibyaLocation? initialValue;
  final ValueChanged<LibyaLocation?> onChanged;
  final bool isRequired;
  final String? errorText;

  const LibyaLocationPicker({
    super.key,
    this.initialValue,
    required this.onChanged,
    this.isRequired = false,
    this.errorText,
  });

  @override
  State<LibyaLocationPicker> createState() => _LibyaLocationPickerState();
}

class _LibyaLocationPickerState extends State<LibyaLocationPicker> {
  final LibyaLocationRepository _locationRepo = Get.find<LibyaLocationRepository>();

  final TextEditingController _regionController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  String? _selectedRegionId;
  String? _selectedCityId;

  @override
  void initState() {
    super.initState();
    _initializeValues();
  }

  @override
  void didUpdateWidget(covariant LibyaLocationPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Picking a new region reports null until a city is picked too: that is our own change coming back, keep the region.
    if (widget.initialValue == null && _selectedCityId == null) return;
    if (widget.initialValue?.regionId != oldWidget.initialValue?.regionId ||
        widget.initialValue?.cityId != oldWidget.initialValue?.cityId) {
      _initializeValues();
    }
  }

  void _initializeValues() {
    final init = widget.initialValue;
    if (init != null) {
      _selectedRegionId = init.regionId;
      _selectedCityId = init.cityId;
      
      final region = _locationRepo.getRegionById(init.regionId);
      final city = _locationRepo.getCityById(init.regionId, init.cityId);
      
      _regionController.text = region?.name ?? '';
      _cityController.text = city?.name ?? '';
    } else {
      _selectedRegionId = null;
      _selectedCityId = null;
      _regionController.clear();
      _cityController.clear();
    }
  }

  void _showRegionSelection(BuildContext context) {
    final searchController = TextEditingController();
    final allRegions = _locationRepo.getRegions();
    final RxList<LibyaRegion> filteredRegions = RxList<LibyaRegion>(allRegions);

    searchController.addListener(() {
      final query = searchController.text.trim().toLowerCase();
      if (query.isEmpty) {
        filteredRegions.assignAll(allRegions);
      } else {
        filteredRegions.assignAll(allRegions.where((region) {
          return region.nameEn.toLowerCase().contains(query) ||
                 region.nameAr.contains(query);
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
                      'select_region'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 16,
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
                  hintText: 'search_placeholder'.tr,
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
                  if (filteredRegions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40, color: Color(0xFFCBD5E1)),
                          const SizedBox(height: 8),
                          Text(
                            'No regions found',
                            style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filteredRegions.length,
                    itemBuilder: (context, index) {
                      final region = filteredRegions[index];
                      final isSelected = _selectedRegionId == region.id;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Material(type: MaterialType.transparency, child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                          title: Text(
                            region.name,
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
                            setState(() {
                              _selectedRegionId = region.id;
                              _regionController.text = region.name;
                              
                              // Clear city when region changes
                              _selectedCityId = null;
                              _cityController.clear();
                            });
                            widget.onChanged(null);
                            Get.back();
                          },
                        )),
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

  void _showCitySelection(BuildContext context) {
    if (_selectedRegionId == null) return;
    
    final searchController = TextEditingController();
    final allCities = _locationRepo.getCitiesForRegion(_selectedRegionId!);
    final RxList<LibyaCity> filteredCities = RxList<LibyaCity>(allCities);

    searchController.addListener(() {
      final query = searchController.text.trim().toLowerCase();
      if (query.isEmpty) {
        filteredCities.assignAll(allCities);
      } else {
        filteredCities.assignAll(allCities.where((city) {
          return city.nameEn.toLowerCase().contains(query) ||
                 city.nameAr.contains(query);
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
                      'select_city'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 16,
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
                  hintText: 'search_placeholder'.tr,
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
                  if (filteredCities.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40, color: Color(0xFFCBD5E1)),
                          const SizedBox(height: 8),
                          Text(
                            'No cities found',
                            style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filteredCities.length,
                    itemBuilder: (context, index) {
                      final city = filteredCities[index];
                      final isSelected = _selectedCityId == city.id;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Material(type: MaterialType.transparency, child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                          title: Text(
                            city.name,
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
                            setState(() {
                              _selectedCityId = city.id;
                              _cityController.text = city.name;
                            });
                            widget.onChanged(LibyaLocation(
                              regionId: _selectedRegionId!,
                              cityId: _selectedCityId!,
                            ));
                            Get.back();
                          },
                        )),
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

  @override
  Widget build(BuildContext context) {
    final bool isCityEnabled = _selectedRegionId != null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Region Dropdown Input Field
        GestureDetector(
          onTap: () => _showRegionSelection(context),
          child: AbsorbPointer(
            child: TextFormField(
              controller: _regionController,
              style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'select_region_hint'.tr,
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                prefixIcon: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.map_rounded, color: Color(0xFF94A3B8), size: 18),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
          ),
        ),
        const SizedBox(height: 12),
        
        // City Dropdown Input Field
        GestureDetector(
          onTap: isCityEnabled ? () => _showCitySelection(context) : null,
          child: AbsorbPointer(
            child: TextFormField(
              controller: _cityController,
              enabled: isCityEnabled,
              style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: isCityEnabled ? 'select_city_hint'.tr : 'اختر المنطقة أولاً',
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                prefixIcon: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.location_city_rounded, color: Color(0xFF94A3B8), size: 18),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
                filled: true,
                fillColor: isCityEnabled ? Colors.white : const Color(0xFFF1F5F9),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                ),
              ),
            ),
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontSize: 11),
          ),
        ],
      ],
    );
  }
}
