import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../auth/services/auth_api_service.dart';
import '../../auth/controllers/auth_controller.dart';

class PaymentCheckoutDialog extends StatefulWidget {
  final String planId;
  final String planName;
  final double amountLYD;

  const PaymentCheckoutDialog({
    super.key,
    required this.planId,
    required this.planName,
    required this.amountLYD,
  });

  /// Resolves to true once the payment is confirmed COMPLETED.
  static Future<bool> show(
    BuildContext context, {
    required String planId,
    required String planName,
    required double amountLYD,
  }) async {
    final paid = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentCheckoutDialog(
        planId: planId,
        planName: planName,
        amountLYD: amountLYD,
      ),
    );
    return paid ?? false;
  }

  @override
  State<PaymentCheckoutDialog> createState() => _PaymentCheckoutDialogState();
}

class _PaymentCheckoutDialogState extends State<PaymentCheckoutDialog> with WidgetsBindingObserver {
  String _selectedMethod = 'edfaly'; // 'edfaly', 'sadad', 'tadawul'
  bool _isLoading = false;
  bool _isInitiated = false;
  String? _checkoutUrl;
  String? _customRef;
  String? _errorMessage;
  bool _isVerifying = false;
  bool _showTestCard = true;
  bool _sandbox = false; // set by the server: the test card UI must never show on live payments

  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final authController = Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null;
    final userPhone = authController?.currentUser.value?.phoneNumber;
    _phoneController = TextEditingController(
      text: userPhone ?? '',
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _phoneController.dispose();
    super.dispose();
  }

  // Back from the gateway's page (or its "back to Spurgo" link): check the payment without waiting for a tap.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _customRef != null && !_isVerifying) {
      _checkPaymentCompletion(quiet: true);
    }
  }

  Future<void> _initiatePaymentSession() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authApiService = Get.find<AuthApiService>();
    final cleanedPhone = _phoneController.text.trim().replaceAll(RegExp(r'[\s\-]+'), '');
    final result = await authApiService.initiatePayment(
      planId: widget.planId,
      amountLYD: widget.amountLYD,
      phone: cleanedPhone,
      paymentMethod: _selectedMethod,
    );

    if (!mounted) return;

    if (result.isSuccess && result.data != null) {
      setState(() {
        _isLoading = false;
        _isInitiated = true;
        _checkoutUrl = result.data!['checkoutUrl'] as String?;
        _customRef = result.data!['customRef'] as String?;
        _sandbox = result.data!['sandbox'] == true;
      });
      if (_checkoutUrl != null) {
        _launchCheckoutGateway();
      }
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result.error ?? 'Failed to initiate payment gateway session';
      });
    }
  }

  Future<void> _launchCheckoutGateway() async {
    if (_checkoutUrl == null) return;
    final Uri uri = Uri.parse(_checkoutUrl!);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        AppSnackbar.showError('Could not launch payment gateway URL');
      }
    } catch (e) {
      AppSnackbar.showError('Error launching payment gateway: $e');
    }
  }

  Future<void> _checkPaymentCompletion({bool quiet = false}) async {
    if (_customRef == null) {
      // If not yet initiated, initiate first
      await _initiatePaymentSession();
      return;
    }

    setState(() => _isVerifying = true);

    final authApiService = Get.find<AuthApiService>();
    final authController = Get.find<AuthController>();

    final result = await authApiService.getPaymentStatus(_customRef!);

    if (!mounted) return;

    setState(() => _isVerifying = false);

    if (result.isSuccess && result.data != null) {
      final status = result.data!['status'];
      if (status == 'COMPLETED') {
        await authController.checkAuthStatus();
        Get.back(result: true);
        AppSnackbar.showSuccess('تم استكمال عملية الدفع وتفعيل الاشتراك بنجاح.');
      } else if (status == 'FAILED' || status == 'CANCELLED') {
        AppSnackbar.showError('لم تكتمل عملية الدفع أو تم إلغاؤها.');
      } else if (!quiet) {
        AppSnackbar.showInfo('العملية قيد المعالجة. يرجى تأكيد الدفع في نافذة المتصفح.');
      }
    } else if (!quiet) {
      AppSnackbar.showError(result.error ?? 'تعذر التحقق من حالة الدفع');
    }
  }

  // Instantly complete testing using test card credentials
  Future<void> _simulateTestCardSuccess() async {
    if (_customRef == null) {
      // Must initiate first to get ref
      await _initiatePaymentSession();
      if (_customRef == null) return;
    }

    setState(() => _isVerifying = true);

    final authApiService = Get.find<AuthApiService>();
    final authController = Get.find<AuthController>();

    final result = await authApiService.verifyPayment(
      customRef: _customRef!,
      otp: '6666',
      identityCard: '666666',
      phone: _phoneController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (result.isSuccess && result.data != null && result.data!['success'] == true) {
      await authController.checkAuthStatus();
      Get.back(result: true);
      AppSnackbar.showSuccess('تم تفعيل الاشتراك بنجاح عبر بطاقة إدفع لي!');
    } else {
      AppSnackbar.showError(result.error ?? 'فشل التحقق من بطاقة الاختبار');
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    AppSnackbar.showInfo('$label: تم النسخ');
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 0,
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF009E60),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'بوابة الدفع الإلكتروني' : 'Payment Gateway',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          '${widget.planName} • ${widget.amountLYD.toStringAsFixed(2)} د.ل',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Payment Method Selector Tabs
              Text(
                isArabic ? 'اختر وسيلة الدفع:' : 'Select payment method:',
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 8),

              Column(
                children: [
                  Row(
                    children: [
                      _buildMethodCard(
                        id: 'edfaly',
                        title: 'إدفع لي',
                        subtitle: 'Edfaly',
                        isPopular: true,
                        activeColor: const Color(0xFF009E60),
                        icon: Icons.payments_rounded,
                      ),
                      const SizedBox(width: 8),
                      _buildMethodCard(
                        id: 'ezonepay',
                        title: 'Ezone Pay',
                        subtitle: isArabic ? 'بوابة إيزون' : 'Online Pay',
                        isPopular: false,
                        activeColor: const Color(0xFF4F46E5),
                        icon: Icons.account_balance_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildMethodCard(
                        id: 'sadad',
                        title: 'سداد',
                        subtitle: 'Sadad',
                        isPopular: false,
                        activeColor: const Color(0xFF0284C7),
                        icon: Icons.phone_android_rounded,
                      ),
                      const SizedBox(width: 8),
                      _buildMethodCard(
                        id: 'tadawul',
                        title: 'تداول',
                        subtitle: 'Cards',
                        isPopular: false,
                        activeColor: const Color(0xFFFF7A00),
                        icon: Icons.credit_card_rounded,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Sandbox: show the Edfaly test card
              if (_sandbox && _selectedMethod == 'edfaly') ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF6EE7B7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.science_rounded, size: 16, color: Color(0xFF059669)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    isArabic ? 'بيئة الاختبار التجريبية (Edfaly Test)' : 'Edfaly Sandbox Test Card',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF065F46),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() => _showTestCard = !_showTestCard),
                            child: Icon(
                              _showTestCard ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: const Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                      if (_showTestCard) ...[
                        const SizedBox(height: 8),
                        _buildCredentialRow(
                          label: isArabic ? 'رقم الهاتف:' : 'Phone:',
                          value: '0911234567',
                          onTap: () {
                            _phoneController.text = '0911234567';
                            _copyToClipboard('0911234567', 'رقم الهاتف');
                          },
                        ),
                        const SizedBox(height: 4),
                        _buildCredentialRow(
                          label: isArabic ? 'رقم الهوية:' : 'National ID:',
                          value: '666666',
                          onTap: () => _copyToClipboard('666666', 'رقم الهوية'),
                        ),
                        const SizedBox(height: 4),
                        _buildCredentialRow(
                          label: isArabic ? 'رمز التحقق OTP:' : 'OTP Code:',
                          value: '6666',
                          onTap: () => _copyToClipboard('6666', 'رمز التحقق'),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Phone Input Field (required by T-Lync for all payment methods)
              Text(
                _selectedMethod == 'edfaly'
                    ? (isArabic ? 'رقم هاتف المشترك (Edfaly Mobile):' : 'Edfaly Mobile Number:')
                    : _selectedMethod == 'sadad'
                        ? (isArabic ? 'رقم هاتف سداد (Sadad Mobile):' : 'Sadad Mobile Number:')
                        : (isArabic ? 'رقم الهاتف للتأكيد:' : 'Phone Number:'),
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]'))],
                  style: GoogleFonts.cairo(fontSize: 13.5, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: InputBorder.none,
                    hintText: '0912345678',
                    hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13),
                    prefixIcon: Icon(
                      Icons.phone_iphone_rounded,
                      size: 18,
                      color: _selectedMethod == 'edfaly'
                          ? const Color(0xFF009E60)
                          : _selectedMethod == 'sadad'
                              ? const Color(0xFF0284C7)
                              : const Color(0xFFFF7A00),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Reference display if initiated
              if (_customRef != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isArabic ? 'رقم المرجع: ' : 'Ref: ',
                        style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          _customRef!,
                          style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: GoogleFonts.cairo(color: const Color(0xFFDC2626), fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Action Buttons
              if (_isLoading) ...[
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: CircularProgressIndicator(color: Color(0xFF009E60)),
                  ),
                ),
              ] else if (!_isInitiated) ...[
                // Main Initiate Button
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _initiatePaymentSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedMethod == 'edfaly'
                          ? const Color(0xFF009E60)
                          : _selectedMethod == 'sadad'
                              ? const Color(0xFF0284C7)
                              : const Color(0xFFFF7A00),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_rounded, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isArabic
                                ? 'المتابعة والدفع (${widget.amountLYD.toStringAsFixed(2)} د.ل)'
                                : 'Proceed to Pay (${widget.amountLYD.toStringAsFixed(2)} LYD)',
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // Initiated State: Launch Checkout / Verify
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _launchCheckoutGateway,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          side: const BorderSide(color: Color(0xFF009E60)),
                        ),
                        child: Text(
                          isArabic ? 'فتح بوابة الدفع' : 'Open Gateway',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFF009E60),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isVerifying ? null : _checkPaymentCompletion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF009E60),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        child: _isVerifying
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                isArabic ? 'التحقق من الدفع' : 'Verify Payment',
                                style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],

              // One-click quick test button for Sandbox environment
              if (_sandbox && _selectedMethod == 'edfaly') ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: OutlinedButton.icon(
                    onPressed: _isVerifying ? null : _simulateTestCardSuccess,
                    icon: const Icon(Icons.flash_on_rounded, size: 16, color: Color(0xFF059669)),
                    label: Text(
                      isArabic ? 'إتمام الاختبار ببطاقة إدفع لي (6666)' : 'Test Complete with Card (6666)',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF059669),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFF0FDF4),
                      side: const BorderSide(color: Color(0xFFA7F3D0)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),
              // Security Guarantee Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified_user_rounded, size: 12, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      isArabic
                          ? 'معاملة مشفرة وآمنة بالدينار الليبي عبر T-Lync'
                          : 'Secure LYD transaction encrypted via T-Lync',
                      style: GoogleFonts.cairo(
                        fontSize: 10.5,
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMethodCard({
    required String id,
    required String title,
    required String subtitle,
    required bool isPopular,
    required Color activeColor,
    required IconData icon,
  }) {
    final isSelected = _selectedMethod == id;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMethod = id;
            _isInitiated = false;
            _customRef = null;
            _checkoutUrl = null;
            _errorMessage = null;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withOpacity(0.08) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? activeColor : const Color(0xFFE2E8F0),
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: isSelected ? activeColor : const Color(0xFF64748B)),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? activeColor : const Color(0xFF1E293B),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? activeColor.withOpacity(0.8) : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCredentialRow({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
        child: Row(
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF047857), fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: Color(0xFF065F46)),
              ),
            ),
            const Spacer(),
            const Icon(Icons.copy_rounded, size: 12, color: Color(0xFF059669)),
          ],
        ),
      ),
    );
  }
}
