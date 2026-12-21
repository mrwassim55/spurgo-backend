import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/create_offer_controller.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../../requests/models/accessory_request_model.dart';
import 'package:spurgo/core/utils/local_photo.dart';

class CreateOfferStep4Screen extends GetView<CreateOfferController> {
  const CreateOfferStep4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    controller.initFromArguments(Get.arguments);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Compact Request Context Strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                ),
                child: Row(
                  children: [
                    Obx(() {
                      final hasImg = controller.selectedImages.isNotEmpty;
                      return Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(4),
                          image: hasImg
                              ? DecorationImage(
                                  image: localPhoto(controller.selectedImages.first),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: hasImg
                            ? null
                            : const Icon(Icons.build_rounded, color: Colors.white, size: 19),
                      );
                    }),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(() => Text(
                                controller.vehicleBrand.value.isNotEmpty
                                    ? '${controller.vehicleBrand.value} ${controller.modelName.value}'.trim()
                                    : 'custom_part_listing'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                  height: 1.2,
                                ),
                              )),
                          Obx(() {
                            final desc = controller.partDescription.value.trim();
                            return Text(
                              desc.isNotEmpty ? desc : 'specify_part_compatibility'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF64748B),
                                fontSize: 11.5,
                                height: 1.25,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() {
                      final idValue = controller.requestId.value;
                      final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
                      final hasId = idValue != null && idValue.isNotEmpty && idValue != 'N/A';
                      final shortId = hasId
                          ? requestRef(idValue)
                          : '';
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFFDBA74)),
                        ),
                        child: hasId
                            ? Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  '#$shortId',
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFFC2410C),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                              )
                            : Text(
                                isAr ? 'عرض مخصص' : 'Custom',
                                style: GoogleFonts.cairo(
                                  color: const Color(0xFFC2410C),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 14),
              _buildSectionHeader('item_condition'.tr, Icons.verified_outlined),
              const SizedBox(height: 10),
              _buildConditionSelector(),
              
              const SizedBox(height: 20),
              _buildSectionHeader('offer_price'.tr, Icons.payments_outlined),
              const SizedBox(height: 10),
              _buildPriceInput(),
              const SizedBox(height: 6),
              Text('excluding_taxes'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11.5)),

              const SizedBox(height: 20),
              _buildSectionHeader('offer_photo_title'.tr, Icons.photo_camera_outlined),
              const SizedBox(height: 10),
              _buildPhotoSection(),
              
              Obx(() {
                if (controller.requestId.value == null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildSectionHeader('available_quantity'.tr, Icons.inventory_2_outlined),
                      const SizedBox(height: 10),
                      _buildQuantitySelector(),
                    ],
                  );
                }
                return const SizedBox.shrink();
              }),

              const SizedBox(height: 20),
              _buildSectionHeader('estimated_delivery'.tr, Icons.local_shipping_outlined),
              const SizedBox(height: 10),
              _buildDropdownField('select_timeframe'.tr),

              const SizedBox(height: 20),
              _buildSectionHeader('offer_options_title'.tr, Icons.tune_rounded),
              const SizedBox(height: 10),
              Obx(() => IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildOptionTile(
                            icon: Icons.local_shipping_outlined,
                            iconColor: const Color(0xFF2563EB),
                            title: 'delivery_available'.tr,
                            subtitle: 'delivery_available_desc'.tr,
                            value: controller.deliveryAvailable.value,
                            onChanged: (v) => controller.setDeliveryAvailable(v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildOptionTile(
                            icon: Icons.swap_horiz_rounded,
                            iconColor: const Color(0xFF7C3AED),
                            title: 'exchange_available'.tr,
                            subtitle: 'exchange_available_desc'.tr,
                            value: controller.exchangeAvailable.value,
                            onChanged: (v) => controller.exchangeAvailable.value = v,
                          ),
                        ),
                      ],
                    ),
                  )),

              const SizedBox(height: 20),
              _buildSectionHeader('additional_notes'.tr, Icons.note_alt_outlined),
              const SizedBox(height: 10),
              _buildMultilineTextField('notes_placeholder'.tr),
              
              const SizedBox(height: 16),
              _buildPrivacyNote(),
              
              const SizedBox(height: 24),
              _buildBottomActions(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Part photo: preview with a remove button once taken; camera first, gallery as the alternative.
  Widget _buildPhotoSection() {
    const orange = Color(0xFFFF7A00);
    return Obx(() {
      final path = controller.selectedImages.isNotEmpty ? controller.selectedImages.first : null;
      final buttons = Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () => controller.pickOfferPhoto(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_rounded, size: 19, color: Colors.white),
                label: Text('take_photo_btn'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () => controller.pickOfferPhoto(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined, size: 19, color: Color(0xFF334155)),
                label: Text('gallery_btn'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF334155))),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
            ),
          ),
        ],
      );

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (path == null)
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: orange.withOpacity(0.25)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_outlined, color: orange, size: 32),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('offer_photo_hint'.tr,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF9A3412), height: 1.4)),
                    ),
                  ],
                ),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      path.startsWith('http') || path.startsWith('/uploads/')
                          ? Image.network(path, fit: BoxFit.cover)
                          : Image(image: localPhoto(path), fit: BoxFit.cover),
                      PositionedDirectional(
                        top: 8,
                        end: 8,
                        child: Material(
                          color: Colors.black.withOpacity(0.55),
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: 'remove_photo_tip'.tr,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                            onPressed: controller.selectedImages.clear,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            buttons,
          ],
        ),
      );
    });
  }

  // Toggle card: the whole card is the tap target, with a clear on/off state (orange + check when on).
  Widget _buildOptionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    const orange = Color(0xFFFF7A00);
    return Semantics(
      checked: value,
      button: true,
      label: title,
      child: Material(
        color: value ? const Color(0xFFFFF7ED) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: value ? orange : const Color(0xFFE2E8F0), width: value ? 1.6 : 1.2),
        ),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(!value);
          },
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: iconColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(icon, size: 19, color: Colors.white),
                    ),
                    const Spacer(),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: value ? orange : Colors.white,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: value ? orange : const Color(0xFFCBD5E1), width: 1.6),
                      ),
                      child: value ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A), height: 1.3)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 2,
                    style: GoogleFonts.cairo(fontSize: 10.5, color: const Color(0xFF64748B), height: 1.35)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFFF7A00)),
        const SizedBox(width: 6),
        Text(
          title,
          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('quantity_in_stock'.tr, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13)),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  if (controller.selectedQuantity.value > 1) {
                    controller.selectedQuantity.value--;
                  }
                },
                icon: const Icon(Icons.remove_circle_outline_rounded, color: Color(0xFF94A3B8), size: 20),
              ),
              const SizedBox(width: 4),
              Obx(() => Text(
                '${controller.selectedQuantity.value}',
                style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15, color: const Color(0xFF0F172A)),
              )),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () => controller.selectedQuantity.value++,
                icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFFF7A00), size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 56,
      leading: const SpurgoBackButton(),
      title: Text(
        'send_offer'.tr,
        style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.w900, fontSize: 18),
      ),
      centerTitle: true,
      actions: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Text(
                'step_4_of_4'.tr,
                style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontSize: 11, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: const Color(0xFFF1F5F9), height: 1.0),
      ),
    );
  }

  Widget _buildConditionSelector() {
    final conditions = ['New', 'Used', 'Alternative']; // client doc §7: new / used / alternative
    return Obx(() => Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: conditions.map((cond) {
          final isSelected = controller.selectedCondition.value == cond;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.selectedCondition.value = cond,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFF7A00) : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    cond.tr,
                    style: GoogleFonts.cairo(
                      color: isSelected ? Colors.white : const Color(0xFF64748B),
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ));
  }

  Widget _buildPriceInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.priceController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8)),
                border: InputBorder.none,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFFFEDD5)),
            ),
            child: Text(
              'د.ل',
              style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w900, color: const Color(0xFFFF7A00)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String value) {
    return Obx(() {
      final selected = controller.estimatedDelivery.value;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(6),
            elevation: 4,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
            style: GoogleFonts.cairo(color: const Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 13),
            onChanged: (val) {
              if (val != null) controller.setEstimatedDelivery(val);
            },
            items: ['Pickup from store', '1-2 days', '3-5 days', '1 week', '2+ weeks']
                .map((e) {
                  final isSel = selected == e;
                  return DropdownMenuItem<String>(
                    value: e,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      decoration: BoxDecoration(
                        color: isSel ? const Color(0xFFF0F9FF) : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            e.tr,
                            style: GoogleFonts.cairo(
                              fontWeight: isSel ? FontWeight.w900 : FontWeight.w600,
                              color: isSel ? const Color(0xFF0284C7) : const Color(0xFF0F172A),
                              fontSize: 13,
                            ),
                          ),
                          if (isSel)
                            const Icon(Icons.check_rounded, color: Color(0xFF0284C7), size: 16),
                        ],
                      ),
                    ),
                  );
                })
                .toList(),
          ),
        ),
      );
    });
  }

  Widget _buildMultilineTextField(String hint) {
    return Container(
      padding: const EdgeInsets.all(12),
      height: 100,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: TextField(
        controller: controller.notesController,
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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, color: Color(0xFF2563EB), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'offer_private_note'.tr,
              style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF1E40AF), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      return ElevatedButton(
        onPressed: isSubmitting ? null : () => controller.submitOffer(),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSubmitting ? const Color(0xFFCBD5E1) : const Color(0xFFFF7A00),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: isSubmitting ? 0 : 2,
          shadowColor: isSubmitting ? Colors.transparent : const Color(0xFFFF7A00).withOpacity(0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'send_offer'.tr,
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.send_rounded, size: 16),
          ],
        ),
      );
    });
  }
}
