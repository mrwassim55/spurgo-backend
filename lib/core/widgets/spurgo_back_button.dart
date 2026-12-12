import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Standard Spurgo AppBar back button:
/// 36×36 crisp white square with subtle border and RTL-aware dark chevron.
class SpurgoBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final double size;
  final EdgeInsetsGeometry? margin;

  const SpurgoBackButton({
    super.key,
    this.onTap,
    this.size = 36,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Center(
      child: Padding(
        padding: margin ?? const EdgeInsetsDirectional.only(start: 12),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
          ),
          child: InkWell(
            onTap: onTap ?? () => Get.back(),
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: size,
              height: size,
              child: Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    isRtl
                        ? Icons.chevron_right_rounded
                        : Icons.chevron_left_rounded,
                    color: const Color(0xFF0F172A),
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
