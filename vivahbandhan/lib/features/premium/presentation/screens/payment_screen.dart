import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/premium/presentation/providers/premium_provider.dart';

/// Payment screen that displays an order summary and handles Razorpay
/// checkout integration. Shows success or failure states after payment.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({
    super.key,
    required this.tier,
    required this.tierName,
    required this.price,
    required this.durationMonths,
    required this.durationLabel,
  });

  final PremiumTier tier;
  final String tierName;
  final int price;
  final int durationMonths;
  final String durationLabel;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final Animation<double> _confettiAnimation;

  _PaymentPhase _phase = _PaymentPhase.summary;
  String? _orderId;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _confettiAnimation = CurvedAnimation(
      parent: _confettiController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Payment flow
  // ---------------------------------------------------------------------------

  Future<void> _startPayment() async {
    setState(() => _phase = _PaymentPhase.processing);

    final controller = ref.read(premiumControllerProvider.notifier);

    // 1. Create an order in Firestore
    final orderId = await controller.initiatePurchase(
      tier: widget.tier,
      amount: widget.price.toDouble(),
      durationMonths: widget.durationMonths,
    );

    if (orderId == null) {
      setState(() => _phase = _PaymentPhase.failure);
      return;
    }

    _orderId = orderId;

    // 2. Open Razorpay checkout
    _openRazorpayCheckout(orderId);
  }

  /// Opens the Razorpay checkout flow.
  ///
  /// In production, this would use the razorpay_flutter plugin:
  /// ```dart
  /// final razorpay = Razorpay();
  /// razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
  /// razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  /// razorpay.open({
  ///   'key': 'YOUR_RAZORPAY_KEY',
  ///   'amount': widget.price * 100,
  ///   'name': 'VivahBandhan',
  ///   'description': '${widget.tierName} Plan - ${widget.durationLabel}',
  ///   'order_id': razorpayOrderId,
  ///   'prefill': { 'contact': userPhone, 'email': userEmail },
  ///   'theme': { 'color': '#800020' },
  /// });
  /// ```
  void _openRazorpayCheckout(String orderId) {
    // Simulated for now -- in production this triggers actual Razorpay SDK.
    // The callbacks below would be wired to Razorpay events.
    _simulatePaymentResult(orderId);
  }

  /// Simulates a payment result for development/testing purposes.
  /// Replace with actual Razorpay callback handlers in production.
  Future<void> _simulatePaymentResult(String orderId) async {
    await Future.delayed(const Duration(seconds: 2));

    // Simulate success -- in production, these come from Razorpay response
    final controller = ref.read(premiumControllerProvider.notifier);
    final success = await controller.verifyPayment(
      orderId: orderId,
      razorpayPaymentId: 'pay_simulated_${DateTime.now().millisecondsSinceEpoch}',
      razorpayOrderId: 'order_simulated_${DateTime.now().millisecondsSinceEpoch}',
      razorpaySignature: 'sig_simulated',
    );

    if (success) {
      setState(() => _phase = _PaymentPhase.success);
      _confettiController.forward();
    } else {
      setState(() => _phase = _PaymentPhase.failure);
    }
  }

  /// Handles a real Razorpay success callback.
  Future<void> handlePaymentSuccess({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    final controller = ref.read(premiumControllerProvider.notifier);
    final success = await controller.verifyPayment(
      orderId: _orderId!,
      razorpayPaymentId: paymentId,
      razorpayOrderId: orderId,
      razorpaySignature: signature,
    );

    if (success) {
      setState(() => _phase = _PaymentPhase.success);
      _confettiController.forward();
    } else {
      setState(() => _phase = _PaymentPhase.failure);
    }
  }

  /// Handles a real Razorpay error callback.
  void handlePaymentError({
    required String code,
    required String message,
  }) async {
    if (_orderId != null) {
      await ref.read(premiumControllerProvider.notifier).handlePaymentFailure(
            orderId: _orderId!,
            errorCode: code,
            errorMessage: message,
          );
    }
    setState(() => _phase = _PaymentPhase.failure);
  }

  @override
  Widget build(BuildContext context) {
    final premiumState = ref.watch(premiumControllerProvider);

    return Scaffold(
      appBar: _phase == _PaymentPhase.success
          ? null
          : AppBar(
              title: Text(
                'Payment',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textPrimaryLight,
              elevation: 0,
            ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _buildPhase(premiumState),
      ),
    );
  }

  Widget _buildPhase(PremiumState premiumState) {
    switch (_phase) {
      case _PaymentPhase.summary:
        return _buildSummary();
      case _PaymentPhase.processing:
        return _buildProcessing();
      case _PaymentPhase.success:
        return _buildSuccess();
      case _PaymentPhase.failure:
        return _buildFailure(premiumState.errorMessage);
    }
  }

  // ---------------------------------------------------------------------------
  // Summary phase
  // ---------------------------------------------------------------------------

  Widget _buildSummary() {
    final perMonth = (widget.price / widget.durationMonths).ceil();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Order summary card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Card header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(10),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        color: AppColors.primary,
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Order Summary',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),

                // Plan details
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Plan',
                        value: '${widget.tierName} Membership',
                      ),
                      const SizedBox(height: 12),
                      _SummaryRow(
                        label: 'Duration',
                        value: widget.durationLabel,
                      ),
                      const SizedBox(height: 12),
                      _SummaryRow(
                        label: 'Per Month',
                        value: '\u20B9$perMonth',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(color: AppColors.dividerLight),
                      ),
                      _SummaryRow(
                        label: 'Total',
                        value: '\u20B9${widget.price}',
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Security badges
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SecurityBadge(
                icon: Icons.lock_outlined,
                label: 'Secure\nPayment',
              ),
              const SizedBox(width: 24),
              _SecurityBadge(
                icon: Icons.verified_user_outlined,
                label: '256-bit\nEncryption',
              ),
              const SizedBox(width: 24),
              _SecurityBadge(
                icon: Icons.replay_outlined,
                label: '30-day\nRefund',
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Pay button
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _startPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.payment_rounded, size: 24),
                  const SizedBox(width: 10),
                  Text('Pay \u20B9${widget.price}'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Razorpay branding
          Center(
            child: Text(
              'Powered by Razorpay',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Processing phase
  // ---------------------------------------------------------------------------

  Widget _buildProcessing() {
    return Center(
      key: const ValueKey('processing'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Processing Payment...',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please do not press back or close the app',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Success phase
  // ---------------------------------------------------------------------------

  Widget _buildSuccess() {
    return SafeArea(
      child: Center(
        key: const ValueKey('success'),
        child: AnimatedBuilder(
          animation: _confettiAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _confettiAnimation.value.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 0.8 + (_confettiAnimation.value * 0.2),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success icon with animated ring
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success.withAlpha(20),
                    border: Border.all(
                      color: AppColors.success.withAlpha(60),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 64,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 32),

                // Confetti description (decorative stars)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.auto_awesome,
                        color: [
                          AppColors.accent,
                          AppColors.saffron,
                          AppColors.primary,
                          AppColors.gold,
                          AppColors.accent,
                        ][i],
                        size: 20,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),

                Text(
                  'Payment Successful!',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Your premium features are now active!',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.textSecondaryLight,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${widget.tierName} Plan - ${widget.durationLabel}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => context.go('/home'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Start Exploring'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Failure phase
  // ---------------------------------------------------------------------------

  Widget _buildFailure(String? errorMessage) {
    return Center(
      key: const ValueKey('failure'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.error.withAlpha(20),
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 56,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Payment Failed',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Something went wrong. Please try again.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondaryLight,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(premiumControllerProvider.notifier).reset();
                  setState(() => _phase = _PaymentPhase.summary);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Try Again'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: Text(
                'Go Back to Plans',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Payment phase enum
// =============================================================================

enum _PaymentPhase { summary, processing, success, failure }

// =============================================================================
// Helper widgets
// =============================================================================

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            color: isBold
                ? AppColors.textPrimaryLight
                : AppColors.textSecondaryLight,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: isBold ? 18 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isBold ? AppColors.primary : AppColors.textPrimaryLight,
          ),
        ),
      ],
    );
  }
}

class _SecurityBadge extends StatelessWidget {
  const _SecurityBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.success.withAlpha(15),
          ),
          child: Icon(icon, color: AppColors.success, size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textSecondaryLight,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
