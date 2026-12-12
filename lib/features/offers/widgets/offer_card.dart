import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/offer_model.dart';
import '../controllers/offers_controller.dart';

class OfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Widget? footer;

  const OfferCard({super.key, required this.offer, this.onTap, this.onDelete, this.footer});

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> mismatches = [];
    if (offer.request != null) {
      try {
        final offersCtrl = Get.find<OffersController>();
        mismatches = offersCtrl.getMismatchedDetails(offer.request!, offer);
      } catch (_) {}
    }

    final accentColor = offer.status.toLowerCase() == 'accepted'
        ? const Color(0xFF16A34A)
        : (offer.status.toLowerCase() == 'rejected' ? const Color(0xFFDC2626) : const Color(0xFFFF7A00));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: accentColor.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.2),
        child: Column(
          children: [
            // Top Accent Line
            Container(
              height: 3,
              width: double.infinity,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3.2)),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Thumbnail / Icon Block
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFFFEDD5)),
                            ),
                            child: const Center(
                              child: Icon(Icons.inventory_2_rounded, color: Color(0xFFFF7A00), size: 26),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        offer.description,
                                        style: GoogleFonts.cairo(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          color: const Color(0xFF0F172A),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    _buildStatusBadge(offer.status),
                                    if (onDelete != null) ...[
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: onDelete,
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFEF2F2),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: const Color(0xFFFEE2E2)),
                                          ),
                                          child: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600, size: 16),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Builder(
                                  builder: (context) {
                                    final rawLoc = [offer.city, offer.region].join(' ');
                                    final containsArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(rawLoc);
                                    
                                    String displayLoc = '';
                                    if (containsArabic) {
                                      displayLoc = [offer.city, offer.region]
                                          .map((s) => s.replaceAll(RegExp(r'[a-zA-Z0-9\+\,]+'), '').trim())
                                          .where((s) => s.isNotEmpty)
                                          .join('، ');
                                    } else {
                                      displayLoc = offer.city.toLowerCase().contains('tripoli') ? 'طرابلس' : offer.city.replaceAll(RegExp(r'[a-zA-Z0-9\+\,]+'), '').trim();
                                    }

                                    if (displayLoc.isEmpty) displayLoc = 'طرابلس';

                                    return Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.location_on_rounded, color: Color(0xFFFF7A00), size: 12),
                                          const SizedBox(width: 4),
                                          Text(
                                            displayLoc,
                                            style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 11.5, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 10),
                                // Scrollable Tag Row (Fixes 20px overflow)
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  child: Row(
                                    children: [
                                      _buildInfoBadge(offer.condition, const Color(0xFFEFF6FF), const Color(0xFF2563EB)),
                                      const SizedBox(width: 6),
                                      _buildInfoBadge(offer.deliveryTime.tr, const Color(0xFFF0FDF4), const Color(0xFF16A34A)),
                                      if (mismatches.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        _buildInfoBadge('spec_mismatch', const Color(0xFFFFF7ED), const Color(0xFFFF7A00), icon: Icons.warning_amber_rounded),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'asking_price'.tr,
                                style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${offer.price.toInt() == offer.price ? offer.price.toInt() : offer.price.toStringAsFixed(2)} د.ل',
                                style: GoogleFonts.cairo(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFFFF7A00),
                                ),
                              ),
                            ],
                          ),
                          if (offer.requestId != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF7A00),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF7A00).withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'request_response'.tr,
                                    style: GoogleFonts.cairo(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.send_rounded, color: Colors.white, size: 12),
                                ],
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'stock_item'.tr,
                                style: GoogleFonts.cairo(
                                  color: const Color(0xFF64748B),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (footer != null) ...[
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        const SizedBox(height: 10),
                        footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    Color bg;
    switch (status.toLowerCase()) {
      case 'accepted':
        color = const Color(0xFF16A34A);
        bg = const Color(0xFFF0FDF4);
        break;
      case 'rejected':
      case 'declined':
        color = const Color(0xFFDC2626);
        bg = const Color(0xFFFEF2F2);
        break;
      default:
        color = const Color(0xFFFF7A00);
        bg = const Color(0xFFFFF7ED);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            status.tr.toUpperCase(),
            style: GoogleFonts.cairo(color: color, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBadge(String text, Color bg, Color textCol, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: textCol.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textCol, size: 11),
            const SizedBox(width: 4),
          ],
          Text(
            text.tr,
            style: GoogleFonts.cairo(color: textCol, fontSize: 10.5, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
