import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class SubmitOfferScreen extends StatefulWidget {
  const SubmitOfferScreen({super.key});

  @override
  State<SubmitOfferScreen> createState() => _SubmitOfferScreenState();
}

class _SubmitOfferScreenState extends State<SubmitOfferScreen> {
  String selectedCondition = 'new';
  String selectedTimeframe = '1-2 يوم';

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1),
                ),
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Icon(
                      (Get.locale?.languageCode == 'en')
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: const Color(0xFFFF7A00),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            'Spurgo',
            style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 22),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5)),
                ),
                child: const Center(
                  child: Icon(Icons.person_outline_rounded, color: Color(0xFFFF7A00), size: 18),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Request Header Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2),
                  child: Column(
                    children: [
                      Container(
                        height: 3,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF7A00),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(3.2)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFFFEDD5)),
                              ),
                              child: const Center(
                                child: Icon(Icons.construction_rounded, color: Color(0xFFFF7A00), size: 28),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7ED),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: const Color(0xFFFFEDD5)),
                                    ),
                                    child: Text(
                                      'الطلب #A52A4335',
                                      style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'BMW X3',
                                    style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                                  ),
                                  Text(
                                    'اختبار مواصفات القطعة',
                                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Text(
                'item_condition'.tr,
                style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              _buildConditionSelector(),

              const SizedBox(height: 20),
              Text(
                'offer_price'.tr,
                style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              _buildPriceInput(),
              const SizedBox(height: 6),
              Text(
                'excluding_taxes'.tr.isNotEmpty && 'excluding_taxes'.tr != 'excluding_taxes'
                    ? 'excluding_taxes'.tr
                    : 'باستثناء ضرائب الشحن والمناولة.',
                style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 11.5),
              ),

              const SizedBox(height: 20),
              Text(
                'estimated_delivery'.tr,
                style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              _buildDropdownField(selectedTimeframe),

              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'رقم الهاتف',
                    style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                  ),
                  const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              _buildPhoneInput(),

              const SizedBox(height: 20),
              Text(
                'المنطقة / المدينة',
                style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              _buildCityDropdown('الجفارة'),

              const SizedBox(height: 20),
              Text(
                'additional_notes'.tr,
                style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              _buildMultilineTextField('ملاحظات إضافية للمشتري (اختياري)...'),

              const SizedBox(height: 16),
              _buildPrivacyNote(),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Get.snackbar(
                    'تم تقديم العرض',
                    'تم إرسال عرضك بنجاح إلى المشتري.',
                    backgroundColor: const Color(0xFFFF7A00),
                    colorText: Colors.white,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7A00),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'send_offer'.tr.isNotEmpty && 'send_offer'.tr != 'send_offer' ? 'send_offer'.tr : 'تقديم العرض',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.send_rounded, size: 14),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConditionSelector() {
    final conditions = [
      {'key': 'new', 'label': 'جديد'},
      {'key': 'used', 'label': 'مستعمل'},
      {'key': 'refurbished', 'label': 'مجدد'},
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: conditions.map((item) {
          final isSelected = selectedCondition == item['key'];
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedCondition = item['key']!),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFF7A00) : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    item['label']!,
                    style: GoogleFonts.cairo(
                      color: isSelected ? Colors.white : const Color(0xFF64748B),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPriceInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              keyboardType: TextInputType.number,
              style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: GoogleFonts.cairo(color: const Color(0xFFCBD5E1)),
                border: InputBorder.none,
              ),
            ),
          ),
          Text(
            'د.ل',
            style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFFFF7A00)),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TextField(
                keyboardType: TextInputType.phone,
                style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                decoration: InputDecoration(
                  hintText: '913549760',
                  hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFFF7A00), size: 18),
                const SizedBox(width: 4),
                Text(
                  '+218 🇱🇾',
                  style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCityDropdown(String cityName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFFF7A00), size: 20),
          Row(
            children: [
              Text(
                cityName,
                style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.map_outlined, color: Color(0xFF94A3B8), size: 18),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String value) {
    final options = ['1-2 يوم', '3-5 أيام', 'أسبوع واحد', 'أسبوعين أو أكثر'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedTimeframe,
          isExpanded: true,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(4),
          elevation: 3,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFFF7A00), size: 20),
          style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 13),
          onChanged: (val) {
            if (val != null) {
              setState(() => selectedTimeframe = val);
            }
          },
          items: options
              .map((e) {
                final isSel = selectedTimeframe == e;
                return DropdownMenuItem<String>(
                  value: e,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      color: isSel ? const Color(0xFFFFF7ED) : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e,
                          style: GoogleFonts.cairo(
                            fontWeight: isSel ? FontWeight.w900 : FontWeight.w600,
                            color: isSel ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                            fontSize: 13,
                          ),
                        ),
                        if (isSel)
                          const Icon(Icons.check_rounded, color: Color(0xFFFF7A00), size: 16),
                      ],
                    ),
                  ),
                );
              })
              .toList(),
        ),
      ),
    );
  }

  Widget _buildMultilineTextField(String hint) {
    return Container(
      padding: const EdgeInsets.all(12),
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        maxLines: 4,
        style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildPrivacyNote() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, color: Color(0xFF2563EB), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'offer_private_note'.tr.isNotEmpty && 'offer_private_note'.tr != 'offer_private_note'
                  ? 'offer_private_note'.tr
                  : 'معلومات الاتصال ورقم الهاتف محمية وتستعمل لغرض المطابقة فقط.',
              style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF1E40AF), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
