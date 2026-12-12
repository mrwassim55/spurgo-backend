import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';

/// Home / "طلباتي" promo banner: one picture (swap the asset to change it), tap → request a part.
/// AspectRatio keeps the picture's exact proportions on every screen, so it never stretches or jumps.
class PromoBanner extends StatelessWidget {
  final VoidCallback? onTap;
  final String assetPath;

  const PromoBanner({
    super.key,
    this.onTap,
    this.assetPath = asset,
  });

  static const asset = 'lib/assets/promo_banner_dark.png'; // 1140 × 300
  static const supplierAsset = 'lib/assets/promo_banner_supplier_dark.png'; // 1140 × 300
  static const _ratio = 1140 / 300;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.18), blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Material(
          color: const Color(0xFF141C28), // shown while the picture decodes
          child: InkWell(
            onTap: onTap ?? () => Get.toNamed(AppRoutes.createRequestStep1),
            child: AspectRatio(
              aspectRatio: _ratio,
              child: Ink.image(image: AssetImage(assetPath), fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }
}
