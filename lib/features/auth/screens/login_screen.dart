import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final controller = Get.find<AuthController>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  int _devTapCount = 0;

  @override
  Widget build(BuildContext context) {
    final isRtl = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 58,
        leading: Padding(
          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: InkWell(
            onTap: () {
              if (Navigator.canPop(context)) {
                Get.back();
              } else {
                Get.offAllNamed(AppRoutes.onboarding);
              }
            },
            borderRadius: BorderRadius.circular(6),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Color(0xFFFF7A00), size: 20),
            ),
          ),
        ),
        title: Text(
          'Spurgo',
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: const Color(0xFFFF7A00),
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.dns_rounded, color: Color(0xFFFF7A00)),
            tooltip: 'Server Settings',
            onPressed: () => _showDevEnvironmentSwitcher(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFE2E8F0),
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Logo Badge (Dev Switcher Trigger)
            Center(
              child: GestureDetector(
                onTap: () {
                  _devTapCount++;
                  if (_devTapCount >= 10) {
                    _devTapCount = 0;
                    _showDevEnvironmentSwitcher(context);
                  }
                },
                child: Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'lib/assets/spurgoLogo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Headline Section
            Center(
              child: Text(
                'welcome_back'.tr,
                style: GoogleFonts.cairo(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'login_subtitle'.tr,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Form Container Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Email or Phone Label & Field
                  _buildLabel('email_or_phone'.tr, isRequired: true),
                  _buildTextField(
                    controller: _emailController,
                    hint: 'email_or_phone_hint'.tr,
                    keyboardType: TextInputType.emailAddress,
                    leadingIcon: Icons.person_outline_rounded,
                  ),

                  const SizedBox(height: 16),

                  // Password Label & Forgot Password Link Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildLabel('password'.tr, isRequired: true),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.forgotPassword),
                        child: Text(
                          'forgot_password'.tr,
                          style: GoogleFonts.cairo(
                            color: const Color(0xFFFF7A00),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildTextField(
                    controller: _passwordController,
                    hint: '••••••••',
                    isPassword: true,
                    leadingIcon: Icons.lock_outline_rounded,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Sign In Action Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Obx(() => ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            final emailVal = _emailController.text.trim();
                            final passwordVal = _passwordController.text;
                            if (emailVal.isEmpty || passwordVal.isEmpty) {
                              Get.snackbar(
                                'required_fields'.tr,
                                'required_fields_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }
                            final isEmail = GetUtils.isEmail(emailVal);
                            final isPhone = RegExp(r'^[0-9+\-\s()]{7,15}$').hasMatch(emailVal);
                            if (!isEmail && !isPhone) {
                              Get.snackbar(
                                'invalid_email_or_phone'.tr,
                                'invalid_email_or_phone_desc'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                              );
                              return;
                            }
                            controller.login(
                              email: emailVal,
                              password: passwordVal,
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'sign_in'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ],
                          ),
                  )),
            ),

            const SizedBox(height: 20),

            // Registration Action Prompt Footer
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'dont_have_account'.tr,
                    style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.onboarding, arguments: const {'showRoleSelection': true}),
                    child: Text(
                      'sign_up'.tr,
                      style: GoogleFonts.cairo(
                        color: const Color(0xFFFF7A00),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: RichText(
          text: TextSpan(
            text: text,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    TextEditingController? controller,
    bool isPassword = false,
    IconData? leadingIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && _obscurePassword,
      keyboardType: keyboardType,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
        hintTextDirection: TextDirection.ltr,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        prefixIcon: leadingIcon != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(leadingIcon, color: const Color(0xFF94A3B8), size: 18),
              )
            : null,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: const Color(0xFF94A3B8),
                  size: 18,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
        ),
      ),
    );
  }

  void _showDevEnvironmentSwitcher(BuildContext context) {
    final ipController = TextEditingController(
      text: AppConfig.apiBaseUrl,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            'Developer Options',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Base URL:',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConfig.apiBaseUrl,
                  style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                Text(
                  'Custom Server URL / IP:',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: ipController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. http://192.168.1.50:3000/api',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  style: GoogleFonts.cairo(fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final customUrl = ipController.text.trim();
                if (customUrl.isNotEmpty) {
                  await AppConfig.setBaseUrlOverride(customUrl);
                  Get.find<DioClient>().updateBaseUrl(customUrl);
                  Navigator.of(context).pop();
                  Get.snackbar(
                    'Environment Switch',
                    'Set custom base URL: $customUrl',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.black.withOpacity(0.8),
                    colorText: Colors.white,
                  );
                }
              },
              child: Text('Save Custom URL', style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () async {
                const prodServerUrl = 'http://do3irru0qn2gt6vlj5chfhur.62.72.19.46.sslip.io/api';
                await AppConfig.setBaseUrlOverride(prodServerUrl);
                Get.find<DioClient>().updateBaseUrl(prodServerUrl);
                Navigator.of(context).pop();
                Get.snackbar(
                  'Environment Switch',
                  'Switched to VPS Server ($prodServerUrl)',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.black.withOpacity(0.8),
                  colorText: Colors.white,
                );
              },
              child: Text('Production VPS', style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () async {
                const macIpUrl = 'http://192.168.0.147:3000/api';
                await AppConfig.setBaseUrlOverride(macIpUrl);
                Get.find<DioClient>().updateBaseUrl(macIpUrl);
                Navigator.of(context).pop();
                Get.snackbar(
                  'Environment Switch',
                  'Switched to Host LAN IP ($macIpUrl)',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.black.withOpacity(0.8),
                  colorText: Colors.white,
                );
              },
              child: Text('Local Wi-Fi (192.168.0.147)', style: GoogleFonts.cairo(color: const Color(0xFFFF7A00))),
            ),
            TextButton(
              onPressed: () async {
                final localUrl = Platform.isAndroid
                    ? 'http://10.0.2.2:3000/api'
                    : 'http://127.0.0.1:3000/api';
                await AppConfig.setBaseUrlOverride(localUrl);
                Get.find<DioClient>().updateBaseUrl(localUrl);
                Navigator.of(context).pop();
                Get.snackbar(
                  'Environment Switch',
                  'Switched to Emulator ($localUrl)!',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.black.withOpacity(0.8),
                  colorText: Colors.white,
                );
              },
              child: Text('Emulator (10.0.2.2)', style: GoogleFonts.cairo(color: Colors.grey[700])),
            ),
            TextButton(
              onPressed: () async {
                await AppConfig.setBaseUrlOverride(null);
                Get.find<DioClient>().updateBaseUrl(AppConfig.apiBaseUrl);
                Navigator.of(context).pop();
                Get.snackbar(
                  'Environment Switch',
                  'Reset to default configuration!',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.black.withOpacity(0.8),
                  colorText: Colors.white,
                );
              },
              child: Text('Reset', style: GoogleFonts.cairo(color: const Color(0xFF64748B))),
            ),
          ],
        );
      },
    );
  }
}
