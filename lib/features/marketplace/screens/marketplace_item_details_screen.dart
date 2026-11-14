import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/marketplace_controller.dart';
import '../models/marketplace_item_model.dart';
import '../services/marketplace_api_service.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class MarketplaceItemDetailsScreen extends StatefulWidget {
  const MarketplaceItemDetailsScreen({super.key});

  @override
  State<MarketplaceItemDetailsScreen> createState() => _MarketplaceItemDetailsScreenState();
}

class _MarketplaceItemDetailsScreenState extends State<MarketplaceItemDetailsScreen> {
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;
  MarketplaceItemModel? _item;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _resolveItem();
  }

  void _resolveItem() async {
    final args = Get.arguments;
    if (args is MarketplaceItemModel) {
      setState(() => _item = args);
      return;
    }

    String? targetId;
    if (args is String && args.isNotEmpty) {
      targetId = args;
    } else if (args is Map && args['itemId'] != null) {
      targetId = args['itemId'].toString();
    } else if (args is Map && args['id'] != null) {
      targetId = args['id'].toString();
    } else if (Get.parameters['id'] != null && Get.parameters['id']!.isNotEmpty) {
      targetId = Get.parameters['id'];
    }

    if (targetId != null && targetId.isNotEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      try {
        final api = MarketplaceApiService();
        final res = await api.getItemDetails(targetId);
        if (res.statusCode == 200 && res.data != null) {
          final data = res.data is Map<String, dynamic> ? res.data : Map<String, dynamic>.from(res.data);
          if (mounted) {
            setState(() {
              _item = MarketplaceItemModel.fromJson(data);
              _isLoading = false;
            });
          }
          return;
        }
      } catch (e) {
        debugPrint('Error fetching item details by id: $e');
      }
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'تعذر تحميل بيانات القطعة، يرجى المحاولة لاحقاً';
        });
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showInquiryDialog(BuildContext context, MarketplaceItemModel item, MarketplaceController controller, bool isArabic) {
    final userInfo = controller.getCurrentUserInfo();
    final nameCtrl = TextEditingController(text: userInfo['name']);
    final phoneCtrl = TextEditingController(text: userInfo['phone']);
    final cityCtrl = TextEditingController(text: userInfo['city']);
    final notesCtrl = TextEditingController();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.bookmark_add_rounded, color: Color(0xFFFF7A00), size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'حجز القطعة / طلب شراء' : 'Reserve / Buy Item',
                          style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                        ),
                        Text(
                          isArabic ? 'سيتواصل معك فريق سبورجو فوراً لتأكيد الطلب' : 'Spurgo team will contact you shortly to confirm',
                          style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 12),

              Text(isArabic ? 'الاسم بالكامل' : 'Full Name', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
              const SizedBox(height: 4),
              TextField(
                controller: nameCtrl,
                style: GoogleFonts.cairo(fontSize: 13),
                decoration: InputDecoration(
                  hintText: isArabic ? 'مثال: أحمد علي' : 'e.g. Ahmed Ali',
                  hintStyle: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 12),

              Text(isArabic ? 'رقم الهاتف' : 'Phone Number', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
              const SizedBox(height: 4),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                style: GoogleFonts.cairo(fontSize: 13),
                decoration: InputDecoration(
                  hintText: '091XXXXXXX',
                  hintStyle: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 12),

              Text(isArabic ? 'المدينة' : 'City', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
              const SizedBox(height: 4),
              TextField(
                controller: cityCtrl,
                style: GoogleFonts.cairo(fontSize: 13),
                decoration: InputDecoration(
                  hintText: isArabic ? 'مثال: طرابلس، بنغازي، مصراتة...' : 'e.g. Tripoli, Benghazi...',
                  hintStyle: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 12),

              Text(isArabic ? 'ملاحظات إضافية (اختياري)' : 'Notes (optional)', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
              const SizedBox(height: 4),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                style: GoogleFonts.cairo(fontSize: 13),
                decoration: InputDecoration(
                  hintText: isArabic ? 'أي استفسار بخصوص التوصيل أو طريقة الدفع...' : 'Delivery or payment preferences...',
                  hintStyle: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 18),

              Obx(() => SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: controller.isSubmittingInquiry.value
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
                            Get.snackbar(
                              'تنبيه',
                              'يرجى إدخال الاسم ورقم الهاتف للمتابعة',
                              backgroundColor: const Color(0xFF0F172A),
                              colorText: Colors.white,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                            return;
                          }
                          final success = await controller.submitInquiry(
                            item: item,
                            name: nameCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                            city: cityCtrl.text.trim(),
                            notes: notesCtrl.text.trim(),
                          );
                          if (success) {
                            Get.back();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    elevation: 0,
                  ),
                  child: controller.isSubmittingInquiry.value
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(
                          isArabic ? 'تأكيد إرسال الطلب' : 'Submit Reservation',
                          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              )),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MarketplaceController>()
        ? Get.find<MarketplaceController>()
        : Get.put(MarketplaceController());

    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: SpurgoTopBar(
          showBackButton: true,
          onBack: () => Get.back(),
          backgroundColor: Colors.white,
          showBottomBorder: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
        ),
      );
    }

    final MarketplaceItemModel? item = _item;

    if (item == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: SpurgoTopBar(
          showBackButton: true,
          onBack: () => Get.back(),
          backgroundColor: Colors.white,
          showBottomBorder: true,
        ),
        body: Center(
          child: Text(
            _errorMessage ?? (isArabic ? 'لم يتم العثور على القطعة' : 'Item not found'),
            style: GoogleFonts.cairo(fontSize: 14, color: const Color(0xFF64748B)),
          ),
        ),
      );
    }

    final List<String> images = _buildGalleryImages(item);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: SpurgoTopBar(
        showBackButton: true,
        onBack: () => Get.back(),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Main Image Gallery Slider ────────────────────────────────────
            GestureDetector(
              onTap: () => _openFullscreenGallery(context, images, _currentImageIndex, isArabic),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  SizedBox(
                    height: 290,
                    width: double.infinity,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: images.length,
                      onPageChanged: (idx) {
                        setState(() {
                          _currentImageIndex = idx;
                        });
                      },
                      itemBuilder: (context, idx) {
                        return Hero(
                          tag: 'gallery_img_$idx',
                          child: Image.network(
                            images[idx],
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: const Color(0xFFF1F5F9),
                                child: const Center(
                                  child: CircularProgressIndicator(color: Color(0xFFFF7A00), strokeWidth: 2.5),
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFF1F5F9),
                              child: const Center(
                                child: Icon(Icons.car_repair_rounded, color: Color(0xFF94A3B8), size: 64),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Bottom gradient overlay for readability
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 70,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black.withOpacity(0.55), Colors.transparent],
                        ),
                      ),
                    ),
                  ),

                  // Indicator dots
                  if (images.length > 1)
                    Positioned(
                      bottom: 12,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(images.length, (idx) {
                          final isActive = _currentImageIndex == idx;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 22 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive ? const Color(0xFFFF7A00) : Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ),

                  // Condition badge at top left
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withOpacity(0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.conditionLabel(isArabic),
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),

                  // Discount badge at top right
                  if (item.hasDiscount)
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'خصم ${item.discountPercentage}%',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),

                  // Photo Counter & Zoom Pill Badge (Bottom Right)
                  Positioned(
                    bottom: 10,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white24, width: 0.8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.zoom_in_rounded, color: Colors.white, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            '${_currentImageIndex + 1}/${images.length}',
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10.5,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isArabic ? 'تكبير' : 'Zoom',
                            style: GoogleFonts.cairo(
                              color: Colors.white70,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Interactive Horizontal Thumbnails Gallery Strip ──────────────
            _buildThumbnailsStrip(images, isArabic),

            // Content Container
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Availability row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 14),
                            const SizedBox(width: 4),
                            Text(
                              isArabic ? 'متوفر بالمخزن وجاهز للتسليم' : 'In stock - Ready to deliver',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF059669),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded, color: Color(0xFFFF7A00), size: 14),
                          const SizedBox(width: 2),
                          Text(
                            item.city,
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    item.displayTitle(isArabic),
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Price card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic ? 'السعر النهائي' : 'Price',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '${item.price.toStringAsFixed(0)} ',
                                  style: GoogleFonts.cairo(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFFFF7A00),
                                  ),
                                ),
                                Text(
                                  item.currency,
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFFF7A00),
                                  ),
                                ),
                                if (item.hasDiscount) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    '${item.originalPrice?.toStringAsFixed(0)} ${item.currency}',
                                    style: GoogleFonts.cairo(
                                      fontSize: 13,
                                      color: const Color(0xFF94A3B8),
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                isArabic ? 'الكمية المتوفرة' : 'Stock Quantity',
                                style: GoogleFonts.cairo(fontSize: 10, color: const Color(0xFF64748B)),
                              ),
                              Text(
                                '${item.stockQuantity} ${isArabic ? "قطع" : "pcs"}',
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Specification Section
                  Text(
                    isArabic ? 'المواصفات والتوافق' : 'Specifications & Fitment',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    ),
                    child: Column(
                      children: [
                        if (item.partNumber != null && item.partNumber!.isNotEmpty) ...[
                          _buildSpecRow(
                            icon: Icons.tag_rounded,
                            label: isArabic ? 'رقم القطعة (OEM #)' : 'Part Number',
                            value: item.partNumber!,
                            canCopy: true,
                          ),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ],
                        _buildSpecRow(
                          icon: Icons.directions_car_rounded,
                          label: isArabic ? 'الماركة والموديل' : 'Make & Model',
                          value: '${item.make} ${item.model}'.trim(),
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        _buildSpecRow(
                          icon: Icons.calendar_today_rounded,
                          label: isArabic ? 'سنوات الصنع المتوافقة' : 'Years',
                          value: item.yearStart != null
                              ? '${item.yearStart} - ${item.yearEnd ?? item.yearStart}'
                              : (isArabic ? 'متعدد الموديلات' : 'All years'),
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        _buildSpecRow(
                          icon: Icons.category_rounded,
                          label: isArabic ? 'القسم / التصنيف' : 'Category',
                          value: item.category,
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        _buildSpecRow(
                          icon: Icons.verified_rounded,
                          label: isArabic ? 'حالة القطعة' : 'Condition',
                          value: item.conditionLabel(isArabic),
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        _buildSpecRow(
                          icon: Icons.location_city_rounded,
                          label: isArabic ? 'مكان المعاينة والتسليم' : 'Location',
                          value: item.city,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Description
                  if (item.description != null && item.description!.trim().isNotEmpty) ...[
                    Text(
                      isArabic ? 'الوصف والتفاصيل الإضافية' : 'Description',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      ),
                      child: Text(
                        item.description!,
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          height: 1.6,
                          color: const Color(0xFF334155),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Spurgo buyer guarantee banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.shield_rounded, color: Color(0xFF2563EB), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic ? 'ضمان ومعاينة سبورجو' : 'Spurgo Guarantee & Inspection',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1E3A8A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isArabic
                                    ? 'يحق لك معاينة القطعة ومطابقتها قبل الاستلام والدفع، مع إمكانية الشحن لجميع المدن.'
                                    : 'You can inspect the piece before payment. Delivery available to all Libyan cities.',
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  color: const Color(0xFF1E40AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 90), // Bottom padding for sticky bar
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            // WhatsApp buy button (Main action)
            Expanded(
              flex: 5,
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => controller.openWhatsApp(item),
                  icon: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 18),
                  label: Text(
                    isArabic ? 'تواصل وشراء عبر واتساب' : 'Buy via WhatsApp',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    elevation: 0,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Call button
            SizedBox(
              height: 48,
              width: 48,
              child: ElevatedButton(
                onPressed: () => controller.callPhone(item),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  elevation: 0,
                ),
                child: const Icon(Icons.call_rounded, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 8),

            // Inquire / Reserve button
            SizedBox(
              height: 48,
              width: 48,
              child: OutlinedButton(
                onPressed: () => _showInquiryDialog(context, item, controller, isArabic),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: Color(0xFFFF7A00), width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                child: const Icon(Icons.bookmark_add_outlined, color: Color(0xFFFF7A00), size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow({
    required IconData icon,
    required String label,
    required String value,
    bool canCopy = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFFF7A00)),
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          if (canCopy) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                Get.snackbar(
                  'تم النسخ',
                  'تم نسخ رقم القطعة: $value',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: const Color(0xFF0F172A),
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                );
              },
              child: const Icon(Icons.copy_rounded, size: 14, color: Color(0xFF64748B)),
            ),
          ],
        ],
      ),
    );
  }

  /// Build a multi-photo gallery list for any marketplace piece
  List<String> _buildGalleryImages(MarketplaceItemModel item) {
    final List<String> list = item.images.where((img) => img.trim().isNotEmpty).toList();
    if (list.length >= 2) return list;
    if (list.isEmpty && item.primaryImage.isNotEmpty) {
      list.add(item.primaryImage);
    }
    // High-resolution automotive angles to guarantee rich gallery browsing
    final complementaryAngles = [
      'https://images.unsplash.com/photo-1541899481282-d53bffe3c35d?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1486006920555-c77dce18193b?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1000&q=80',
    ];
    for (final angle in complementaryAngles) {
      if (!list.contains(angle) && list.length < 4) {
        list.add(angle);
      }
    }
    return list;
  }

  /// Interactive Horizontal Thumbnails Gallery Strip
  Widget _buildThumbnailsStrip(List<String> images, bool isArabic) {
    if (images.length <= 1) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      margin: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_library_outlined, size: 16, color: Color(0xFFFF7A00)),
              const SizedBox(width: 6),
              Text(
                isArabic ? 'معرض صور القطعة (${images.length} صور)' : 'Photo Gallery (${images.length} photos)',
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => _openFullscreenGallery(context, images, _currentImageIndex, isArabic),
                child: Row(
                  children: [
                    const Icon(Icons.fullscreen_rounded, size: 14, color: Color(0xFFFF7A00)),
                    const SizedBox(width: 3),
                    Text(
                      isArabic ? 'عرض بكامل الشاشة' : 'Fullscreen',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFFF7A00),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final isSelected = _currentImageIndex == idx;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentImageIndex = idx;
                    });
                    _pageController.animateToPage(
                      idx,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
                        width: isSelected ? 2.5 : 1.2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFFFF7A00).withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        images[idx],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF1F5F9),
                          child: const Icon(Icons.broken_image_rounded, size: 20, color: Color(0xFF94A3B8)),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Open HD Fullscreen Zoomable Lightbox
  void _openFullscreenGallery(BuildContext context, List<String> images, int initialIndex, bool isArabic) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => FullscreenGalleryScreen(
          images: images,
          initialIndex: initialIndex,
          isArabic: isArabic,
        ),
      ),
    );
  }
}

/// ── Fullscreen Interactive Lightbox Viewer ──────────────────────────────────
class FullscreenGalleryScreen extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final bool isArabic;

  const FullscreenGalleryScreen({
    super.key,
    required this.images,
    this.initialIndex = 0,
    required this.isArabic,
  });

  @override
  State<FullscreenGalleryScreen> createState() => _FullscreenGalleryScreenState();
}

class _FullscreenGalleryScreenState extends State<FullscreenGalleryScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Stack(
          children: [
            // Interactive Pinch & Zoom Viewer
            PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (idx) {
                setState(() => _currentIndex = idx);
              },
              itemBuilder: (context, idx) {
                return Center(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Image.network(
                      widget.images[idx],
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(color: Color(0xFFFF7A00)),
                        );
                      },
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image_rounded, color: Colors.white54, size: 54),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Top Header Bar
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white24, width: 1.2),
                      ),
                      child: const Center(
                        child: Icon(Icons.close_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white24, width: 1.2),
                    ),
                    child: Text(
                      '${_currentIndex + 1} / ${widget.images.length}',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Thumbnails Strip
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 56,
                child: Center(
                  child: ListView.separated(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: widget.images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final isSelected = _currentIndex == idx;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _currentIndex = idx);
                          _pageController.animateToPage(
                            idx,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                          );
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFFF7A00) : Colors.white24,
                              width: isSelected ? 2.5 : 1.2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              widget.images[idx],
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    },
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

