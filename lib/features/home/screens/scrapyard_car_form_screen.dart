import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/config/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/car_data.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../auth/models/user_model.dart';

const _orange = Color(0xFFFF7A00);
const _orangeSoft = Color(0xFFFFF7ED);
const _orangeBorder = Color(0xFFFFEDD5);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _line = Color(0xFFE2E8F0);
const _bg = Color(0xFFF8FAFC);
const _maxPhotos = 6;

/// Parts a scrapyard car can still offer. Stored in Arabic, shown in the app's language.
const scrapyardParts = <String, String>{
  'محرك': 'Engine',
  'ناقل حركة (جير)': 'Gearbox',
  'أبواب': 'Doors',
  'كبوت': 'Hood',
  'صدام أمامي': 'Front bumper',
  'صدام خلفي': 'Rear bumper',
  'أضواء أمامية': 'Headlights',
  'أضواء خلفية': 'Tail lights',
  'مرايات': 'Mirrors',
  'زجاج': 'Glass',
  'كراسي': 'Seats',
  'طبلون': 'Dashboard',
  'عفشة': 'Suspension',
  'جنوط وإطارات': 'Wheels & tires',
  'رديتر': 'Radiator',
  'كمبيوتر وكهرباء': 'ECU & electrics',
};

String scrapyardPartLabel(String ar) =>
    (Get.locale?.languageCode ?? 'ar').startsWith('ar') ? ar : (scrapyardParts[ar] ?? ar);

/// Full page to publish one scrapyard car: photos, make/model/year/color, parts available, notes.
/// Uploads the photos, then hands the finished post to [onPublish], which saves it.
class ScrapyardCarFormScreen extends StatefulWidget {
  const ScrapyardCarFormScreen({super.key, required this.onPublish});

  final Future<bool> Function(ScrapyardCarPost car) onPublish;

  @override
  State<ScrapyardCarFormScreen> createState() => _ScrapyardCarFormScreenState();
}

class _ScrapyardCarFormScreenState extends State<ScrapyardCarFormScreen> {
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _color = TextEditingController();
  final _notes = TextEditingController();
  final List<XFile> _photos = [];
  final Set<String> _parts = {};
  bool _busy = false;

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  String _t(String ar, String en) => _isAr ? ar : en;

  static final List<String> _allMakes = {
    for (final brands in countryBrands.values) ...brands,
  }.toList();

  @override
  void dispose() {
    for (final c in [_make, _model, _year, _color, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final left = _maxPhotos - _photos.length;
    if (left <= 0) {
      AppSnackbar.error(_t('يمكنك رفع حتى 6 صور لكل سيارة.', 'You can upload up to 6 photos per car.'));
      return;
    }
    final picker = ImagePicker();
    final List<XFile> picked;
    if (source == ImageSource.gallery) {
      picked = await picker.pickMultiImage(imageQuality: 80);
    } else {
      final photo = await picker.pickImage(source: source, imageQuality: 80);
      picked = photo == null ? const [] : [photo];
    }
    if (picked.isNotEmpty && mounted) {
      setState(() => _photos.addAll(picked.take(left)));
    }
  }

  Future<List<String>> _upload() async {
    final client = Get.find<DioClient>().dio;
    final urls = <String>[];
    for (final file in _photos) {
      final form = dio.FormData.fromMap({
        'file': await dio.MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
      });
      final res = await client.post(ApiEndpoints.upload, data: form);
      final url = res.data is Map ? res.data['url']?.toString() : null;
      if (url != null && url.isNotEmpty) urls.add(url);
    }
    return urls;
  }

  Future<void> _publish() async {
    final make = _make.text.trim();
    final model = _model.text.trim();
    final year = int.tryParse(_year.text.trim());
    final maxYear = DateTime.now().year + 1;
    String? error;
    if (_photos.isEmpty) {
      error = _t('أضف صورة واحدة على الأقل للسيارة.', 'Add at least one photo of the car.');
    } else if (make.isEmpty || model.isEmpty) {
      error = _t('اختر الماركة والموديل.', 'Choose the make and model.');
    } else if (_year.text.trim().isNotEmpty && (year == null || year < 1950 || year > maxYear)) {
      error = _t('سنة الصنع غير صحيحة.', 'Invalid year.');
    }
    if (error != null) {
      AppSnackbar.error(error);
      return;
    }

    setState(() => _busy = true);
    var urls = const <String>[];
    try {
      urls = await _upload();
    } catch (e) {
      debugPrint('ScrapyardCarForm upload error: $e');
    }
    if (urls.isEmpty) {
      AppSnackbar.error(_t('تعذّر رفع الصور، حاول مجدداً.', 'Could not upload the photos, please try again.'));
      if (mounted) setState(() => _busy = false);
      return;
    }

    final ok = await widget.onPublish(ScrapyardCarPost(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: [make, model, if (year != null) '$year'].join(' '),
      make: make,
      model: model,
      year: year,
      color: _color.text.trim(),
      parts: scrapyardParts.keys.where(_parts.contains).toList(), // keep a stable order
      notes: _notes.text.trim(),
      images: urls,
      createdAt: DateTime.now(),
    ));
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      AppSnackbar.success(_t('تم نشر السيارة', 'Car published'));
    } else {
      setState(() => _busy = false);
    }
  }

  // ── UI ──────────────────────────────────────────────────────────────────────

  InputDecoration _decoration(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: _line),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF94A3B8)),
      counterText: '',
      filled: true,
      fillColor: _bg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: const BorderSide(color: _orange, width: 1.5)),
    );
  }

  Widget _label(String text, {bool required = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: text),
            if (required) const TextSpan(text: ' *', style: TextStyle(color: _orange)),
          ]),
          style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: _ink),
        ),
      );

  Widget _field(TextEditingController c, String hint,
      {int maxLength = 40, int maxLines = 1, TextInputType? keyboard, List<TextInputFormatter>? formatters}) {
    return TextField(
      controller: c,
      enabled: !_busy,
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: keyboard,
      inputFormatters: formatters,
      style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: _ink),
      decoration: _decoration(hint),
    );
  }

  Widget _section({required IconData icon, required String title, String? trailing, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _line, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: _orange, borderRadius: BorderRadius.circular(5)),
                child: Icon(icon, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(title,
                    style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: _ink)),
              ),
              if (trailing != null)
                Text(trailing,
                    style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: _muted)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _pickButton(ImageSource source) {
    final isCamera = source == ImageSource.camera;
    final color = isCamera ? _orange : _ink;
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: _busy ? null : () => _pick(source),
        icon: Icon(isCamera ? Icons.photo_camera_outlined : Icons.photo_library_outlined, size: 17, color: color),
        label: Text(
          isCamera ? _t('التقاط صورة', 'Camera') : _t('من المعرض', 'Gallery'),
          style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w800, color: color),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: isCamera ? _orangeSoft : Colors.white,
          side: BorderSide(color: isCamera ? _orangeBorder : _line, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
    );
  }

  Widget _photosSection() {
    return _section(
      icon: Icons.photo_camera_rounded,
      title: _t('صور السيارة', 'Car photos'),
      trailing: '${_photos.length}/$_maxPhotos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            _pickButton(ImageSource.camera),
            const SizedBox(width: 8),
            _pickButton(ImageSource.gallery),
          ]),
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < _photos.length; i++)
                  Stack(
                    fit: StackFit.expand,
                    children: [
                      SafeNetworkImage(url: _photos[i].path, borderRadius: BorderRadius.circular(6)),
                      if (i == 0)
                        PositionedDirectional(
                          bottom: 4,
                          start: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: _ink.withOpacity(0.75), borderRadius: BorderRadius.circular(4)),
                            child: Text(_t('الغلاف', 'Cover'),
                                style: GoogleFonts.cairo(fontSize: 9.5, fontWeight: FontWeight.w700, color: Colors.white)),
                          ),
                        ),
                      PositionedDirectional(
                        top: 4,
                        end: 4,
                        child: GestureDetector(
                          onTap: _busy ? null : () => setState(() => _photos.removeAt(i)),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(color: _ink, shape: BoxShape.circle),
                            child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailsSection() {
    return _section(
      icon: Icons.directions_car_rounded,
      title: _t('بيانات السيارة', 'Car details'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label(_t('الماركة', 'Make'), required: true),
          AbsorbPointer(
            absorbing: _busy,
            child: SearchableDropdownField(
              controller: _make,
              title: _t('الماركة', 'Make'),
              hint: _t('مثال: تويوتا', 'e.g. Toyota'),
              optionsBuilder: () => _allMakes,
              onSelected: (_) => _model.clear(),
              decoration: _decoration(''),
            ),
          ),
          const SizedBox(height: 12),
          _label(_t('الموديل', 'Model'), required: true),
          AbsorbPointer(
            absorbing: _busy,
            child: SearchableDropdownField(
              controller: _model,
              title: _t('الموديل', 'Model'),
              hint: _t('مثال: كامري', 'e.g. Camry'),
              optionsBuilder: () => getModelsForBrand(_make.text),
              decoration: _decoration(''),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _label(_t('سنة الصنع', 'Year')),
                    _field(_year, _t('مثال: 2015', 'e.g. 2015'),
                        maxLength: 4,
                        keyboard: TextInputType.number,
                        formatters: [FilteringTextInputFormatter.digitsOnly]),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _label(_t('اللون', 'Color')),
                    _field(_color, _t('مثال: أبيض', 'e.g. White'), maxLength: 30),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _partsSection() {
    return _section(
      icon: Icons.build_rounded,
      title: _t('القطع المتوفرة من السيارة', 'Parts available'),
      trailing: _parts.isEmpty ? null : '${_parts.length}',
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final part in scrapyardParts.keys)
            FilterChip(
              label: Text(scrapyardPartLabel(part)),
              selected: _parts.contains(part),
              onSelected: _busy
                  ? null
                  : (on) => setState(() => on ? _parts.add(part) : _parts.remove(part)),
              labelStyle: GoogleFonts.cairo(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: _parts.contains(part) ? const Color(0xFFC2410C) : _ink,
              ),
              backgroundColor: Colors.white,
              selectedColor: _orangeSoft,
              checkmarkColor: _orange,
              side: BorderSide(color: _parts.contains(part) ? _orange : _line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
        ],
      ),
    );
  }

  Widget _notesSection() {
    return _section(
      icon: Icons.notes_rounded,
      title: _t('ملاحظات (اختياري)', 'Notes (optional)'),
      child: _field(
        _notes,
        _t('مثال: السيارة بحادث أمامي، المحرك يعمل', 'e.g. Front collision, engine runs'),
        maxLength: 300,
        maxLines: 4,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          _t('إضافة سيارة', 'Add a car'),
          style: GoogleFonts.cairo(fontSize: 15.5, fontWeight: FontWeight.w800, color: _ink),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _photosSection(),
                    const SizedBox(height: 14),
                    _detailsSection(),
                    const SizedBox(height: 14),
                    _partsSection(),
                    const SizedBox(height: 14),
                    _notesSection(),
                  ],
                ),
              ),
            ),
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
                  onPressed: _busy ? null : _publish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _orange.withOpacity(0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : Text(
                          _t('نشر السيارة', 'Publish car'),
                          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
