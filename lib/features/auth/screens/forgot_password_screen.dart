import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../../../core/widgets/support_bottom_sheet.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/web/web_shell.dart';
import '../../../core/widgets/spurgo_back_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendCode() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      AppSnackbar.error('يرجى إدخال عنوان البريد الإلكتروني', title: 'خطأ');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      AppSnackbar.error('يرجى إدخال عنوان بريد إلكتروني صحيح', title: 'خطأ');
      return;
    }
    _authController.forgotPassword(email);
  }

  @override
  Widget build(BuildContext context) {
    final look = AuthLook.of(context);
    return Scaffold(
      backgroundColor: look.page,
      appBar: look.minimal ? null : AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leadingWidth: 56,
        leading: SpurgoBackButton(
          onTap: () {
            if (Navigator.canPop(context)) {
              Get.back();
            } else {
              Get.offAllNamed(AppRoutes.login);
            }
          },
        ),
        title: Text(
          'Spurgo',
          style: GoogleFonts.cairo(
            color: const Color(0xFFFF7A00),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: look.padding(const EdgeInsets.all(16), width: 480),
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Main Auth Card Container
            Container(
              width: double.infinity,
              padding: look.cardPadding(const EdgeInsets.all(20)),
              decoration: look.card(BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              )),
              child: Column(
                crossAxisAlignment: look.column,
                children: [
                  // Icon Header Box
                  if (!look.minimal) ...[Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      size: 32,
                      color: Color(0xFFFF7A00),
                    ),
                  ),
                  const SizedBox(height: 16)],

                  Text(
                    'reset_your_password'.tr,
                    textAlign: look.titleAlign,
                    style: GoogleFonts.cairo(
                      fontSize: look.minimal ? 28 : 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'reset_password_desc'.tr,
                    textAlign: look.titleAlign,
                    style: GoogleFonts.cairo(
                      fontSize: look.minimal ? 14 : 11,
                      color: const Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Email Field Label & Input
                  _buildLabel('email_address_label'.tr),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: _emailController,
                    hint: 'email_hint'.tr,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                  ),

                  const SizedBox(height: 16),

                  // Having Trouble Info Box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: look.fill,
                      borderRadius: BorderRadius.circular(look.radius),
                      border: Border.all(color: look.line),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: look.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(Icons.info_outline_rounded, color: look.accent, size: 15),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'having_trouble'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'having_trouble_desc'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  color: const Color(0xFF64748B),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Send Code Button
                  Obx(() {
                    final isSending = _authController.isLoading.value;
                    return SizedBox(
                      width: double.infinity,
                      height: look.minimal ? 54 : 44,
                      child: ElevatedButton(
                        onPressed: isSending ? null : _sendCode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A00),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(look.minimal ? 28 : 6),
                          ),
                          elevation: 0,
                        ),
                        child: isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'send_code'.tr,
                                    style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.send_rounded, size: 15),
                                ],
                              ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: () => showSupportBottomSheet(context),
                icon: Icon(Icons.headset_mic_rounded, color: look.accent, size: 16),
                label: Text(
                  'contact_support'.tr,
                  style: GoogleFonts.cairo(
                    color: look.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        style: GoogleFonts.cairo(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF0F172A),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final look = AuthLook.of(context);
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
        filled: true,
        fillColor: look.minimal ? look.fill : Colors.white,
        hoverColor: Colors.transparent,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: look.minimal ? 17 : 12),
        prefixIcon: prefixIcon != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(prefixIcon, color: const Color(0xFF94A3B8), size: 18),
              )
            : null,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(look.radius),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(look.radius),
          borderSide: BorderSide(color: look.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(look.radius),
          borderSide: BorderSide(color: look.accent, width: 1.5),
        ),
      ),
    );
  }
}
