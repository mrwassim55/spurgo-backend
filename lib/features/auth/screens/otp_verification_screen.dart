import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../../../core/widgets/spurgo_back_button.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  String _email = '';
  int _secondsRemaining = 90; // 1.5 min before "resend" (server allows a resend after 60s)
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _email = Get.arguments as String? ?? '';
    for (int i = 0; i < _focusNodes.length; i++) {
      final index = i;
      _focusNodes[index].addListener(_onFocusOrTextChanged);
      _focusNodes[index].onKeyEvent = (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.backspace &&
            _controllers[index].text.isEmpty &&
            index > 0) {
          _controllers[index - 1].clear();
          _focusNodes[index - 1].requestFocus();
          _onFocusOrTextChanged();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      };
    }
    _startTimer();
  }

  void _onFocusOrTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.removeListener(_onFocusOrTextChanged);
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
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        setState(() {
          _secondsRemaining = 0;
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

  bool get _hasAnyDigit => _controllers.any((c) => c.text.isNotEmpty);

  String _formatCountdown(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();
    final code = _getOtpCode();
    if (code.length < 6) {
      Get.snackbar(
        'error'.tr,
        'otp_incomplete_error'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        margin: const EdgeInsets.all(14),
        borderRadius: 8,
      );
      return;
    }

    await _authController.verifyOtp(_email, code);
  }

  Future<void> _resendOtp() async {
    if (!_canResend || _authController.isLoading.value) return;
    final success = await _authController.resendOtp(_email);
    if (success && mounted) {
      _clearAll(requestFirstFocus: true);
      _startTimer();
    }
  }

  void _clearAll({bool requestFirstFocus = true}) {
    for (final controller in _controllers) {
      controller.clear();
    }
    if (requestFirstFocus) {
      _focusNodes[0].requestFocus();
    }
    setState(() {});
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text ?? '';
    final cleanCode = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanCode.isEmpty || !mounted) return;
    _applyCode(cleanCode, startIndex: 0);
  }

  void _applyCode(String cleanCode, {required int startIndex}) {
    final start = cleanCode.length >= 6 ? 0 : startIndex;
    int fillIndex = start;
    for (int i = 0; i < cleanCode.length && fillIndex < 6; i++) {
      _controllers[fillIndex].text = cleanCode[i];
      _controllers[fillIndex].selection = const TextSelection.collapsed(offset: 1);
      fillIndex++;
    }
    setState(() {});

    if (_getOtpCode().length == 6) {
      _focusNodes[5].unfocus();
      _verifyOtp();
    } else if (fillIndex < 6) {
      _focusNodes[fillIndex].requestFocus();
    }
  }

  void _handleInput(int index, String value) {
    if (value.isEmpty) {
      setState(() {});
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
      return;
    }

    final cleanCode = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanCode.isEmpty) {
      _controllers[index].clear();
      setState(() {});
      return;
    }

    // Pasted multiple digits
    if (cleanCode.length >= 3) {
      _applyCode(cleanCode, startIndex: index);
      return;
    }

    // Typing over an already-filled single box: keep the newest digit
    final singleDigit = cleanCode[cleanCode.length - 1];
    if (_controllers[index].text != singleDigit) {
      _controllers[index].text = singleDigit;
      _controllers[index].selection = const TextSelection.collapsed(offset: 1);
    }
    setState(() {});

    if (index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
      if (_getOtpCode().length == 6) {
        _verifyOtp();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 56,
          leading: const SpurgoBackButton(),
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
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Main Verification Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 24, 18, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Solid Orange Brand Icon Tile
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.sms_rounded,
                          size: 28,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title
                      Text(
                        'otp_verify_title'.tr,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF0F172A),
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Subtitle
                      Text(
                        'otp_sent_whatsapp'.tr,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                          height: 1.55,
                        ),
                      ),

                      if (_email.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.alternate_email_rounded,
                                  size: 14,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    _email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF334155),
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 18),

                      // Label + Paste / Clear Action Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'otp_code_label'.tr,
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          InkWell(
                            onTap: _hasAnyDigit
                                ? () => _clearAll(requestFirstFocus: true)
                                : _pasteFromClipboard,
                            borderRadius: BorderRadius.circular(3),
                            child: Container(
                              height: 24,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: _hasAnyDigit
                                    ? const Color(0xFFF1F5F9)
                                    : const Color(0xFFFF7A00),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _hasAnyDigit
                                        ? Icons.close_rounded
                                        : Icons.content_paste_rounded,
                                    size: 12.5,
                                    color: _hasAnyDigit
                                        ? const Color(0xFF475569)
                                        : Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _hasAnyDigit
                                        ? 'otp_clear_code'.tr
                                        : 'otp_paste_code'.tr,
                                    strutStyle: const StrutStyle(
                                      fontSize: 11,
                                      height: 1.0,
                                      forceStrutHeight: true,
                                    ),
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _hasAnyDigit
                                          ? const Color(0xFF475569)
                                          : Colors.white,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 6 Equal-Width OTP Digit Boxes (always LTR for numeric entry)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          children: List.generate(6, (index) {
                            final isFocused = _focusNodes[index].hasFocus;
                            final isFilled = _controllers[index].text.isNotEmpty;

                            final Color bgColor = isFocused
                                ? Colors.white
                                : isFilled
                                    ? const Color(0xFFFFF7ED)
                                    : const Color(0xFFF8FAFC);

                            final Color borderColor = isFocused
                                ? const Color(0xFFFF7A00)
                                : isFilled
                                    ? const Color(0xFFFDBA74)
                                    : const Color(0xFFE2E8F0);

                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: index < 5 ? 8 : 0),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: borderColor,
                                      width: isFocused ? 1.6 : 1,
                                    ),
                                  ),
                                  child: TextField(
                                    controller: _controllers[index],
                                    focusNode: _focusNodes[index],
                                    keyboardType: TextInputType.number,
                                    textInputAction: index < 5
                                        ? TextInputAction.next
                                        : TextInputAction.done,
                                    textAlign: TextAlign.center,
                                    textAlignVertical: TextAlignVertical.center,
                                    autofillHints: const [AutofillHints.oneTimeCode],
                                    cursorColor: const Color(0xFFFF7A00),
                                    cursorHeight: 22,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(6),
                                    ],
                                    style: GoogleFonts.cairo(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF0F172A),
                                      height: 1.1,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      counterText: '',
                                    ),
                                    onChanged: (value) => _handleInput(index, value),
                                    onSubmitted: (_) {
                                      if (index == 5) {
                                        _verifyOtp();
                                      }
                                    },
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Stable Fixed-Height Resend Timer Bar
                      Container(
                        width: double.infinity,
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'otp_didnt_receive'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF64748B),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(width: 6),
                            if (_canResend)
                              InkWell(
                                onTap: _resendOtp,
                                borderRadius: BorderRadius.circular(4),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.refresh_rounded,
                                        size: 14,
                                        color: Color(0xFFFF7A00),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'otp_resend_code'.tr,
                                        style: GoogleFonts.cairo(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFFFF7A00),
                                          height: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              Text(
                                'otp_resend_in'.trParams({
                                  'time': _formatCountdown(_secondsRemaining),
                                }),
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFFF7A00),
                                  height: 1.2,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Primary Verify Button
                      Obx(() {
                        final isVerifying = _authController.isLoading.value;
                        return SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isVerifying ? null : _verifyOtp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7A00),
                              disabledBackgroundColor:
                                  const Color(0xFFFF7A00).withOpacity(0.6),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: isVerifying
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.4,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'otp_verify_proceed'.tr,
                                        style: GoogleFonts.cairo(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        isRtl
                                            ? Icons.arrow_back_rounded
                                            : Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Centered Reassurance Card (matches Spurgo registration screens)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFFEDD5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.verified_user_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'otp_tip_title'.tr,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF9A3412),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'otp_tip_desc'.tr,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF7C2D12),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
