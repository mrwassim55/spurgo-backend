import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/web/web_shell.dart';
import '../../../core/widgets/spurgo_back_button.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  late String _email;
  late String _resetToken;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    _email = args['email'] as String? ?? '';
    _resetToken = args['resetToken'] as String? ?? '';
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password.isEmpty || confirmPassword.isEmpty) {
      AppSnackbar.error('required_fields_desc'.tr, title: 'error'.tr);
      return;
    }

    if (password.length < 6) {
      AppSnackbar.error('Password must be at least 6 characters long', title: 'error'.tr);
      return;
    }

    if (password != confirmPassword) {
      AppSnackbar.error('Passwords do not match', title: 'error'.tr);
      return;
    }

    _authController.resetPassword(
      resetToken: _resetToken,
      newPassword: password,
      confirmPassword: confirmPassword,
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = AuthLook.of(context);
    return Scaffold(
      backgroundColor: look.page,
      appBar: look.minimal ? null : AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 56,
        leading: const SpurgoBackButton(),
        title: const Text(
          'Spurgo',
          style: TextStyle(
            color: Color(0xFFFF7A00),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: look.padding(const EdgeInsets.symmetric(horizontal: 30, vertical: 20), width: 480),
        child: Container(
          padding: look.cardPadding(EdgeInsets.zero),
          decoration: look.minimal ? AuthLook.webCard : null,
          child: Column(
          crossAxisAlignment: look.column,
          children: [
            // Lock Reset Icon
            if (!look.minimal) ...[const SizedBox(height: 20), Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF7EF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.vpn_key_outlined,
                size: 48,
                color: Color(0xFFFF7A00),
              ),
            ),
            const SizedBox(height: 40)],
            Text(
              'reset_your_password'.tr,
              textAlign: look.titleAlign,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              Get.locale?.languageCode == 'ar' ? 'أدخل كلمة مرور جديدة للحساب:\n$_email' : 'Enter a new password for:\n$_email',
              textAlign: look.titleAlign,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
            SizedBox(height: look.minimal ? 32 : 40),

            // Password Field
            _buildLabel('password_label'.tr),
            _buildTextField(
              controller: _passwordController,
              hint: 'password_hint'.tr,
              obscureText: _obscurePassword,
              onToggleVisibility: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),

            const SizedBox(height: 20),

            // Confirm Password Field
            _buildLabel('confirm_password_label'.tr),
            _buildTextField(
              controller: _confirmPasswordController,
              hint: 'confirm_password_hint'.tr,
              obscureText: _obscureConfirmPassword,
              onToggleVisibility: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),

            SizedBox(height: look.minimal ? 28 : 50),

            // Submit Button
            Obx(() {
              final isSubmitting = _authController.isLoading.value;
              return SizedBox(
                width: double.infinity,
                height: look.minimal ? 54 : 56,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(look.minimal ? 28 : 12),
                    ),
                    elevation: look.minimal ? 0 : 2,
                    shadowColor: const Color(0xFFFF7A00).withOpacity(0.4),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'save'.tr,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.save_outlined, size: 20),
                          ],
                        ),
                ),
              );
            }),
          ],
        )),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
  }) {
    final look = AuthLook.of(context);
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
        filled: true,
        fillColor: look.minimal ? look.fill : Colors.white,
        hoverColor: Colors.transparent,
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: look.minimal ? 14 : 18),
        prefixIcon: Icon(Icons.lock_outline, color: Colors.grey.shade400, size: 22),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.grey.shade400,
            size: 22,
          ),
          onPressed: onToggleVisibility,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(look.minimal ? 14 : 12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(look.minimal ? 14 : 12),
          borderSide: BorderSide(color: look.minimal ? look.line : Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(look.minimal ? 14 : 12),
          borderSide: BorderSide(color: look.accent),
        ),
      ),
    );
  }
}
