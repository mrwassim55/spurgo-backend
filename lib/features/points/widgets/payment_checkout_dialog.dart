import 'package:flutter/material.dart';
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
  final int points;

  const PaymentCheckoutDialog({
    super.key,
    required this.planId,
    required this.planName,
    required this.amountLYD,
    required this.points,
  });

  /// Resolves to true once the payment is confirmed COMPLETED.
  static Future<bool> show(
    BuildContext context, {
    required String planId,
    required String planName,
    required double amountLYD,
    required int points,
  }) async {
    final paid = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentCheckoutDialog(
        planId: planId,
        planName: planName,
        amountLYD: amountLYD,
        points: points,
      ),
    );
    return paid ?? false;
  }

  @override
  State<PaymentCheckoutDialog> createState() => _PaymentCheckoutDialogState();
}

class _PaymentCheckoutDialogState extends State<PaymentCheckoutDialog> {
  bool _isLoading = true;
  String? _checkoutUrl;
  String? _customRef;
  String? _errorMessage;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _initiatePaymentSession();
  }

  Future<void> _initiatePaymentSession() async {
    final authApiService = Get.find<AuthApiService>();
    final result = await authApiService.initiatePayment(
      planId: widget.planId,
      amountLYD: widget.amountLYD,
      points: widget.points,
    );

    if (!mounted) return;

    if (result.isSuccess && result.data != null) {
      setState(() {
        _isLoading = false;
        _checkoutUrl = result.data!['checkoutUrl'] as String?;
        _customRef = result.data!['customRef'] as String?;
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

  Future<void> _checkPaymentCompletion() async {
    if (_customRef == null) return;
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
        AppSnackbar.showSuccess(widget.points > 0
            ? 'Payment Successful! ${widget.points} points credited.'
            : 'payment_success'.tr);
      } else if (status == 'FAILED' || status == 'CANCELLED') {
        AppSnackbar.showError('Payment session was incomplete or cancelled.');
      } else {
        AppSnackbar.showInfo('Payment is still processing. Please complete payment in your browser.');
      }
    } else {
      AppSnackbar.showError(result.error ?? 'Could not check payment status');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Gateway Header Icon
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Color(0xFFFF7A00),
                size: 26,
              ),
            ),
            const SizedBox(height: 14),

            // Cairo Font Title with isolated spans for LTR/RTL text direction
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
                children: isArabic
                    ? [
                        const TextSpan(text: 'بوابة الدفع '),
                        TextSpan(
                          text: 'Pay.net.ly',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFFFF7A00),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ]
                    : [
                        TextSpan(
                          text: 'Pay.net.ly ',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFFFF7A00),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const TextSpan(text: 'Payment Gateway'),
                      ],
              ),
            ),
            const SizedBox(height: 4),

            Text(
              '${widget.planName} (${widget.amountLYD.toStringAsFixed(2)} LYD)',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),

            if (_isLoading) ...[
              const CircularProgressIndicator(color: Color(0xFFFF7A00)),
              const SizedBox(height: 14),
              Text(
                isArabic ? 'جاري الاتصال الآمن ببوابة الدفع...' : 'Connecting securely to payment gateway...',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF64748B)),
              ),
            ] else if (_errorMessage != null) ...[
              Icon(Icons.error_outline_rounded, color: Colors.red.shade400, size: 36),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(color: Colors.red, fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _initiatePaymentSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7A00),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  isArabic ? 'إعادة المحاولة' : 'Retry',
                  style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ] else ...[
              // Information Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFFFF7A00)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isArabic
                                ? 'ادفع بواسطة تداول، سداد، أو إدفع لي بالدينار الليبي'
                                : 'Pay with Tadawul, Sadad, or Edfaly in Libyan Dinars',
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              color: const Color(0xFF334155),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_customRef != null) ...[
                      const Divider(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isArabic ? 'رقم المرجع: ' : 'Ref: ',
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              _customRef!,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontFamily: 'monospace',
                                color: Colors.grey.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        isArabic ? 'إلغاء' : 'Cancel',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isVerifying ? null : _checkPaymentCompletion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _isVerifying
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              isArabic ? 'التحقق من الدفع' : 'Verify Payment',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              TextButton(
                onPressed: _launchCheckoutGateway,
                child: Text(
                  isArabic ? 'إعادة فتح صفحة الدفع' : 'Re-open Payment Page',
                  style: GoogleFonts.cairo(
                    color: const Color(0xFFFF7A00),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
