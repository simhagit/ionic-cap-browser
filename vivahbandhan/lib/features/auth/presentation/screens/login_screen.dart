import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/utils/validators.dart';
import 'package:vivahbandhan/core/widgets/custom_text_field.dart';
import 'package:vivahbandhan/features/auth/presentation/providers/auth_provider.dart';

/// Login screen with Phone / Email tabs, Google Sign-In, and Indian-themed
/// decorative elements using the maroon/gold color scheme.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Phone tab
  final _phoneFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  // Email tab
  final _emailFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Actions
  // -------------------------------------------------------------------------

  void _sendOtp() {
    if (!_phoneFormKey.currentState!.validate()) return;

    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    ref.read(authControllerProvider.notifier).signInWithPhone('+91$phone');
  }

  void _signInWithEmail() {
    if (!_emailFormKey.currentState!.validate()) return;

    ref.read(authControllerProvider.notifier).signInWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  void _signInWithGoogle() {
    ref.read(authControllerProvider.notifier).signInWithGoogle();
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController();
    final resetFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Reset Password',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Form(
          key: resetFormKey,
          child: CustomTextField(
            controller: resetEmailController,
            label: 'Email',
            hint: 'Enter your registered email',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (resetFormKey.currentState!.validate()) {
                ref
                    .read(authControllerProvider.notifier)
                    .resetPassword(resetEmailController.text.trim());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'If this email is registered, a password reset link has been sent.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final size = MediaQuery.of(context).size;

    // Listen to state changes for navigation and error display.
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next.isOtpSent) {
        final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
        context.push('/otp-verification', extra: {
          'phoneNumber': phone,
          'verificationId': next.verificationId,
        });
      } else if (next.isAuthenticated) {
        context.go('/home');
      } else if (next.isError && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
        ref.read(authControllerProvider.notifier).resetState();
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          // Indian-themed background gradient
          Container(
            width: double.infinity,
            height: size.height * 0.35,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: CustomPaint(
              painter: _LoginPatternPainter(),
            ),
          ),

          // Main scrollable content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // Logo and branding
                  _buildLogoSection(),

                  const SizedBox(height: 32),

                  // Login card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(25),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Tab bar
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.dividerLight,
                                width: 1,
                              ),
                            ),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            labelColor: AppColors.primary,
                            unselectedLabelColor: AppColors.textSecondaryLight,
                            indicatorColor: AppColors.primary,
                            indicatorWeight: 3,
                            labelStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            unselectedLabelStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                            tabs: const [
                              Tab(
                                icon: Icon(Icons.phone_android, size: 20),
                                text: 'Phone Login',
                              ),
                              Tab(
                                icon: Icon(Icons.email_outlined, size: 20),
                                text: 'Email Login',
                              ),
                            ],
                          ),
                        ),

                        // Tab content
                        SizedBox(
                          height: 240,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildPhoneTab(authState),
                              _buildEmailTab(authState),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // "OR" divider
                  _buildOrDivider(),

                  const SizedBox(height: 24),

                  // Google Sign-In button
                  _buildGoogleSignInButton(authState),

                  const SizedBox(height: 32),

                  // Register link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'New user? ',
                        style: GoogleFonts.poppins(
                          color: AppColors.textSecondaryLight,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/register'),
                        child: Text(
                          'Register here',
                          style: GoogleFonts.poppins(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Full-screen loading overlay
          if (authState.isLoading)
            Container(
              color: Colors.black.withAlpha(60),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Widget builders
  // -------------------------------------------------------------------------

  Widget _buildLogoSection() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withAlpha(60),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.favorite,
              size: 40,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'VivahBandhan',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Sign in to continue',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: Colors.white.withAlpha(200),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneTab(AuthState authState) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _phoneFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            CustomTextField(
              controller: _phoneController,
              label: 'Phone Number',
              hint: '98765 43210',
              prefixText: '+91  ',
              prefixIcon: Icons.phone_outlined,
              isPhoneNumber: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              validator: Validators.validatePhoneNumber,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: authState.isLoading ? null : _sendOtp,
                icon: const Icon(Icons.sms_outlined, size: 20),
                label: Text(
                  'Send OTP',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailTab(AuthState authState) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _emailFormKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _emailController,
                label: 'Email',
                hint: 'you@example.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Enter your password',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                enableObscureToggle: true,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _showForgotPasswordDialog,
                  child: Text(
                    'Forgot Password?',
                    style: GoogleFonts.poppins(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: authState.isLoading ? null : _signInWithEmail,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Login',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.dividerLight)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
            style: GoogleFonts.poppins(
              color: AppColors.textSecondaryLight,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.dividerLight)),
      ],
    );
  }

  Widget _buildGoogleSignInButton(AuthState authState) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: authState.isLoading ? null : _signInWithGoogle,
        icon: Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.g_mobiledata_rounded,
            size: 28,
            color: AppColors.textPrimaryLight,
          ),
        ),
        label: Text(
          'Sign in with Google',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimaryLight,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.dividerLight, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Decorative Indian-themed pattern for the login header
// ---------------------------------------------------------------------------

class _LoginPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Curved lines
    for (int i = 0; i < 5; i++) {
      final path = Path();
      path.moveTo(0, size.height * (0.3 + i * 0.15));
      path.quadraticBezierTo(
        size.width * 0.5,
        size.height * (0.1 + i * 0.15),
        size.width,
        size.height * (0.3 + i * 0.15),
      );
      canvas.drawPath(path, paint);
    }

    // Decorative dots
    final dotPaint = Paint()
      ..color = AppColors.accent.withAlpha(25)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * (math.pi / 180);
      canvas.drawCircle(
        Offset(
          size.width * 0.85 + 40 * math.cos(angle),
          size.height * 0.3 + 40 * math.sin(angle),
        ),
        3,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
