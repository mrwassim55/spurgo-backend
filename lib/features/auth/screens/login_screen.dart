import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../core/web/web_shell.dart';
import '../../../core/widgets/spurgo_back_button.dart';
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
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;
  int _devTapCount = 0;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (controller.isLoading.value) return;
    final emailVal = _emailController.text.trim();
    final passwordVal = _passwordController.text;

    String? nextEmailError;
    String? nextPasswordError;

    if (emailVal.isEmpty) {
      nextEmailError = 'required_fields_desc'.tr;
    } else {
      final isEmail = GetUtils.isEmail(emailVal);
      final isPhone = RegExp(r'^[0-9٠-٩+\-\s()]{7,18}$').hasMatch(emailVal);
      if (!isEmail && !isPhone) {
        nextEmailError = 'invalid_email_or_phone_desc'.tr;
      }
    }

    if (passwordVal.isEmpty) {
      nextPasswordError = 'required_fields_desc'.tr;
    }

    if (nextEmailError != null || nextPasswordError != null) {
      setState(() {
        _emailError = nextEmailError;
        _passwordError = nextPasswordError;
      });
      if (nextEmailError != null) {
        _emailFocusNode.requestFocus();
      } else {
        _passwordFocusNode.requestFocus();
      }
      return;
    }

    if (_emailError != null || _passwordError != null) {
      setState(() {
        _emailError = null;
        _passwordError = null;
      });
    }

    controller.login(
      email: emailVal,
      password: passwordVal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = AuthLook.of(context);
    final isDesktop = look.minimal;
    // Narrower than this, the phone in the photo would be cut off.
    final showPhoto = isDesktop && MediaQuery.sizeOf(context).width >= 1240;
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    final page = Scaffold(
      backgroundColor: look.page,
      appBar: isDesktop ? null : AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 56,
        leading: SpurgoBackButton(
          onTap: () {
            if (Navigator.canPop(context)) {
              Get.back();
            } else {
              Get.offAllNamed(AppRoutes.onboarding);
            }
          },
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
        // With the photo, the page is as wide as the navbar above it.
        padding: look.padding(
          EdgeInsets.symmetric(horizontal: showPhoto ? 24 : 20, vertical: 24),
          width: showPhoto ? 1240 : 480,
        ),
        child: _withPhoto(
          showPhoto,
          Container(
            constraints: const BoxConstraints(maxWidth: 480),
            padding: look.cardPadding(EdgeInsets.zero),
            decoration: isDesktop ? AuthLook.webCard : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Logo Badge (Dev Switcher Trigger)
                if (!isDesktop) Center(
                  child: GestureDetector(
                    // ponytail: no server switcher in store builds (App Store 2.3.1 hidden features).
                    onTap: kReleaseMode ? null : () {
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
                            color: Colors.black.withValues(alpha: 0.08),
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
                if (!isDesktop) const SizedBox(height: 20),

                // Headline Section
                Text(
                  'welcome_back'.tr,
                  textAlign: isDesktop ? TextAlign.start : TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: isDesktop ? 32 : 24,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                    height: isDesktop ? 1.25 : null,
                  ),
                ),
                SizedBox(height: isDesktop ? 6 : 4),
                Text(
                  'login_subtitle'.tr,
                  textAlign: isDesktop ? TextAlign.start : TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: isDesktop ? 15 : 13,
                    color: const Color(0xFF64748B),
                    height: isDesktop ? 1.4 : 1.3,
                  ),
                ),
                SizedBox(height: isDesktop ? 28 : 24),

                // Form Container Card
                Container(
                  padding: isDesktop ? EdgeInsets.zero : const EdgeInsets.all(18),
                  decoration: isDesktop ? null : BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  // Tab goes email, password, then the links.
                  child: FocusTraversalGroup(
                    policy: OrderedTraversalPolicy(),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Email or Phone Label & Field
                          _buildLabel('email_or_phone'.tr, isRequired: true),
                          _buildTextField(
                            controller: _emailController,
                            focusNode: _emailFocusNode,
                            order: 1,
                            hint: 'email_or_phone_hint'.tr,
                            keyboardType: TextInputType.emailAddress,
                            leadingIcon: Icons.person_outline_rounded,
                            errorText: _emailError,
                            onChanged: (_) {
                              if (_emailError != null) {
                                setState(() => _emailError = null);
                              }
                            },
                            onSubmitted: (_) => _passwordFocusNode.requestFocus(),
                          ),

                          SizedBox(height: isDesktop ? 18 : 16),

                          // Password Label & Forgot Password Link Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildLabel('password'.tr, isRequired: true),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(6),
                                  onTap: () => Get.toNamed(AppRoutes.forgotPassword),
                                  child: Padding(
                                    padding: isDesktop ? const EdgeInsets.only(bottom: 5) : EdgeInsets.zero,
                                    child: Text(
                                      'forgot_password'.tr,
                                      style: GoogleFonts.cairo(
                                        color: look.accent,
                                        fontSize: isDesktop ? 13 : 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _buildTextField(
                            controller: _passwordController,
                            focusNode: _passwordFocusNode,
                            order: 2,
                            hint: '••••••••',
                            isPassword: true,
                            leadingIcon: Icons.lock_outline_rounded,
                            errorText: _passwordError,
                            onChanged: (_) {
                              if (_passwordError != null) {
                                setState(() => _passwordError = null);
                              }
                            },
                            onSubmitted: (_) => _submit(),
                          ),

                          if (isDesktop) ...[const SizedBox(height: 24), _buildSignInButton(isDesktop)],
                        ],
                      ),
                    ),
                  ),
                ),

                if (!isDesktop) ...[const SizedBox(height: 24), _buildSignInButton(isDesktop)],
                const SizedBox(height: 20),

                // Registration Action Prompt Footer
                if (isDesktop) ...[
                  Row(children: [
                    const Expanded(child: Divider(color: Color(0xFFE7E0D4))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        'dont_have_account'.tr,
                        style: GoogleFonts.cairo(color: const Color(0xFF5E574E), fontSize: 13),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0xFFE7E0D4))),
                  ]),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () => Get.toNamed(
                        AppRoutes.onboarding,
                        arguments: const {'showRoleSelection': true},
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: look.accent,
                        side: BorderSide(color: look.line, width: 1.5),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        'sign_up'.tr,
                        style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800, color: look.accent),
                      ),
                    ),
                  ),
                ] else Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'dont_have_account'.tr,
                        style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 13),
                      ),
                      const SizedBox(width: 4),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => Get.toNamed(
                            AppRoutes.onboarding,
                            arguments: const {'showRoleSelection': true},
                          ),
                          child: Text(
                            'sign_up'.tr,
                            style: GoogleFonts.cairo(
                              color: look.accent,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (isDesktop) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: Wrap(
                      spacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildFooterLink(isAr ? 'الشروط والأحكام' : 'Terms', AppRoutes.terms),
                        Text('•', style: GoogleFonts.cairo(color: const Color(0xFFCBD5E1), fontSize: 12)),
                        _buildFooterLink(isAr ? 'سياسة الخصوصية' : 'Privacy', AppRoutes.privacy),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (isDesktop) return page;
    // A narrow window on a computer: the phone's sizes, not the tighter ones Flutter uses with a mouse.
    return Theme(
      data: Theme.of(context).copyWith(
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: page,
    );
  }

  /// Wide browser window: the landing page's photo beside the form, as tall as the form.
  Widget _withPhoto(bool show, Widget card) {
    if (!show) return Center(child: card);
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          card,
          const SizedBox(width: 24),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: WebPhoto(
                'login_${isAr ? 'ar' : 'en'}.jpg',
                alignment: isAr ? Alignment.centerLeft : Alignment.centerRight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInButton(bool isDesktop) {
    return SizedBox(
      width: double.infinity,
      height: isDesktop ? 54 : 52,
      child: Obx(() => ElevatedButton(
            onPressed: controller.isLoading.value ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFFF7A00).withValues(alpha: 0.8),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isDesktop ? 28 : 6),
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
                          fontSize: isDesktop ? 17 : 16,
                          fontWeight: isDesktop ? FontWeight.w800 : FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_rounded, // mirrors itself in Arabic
                        color: Colors.white,
                        size: 18,
                      ),
                    ],
                  ),
          )),
    );
  }

  Widget _buildFooterLink(String label, String route) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () => Get.toNamed(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: const Color(0xFF94A3B8),
              fontWeight: FontWeight.w600,
            ),
          ),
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
              fontSize: isDesktopWeb(context) ? 13 : 12,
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
    required FocusNode focusNode,
    required double order,
    TextEditingController? controller,
    bool isPassword = false,
    IconData? leadingIcon,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) {
    final look = AuthLook.of(context);
    final radius = BorderRadius.circular(look.radius);
    return FocusTraversalOrder(
      order: NumericFocusOrder(order),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: isPassword && _obscurePassword,
        keyboardType: keyboardType,
        autofillHints: isPassword
            ? const [AutofillHints.password]
            : const [AutofillHints.username, AutofillHints.email],
        textInputAction: isPassword ? TextInputAction.done : TextInputAction.next,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
        style: GoogleFonts.cairo(fontSize: look.minimal ? 14 : 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: look.minimal ? 13 : 12),
          hintTextDirection: look.minimal ? null : TextDirection.ltr,
          errorText: errorText,
          errorStyle: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontSize: 11.5, fontWeight: FontWeight.w600),
          filled: true,
          fillColor: look.minimal ? look.fill : Colors.white,
          hoverColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: look.minimal ? 17 : 14),
          prefixIcon: leadingIcon != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(leadingIcon, color: const Color(0xFF94A3B8), size: 18),
                )
              : null,
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: isPassword
              ? IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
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
            borderRadius: radius,
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: look.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: look.accent, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: const BorderSide(color: Color(0xFFEF4444)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
          ),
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
                final localUrl = GetPlatform.isAndroid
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
