import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/web/web_shell.dart';
import '../../../core/widgets/spurgo_back_button.dart';

class ForgotPasswordOtpScreen extends StatefulWidget {
  const ForgotPasswordOtpScreen({super.key});

  @override
  State<ForgotPasswordOtpScreen> createState() => _ForgotPasswordOtpScreenState();
}

class _ForgotPasswordOtpScreenState extends State<ForgotPasswordOtpScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  
  late String _email;
  int _secondsRemaining = 90; // 1.5 min before "resend" (server allows a resend after 60s)
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _email = Get.arguments as String? ?? '';
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _secondsRemaining = 90; // 1.5 min before "resend" (server allows a resend after 60s)
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        setState(() {
          _canResend = true;
        });
        _timer?.cancel();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  String _getOtpCode() {
    return _controllers.map((c) => c.text).join();
  }

  Future<void> _verifyOtp() async {
    final code = _getOtpCode();
    if (code.length < 6) {
      AppSnackbar.error('يرجى إدخال الرمز المكون من 6 أرقام كلياً', title: 'خطأ');
      return;
    }

    await _authController.verifyResetOtp(_email, code);
  }

  Future<void> _resendOtp() async {
    if (!_canResend) return;
    final success = await _authController.resendOtp(_email);
    if (success) {
      _startTimer();
    }
  }

  void _handleInput(int index, String value) {
    if (value.isEmpty) return;

    if (value.length > 1) {
      final cleanCode = value.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleanCode.isEmpty) {
        _controllers[index].clear();
        return;
      }

      int fillIndex = index;
      for (int i = 0; i < cleanCode.length && fillIndex < 6; i++) {
        _controllers[fillIndex].text = cleanCode[i];
        fillIndex++;
      }

      if (fillIndex < 6) {
        _focusNodes[fillIndex].requestFocus();
      } else {
        _focusNodes[5].unfocus();
        _verifyOtp();
      }
      return;
    }

    if (index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
      _verifyOtp();
    }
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
            // Card Container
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
                  // Visual Icon
                  if (!look.minimal) ...[Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: const Icon(
                      Icons.sms_outlined,
                      size: 32,
                      color: Color(0xFFFF7A00),
                    ),
                  ),
                  const SizedBox(height: 16)],

                  Text(
                    'التحقق من رمز المرور',
                    textAlign: look.titleAlign,
                    style: GoogleFonts.cairo(
                      fontSize: look.minimal ? 28 : 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'قمنا بإرسال رمز إعادة تعيين كلمة المرور المكون من 6 أرقام إلى بريدك الإلكتروني.',
                    textAlign: look.titleAlign,
                    style: GoogleFonts.cairo(
                      fontSize: look.minimal ? 14 : 11,
                      color: const Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // OTP Digits Row: digits read left to right even in Arabic
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        return SizedBox(
                          width: look.minimal ? 56 : 44,
                          height: look.minimal ? 56 : 50,
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.zero,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(look.radius),
                                borderSide: BorderSide(color: look.line),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(look.radius),
                                borderSide: BorderSide(color: look.accent, width: 1.5),
                              ),
                            ),
                            onChanged: (value) {
                              if (value.isEmpty) {
                                if (index > 0) {
                                  _focusNodes[index - 1].requestFocus();
                                }
                              } else {
                                _handleInput(index, value);
                              }
                            },
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Resend Timer Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "لم تتلق الرمز؟ ",
                        style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12),
                      ),
                      _canResend
                          ? TextButton(
                              onPressed: _resendOtp,
                              style: TextButton.styleFrom(
                                foregroundColor: look.accent,
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                              ),
                              child: Text(
                                'إعادة إرسال الرمز',
                                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            )
                          : Text(
                              'إعادة الإرسال خلال ${_secondsRemaining} ثانية',
                              style: GoogleFonts.cairo(
                                color: look.accent,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Verify Button
                  Obx(() {
                    final isVerifying = _authController.isLoading.value;
                    return SizedBox(
                      width: double.infinity,
                      height: look.minimal ? 54 : 44,
                      child: ElevatedButton(
                        onPressed: isVerifying ? null : _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A00),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(look.minimal ? 28 : 6),
                          ),
                          elevation: 0,
                        ),
                        child: isVerifying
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
                                    'تأكيد المتابعة',
                                    style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.check_circle_outline_rounded, size: 16),
                                ],
                              ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
