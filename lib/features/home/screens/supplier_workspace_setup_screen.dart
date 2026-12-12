import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../auth/models/user_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../profile/services/profile_api_service.dart';
import 'scrapyard_car_form_screen.dart';

/// Post-login setup & management screen for connected Workshop (ورشة) & Scrapyard (رابش) suppliers:
/// - Workshop (ورشة): Declare workshop map position (GPS + address) & workshop speciality.
/// - Scrapyard (رابش): Add map location (GPS + address), then one post per car (name, photos, notes).
const _orange = Color(0xFFFF7A00);
const _orangeSoft = Color(0xFFFFF7ED);
const _orangeBorder = Color(0xFFFFEDD5);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _line = Color(0xFFE2E8F0);
const _bg = Color(0xFFF8FAFC);
const _green = Color(0xFF16A34A);
const _red = Color(0xFFEF4444);
const _maxCarPhotos = 6;

class SupplierWorkspaceSetupScreen extends StatefulWidget {
  const SupplierWorkspaceSetupScreen({super.key});

  @override
  State<SupplierWorkspaceSetupScreen> createState() =>
      _SupplierWorkspaceSetupScreenState();
}

class _SupplierWorkspaceSetupScreenState
    extends State<SupplierWorkspaceSetupScreen> {
  final AuthController _auth = Get.find<AuthController>();
  final TextEditingController _addressController = TextEditingController();

  double? _latitude;
  double? _longitude;
  bool _isLocating = false;
  bool _isSaving = false;

  final List<String> _selectedSpecialities = [];
  final List<ScrapyardCarPost> _cars = []; // newest first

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
      _cars.addAll(user.scrapyardCars);
      // Photos saved before car posts existed: show them as one post so nothing is lost.
      if (_cars.isEmpty && user.scrapyardCarImages.isNotEmpty) {
        _cars.add(ScrapyardCarPost(
          id: 'legacy',
          title: _t('سيارات مضافة سابقاً', 'Previously added cars'),
          images: user.scrapyardCarImages.take(_maxCarPhotos).toList(),
          createdAt: user.updatedAt,
        ));
      }
      final rawSpecs = (user.specializations ?? '')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty);
      _selectedSpecialities.addAll(rawSpecs);
    }
    _addressController.addListener(() => setState(() {}));
  }

  // A GPS pin or a typed address counts as a location (unlocks the cars section).
  bool get _hasLocation =>
      _latitude != null || _addressController.text.trim().isNotEmpty;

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

  ProfileApiService get _profileApi => Get.isRegistered<ProfileApiService>()
      ? Get.find<ProfileApiService>()
      : Get.put(ProfileApiService());

  // Publishing or deleting a car saves right away, together with the pinned location.
  Future<bool> _persistCars(List<ScrapyardCarPost> cars) async {
    try {
      final res = await _profileApi.updateProfile({
        'address': _addressController.text.trim(),
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
        'scrapyardCars': cars.map((c) => c.toJson()).toList(),
        'scrapyardCarImages': <String>[], // legacy list now lives in the posts
      });
      if (!res.isSuccess) {
        AppSnackbar.error(
            res.error ?? _t('فشل حفظ البيانات', 'Failed to save changes'));
        return false;
      }
      if (mounted) {
        setState(() => _cars
          ..clear()
          ..addAll(cars));
      }
      _auth.refreshProfile();
      return true;
    } catch (e) {
      debugPrint('SupplierWorkspaceSetup cars save error: $e');
      AppSnackbar.error(_t('حدث خطأ أثناء الحفظ، حاول مجدداً.',
          'Error saving changes, please try again.'));
      return false;
    }
  }

  void _openAddCar() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ScrapyardCarFormScreen(
        onPublish: (car) => _persistCars([car, ..._cars]),
      ),
    ));
  }

  Future<void> _deleteCar(ScrapyardCarPost car) async {
    final ok = await CustomConfirmDialog.show(
      title: _t('حذف السيارة', 'Delete car'),
      message: _t('سيتم حذف منشور «${car.title}» وصوره.',
          'The "${car.title}" post and its photos will be removed.'),
      confirmText: _t('حذف', 'Delete'),
      icon: Icons.delete_outline_rounded,
    );
    if (ok == true) {
      await _persistCars(_cars.where((c) => c.id != car.id).toList());
    }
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
      final payload = <String, dynamic>{
        'address': _addressController.text.trim(),
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
        if (_isWorkshop) 'specializations': _selectedSpecialities.join(','),
      };

      final res = await _profileApi.updateProfile(payload);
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
                      trailing: _hasLocation ? _doneBadge() : null,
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
                        icon: Icons.directions_car_rounded,
                        title: _t('السيارات المتوفرة (التشليح)',
                            'Scrapyard Cars'),
                        trailing: _cars.isEmpty ? null : _countBadge(_cars.length),
                        subtitle: _t(
                          'أضف كل سيارة في منشور خاص بها مع صورها والقطع المتوفرة منها. تُنشر السيارة فور إضافتها.',
                          'Add each car as its own post with its photos and available parts. It goes live as soon as you add it.',
                        ),
                        child: _hasLocation ? _carsList() : _carsLocked(),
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
                          _isWorkshop
                              ? _t('حفظ التغييرات', 'Save Changes')
                              : _t('حفظ الموقع', 'Save Location'),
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

  Widget _carsLocked() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, size: 18, color: _muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _t('أضف موقع الرابش أولاً (على الخريطة أو بكتابة العنوان)، ثم أضف السيارات.',
                  'Add your scrapyard location first (map pin or address), then add cars.'),
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _muted,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addCarButton() {
    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: _openAddCar,
        icon: const Icon(Icons.add_rounded, size: 18, color: _orange),
        label: Text(
          _t('إضافة سيارة جديدة', 'Add a car'),
          style: GoogleFonts.cairo(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: _orange,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: _orangeSoft,
          side: const BorderSide(color: _orangeBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    );
  }

  Widget _carsList() {
    if (_cars.isEmpty) {
      return Container(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: _orangeSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.directions_car_filled_outlined,
                  size: 24, color: _orange),
            ),
            const SizedBox(height: 10),
            Text(
              _t('لم تضف أي سيارة بعد', 'No cars yet'),
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            Text(
              _t('أضف أول سيارة بصورها والقطع المتوفرة منها.',
                  'Add your first car with its photos and available parts.'),
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 11.5,
                color: _muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            _addCarButton(),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _addCarButton(),
        for (final car in _cars) ...[
          const SizedBox(height: 12),
          _carCard(car),
        ],
      ],
    );
  }

  Widget _doneBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 13, color: _green),
          const SizedBox(width: 3),
          Text(
            _t('تم', 'Done'),
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF065F46),
            ),
          ),
        ],
      ),
    );
  }

  Widget _countBadge(int n) {
    return Container(
      constraints: const BoxConstraints(minWidth: 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _orangeSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _orangeBorder),
      ),
      child: Text(
        '$n',
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: const Color(0xFFC2410C),
        ),
      ),
    );
  }

  Widget _carCard(ScrapyardCarPost car) {
    final d = car.createdAt.toLocal();
    final meta = [
      if (car.year != null) '${car.year}',
      if (car.color.isNotEmpty) car.color,
      '${d.day}/${d.month}/${d.year}',
    ].join('  •  ');

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
        boxShadow: [
          BoxShadow(
            color: _ink.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Swipeable photos, cover first.
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  itemCount: car.images.length,
                  itemBuilder: (_, i) => SafeNetworkImage(
                    url: car.images[i],
                    fallbackIcon: Icons.directions_car_rounded,
                    backgroundColor: _bg,
                  ),
                ),
                PositionedDirectional(
                  bottom: 8,
                  start: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _ink.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.photo_library_outlined,
                            size: 13, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          '${car.images.length}',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 1,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _deleteCar(car),
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: Icon(Icons.delete_outline_rounded,
                            size: 18,
                            color: _red,
                            semanticLabel: _t('حذف', 'Delete')),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  car.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                    height: 1.3,
                  ),
                ),
                Text(
                  meta,
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _muted,
                    height: 1.4,
                  ),
                ),
                if (car.parts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _t('القطع المتوفرة', 'Parts available'),
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final part in car.parts)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _orangeSoft,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _orangeBorder),
                          ),
                          child: Text(
                            scrapyardPartLabel(part),
                            style: GoogleFonts.cairo(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFC2410C),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (car.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.notes_rounded,
                              size: 14, color: _muted),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            car.notes,
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              color: const Color(0xFF334155),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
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
    Widget? trailing,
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
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing,
              ],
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
