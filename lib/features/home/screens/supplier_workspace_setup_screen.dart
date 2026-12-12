import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/config/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../profile/services/profile_api_service.dart';

/// Post-login setup & management screen for connected Workshop (ورشة) & Scrapyard (رابش) suppliers:
/// - Workshop (ورشة): Declare workshop map position (GPS + address) & workshop speciality.
/// - Scrapyard (رابش): Add map location (GPS + address) & upload scrapyard car photos.
class SupplierWorkspaceSetupScreen extends StatefulWidget {
  const SupplierWorkspaceSetupScreen({super.key});

  @override
  State<SupplierWorkspaceSetupScreen> createState() =>
      _SupplierWorkspaceSetupScreenState();
}

class _SupplierWorkspaceSetupScreenState
    extends State<SupplierWorkspaceSetupScreen> {
  static const _orange = Color(0xFFFF7A00);
  static const _orangeSoft = Color(0xFFFFF7ED);
  static const _orangeBorder = Color(0xFFFFEDD5);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF16A34A);

  final AuthController _auth = Get.find<AuthController>();
  final TextEditingController _addressController = TextEditingController();

  double? _latitude;
  double? _longitude;
  bool _isLocating = false;
  bool _isSaving = false;

  final List<String> _selectedSpecialities = [];
  final List<String> _existingCarUrls = [];
  final List<XFile> _newCarPhotos = [];

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  String _t(String ar, String en) => _isAr ? ar : en;

  String get _supplierType =>
      _auth.currentUser.value?.supplierType ?? 'workshop';
  bool get _isWorkshop => _supplierType == 'workshop';

  List<String> get _workshopOptions => _isAr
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

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser.value;
    if (user != null) {
      _latitude = user.latitude;
      _longitude = user.longitude;
      _addressController.text = user.address ?? '';
      _existingCarUrls.addAll(user.scrapyardCarImages);
      final rawSpecs = (user.specializations ?? '')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty);
      _selectedSpecialities.addAll(rawSpecs);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _detectCurrentLocation() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppSnackbar.error(
          _t('يرجى تفعيل GPS في جهازك ثم المحاولة مجدداً.',
              'Please enable GPS on your device and try again.'),
        );
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        AppSnackbar.error(
          _t('يرجى السماح بالوصول إلى الموقع لتحديد مكانك على الخريطة.',
              'Please allow location access to pin your position on the map.'),
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
      });

      try {
        final placemarks = await placemarkFromCoordinates(
          pos.latitude,
          pos.longitude,
        );
        if (placemarks.isNotEmpty && _addressController.text.trim().isEmpty) {
          final p = placemarks.first;
          final parts = [p.street, p.subLocality, p.locality]
              .where((s) => s != null && s.trim().isNotEmpty)
              .toList();
          if (parts.isNotEmpty) {
            _addressController.text = parts.join('، ');
          }
        }
      } catch (_) {}
    } catch (_) {
      AppSnackbar.error(
        _t('تعذّر تحديد الموقع، حاول مجدداً أو اكتب العنوان.',
            'Could not detect location, please try again or enter address.'),
      );
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _openMapPreview() async {
    if (_latitude == null || _longitude == null) return;
    await launchUrl(
      Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$_latitude,$_longitude',
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _pickCarPhoto(ImageSource source) async {
    final total = _existingCarUrls.length + _newCarPhotos.length;
    if (total >= 6) {
      AppSnackbar.error(
        _t('يمكنك رفع حتى 6 صور للسيارات.', 'You can upload up to 6 car photos.'),
      );
      return;
    }
    final picker = ImagePicker();
    if (source == ImageSource.gallery) {
      final picked = await picker.pickMultiImage(imageQuality: 80);
      if (picked.isNotEmpty) {
        setState(() {
          _newCarPhotos.addAll(picked.take(6 - total));
        });
      }
    } else {
      final photo = await picker.pickImage(source: source, imageQuality: 80);
      if (photo != null) {
        setState(() => _newCarPhotos.add(photo));
      }
    }
  }

  Future<List<String>> _uploadNewCarPhotos() async {
    if (_newCarPhotos.isEmpty) return [];
    final dioInstance = Get.find<DioClient>().dio;
    final List<String> uploaded = [];
    for (final file in _newCarPhotos) {
      final form = dio.FormData.fromMap({
        'file': await dio.MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });
      final res = await dioInstance.post(ApiEndpoints.upload, data: form);
      final url = res.data is Map ? res.data['url']?.toString() : null;
      if (url != null && url.isNotEmpty) {
        uploaded.add(url);
      }
    }
    return uploaded;
  }

  Future<void> _save() async {
    if (_isSaving) return;

    if (_isWorkshop && _selectedSpecialities.isEmpty) {
      AppSnackbar.error(
        _t('يرجى اختيار تخصص واحد على الأقل للورشة.',
            'Please select at least one workshop speciality.'),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final uploadedUrls = await _uploadNewCarPhotos();
      final allCarUrls = [..._existingCarUrls, ...uploadedUrls];

      final payload = <String, dynamic>{
        'address': _addressController.text.trim(),
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
        if (_isWorkshop) 'specializations': _selectedSpecialities.join(','),
        if (!_isWorkshop) 'scrapyardCarImages': allCarUrls,
      };

      final profileApi = Get.isRegistered<ProfileApiService>()
          ? Get.find<ProfileApiService>()
          : Get.put(ProfileApiService());
      final res = await profileApi.updateProfile(payload);
      if (res.isSuccess) {
        await _auth.refreshProfile();
        if (mounted) {
          Navigator.of(context).pop();
        }
        AppSnackbar.success(
          _t('تم حفظ البيانات بنجاح', 'Saved successfully'),
        );
      } else {
        AppSnackbar.error(
          res.error ?? _t('فشل حفظ البيانات', 'Failed to save changes'),
        );
      }
    } catch (e) {
      debugPrint('SupplierWorkspaceSetup save error: $e');
      AppSnackbar.error(
        _t('حدث خطأ أثناء الحفظ، حاول مجدداً.',
            'Error saving changes, please try again.'),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenTitle = _isWorkshop
        ? _t('موقع الورشة والتخصص', 'Workshop Map & Speciality')
        : _t('موقع الرابش وصور السيارات', 'Scrapyard Location & Cars');

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 56,
        leading: const SpurgoBackButton(),
        shape: const Border(bottom: BorderSide(color: _line, width: 1.2)),
        titleSpacing: 4,
        title: Text(
          screenTitle,
          style: GoogleFonts.cairo(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Map Position Section (Workshop & Scrapyard)
                    _buildSection(
                      icon: Icons.location_on_rounded,
                      title: _isWorkshop
                          ? _t('موقع الورشة على الخريطة',
                              'Workshop Position on Map')
                          : _t('موقع الرابش على الخريطة',
                              'Scrapyard Location on Map'),
                      subtitle: _isWorkshop
                          ? _t(
                              'حدّد موقع الورشة على الخريطة ليظهر للسائقين عند البحث.',
                              'Pin your workshop location on the map so drivers can reach you.',
                            )
                          : _t(
                              'أضف موقع الرابش على الخريطة والعنوان لتسهيل استلام القطع.',
                              'Add your scrapyard GPS location and address for pickup.',
                            ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 44,
                            child: ElevatedButton.icon(
                              onPressed:
                                  _isLocating ? null : _detectCurrentLocation,
                              icon: _isLocating
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      _latitude != null
                                          ? Icons.my_location_rounded
                                          : Icons.add_location_alt_rounded,
                                      size: 18,
                                    ),
                              label: Text(
                                _latitude != null
                                    ? _t('تحديث الموقع على الخريطة',
                                        'Update Map Pin')
                                    : _t('تحديد الموقع على الخريطة (GPS)',
                                        'Pin Location on Map (GPS)'),
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _latitude != null ? _green : _ink,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                          if (_latitude != null && _longitude != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded,
                                      size: 16, color: _green),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF065F46),
                                        ),
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: _openMapPreview,
                                    child: Text(
                                      _t('معاينة الخريطة', 'View Map'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF2563EB),
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            _t('العنوان التفصيلي / أقرب معلم',
                                'Detailed Address / Landmark'),
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _addressController,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                            decoration: InputDecoration(
                              hintText: _t(
                                  'مثال: طريق المطار، بجانب محطة الوقود',
                                  'e.g. Airport Rd, near fuel station'),
                              hintStyle: GoogleFonts.cairo(
                                  fontSize: 12.5, color: _muted),
                              filled: true,
                              fillColor: _bg,
                              isDense: true,
                              prefixIcon: const Icon(Icons.place_outlined,
                                  color: _muted, size: 18),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: _line),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: _line),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide:
                                    const BorderSide(color: _orange, width: 1.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 2A. Workshop Specialities OR 2B. Scrapyard Car Upload
                    if (_isWorkshop)
                      _buildSection(
                        icon: Icons.handyman_rounded,
                        title: _t('تخصص الورشة', 'Workshop Speciality'),
                        subtitle: _t(
                          'اختر مجالات الصيانة والتصليح التي تقدمها ورشتك.',
                          'Select the maintenance and repair services your workshop provides.',
                        ),
                        child: Column(
                          children: [
                            for (int i = 0;
                                i < _workshopOptions.length;
                                i += 2) ...[
                              if (i > 0) const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                      child: _specTile(_workshopOptions[i])),
                                  const SizedBox(width: 8),
                                  if (i + 1 < _workshopOptions.length)
                                    Expanded(
                                        child:
                                            _specTile(_workshopOptions[i + 1]))
                                  else
                                    const Spacer(),
                                ],
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      _buildSection(
                        icon: Icons.camera_alt_rounded,
                        title: _t('صور السيارات المتوفرة (التشليح)',
                            'Scrapyard Car Photos'),
                        subtitle: _t(
                          'ارفع صور السيارات المتوفرة في الرابش ليتمكن العملاء من تصفحها.',
                          'Upload photos of the cars available at your scrapyard.',
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _pickCarPhoto(ImageSource.camera),
                                    icon: const Icon(
                                      Icons.photo_camera_outlined,
                                      size: 17,
                                      color: _orange,
                                    ),
                                    label: Text(
                                      _t('التقاط صورة', 'Camera'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: _orange,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: _orangeSoft,
                                      side: const BorderSide(
                                          color: _orangeBorder, width: 1.2),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _pickCarPhoto(ImageSource.gallery),
                                    icon: const Icon(
                                      Icons.photo_library_outlined,
                                      size: 17,
                                      color: _ink,
                                    ),
                                    label: Text(
                                      _t('من المعرض', 'Gallery'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: _ink,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: _line, width: 1.2),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_existingCarUrls.isNotEmpty ||
                                _newCarPhotos.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (var i = 0;
                                      i < _existingCarUrls.length;
                                      i++)
                                    _photoThumb(
                                      image: Image.network(
                                        _existingCarUrls[i],
                                        width: 86,
                                        height: 86,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 86,
                                          height: 86,
                                          color: _bg,
                                          child: const Icon(
                                              Icons.directions_car_rounded,
                                              color: _muted),
                                        ),
                                      ),
                                      onRemove: () => setState(
                                          () => _existingCarUrls.removeAt(i)),
                                    ),
                                  for (var i = 0; i < _newCarPhotos.length; i++)
                                    _photoThumb(
                                      image: Image.file(
                                        File(_newCarPhotos[i].path),
                                        width: 86,
                                        height: 86,
                                        fit: BoxFit.cover,
                                      ),
                                      onRemove: () => setState(
                                          () => _newCarPhotos.removeAt(i)),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Sticky Save Button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _line, width: 1.2)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _t('حفظ التغييرات', 'Save Changes'),
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoThumb({required Widget image, required VoidCallback onRemove}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: image,
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: _ink,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.close_rounded, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _specTile(String item) {
    final selected = _selectedSpecialities.contains(item);
    return InkWell(
      onTap: () {
        setState(() {
          if (selected) {
            _selectedSpecialities.remove(item);
          } else {
            _selectedSpecialities.add(item);
          }
        });
      },
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? _orangeSoft : _bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? _orange : _line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 16,
              color: selected ? _orange : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                item,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? const Color(0xFFC2410C) : _ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _line, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _orange,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              color: _muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
